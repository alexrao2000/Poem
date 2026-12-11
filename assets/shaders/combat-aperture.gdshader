shader_type canvas_item;
render_mode unshaded;

uniform float opening : hint_range(0.0, 1.0) = 0.0;
uniform vec2 focus = vec2(0.5);
uniform vec4 edge_color : source_color = vec4(0.71, 0.80, 0.84, 1.0);
uniform vec4 frame_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec4 frame_ink : source_color = vec4(0.06, 0.10, 0.16, 1.0);

void fragment() {
 vec2 ellipse = vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x * 0.80, 1.0);
 float distance_from_focus = length((SCREEN_UV - focus) * ellipse);
 float farthest_corner = length(max(focus, 1.0 - focus) * ellipse);
 float radius = mix(-0.034, farthest_corner + 0.034, opening);
 float edge = distance_from_focus - radius;
 float map_coverage = smoothstep(-0.016, 0.016, edge);
 float gleam = (1.0 - smoothstep(0.003, 0.033, abs(edge))) * sin(PI * opening);
 vec2 frame_uv = (UV - frame_rect.xy) / frame_rect.zw;
 vec2 coverage = step(vec2(0.0), frame_uv) * step(frame_uv, vec2(1.0));
 vec4 map_color = mix(frame_ink, texture(TEXTURE, clamp(frame_uv, vec2(0.0), vec2(1.0))), coverage.x * coverage.y);
 COLOR = vec4(mix(map_color.rgb, edge_color.rgb, gleam * 0.40), max(map_color.a * map_coverage, gleam * 0.52));
}
