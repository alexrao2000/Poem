shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec3 dark_stone : source_color = vec3(0.15, 0.20, 0.23);
uniform vec3 pale_stone : source_color = vec3(0.37, 0.42, 0.42);
uniform vec3 moss : source_color = vec3(0.24, 0.31, 0.28);
varying vec3 stone_point;
varying float up_slope;

void vertex() {
	stone_point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up_slope = normalize(MODEL_NORMAL_MATRIX * NORMAL).y;
}

float hash(vec2 cell) {
	vec3 p = fract(cell.xyx * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float grain(vec2 point) {
	vec2 cell = floor(point);
	vec2 blend = smoothstep(vec2(0.0), vec2(1.0), fract(point));
	return mix(mix(hash(cell), hash(cell + vec2(1, 0)), blend.x),
		mix(hash(cell + vec2(0, 1)), hash(cell + vec2(1, 1)), blend.x), blend.y);
}

void fragment() {
	vec2 base = vec2(stone_point.x + stone_point.z * 0.37, stone_point.y + stone_point.z * 0.15);
	float folded = grain(base * vec2(0.46, 0.73)) - 0.5;
	float beds = base.y * 4.15 + base.x * 0.07 + folded * 1.2 + grain(base * vec2(1.9, 0.9)) * 0.27;
	float bed = floor(beds);
	float band = fract(beds);
	float cell_width = mix(1.4, 2.45, hash(vec2(bed, 1.3)));
	float split = base.x * cell_width + hash(vec2(bed, 4.9)) + band * 0.29 + folded * 0.62;
	float bed_seam = smoothstep(0.018, max(0.12, fwidth(beds)), min(band, 1.0 - band));
	float split_seam = smoothstep(0.008, max(0.068, fwidth(split)), min(fract(split), 1.0 - fract(split)));
	float mottled = grain(base * 3.8) * 0.45 + grain(base * 13.1) * 0.23;
	float stone_color = hash(vec2(floor(split), bed)) * 0.27 + mottled;
	float lichen = smoothstep(0.35, 0.95, up_slope) * smoothstep(0.49, 0.80, grain(stone_point.xz * 1.35));
	vec3 paint = mix(mix(dark_stone, pale_stone, stone_color), moss, lichen * 0.68);
	float exposure = smoothstep(0.2, 0.78, grain(base * vec2(1.36, 2.03) + 7.8));
	ALBEDO = paint * (1.0 - (1.0 - bed_seam) * exposure * 0.31) * (1.0 - (1.0 - split_seam) * exposure * 0.20);
	ROUGHNESS = 0.88 + mottled * 0.11;
}
