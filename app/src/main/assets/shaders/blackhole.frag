#version 300 es
precision highp float;

uniform vec2 uResolution;
uniform float uTime;
uniform float uMass;
uniform float uSpin;
uniform float uDiskIntensity;
uniform float uDiskRadius;
uniform vec3 uCamPos;

out vec4 FragColor;

#define MAX_STEPS 64
#define MAX_DIST 30.0
#define EPS 0.001

// Simple hash
float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// Accretion disk noise
float diskNoise(vec2 p) {
    return hash(floor(p)) * 0.5 + hash(floor(p * 2.0)) * 0.25 + hash(floor(p * 4.0)) * 0.125;
}

// Schwarzschild-like potential (simplified ray bending)
vec3 bendRay(vec3 ro, vec3 rd, float mass) {
    vec3 pos = ro;
    vec3 vel = rd;
    float dt = 0.08;
    for (int i = 0; i < MAX_STEPS; i++) {
        float r = length(pos);
        if (r < 1.2 * mass) {
            return vec3(0.0); // captured by event horizon
        }
        if (r > MAX_DIST) break;

        // Gravitational acceleration toward singularity
        vec3 acc = -normalize(pos) * (mass / (r * r + 0.01));
        // Frame dragging (spin)
        acc += cross(vec3(0.0, uSpin, 0.0), vel) * 0.15;

        vel += acc * dt;
        vel = normalize(vel);
        pos += vel * dt * 0.6;
    }
    return pos;
}

void main() {
    vec2 uv = (gl_FragCoord.xy - 0.5 * uResolution) / uResolution.y;

    vec3 ro = uCamPos;
    vec3 rd = normalize(vec3(uv, -1.5));

    // Bend the ray
    vec3 hit = bendRay(ro, rd, uMass);

    vec3 color = vec3(0.0);

    if (length(hit) > 0.01) {
        // Background stars
        float stars = step(0.997, hash(hit.xy * 20.0 + uTime * 0.01));
        color += stars * vec3(0.9, 0.95, 1.0);

        // Accretion disk
        float r = length(hit.xz);
        float y = abs(hit.y);
        if (r > 1.8 * uMass && r < uDiskRadius && y < 0.25) {
            float angle = atan(hit.z, hit.x);
            float dens = smoothstep(uDiskRadius, 2.0 * uMass, r);
            dens *= smoothstep(0.25, 0.0, y);
            float n = diskNoise(vec2(angle * 3.0 + uTime * 1.5, r * 2.0));
            vec3 diskCol = mix(vec3(1.0, 0.4, 0.1), vec3(1.0, 0.9, 0.5), n);
            color += diskCol * dens * uDiskIntensity * (1.0 + n * 0.8);
        }

        // Photon ring glow
        float photonRing = abs(length(hit) - 2.5 * uMass);
        color += vec3(1.0, 0.7, 0.3) * exp(-photonRing * 8.0) * 1.5;
    } else {
        // Inside event horizon – pure black
        color = vec3(0.0);
    }

    // Vignette
    float vig = 1.0 - smoothstep(0.6, 1.4, length(uv));
    color *= vig;

    // Tonemap
    color = color / (color + vec3(1.0));
    FragColor = vec4(color, 1.0);
}
