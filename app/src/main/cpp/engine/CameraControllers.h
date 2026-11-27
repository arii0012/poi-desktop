#pragma once

#include "EngineConfig.h"
#include <cmath>

struct Mat4 {
    float m[16];

    static Mat4 identity() {
        Mat4 r{};
        r.m[0] = r.m[5] = r.m[10] = r.m[15] = 1.0f;
        return r;
    }

    static Mat4 perspective(float fovDeg, float aspect, float zNear, float zFar) {
        Mat4 r{};
        float f = 1.0f / std::tan(fovDeg * 0.00872664625f);
        r.m[0]  = f / aspect;
        r.m[5]  = f;
        r.m[10] = (zFar + zNear) / (zNear - zFar);
        r.m[11] = -1.0f;
        r.m[14] = (2.0f * zFar * zNear) / (zNear - zFar);
        return r;
    }

    static Mat4 lookAt(float eyeX, float eyeY, float eyeZ,
                       float cenX, float cenY, float cenZ,
                       float upX, float upY, float upZ) {
        float fx = cenX - eyeX;
        float fy = cenY - eyeY;
        float fz = cenZ - eyeZ;
        float flen = std::sqrt(fx*fx + fy*fy + fz*fz);
        if (flen > 1e-6f) { fx /= flen; fy /= flen; fz /= flen; }

        float sx = fy * upZ - fz * upY;
        float sy = fz * upX - fx * upZ;
        float sz = fx * upY - fy * upX;
        float slen = std::sqrt(sx*sx + sy*sy + sz*sz);
        if (slen > 1e-6f) { sx /= slen; sy /= slen; sz /= slen; }

        float ux = sy * fz - sz * fy;
        float uy = sz * fx - sx * fz;
        float uz = sx * fy - sy * fx;

        Mat4 r = identity();
        r.m[0] = sx;  r.m[4] = sy;  r.m[8]  = sz;
        r.m[1] = ux;  r.m[5] = uy;  r.m[9]  = uz;
        r.m[2] = -fx; r.m[6] = -fy; r.m[10] = -fz;
        r.m[12] = -(sx*eyeX + sy*eyeY + sz*eyeZ);
        r.m[13] = -(ux*eyeX + uy*eyeY + uz*eyeZ);
        r.m[14] =  (fx*eyeX + fy*eyeY + fz*eyeZ);
        return r;
    }
};

class CameraController {
public:
    CameraController();

    void update(const EngineConfig& cfg, float dt);
    void setViewport(int width, int height);

    const Mat4& viewMatrix() const { return view_; }
    const Mat4& projMatrix() const { return proj_; }
    const float* eye() const { return eye_; }

private:
    void updateStatic(const EngineConfig& cfg);
    void updateLevitation(const EngineConfig& cfg, float t);
    void updateOrbit(const EngineConfig& cfg, float t);
    void updateBreathing(const EngineConfig& cfg, float t);
    void updatePendulum(const EngineConfig& cfg, float t);
    void updateWave(const EngineConfig& cfg, float t);
    void updateFreeLook(const EngineConfig& cfg);

    Mat4 view_ = Mat4::identity();
    Mat4 proj_ = Mat4::identity();
    float eye_[3] = {0.0f, 0.0f, 4.0f};
    float target_[3] = {0.0f, 0.0f, 0.0f};
    int width_ = 1080;
    int height_ = 1920;
    float time_ = 0.0f;
};
