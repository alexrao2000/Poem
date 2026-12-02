shader_type spatial;
varying vec2 floor_point;
void vertex() {
	floor_point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}
void fragment() {
	float row = floor(floor_point.y * 2.7);
	float seed = fract(sin(row * 78.32) * 4375.18);
	vec2 board = vec2(floor_point.x * 0.36 + seed, floor_point.y * 2.7);
	vec2 edges = min(fract(board), 1.0 - fract(board));
	vec2 footprint = fwidth(floor_point) * vec2(0.36, 2.7);
	vec2 joints = smoothstep(vec2(0.0), vec2(0.013, 0.018) + footprint, edges);
	float seams = joints.x * joints.y;
	float fine_grain = 1.0 - smoothstep(0.04, 0.21, footprint.y);
	float grain = sin(board.y * 119.0 + 2.0 * sin(board.x * 14.0)) * (0.027 * fine_grain);
	float wave = sin(board.x * 3.6 + seed * 9.0) * 0.06;
	vec3 timber = mix(vec3(0.23, 0.17, 0.13), vec3(0.37, 0.29, 0.22), seed);
	float board_tone = fract(sin(dot(floor(board), vec2(32.1, 45.6))) * 4375.18);
	ALBEDO = mix(timber * 0.62, timber * (0.94 + 0.11 * board_tone + grain + wave), seams);
	ROUGHNESS = 0.72;
}
