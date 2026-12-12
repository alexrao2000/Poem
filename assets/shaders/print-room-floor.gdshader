shader_type spatial;
uniform sampler2D timber_atlas : source_color, filter_linear_mipmap, repeat_disable;
varying vec2 floor_point;

float timber_seed(vec2 point) {
 return fract(sin(dot(point, vec2(32.1, 45.6))) * 4375.18);
}

void vertex() {
 floor_point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
 vec2 board = floor_point * vec2(0.36, 2.7);
 float row = timber_seed(vec2(floor(board.y), 4.0));
 board.x += row;
 vec2 position = fract(board);
 vec2 edges = min(position, 1.0 - position);
 vec2 footprint = fwidth(floor_point) * vec2(0.36, 2.7);
 vec2 joints = smoothstep(vec2(0.004), vec2(0.014, 0.025) + min(footprint, vec2(0.035, 0.095)), edges);
 float seams = joints.x * joints.y;
 float tone = timber_seed(floor(board));
 vec3 timber = mix(vec3(0.23, 0.17, 0.13), vec3(0.37, 0.29, 0.22), mix(row, tone, 0.66));

 // The oak quadrant repeats along the length of the planks without sampling its neighbors.
 vec2 grain_scale = floor_point * vec2(0.31, 1.35);
 vec2 oak_uv = vec2(0.022, 0.522) + abs(fract(grain_scale) * 2.0 - 1.0) * 0.456;
 vec3 grain_paint = textureGrad(timber_atlas, oak_uv, dFdx(grain_scale) * 0.912, dFdy(grain_scale) * 0.912).rgb;
 float grain = sin(position.y * 72.0 + sin(position.x * 8.0 + tone * 7.0) * 1.5);
 grain *= 1.0 - smoothstep(0.035, 0.15, footprint.y);
 float wear = smoothstep(0.09, 0.43, edges.y) * mix(0.33, 0.86, tone);
 vec3 board_color = mix(timber, grain_paint * vec3(0.46, 0.35, 0.28), 0.24);
 board_color *= 0.97 + 0.035 * grain + 0.12 * wear;
 ALBEDO = mix(timber * 0.60, board_color, seams);
 ROUGHNESS = mix(0.91, 0.66, wear * seams);
}
