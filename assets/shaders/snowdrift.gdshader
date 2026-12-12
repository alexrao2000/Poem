shader_type spatial;
render_mode cull_back, depth_prepass_alpha;

varying vec3 world_point;

float hash(vec2 cell) {
	return fract(sin(dot(cell, vec2(34.147, 67.353))) * 43758.5453);
}

float grain(vec2 point) {
	vec2 cell = floor(point);
	vec2 fraction = fract(point);
	vec2 t = fraction * fraction * (3.0 - 2.0 * fraction);
	return mix(mix(hash(cell), hash(cell + vec2(1.0, 0.0)), t.x),
		mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), t.x), t.y);
}

void vertex() {
	world_point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float ripples = grain(world_point.xz * vec2(11.0, 24.0));
	float crystals = grain(world_point.xz * 91.0);
	float exposure = 0.90 + ripples * 0.11 + crystals * 0.05;
	vec3 base = mix(vec3(0.49, 0.55, 0.55), vec3(0.67, 0.72, 0.72), COLOR.r);
	ALBEDO = base * exposure;
	ALPHA = smoothstep(0.09, 0.72, COLOR.a + (ripples - 0.5) * 0.26);
	ROUGHNESS = 0.94;
	SPECULAR = 0.14;
}
