shader_type spatial;
render_mode cull_disabled;
uniform sampler2D painting : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 arena_center;
uniform bool archive = false;
uniform bool is_floor = false;
varying vec3 room_position;
void vertex() {
	room_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - arena_center;
}
void fragment() {
	// Project the same painted perspective onto both the distant walls and
	// the floor. The floor and wall therefore share an unbroken waterline.
	vec2 direction = normalize(vec2(-0.35, -1.0));
	vec2 right = vec2(-direction.y, direction.x);
	vec2 relative = room_position.xz + direction * 5.9;
	float depth = max(1.2, dot(relative, direction));
	float u = 0.5 + dot(relative, right) / (depth * 1.74);
	float v = 0.55 - (room_position.y - 1.62) / (depth * 0.87);
	vec2 uv = vec2(1.0 - abs(mod(u, 2.0) - 1.0), clamp(v, 0.002, 0.998));
	vec3 pigment = texture(painting, uv).rgb;
	float near_ground = is_floor ? smoothstep(0.80, 0.99, v) : 0.0;
	vec2 board = room_position.xz * (archive ? vec2(0.34, 2.65) : vec2(1.31, 1.86));
	board.x += fract(sin(floor(board.y) * 34.8) * 1382.8);
	vec2 edge = min(fract(board), 1.0 - fract(board));
	float grain = sin(board.y * 80.0 + 1.6 * sin(board.x * 11.0)) * 0.022;
	float seam = smoothstep(0.0, 0.018, min(edge.x, edge.y));
	vec3 base = archive ? vec3(0.19, 0.145, 0.12) : vec3(0.215, 0.17, 0.146);
	vec3 paving = base * (0.83 + 0.12 * seam + grain + 0.05 * sin(board.x * 7.0 + floor(board.y)));
	ALBEDO = mix(pigment * 0.11, paving, near_ground);
	EMISSION = pigment * (0.86 * (1.0 - near_ground));
	ROUGHNESS = 0.90;
}
