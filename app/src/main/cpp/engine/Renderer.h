#pragma once

#include "EngineConfig.h"
#include "CameraControllers.h"
#include <GLES3/gl3.h>

class Renderer {
public:
    Renderer();
    ~Renderer();

    bool init(int width, int height);
    void resize(int width, int height);
    void destroy();

    void beginFrame(const EngineConfig& cfg, const CameraController& cam);
    void drawPBRSphere(const EngineConfig& cfg);
    void endFrame();

    GLuint sceneTexture() const { return sceneColorTex_; }
    int width() const { return width_; }
    int height() const { return height_; }

private:
    bool createShaders();
    bool createSphereMesh();
    bool createFramebuffer(int w, int h);
    void destroyFramebuffer();

    GLuint compileShader(GLenum type, const char* source);
    GLuint linkProgram(GLuint vs, GLuint fs);

    int width_ = 0;
    int height_ = 0;

    // Main FBO for scene
    GLuint fbo_ = 0;
    GLuint sceneColorTex_ = 0;
    GLuint sceneDepthRbo_ = 0;

    // PBR sphere
    GLuint sphereVao_ = 0;
    GLuint sphereVbo_ = 0;
    GLuint sphereIbo_ = 0;
    int sphereIndexCount_ = 0;

    GLuint pbrProgram_ = 0;
    GLint loc_uMVP_ = -1;
    GLint loc_uModel_ = -1;
    GLint loc_uView_ = -1;
    GLint loc_uLightDir_ = -1;
    GLint loc_uLightColor_ = -1;
    GLint loc_uLightIntensity_ = -1;
    GLint loc_uAlbedo_ = -1;
    GLint loc_uRoughness_ = -1;
    GLint loc_uMetallic_ = -1;
    GLint loc_uAO_ = -1;
    GLint loc_uEmission_ = -1;
    GLint loc_uCamPos_ = -1;
};
