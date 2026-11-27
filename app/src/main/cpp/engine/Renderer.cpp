#include "Renderer.h"
#include <cmath>
#include <vector>
#include <android/log.h>

#define LOG_TAG "CodeWallRenderer"
#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, LOG_TAG, __VA_ARGS__)

static const char* kPbrVS = R"(#version 300 es
precision highp float;
layout(location = 0) in vec3 aPos;
layout(location = 1) in vec3 aNormal;
uniform mat4 uMVP;
uniform mat4 uModel;
out vec3 vWorldPos;
out vec3 vNormal;
void main() {
    vec4 world = uModel * vec4(aPos, 1.0);
    vWorldPos = world.xyz;
    vNormal = mat3(uModel) * aNormal;
    gl_Position = uMVP * vec4(aPos, 1.0);
}
)";

static const char* kPbrFS = R"(#version 300 es
precision highp float;
in vec3 vWorldPos;
in vec3 vNormal;
uniform vec3 uLightDir;
uniform vec3 uLightColor;
uniform float uLightIntensity;
uniform vec3 uAlbedo;
uniform float uRoughness;
uniform float uMetallic;
uniform float uAO;
uniform float uEmission;
uniform vec3 uCamPos;
out vec4 FragColor;

const float PI = 3.14159265359;

float DistributionGGX(vec3 N, vec3 H, float roughness) {
    float a = roughness * roughness;
    float a2 = a * a;
    float NdotH = max(dot(N, H), 0.0);
    float NdotH2 = NdotH * NdotH;
    float denom = (NdotH2 * (a2 - 1.0) + 1.0);
    denom = PI * denom * denom;
    return a2 / max(denom, 0.0001);
}

float GeometrySchlickGGX(float NdotV, float roughness) {
    float r = roughness + 1.0;
    float k = (r * r) / 8.0;
    return NdotV / (NdotV * (1.0 - k) + k);
}

float GeometrySmith(vec3 N, vec3 V, vec3 L, float roughness) {
    float NdotV = max(dot(N, V), 0.0);
    float NdotL = max(dot(N, L), 0.0);
    return GeometrySchlickGGX(NdotV, roughness) * GeometrySchlickGGX(NdotL, roughness);
}

vec3 fresnelSchlick(float cosTheta, vec3 F0) {
    return F0 + (1.0 - F0) * pow(clamp(1.0 - cosTheta, 0.0, 1.0), 5.0);
}

void main() {
    vec3 N = normalize(vNormal);
    vec3 V = normalize(uCamPos - vWorldPos);
    vec3 L = normalize(uLightDir);
    vec3 H = normalize(V + L);

    vec3 F0 = mix(vec3(0.04), uAlbedo, uMetallic);
    float NDF = DistributionGGX(N, H, uRoughness);
    float G   = GeometrySmith(N, V, L, uRoughness);
    vec3  F   = fresnelSchlick(max(dot(H, V), 0.0), F0);

    vec3 numerator = NDF * G * F;
    float denom = 4.0 * max(dot(N, V), 0.0) * max(dot(N, L), 0.0) + 0.0001;
    vec3 specular = numerator / denom;

    vec3 kS = F;
    vec3 kD = (vec3(1.0) - kS) * (1.0 - uMetallic);
    float NdotL = max(dot(N, L), 0.0);
    vec3 Lo = (kD * uAlbedo / PI + specular) * uLightColor * uLightIntensity * NdotL;

    vec3 ambient = vec3(0.03) * uAlbedo * uAO;
    vec3 color = ambient + Lo + uAlbedo * uEmission;

    color = color / (color + vec3(1.0));
    color = pow(color, vec3(1.0 / 2.2));
    FragColor = vec4(color, 1.0);
}
)";

Renderer::Renderer() = default;

Renderer::~Renderer() {
    destroy();
}

bool Renderer::init(int width, int height) {
    width_ = width;
    height_ = height;
    if (!createShaders()) return false;
    if (!createSphereMesh()) return false;
    if (!createFramebuffer(width, height)) return false;
    return true;
}

void Renderer::resize(int width, int height) {
    if (width == width_ && height == height_) return;
    width_ = width;
    height_ = height;
    destroyFramebuffer();
    createFramebuffer(width, height);
}

void Renderer::destroy() {
    destroyFramebuffer();
    if (sphereVao_) { glDeleteVertexArrays(1, &sphereVao_); sphereVao_ = 0; }
    if (sphereVbo_) { glDeleteBuffers(1, &sphereVbo_); sphereVbo_ = 0; }
    if (sphereIbo_) { glDeleteBuffers(1, &sphereIbo_); sphereIbo_ = 0; }
    if (pbrProgram_) { glDeleteProgram(pbrProgram_); pbrProgram_ = 0; }
}

GLuint Renderer::compileShader(GLenum type, const char* source) {
    GLuint shader = glCreateShader(type);
    glShaderSource(shader, 1, &source, nullptr);
    glCompileShader(shader);
    GLint ok = 0;
    glGetShaderiv(shader, GL_COMPILE_STATUS, &ok);
    if (!ok) {
        char log[512];
        glGetShaderInfoLog(shader, 512, nullptr, log);
        LOGE("Shader compile error: %s", log);
        glDeleteShader(shader);
        return 0;
    }
    return shader;
}

GLuint Renderer::linkProgram(GLuint vs, GLuint fs) {
    GLuint prog = glCreateProgram();
    glAttachShader(prog, vs);
    glAttachShader(prog, fs);
    glLinkProgram(prog);
    GLint ok = 0;
    glGetProgramiv(prog, GL_LINK_STATUS, &ok);
    if (!ok) {
        char log[512];
        glGetProgramInfoLog(prog, 512, nullptr, log);
        LOGE("Program link error: %s", log);
        glDeleteProgram(prog);
        return 0;
    }
    return prog;
}

bool Renderer::createShaders() {
    GLuint vs = compileShader(GL_VERTEX_SHADER, kPbrVS);
    GLuint fs = compileShader(GL_FRAGMENT_SHADER, kPbrFS);
    if (!vs || !fs) return false;
    pbrProgram_ = linkProgram(vs, fs);
    glDeleteShader(vs);
    glDeleteShader(fs);
    if (!pbrProgram_) return false;

    loc_uMVP_ = glGetUniformLocation(pbrProgram_, "uMVP");
    loc_uModel_ = glGetUniformLocation(pbrProgram_, "uModel");
    loc_uView_ = glGetUniformLocation(pbrProgram_, "uView");
    loc_uLightDir_ = glGetUniformLocation(pbrProgram_, "uLightDir");
    loc_uLightColor_ = glGetUniformLocation(pbrProgram_, "uLightColor");
    loc_uLightIntensity_ = glGetUniformLocation(pbrProgram_, "uLightIntensity");
    loc_uAlbedo_ = glGetUniformLocation(pbrProgram_, "uAlbedo");
    loc_uRoughness_ = glGetUniformLocation(pbrProgram_, "uRoughness");
    loc_uMetallic_ = glGetUniformLocation(pbrProgram_, "uMetallic");
    loc_uAO_ = glGetUniformLocation(pbrProgram_, "uAO");
    loc_uEmission_ = glGetUniformLocation(pbrProgram_, "uEmission");
    loc_uCamPos_ = glGetUniformLocation(pbrProgram_, "uCamPos");
    return true;
}

bool Renderer::createSphereMesh() {
    const int stacks = 32;
    const int slices = 32;
    std::vector<float> vertices;
    std::vector<unsigned int> indices;

    for (int i = 0; i <= stacks; ++i) {
        float v = static_cast<float>(i) / stacks;
        float phi = v * 3.14159265f;
        for (int j = 0; j <= slices; ++j) {
            float u = static_cast<float>(j) / slices;
            float theta = u * 6.28318530f;
            float x = std::sin(phi) * std::cos(theta);
            float y = std::cos(phi);
            float z = std::sin(phi) * std::sin(theta);
            vertices.push_back(x);
            vertices.push_back(y);
            vertices.push_back(z);
            vertices.push_back(x);
            vertices.push_back(y);
            vertices.push_back(z);
        }
    }

    for (int i = 0; i < stacks; ++i) {
        for (int j = 0; j < slices; ++j) {
            unsigned int first = i * (slices + 1) + j;
            unsigned int second = first + slices + 1;
            indices.push_back(first);
            indices.push_back(second);
            indices.push_back(first + 1);
            indices.push_back(second);
            indices.push_back(second + 1);
            indices.push_back(first + 1);
        }
    }
    sphereIndexCount_ = static_cast<int>(indices.size());

    glGenVertexArrays(1, &sphereVao_);
    glGenBuffers(1, &sphereVbo_);
    glGenBuffers(1, &sphereIbo_);

    glBindVertexArray(sphereVao_);
    glBindBuffer(GL_ARRAY_BUFFER, sphereVbo_);
    glBufferData(GL_ARRAY_BUFFER, vertices.size() * sizeof(float), vertices.data(), GL_STATIC_DRAW);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, sphereIbo_);
    glBufferData(GL_ELEMENT_ARRAY_BUFFER, indices.size() * sizeof(unsigned int), indices.data(), GL_STATIC_DRAW);

    glEnableVertexAttribArray(0);
    glVertexAttribPointer(0, 3, GL_FLOAT, GL_FALSE, 6 * sizeof(float), (void*)0);
    glEnableVertexAttribArray(1);
    glVertexAttribPointer(1, 3, GL_FLOAT, GL_FALSE, 6 * sizeof(float), (void*)(3 * sizeof(float)));

    glBindVertexArray(0);
    return true;
}

bool Renderer::createFramebuffer(int w, int h) {
    glGenFramebuffers(1, &fbo_);
    glBindFramebuffer(GL_FRAMEBUFFER, fbo_);

    glGenTextures(1, &sceneColorTex_);
    glBindTexture(GL_TEXTURE_2D, sceneColorTex_);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA16F, w, h, 0, GL_RGBA, GL_HALF_FLOAT, nullptr);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, sceneColorTex_, 0);

    glGenRenderbuffers(1, &sceneDepthRbo_);
    glBindRenderbuffer(GL_RENDERBUFFER, sceneDepthRbo_);
    glRenderbufferStorage(GL_RENDERBUFFER, GL_DEPTH24_STENCIL8, w, h);
    glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_DEPTH_STENCIL_ATTACHMENT, GL_RENDERBUFFER, sceneDepthRbo_);

    GLenum status = glCheckFramebufferStatus(GL_FRAMEBUFFER);
    glBindFramebuffer(GL_FRAMEBUFFER, 0);
    return status == GL_FRAMEBUFFER_COMPLETE;
}

void Renderer::destroyFramebuffer() {
    if (sceneColorTex_) { glDeleteTextures(1, &sceneColorTex_); sceneColorTex_ = 0; }
    if (sceneDepthRbo_) { glDeleteRenderbuffers(1, &sceneDepthRbo_); sceneDepthRbo_ = 0; }
    if (fbo_) { glDeleteFramebuffers(1, &fbo_); fbo_ = 0; }
}

void Renderer::beginFrame(const EngineConfig& cfg, const CameraController& cam) {
    int rw = static_cast<int>(width_ * cfg.renderScale);
    int rh = static_cast<int>(height_ * cfg.renderScale);
    if (rw < 64) rw = 64;
    if (rh < 64) rh = 64;

    glBindFramebuffer(GL_FRAMEBUFFER, fbo_);
    glViewport(0, 0, rw, rh);
    glClearColor(0.02f, 0.02f, 0.04f, 1.0f);
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
    glEnable(GL_DEPTH_TEST);
    glEnable(GL_CULL_FACE);
}

void Renderer::drawPBRSphere(const EngineConfig& cfg) {
    if (!isEnabled(cfg.featureFlags, Feature::ScenePBRSphere) &&
        !isEnabled(cfg.featureFlags, Feature::CamOrbit) &&
        !isEnabled(cfg.featureFlags, Feature::CamLevitation)) {
        // still draw as default content
    }

    glUseProgram(pbrProgram_);

    // Simple model matrix (identity + scale)
    float model[16] = {
        1,0,0,0,
        0,1,0,0,
        0,0,1,0,
        0,0,0,1
    };

    // We need view and proj from camera – passed via uniforms later if needed.
    // For MVP we compute a basic one here for the sphere at origin.
    // Full matrix upload is done from Engine using camera matrices.

    float h = cfg.hue;
    float s = cfg.saturation;
    float v = cfg.value;
    // HSV to RGB
    float c = v * s;
    float x = c * (1.0f - std::fabs(std::fmod(h * 6.0f, 2.0f) - 1.0f));
    float m = v - c;
    float r = 0, g = 0, b = 0;
    int sector = static_cast<int>(h * 6.0f) % 6;
    switch (sector) {
        case 0: r=c; g=x; b=0; break;
        case 1: r=x; g=c; b=0; break;
        case 2: r=0; g=c; b=x; break;
        case 3: r=0; g=x; b=c; break;
        case 4: r=x; g=0; b=c; break;
        default: r=c; g=0; b=x; break;
    }
    float albedo[3] = { r + m, g + m, b + m };

    glUniform3fv(loc_uLightDir_, 1, cfg.lightDir);
    glUniform3fv(loc_uLightColor_, 1, cfg.lightColor);
    glUniform1f(loc_uLightIntensity_, cfg.lightIntensity);
    glUniform3fv(loc_uAlbedo_, 1, albedo);
    glUniform1f(loc_uRoughness_, cfg.roughness);
    glUniform1f(loc_uMetallic_, cfg.metallic);
    glUniform1f(loc_uAO_, cfg.ao);
    glUniform1f(loc_uEmission_, cfg.emission);

    glBindVertexArray(sphereVao_);
    glDrawElements(GL_TRIANGLES, sphereIndexCount_, GL_UNSIGNED_INT, nullptr);
    glBindVertexArray(0);
}

void Renderer::endFrame() {
    glBindFramebuffer(GL_FRAMEBUFFER, 0);
}
