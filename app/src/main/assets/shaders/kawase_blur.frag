#version 300 es
precision highp float;

uniform sampler2D uTexture;
uniform vec2 uResolution;
uniform float uOffset;   // blur radius in pixels
uniform int uPass;       // 0 = down, 1 = up

out vec4 FragColor;

// Dual Kawase Blur (high quality, cheap)
void main() {
    vec2 uv = gl_FragCoord.xy / uResolution;
    vec2 texel = 1.0 / uResolution;
    float o = uOffset;

    if (uPass == 0) {
        // Downsample
        vec4 sum = texture(uTexture, uv) * 4.0;
        sum += texture(uTexture, uv + vec2(-o, -o) * texel);
        sum += texture(uTexture, uv + vec2( o, -o) * texel);
        sum += texture(uTexture, uv + vec2(-o,  o) * texel);
        sum += texture(uTexture, uv + vec2( o,  o) * texel);
        FragColor = sum / 8.0;
    } else {
        // Upsample
        vec4 sum = vec4(0.0);
        sum += texture(uTexture, uv + vec2(-o * 2.0, 0.0) * texel);
        sum += texture(uTexture, uv + vec2( o * 2.0, 0.0) * texel);
        sum += texture(uTexture, uv + vec2(0.0, -o * 2.0) * texel);
        sum += texture(uTexture, uv + vec2(0.0,  o * 2.0) * texel);
        sum += texture(uTexture, uv + vec2(-o, -o) * texel) * 2.0;
        sum += texture(uTexture, uv + vec2( o, -o) * texel) * 2.0;
        sum += texture(uTexture, uv + vec2(-o,  o) * texel) * 2.0;
        sum += texture(uTexture, uv + vec2( o,  o) * texel) * 2.0;
        FragColor = sum / 12.0;
    }
}
