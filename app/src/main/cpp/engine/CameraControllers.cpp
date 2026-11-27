#include "CameraControllers.h"
#include <algorithm>

CameraController::CameraController() {
    view_ = Mat4::identity();
    proj_ = Mat4::identity();
}

void CameraController::setViewport(int width, int height) {
    width_ = width > 0 ? width : 1;
    height_ = height > 0 ? height : 1;
}

void CameraController::update(const EngineConfig& cfg, float dt) {
    time_ += dt;
    float t = time_;

    float aspect = static_cast<float>(width_) / static_cast<float>(height_);
    proj_ = Mat4::perspective(cfg.camFov, aspect, 0.05f, 200.0f);

    if (isEnabled(cfg.featureFlags, Feature::CamOrbit)) {
        updateOrbit(cfg, t);
    } else if (isEnabled(cfg.featureFlags, Feature::CamLevitation)) {
        updateLevitation(cfg, t);
    } else if (isEnabled(cfg.featureFlags, Feature::CamBreathing)) {
        updateBreathing(cfg, t);
    } else if (isEnabled(cfg.featureFlags, Feature::CamPendulum)) {
        updatePendulum(cfg, t);
    } else if (isEnabled(cfg.featureFlags, Feature::CamWave)) {
        updateWave(cfg, t);
    } else if (isEnabled(cfg.featureFlags, Feature::CamFreeLook)) {
        updateFreeLook(cfg);
    } else {
        updateStatic(cfg);
    }

    // Gyro parallax (always applied as small offset when enabled)
    if (isEnabled(cfg.featureFlags, Feature::SensorGyro)) {
        eye_[0] += cfg.gyroY * 0.35f;
        eye_[1] += cfg.gyroX * 0.25f;
    }

    view_ = Mat4::lookAt(eye_[0], eye_[1], eye_[2],
                         target_[0], target_[1], target_[2],
                         0.0f, 1.0f, 0.0f);
}

void CameraController::updateStatic(const EngineConfig& cfg) {
    float r = cfg.camRadius;
    eye_[0] = 0.0f;
    eye_[1] = 0.4f;
    eye_[2] = r;
    target_[0] = target_[1] = target_[2] = 0.0f;
}

void CameraController::updateLevitation(const EngineConfig& cfg, float t) {
    float r = cfg.camRadius;
    float speed = cfg.camSpeed;
    eye_[0] = std::sin(t * speed * 0.7f) * 0.25f;
    eye_[1] = 0.35f + std::sin(t * speed) * 0.18f;
    eye_[2] = r + std::cos(t * speed * 0.5f) * 0.15f;
    target_[0] = target_[1] = target_[2] = 0.0f;
}

void CameraController::updateOrbit(const EngineConfig& cfg, float t) {
    float r = cfg.camRadius;
    float speed = cfg.camSpeed;
    float angle = t * speed + cfg.camOrbitAngle;
    float pitch = cfg.camPitch;

    eye_[0] = r * std::cos(pitch) * std::sin(angle);
    eye_[1] = r * std::sin(pitch);
    eye_[2] = r * std::cos(pitch) * std::cos(angle);
    target_[0] = target_[1] = target_[2] = 0.0f;
}

void CameraController::updateBreathing(const EngineConfig& cfg, float t) {
    float base = cfg.camRadius;
    float speed = cfg.camSpeed;
    float pulse = 0.5f + 0.5f * std::sin(t * speed * 1.5f);
    float r = base * (0.85f + 0.25f * pulse);

    eye_[0] = 0.0f;
    eye_[1] = 0.3f;
    eye_[2] = r;
    target_[0] = target_[1] = target_[2] = 0.0f;
}

void CameraController::updatePendulum(const EngineConfig& cfg, float t) {
    float r = cfg.camRadius;
    float speed = cfg.camSpeed;
    float swing = std::sin(t * speed) * 0.9f;

    eye_[0] = r * std::sin(swing);
    eye_[1] = 0.4f + std::abs(std::sin(swing)) * 0.2f;
    eye_[2] = r * std::cos(swing);
    target_[0] = target_[1] = target_[2] = 0.0f;
}

void CameraController::updateWave(const EngineConfig& cfg, float t) {
    float r = cfg.camRadius;
    float speed = cfg.camSpeed;

    eye_[0] = std::sin(t * speed * 0.8f) * 0.6f;
    eye_[1] = 0.3f + std::sin(t * speed * 1.3f) * 0.4f;
    eye_[2] = r + std::sin(t * speed * 0.5f) * 0.5f;
    target_[0] = std::sin(t * speed * 0.4f) * 0.15f;
    target_[1] = 0.0f;
    target_[2] = 0.0f;
}

void CameraController::updateFreeLook(const EngineConfig& cfg) {
    float r = cfg.camRadius;
    float yaw = cfg.camYaw;
    float pitch = std::clamp(cfg.camPitch, -1.4f, 1.4f);

    eye_[0] = r * std::cos(pitch) * std::sin(yaw);
    eye_[1] = r * std::sin(pitch);
    eye_[2] = r * std::cos(pitch) * std::cos(yaw);
    target_[0] = target_[1] = target_[2] = 0.0f;
}
