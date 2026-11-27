#include "Engine.h"
#include "Renderer.h"
#include "CameraControllers.h"
#include <android/log.h>
#include <cmath>

#define LOG_TAG "CodeWallEngine"
#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, LOG_TAG, __VA_ARGS__)
#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, LOG_TAG, __VA_ARGS__)

Engine::Engine() {
    startTime_ = std::chrono::steady_clock::now();
    lastFrameTime_ = startTime_;
}

Engine::~Engine() {
    destroy();
}

bool Engine::init(ANativeWindow* window, int width, int height) {
    window_ = window;
    width_ = width;
    height_ = height;

    initEGL(window);
    if (display_ == EGL_NO_DISPLAY) {
        LOGE("EGL init failed");
        return false;
    }

    renderer_ = std::make_unique<Renderer>();
    if (!renderer_->init(width, height)) {
        LOGE("Renderer init failed");
        return false;
    }

    camera_ = std::make_unique<CameraController>();
    camera_->setViewport(width, height);

    // Default flags: orbit camera + PBR sphere
    setFlag(config_.featureFlags, Feature::CamOrbit, true);
    setFlag(config_.featureFlags, Feature::ScenePBRSphere, true);
    setFlag(config_.featureFlags, Feature::PerfAdaptiveFPS, true);
    setFlag(config_.featureFlags, Feature::PerfZeroDrain, true);

    LOGI("Engine initialized %dx%d", width, height);
    return true;
}

void Engine::resize(int width, int height) {
    width_ = width;
    height_ = height;
    if (renderer_) renderer_->resize(width, height);
    if (camera_) camera_->setViewport(width, height);
}

void Engine::destroy() {
    if (renderer_) {
        renderer_->destroy();
        renderer_.reset();
    }
    camera_.reset();
    destroyEGL();
    window_ = nullptr;
}

void Engine::initEGL(ANativeWindow* window) {
    display_ = eglGetDisplay(EGL_DEFAULT_DISPLAY);
    if (display_ == EGL_NO_DISPLAY) return;

    EGLint major = 0, minor = 0;
    if (!eglInitialize(display_, &major, &minor)) {
        display_ = EGL_NO_DISPLAY;
        return;
    }

    const EGLint attribs[] = {
        EGL_SURFACE_TYPE, EGL_WINDOW_BIT,
        EGL_RENDERABLE_TYPE, EGL_OPENGL_ES3_BIT,
        EGL_BLUE_SIZE, 8,
        EGL_GREEN_SIZE, 8,
        EGL_RED_SIZE, 8,
        EGL_ALPHA_SIZE, 8,
        EGL_DEPTH_SIZE, 24,
        EGL_NONE
    };

    EGLConfig config = nullptr;
    EGLint numConfigs = 0;
    eglChooseConfig(display_, attribs, &config, 1, &numConfigs);
    if (numConfigs == 0) {
        destroyEGL();
        return;
    }

    const EGLint contextAttribs[] = {
        EGL_CONTEXT_CLIENT_VERSION, 3,
        EGL_NONE
    };
    context_ = eglCreateContext(display_, config, EGL_NO_CONTEXT, contextAttribs);
    surface_ = eglCreateWindowSurface(display_, config, window, nullptr);

    if (context_ == EGL_NO_CONTEXT || surface_ == EGL_NO_SURFACE) {
        destroyEGL();
        return;
    }

    eglMakeCurrent(display_, surface_, surface_, context_);
}

void Engine::destroyEGL() {
    if (display_ != EGL_NO_DISPLAY) {
        eglMakeCurrent(display_, EGL_NO_SURFACE, EGL_NO_SURFACE, EGL_NO_CONTEXT);
        if (context_ != EGL_NO_CONTEXT) eglDestroyContext(display_, context_);
        if (surface_ != EGL_NO_SURFACE) eglDestroySurface(display_, surface_);
        eglTerminate(display_);
    }
    display_ = EGL_NO_DISPLAY;
    context_ = EGL_NO_CONTEXT;
    surface_ = EGL_NO_SURFACE;
}

void Engine::updateConfig(const EngineConfig& cfg) {
    config_ = cfg;
}

void Engine::setVisible(bool visible) {
    visible_.store(visible, std::memory_order_relaxed);
    config_.isVisible = visible;
}

void Engine::setInteractive(bool interactive) {
    interactive_.store(interactive, std::memory_order_relaxed);
    config_.isInteractive = interactive;
}

void Engine::setPerformanceProfile(int profile) {
    config_.performanceProfile = profile;
    switch (profile) {
        case 0: config_.targetFps = 30; break;
        case 1: config_.targetFps = 60; break;
        case 2: config_.targetFps = 120; break;
        default: config_.targetFps = 60; break;
    }
}

void Engine::updateTiming() {
    auto now = std::chrono::steady_clock::now();
    float dt = std::chrono::duration<float>(now - lastFrameTime_).count();
    lastFrameTime_ = now;
    config_.deltaTime = dt;
    config_.time = std::chrono::duration<float>(now - startTime_).count();

    frameCounter_++;
    if (frameCounter_ >= 30) {
        measuredFps_ = 30.0f / std::max(dt * 30.0f, 0.001f);
        frameCounter_ = 0;
    }
}

void Engine::applyAdaptiveFPS() {
    if (!isEnabled(config_.featureFlags, Feature::PerfAdaptiveFPS)) return;

    if (config_.performanceProfile == 3) { // Auto
        if (config_.deviceTempC > 42.0f || config_.batteryLevel < 0.2f) {
            config_.targetFps = 30;
            config_.renderScale = 0.75f;
        } else if (config_.deviceTempC > 38.0f) {
            config_.targetFps = 60;
            config_.renderScale = 0.9f;
        } else {
            config_.targetFps = 60;
            config_.renderScale = 1.0f;
        }
    }
}

void Engine::applyThermalThrottling() {
    if (!isEnabled(config_.featureFlags, Feature::PerfThermalGuard)) return;
    if (config_.deviceTempC > 45.0f) {
        // Disable heavy effects
        setFlag(config_.featureFlags, Feature::PostKawaseBlur, false);
        setFlag(config_.featureFlags, Feature::SceneBlackHole, false);
        config_.renderScale = 0.7f;
    }
}

void Engine::onDrawFrame() {
    if (!visible_.load(std::memory_order_relaxed)) {
        // Zero-Drain: do nothing
        return;
    }

    if (display_ == EGL_NO_DISPLAY || surface_ == EGL_NO_SURFACE) return;

    updateTiming();
    applyAdaptiveFPS();
    applyThermalThrottling();

    // Simple frame limiter
    float targetDt = 1.0f / static_cast<float>(config_.targetFps);
    if (config_.deltaTime < targetDt * 0.8f) {
        // too fast, skip heavy work occasionally (simple)
    }

    camera_->update(config_, config_.deltaTime);

    renderer_->beginFrame(config_, *camera_);
    renderer_->drawPBRSphere(config_);
    renderer_->endFrame();

    eglSwapBuffers(display_, surface_);
}
