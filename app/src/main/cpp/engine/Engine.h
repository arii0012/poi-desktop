#pragma once

#include "EngineConfig.h"
#include <android/native_window.h>
#include <EGL/egl.h>
#include <GLES3/gl3.h>
#include <memory>
#include <atomic>
#include <chrono>

class Renderer;
class CameraController;

class Engine {
public:
    Engine();
    ~Engine();

    bool init(ANativeWindow* window, int width, int height);
    void resize(int width, int height);
    void destroy();

    void onDrawFrame();
    void updateConfig(const EngineConfig& cfg);

    void setVisible(bool visible);
    void setInteractive(bool interactive);
    void setPerformanceProfile(int profile);

    EngineConfig& config() { return config_; }
    const EngineConfig& config() const { return config_; }

    int width() const { return width_; }
    int height() const { return height_; }

private:
    void initEGL(ANativeWindow* window);
    void destroyEGL();
    void updateTiming();
    void applyAdaptiveFPS();
    void applyThermalThrottling();

    EngineConfig config_{};
    std::atomic<bool> visible_{true};
    std::atomic<bool> interactive_{true};

    EGLDisplay display_ = EGL_NO_DISPLAY;
    EGLSurface surface_ = EGL_NO_SURFACE;
    EGLContext context_ = EGL_NO_CONTEXT;
    ANativeWindow* window_ = nullptr;

    int width_ = 0;
    int height_ = 0;

    std::unique_ptr<Renderer> renderer_;
    std::unique_ptr<CameraController> camera_;

    std::chrono::steady_clock::time_point startTime_;
    std::chrono::steady_clock::time_point lastFrameTime_;
    float measuredFps_ = 60.0f;
    int frameCounter_ = 0;
};
