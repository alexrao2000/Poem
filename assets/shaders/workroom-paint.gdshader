shader_type spatial;
render_mode cull_disabled;

uniform sampler2D painting : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 arena_center;
uniform bool archive = false;
uniform vec2 painting_direction = vec2(-0.35, -1.0);
uniform vec2 painting_span = vec2(1.74, 0.87);
varying vec3 room_position;

void vertex() {
	room_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - arena_center;
}

vec3 masonry(vec3 point) {
	float turn = atan(point.z, point.x);
	vec2 brick = vec2(turn * (166.0 / TAU), point.y * 3.6);
	brick.x += mod(floor(brick.y), 2.0) * 0.5;
	vec2 edge = min(fract(brick), 1.0 - fract(brick));
	vec2 footprint = max(fwidth(brick), vec2(0.006));
	vec2 joint = smoothstep(vec2(0.012, 0.037), vec2(0.012, 0.037) + footprint, edge);
	float courses = joint.x * joint.y;
	vec2 tile = floor(brick);
	float variation = fract(sin(dot(tile, vec2(53.0, 19.0))) * 781.329);
	float wear = 0.91 + 0.13 * variation + sin(point.y * 42.0 + sin(turn * 63.0)) * 0.022;
	vec3 stone = archive ? vec3(0.27, 0.245, 0.218) : vec3(0.36, 0.205, 0.141);
	vec3 mortar = archive ? vec3(0.19, 0.182, 0.169) : vec3(0.25, 0.183, 0.146);
	vec3 wall = mix(mortar, stone * wear, courses);
	float damp = smoothstep(0.15, 1.8, point.y);
	float ceiling = smoothstep(4.1, 12.0, point.y);
	return wall * mix(0.60, 1.0, damp) * mix(1.0, 0.63, ceiling);
}

void fragment() {
	// The illustration is a single forward view. Side and ceiling surfaces use
	// masonry in room coordinates, so the frame never stretches edge pixels.
	vec2 direction = normalize(painting_direction);
	vec2 right = vec2(-direction.y, direction.x);
	vec2 relative = room_position.xz + direction * 5.9;
	float view_depth = dot(relative, direction);
	float depth = max(3.2, view_depth);
	float u = 0.5 + dot(relative, right) / (depth * painting_span.x);
	float v = 0.55 - (room_position.y - 1.62) / (depth * painting_span.y);
	float inside_u = smoothstep(0.01, 0.115, u) * (1.0 - smoothstep(0.885, 0.99, u));
	float inside_v = smoothstep(0.02, 0.15, v) * (1.0 - smoothstep(0.86, 0.98, v));
	float opening = inside_u * inside_v * smoothstep(3.2, 9.0, view_depth);
	vec3 pigment = texture(painting, clamp(vec2(u, v), vec2(0.002), vec2(0.998))).rgb;
	vec3 wall = masonry(room_position);
	vec3 sidelight = wall * 0.46;
	if (!archive) {
		float turn = atan(room_position.z, room_position.x);
		float parapet = 3.0 + 0.18 * sin(turn * 3.0);
		float skyline = smoothstep(parapet - 0.08, parapet + 0.04, room_position.y);
		float altitude = smoothstep(3.0, 12.0, room_position.y);
		vec3 evening = mix(vec3(0.56, 0.54, 0.48), vec3(0.39, 0.45, 0.51), altitude);
		float haze = sin(turn * 5.0 + sin(room_position.y * 0.84)) * 0.023;
		wall *= 1.0 - skyline;
		sidelight = mix(sidelight, evening + vec3(haze), skyline);
	}
	ALBEDO = mix(wall * 0.48, pigment * 0.11, opening);
	EMISSION = mix(sidelight, pigment * 0.86, opening);
	ROUGHNESS = 0.91;
}
