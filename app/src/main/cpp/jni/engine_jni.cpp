#include <jni.h>
#include <android/native_window_jni.h>
#include <android/log.h>
#include "engine/Engine.h"
#include "engine/EngineConfig.h"
#include <cstring>

#define LOG_TAG "CodeWallJNI"
#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, LOG_TAG, __VA_ARGS__)

static Engine* g_engine = nullptr;

extern "C" {

JNIEXPORT jlong JNICALL
Java_com_codewall_NativeBridge_nativeInit(JNIEnv* env, jclass, jobject surface, jint width, jint height) {
    if (g_engine) {
        g_engine->destroy();
        delete g_engine;
        g_engine = nullptr;
    }

    ANativeWindow* window = ANativeWindow_fromSurface(env, surface);
    if (!window) {
        return 0;
    }

    g_engine = new Engine();
    if (!g_engine->init(window, width, height)) {
        delete g_engine;
        g_engine = nullptr;
        ANativeWindow_release(window);
        return 0;
    }
    return reinterpret_cast<jlong>(g_engine);
}

JNIEXPORT void JNICALL
Java_com_codewall_NativeBridge_nativeDestroy(JNIEnv*, jclass, jlong handle) {
    Engine* engine = reinterpret_cast<Engine*>(handle);
    if (engine) {
        engine->destroy();
        delete engine;
        if (engine == g_engine) g_engine = nullptr;
    }
}

JNIEXPORT void JNICALL
Java_com_codewall_NativeBridge_nativeResize(JNIEnv*, jclass, jlong handle, jint width, jint height) {
    Engine* engine = reinterpret_cast<Engine*>(handle);
    if (engine) engine->resize(width, height);
}

JNIEXPORT void JNICALL
Java_com_codewall_NativeBridge_nativeDrawFrame(JNIEnv*, jclass, jlong handle) {
    Engine* engine = reinterpret_cast<Engine*>(handle);
    if (engine) engine->onDrawFrame();
}

JNIEXPORT void JNICALL
Java_com_codewall_NativeBridge_nativeSetVisible(JNIEnv*, jclass, jlong handle, jboolean visible) {
    Engine* engine = reinterpret_cast<Engine*>(handle);
    if (engine) engine->setVisible(visible);
}

JNIEXPORT void JNICALL
Java_com_codewall_NativeBridge_nativeSetConfig(JNIEnv* env, jclass, jlong handle, jbyteArray configBytes) {
    Engine* engine = reinterpret_cast<Engine*>(handle);
    if (!engine) return;

    jsize len = env->GetArrayLength(configBytes);
    if (len < static_cast<jsize>(sizeof(EngineConfig))) return;

    jbyte* bytes = env->GetByteArrayElements(configBytes, nullptr);
    if (!bytes) return;

    EngineConfig cfg;
    std::memcpy(&cfg, bytes, sizeof(EngineConfig));
    engine->updateConfig(cfg);

    env->ReleaseByteArrayElements(configBytes, bytes, JNI_ABORT);
}

JNIEXPORT void JNICALL
Java_com_codewall_NativeBridge_nativeSetPerformanceProfile(JNIEnv*, jclass, jlong handle, jint profile) {
    Engine* engine = reinterpret_cast<Engine*>(handle);
    if (engine) engine->setPerformanceProfile(profile);
}

} // extern "C"
