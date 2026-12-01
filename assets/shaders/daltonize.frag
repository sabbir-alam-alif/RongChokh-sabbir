#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform sampler2D uTexture;
uniform float uIntensity;
uniform float uContrast;
uniform vec3 uRow0;
uniform vec3 uRow1;
uniform vec3 uRow2;

out vec4 fragColor;

void main() {
    vec2 uv = FlutterFragCoord().xy / uSize;
    vec4 src = texture(uTexture, uv);
    vec3 rgb = src.rgb;

    // Apply personalized 3x3 Daltonization correction matrix on GPU
    vec3 corrected = vec3(
        dot(uRow0, rgb),
        dot(uRow1, rgb),
        dot(uRow2, rgb)
    );

    // Blend original & corrected according to user intensity_slider
    vec3 mixedColor = mix(rgb, corrected, clamp(uIntensity, 0.0, 1.0));

    // Apply personalized contrast_boost around mid-gray (0.5)
    vec3 finalRgb = clamp((mixedColor - 0.5) * uContrast + 0.5, 0.0, 1.0);

    fragColor = vec4(finalRgb, src.a);
}
