shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform vec4 deep : source_color = vec4(0.15, 0.17, 0.29, 1.0);
uniform vec4 wash : source_color = vec4(0.33, 0.33, 0.51, 1.0);
uniform vec4 stain : source_color = vec4(0.55, 0.38, 0.47, 1.0);
uniform vec4 deck_pigment : source_color = vec4(0.49, 0.35, 0.42, 1.0);
uniform bool arena_wash = false;
varying vec2 point;

float grain(vec2 cell) {
 return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
 point = VERTEX.xz;
}

vec3 map_wash(vec4 bank_markers) {
 vec2 cell = fract(point + 0.5);
 // Vertex color marks banks, in west, east, north and south order.
 vec4 adjacent = mix(vec4(1.0), vec4(cell.x, 1.0 - cell.x, cell.y, 1.0 - cell.y), bank_markers);
 float shore = min(min(adjacent.x, adjacent.y), min(adjacent.z, adjacent.w));
 float tooth = grain(floor(point * vec2(42.0, 48.0))) - 0.5;
 shore += 0.032 * sin(point.x * 8.0 + point.y * 9.4) + 0.032 * tooth;
 float bleeding_edge = 1.0 - smoothstep(0.012, 0.145, shore);
 float clouds = sin(point.x * 3.3 + sin(point.y * 1.2)) * sin(point.y * 1.0 - point.x * 2.6);
 float streak = sin(point.y * 13.3 + 0.62 * sin(point.x * 5.9));
 float drybrush = smoothstep(0.76, 0.98, streak) * smoothstep(0.1, 0.9, grain(floor(point * vec2(4.6, 16.0))));
 vec3 pigment = mix(deep.rgb, wash.rgb, 0.36 + 0.21 * clouds + 0.10 * tooth + 0.19 * drybrush);
 pigment = mix(pigment, stain.rgb, bleeding_edge * 0.58);
 vec2 ruler = min(cell, 1.0 - cell);
 float grid = 1.0 - smoothstep(0.008, 0.030, min(ruler.x, ruler.y));
 return pigment * (1.0 - grid * 0.13);
}

vec3 crossing_wash(vec2 bridge_uv) {
 float tooth = grain(floor(point * vec2(28.0, 43.0))) - 0.5;
 float bank = min(bridge_uv.y, 1.0 - bridge_uv.y) * 6.0;
 bank += sin(point.x * 1.24) * 0.055 + tooth * 0.045;
 float fringe = 1.0 - smoothstep(0.01, 0.24, bank);
 float pools = sin(point.x * 0.71 + sin(point.y * 0.79)) * sin(point.y * 1.55 - point.x * 0.23);
 float bands = sin(point.y * 8.7 + 0.88 * sin(point.x * 0.61));
 float drybrush = smoothstep(0.71, 0.98, bands) * smoothstep(-0.2, 0.75, pools);
 vec3 pigment = mix(deep.rgb, wash.rgb, 0.34 + 0.21 * pools + 0.23 * drybrush + 0.11 * tooth);
 vec3 bleeding_ink = mix(stain.rgb, deck_pigment.rgb, 0.30 + 0.17 * pools);
 return mix(pigment, bleeding_ink, fringe * 0.66);
}

void fragment() {
 ALBEDO = arena_wash ? crossing_wash(UV) : map_wash(COLOR);
}
