#version 300 es
precision highp float;

uniform sampler2D uScene;
uniform vec2 uResolution;
uniform float uTime;

// Feature toggles (0 or 1)
uniform float uGlitch;
uniform float uCRT;
uniform float uChromatic;
uniform float uRipple;
uniform float uCyberScanner;
uniform float uIconDim;

// Parameters
uniform float uGlitchStrength;
uniform float uCrtCurvature;
uniform float uCrtScanline;
uniform float uRippleStrength;
uniform float uRippleCenterX;
uniform float uRippleCenterY;
uniform float uRippleTime;

out vec4 FragColor;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

vec2 curveUV(vec2 uv, float amount) {
    uv = uv * 2.0 - 1.0;
    vec2 offset = abs(uv.yx) / vec2(6.0, 4.0);
    uv = uv + uv * offset * offset * amount;
    uv = uv * 0.5 + 0.5;
    return uv;
}

void main() {
    vec2 uv = gl_FragCoord.xy / uResolution;
    vec3 color = texture(uScene, uv).rgb;

    // --- Water Ripple ---
    if (uRipple > 0.5) {
        vec2 center = vec2(uRippleCenterX, uRippleCenterY);
        float dist = distance(uv, center);
        float wave = sin(dist * 40.0 - uRippleTime * 8.0) * exp(-dist * 6.0);
        vec2 offset = normalize(uv - center) * wave * uRippleStrength * 0.03;
        color = texture(uScene, uv + offset).rgb;
    }

    // --- Chromatic Aberration ---
    if (uChromatic > 0.5) {
        float ca = 0.004 + uGlitchStrength * 0.01;
        float r = texture(uScene, uv + vec2(ca, 0.0)).r;
        float g = texture(uScene, uv).g;
        float b = texture(uScene, uv - vec2(ca, 0.0)).b;
        color = vec3(r, g, b);
    }

    // --- Glitch ---
    if (uGlitch > 0.5 && uGlitchStrength > 0.01) {
        float t = uTime * 10.0;
        float line = step(0.98, hash(vec2(floor(uv.y * 40.0), floor(t))));
        float shift = (hash(vec2(t, uv.y)) - 0.5) * uGlitchStrength * 0.15 * line;
        color = texture(uScene, uv + vec2(shift, 0.0)).rgb;

        // RGB split on glitch lines
        if (line > 0.5) {
            color.r = texture(uScene, uv + vec2(shift + 0.01, 0.0)).r;
            color.b = texture(uScene, uv + vec2(shift - 0.01, 0.0)).b;
        }
    }

    // --- CRT ---
    if (uCRT > 0.5) {
        vec2 curved = curveUV(uv, uCrtCurvature);
        if (curved.x < 0.0 || curved.x > 1.0 || curved.y < 0.0 || curved.y > 1.0) {
            color = vec3(0.0);
        } else {
            color = texture(uScene, curved).rgb;
            // Scanlines
            float scan = sin(curved.y * uResolution.y * 1.5) * 0.5 + 0.5;
            color *= 1.0 - (1.0 - scan) * uCrtScanline;
            // Slight vignette
            float vig = 1.0 - smoothstep(0.7, 1.3, length(curved - 0.5));
            color *= vig;
            // Flicker
            color *= 0.97 + 0.03 * hash(vec2(uTime * 8.0, 0.0));
        }
    }

    // --- Cyber Scanner ---
    if (uCyberScanner > 0.5) {
        float scanY = fract(uTime * 0.25);
        float dist = abs(uv.y - scanY);
        float beam = exp(-dist * 40.0);
        color += vec3(0.2, 1.0, 0.6) * beam * 0.6;
        // Edge highlight
        color += vec3(0.1, 0.8, 0.4) * beam * 0.3 * (1.0 - abs(uv.x - 0.5) * 2.0);
    }

    // --- Icon Dim (soft darkening under icon grid) ---
    if (uIconDim > 0.5) {
        // Approximate launcher icon areas (top 20% + bottom dock)
        float topZone = smoothstep(0.75, 0.85, uv.y);
        float bottomZone = 1.0 - smoothstep(0.08, 0.14, uv.y);
        float dim = max(topZone, bottomZone) * 0.35;
        color *= 1.0 - dim;
    }

    FragColor = vec4(color, 1.0);
}
