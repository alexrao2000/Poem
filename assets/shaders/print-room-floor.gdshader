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
	float seams = smoothstep(0.0, 0.016, edges.x) * smoothstep(0.0, 0.028, edges.y);
	float grain = sin(board.y * 119.0 + 2.0 * sin(board.x * 14.0)) * 0.024;
	float wave = sin(board.x * 3.6 + seed * 9.0) * 0.06;
	vec3 timber = mix(vec3(0.23, 0.17, 0.13), vec3(0.37, 0.29, 0.22), seed);
	ALBEDO = mix(timber * 0.48, timber * (1.0 + grain + wave), seams);
	ROUGHNESS = 0.72;
}
