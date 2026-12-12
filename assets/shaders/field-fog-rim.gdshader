shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

uniform vec4 ink : source_color;
uniform vec4 haze : source_color;
uniform bool outdoor_paint = false;
uniform sampler2D edge_sight : filter_linear, repeat_disable;
uniform sampler2D sight_mask : filter_linear, repeat_disable;
uniform vec2 board_size;
uniform float reach;
#include "res://assets/shaders/ridge-fog-paint.gdshaderinc"
varying vec2 ground;
varying vec2 board_site;

void vertex() {
 ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
 board_site = VERTEX.xz;
}

void fragment() {
 vec2 cell = board_site + vec2(0.5);
 vec2 outside = cell - clamp(cell, vec2(0.0), board_size);
 float distance_out = length(outside);
 float billow = sin(dot(ground, vec2(0.46, 0.71))) * sin(dot(ground, vec2(-0.23, 0.38)));
 float feather = 1.0 - smoothstep(0.0, reach * (0.85 + 0.15 * billow), distance_out);
 vec2 uv = cell / board_size;
 ALBEDO = outdoor_paint ? ridge_fog_pigment(ground, ink.rgb, haze.rgb, TIME) : ink.rgb;
 ALPHA = texture(edge_sight, uv).r * feather;
 if (outdoor_paint) {
  ALPHA *= ridge_fog_opacity(texture(sight_mask, uv).r);
 }
}
