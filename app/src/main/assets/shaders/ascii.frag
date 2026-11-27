#version 300 es
precision highp float;

uniform sampler2D uScene;
uniform sampler2D uFontAtlas;
uniform vec2 uResolution;
uniform float uCellSize;
uniform float uOpacity;
uniform float uBrightness;
uniform int uCharset; // 0=latin, 1=cyrillic, 2=binary, 3=hearts
uniform float uTime;

out vec4 FragColor;

float luminance(vec3 c) {
    return dot(c, vec3(0.299, 0.587, 0.114));
}

// Character selection based on brightness and charset
float pickChar(float lum, int charset) {
    // 0..1 brightness → character index
    float t = clamp(lum, 0.0, 1.0);
    if (charset == 2) { // binary
        return t > 0.5 ? 1.0 : 0.0;
    }
    return floor(t * 10.0) / 10.0; // 10 levels
}

void main() {
    vec2 uv = gl_FragCoord.xy / uResolution;
    vec2 cell = floor(gl_FragCoord.xy / uCellSize);
    vec2 cellUV = (cell + 0.5) * uCellSize / uResolution;

    // Sample average color of the cell
    vec3 sceneCol = texture(uScene, cellUV).rgb;
    float lum = luminance(sceneCol) * uBrightness;

    // Character UV inside atlas (simplified 10x1 strip)
    float charIdx = pickChar(lum, uCharset);
    vec2 atlasUV = vec2(charIdx, 0.5);

    // Local UV inside the cell
    vec2 local = fract(gl_FragCoord.xy / uCellSize);
    vec2 charSampleUV = vec2(charIdx + local.x * 0.1, local.y);

    // For real font atlas you would sample uFontAtlas here.
    // Fallback: generate procedural character brightness
    float charMask = step(0.3, local.x) * step(local.x, 0.7) *
                     step(0.2, local.y) * step(local.y, 0.8);
    // Make denser characters for brighter areas
    charMask *= smoothstep(0.0, 0.8, lum);

    vec3 asciiCol = sceneCol * charMask;
    // Mix with original for soft look
    vec3 finalCol = mix(sceneCol * 0.15, asciiCol, uOpacity);

    FragColor = vec4(finalCol, 1.0);
}
