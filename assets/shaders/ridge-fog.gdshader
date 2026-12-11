shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform vec4 shadow : source_color = vec4(0.055, 0.10, 0.18, 1.0);
uniform vec4 haze : source_color = vec4(0.13, 0.20, 0.29, 1.0);
uniform bool ground_tint = false;
#include "res://assets/shaders/fog-wash.gdshaderinc"
varying vec2 ground;

void vertex() {
 ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
 float ridge = sin(dot(ground, vec2(0.39, 0.59)) + sin(ground.x * 0.26) * 1.05 - TIME * 0.17);
 float drift = sin(dot(ground, vec2(0.22, -0.94)) + TIME * 0.11);
 float veil = smoothstep(0.23, 0.95, ridge * 0.76 + drift * 0.24);
 vec3 pigment = ground_tint ? COLOR.rgb : mix(shadow.rgb, haze.rgb, veil);
 vec4 fog = lantern_wash(ground, vec4(pigment, COLOR.a));
 ALBEDO = fog.rgb;
 ALPHA = fog.a;
}
