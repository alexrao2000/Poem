shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

uniform vec4 ink : source_color;
uniform sampler2D edge_sight : filter_linear, repeat_disable;
uniform vec2 board_size;
uniform float reach;
varying vec2 ground;

void vertex() {
 ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
 vec2 cell = ground + vec2(0.5);
 vec2 outside = cell - clamp(cell, vec2(0.0), board_size);
 float distance_out = length(outside);
 float billow = sin(dot(ground, vec2(0.46, 0.71))) * sin(dot(ground, vec2(-0.23, 0.38)));
 float feather = 1.0 - smoothstep(0.0, reach * (0.85 + 0.15 * billow), distance_out);
 ALBEDO = ink.rgb;
 ALPHA = texture(edge_sight, cell / board_size).r * feather;
}
