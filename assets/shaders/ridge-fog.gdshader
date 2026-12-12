shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform vec4 shadow : source_color = vec4(0.055, 0.10, 0.18, 1.0);
uniform vec4 haze : source_color = vec4(0.13, 0.20, 0.29, 1.0);
uniform bool ground_tint = false;
uniform bool feather_sight = false;
uniform sampler2D sight_mask : filter_linear, repeat_disable;
uniform vec2 board_size = vec2(1.0);
#include "res://assets/shaders/fog-wash.gdshaderinc"
#include "res://assets/shaders/ridge-fog-paint.gdshaderinc"
varying vec2 ground;
varying vec2 board_site;

void vertex() {
 ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
 board_site = VERTEX.xz;
}

void fragment() {
 vec3 pigment = ground_tint ? COLOR.rgb : ridge_fog_pigment(ground, shadow.rgb, haze.rgb, TIME);
 vec4 fog = lantern_wash(ground, vec4(pigment, COLOR.a));
 if (feather_sight) {
  float near_scouted = texture(sight_mask, (board_site + vec2(0.5)) / board_size).r;
  fog.a *= ridge_fog_opacity(near_scouted);
 }
 ALBEDO = fog.rgb;
 ALPHA = fog.a;
}
