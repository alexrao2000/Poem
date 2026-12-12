// Position-hashed shared edges select a complete two-color Wang set. Explicit
// gradients keep atlas jumps out of mip selection; reflected gutters protect
// adjacent cells. Distant ground can use mip 4, where a 144-pixel cell is nine
// texels wide and the eight-pixel gutters still cover the bilinear samples.

shader_type spatial;
const float WANG_FAR_MIP = 4.0;
uniform sampler2D atlas_texture : source_color, filter_linear_mipmap;
uniform sampler2D wang_texture : source_color, filter_linear_mipmap, repeat_disable;
uniform bool night_field = false;
uniform bool ridge_stone = false;
uniform sampler2D ridge_sight : filter_linear, repeat_disable;
uniform vec2 ridge_board_size = vec2(1.0);
uniform bool wang_enabled = false;
uniform int natural_surface = 0;
uniform float wang_scale = 2.44921875;
uniform vec2 quadrant = vec2(0.0);
uniform bool blend_edges = false;
uniform sampler2D surface_weights : filter_linear, repeat_disable;
uniform vec2 control_size = vec2(1.0);
uniform float control_padding = 2.0;
uniform vec2 control_origin = vec2(0.0);
uniform bool rain_soaked = false;
uniform bool creek_bank = false;
uniform vec2 creek_bank_origin = vec2(0.0);
uniform bool frost_dusting = false;
uniform bool ash_paving = false;
uniform bool crown_road = false;
uniform vec2 crown_map_origin = vec2(0.0);
uniform vec2 crown_world_origin = vec2(0.0);
uniform vec2 crown_axis = vec2(1.0, 0.0);
uniform float crown_scale = 1.0;
varying vec3 world_position;

void vertex() { world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

int edge_color(ivec2 edge, int axis) {
	ivec2 position = ivec2(mod(vec2(edge), vec2(251.0)));
	int key = (position.x * 37 + position.y * 101 + axis * 53 + 17) % 251;
	return ((key * key * 13 + key * 19 + 23) % 101) % 2;
}

vec3 wang_paint(int index, int surface, vec2 local_uv, vec2 dx, vec2 dy) {
	vec2 cell = vec2(float(index % 4), float(index / 4 + surface * 4));
	vec2 dimensions = vec2(textureSize(wang_texture, 0));
	vec2 uv = (cell * 144.0 + vec2(8.5) + local_uv * 127.0) / dimensions;
	float footprint = max(max(length(dx), length(dy)) * 127.0, 1.0);
	if (footprint > 16.0) {
		return textureLod(wang_texture, uv, min(WANG_FAR_MIP, log2(footprint) - 1.0)).rgb;
	}
	float mip_scale = min(1.0, 8.0 / footprint);
	return textureGrad(wang_texture, uv, dx * 127.0 * mip_scale / dimensions, dy * 127.0 * mip_scale / dimensions).rgb;
}

float field_corner(ivec2 cell) {
	ivec2 position = ivec2(mod(vec2(cell), vec2(251.0)));
	int key = (position.x * 113 + position.y * 73 + 19) % 251;
	return float((key * key * 97 + key * 61 + 29) % 251) / 250.0;
}

float terrain_field(vec2 point) {
	ivec2 cell = ivec2(floor(point));
	vec2 blend = smoothstep(vec2(0.0), vec2(1.0), fract(point));
	float near_edge = mix(field_corner(cell), field_corner(cell + ivec2(1, 0)), blend.x);
	float far_edge = mix(field_corner(cell + ivec2(0, 1)), field_corner(cell + ivec2(1, 1)), blend.x);
	return mix(near_edge, far_edge, blend.y);
}

vec3 crown_paving(vec3 ground_color) {
	vec2 local = (world_position.xz - crown_world_origin) / crown_scale;
	vec2 point = crown_map_origin + local.x * crown_axis + local.y * vec2(-crown_axis.y, crown_axis.x);
	float shoulder = abs(point.y - 4.5);
	vec2 dx = dFdx(point);
	vec2 dy = dFdy(point);
	float footprint = max(0.005, max(length(dx), length(dy)));
	float end_distance = min(point.x - 5.08, 12.46 - point.x);
	float lane = smoothstep(0.0, 0.46, end_distance) * (1.0 - smoothstep(0.77 - footprint, 0.93 + footprint, shoulder));
	if (lane <= 0.0) {
		return ground_color;
	}
	// A single coordinate field keeps the worn seams and slate edging in place through the combat cut.
	vec2 courses = point / vec2(0.47, 0.31);
	courses.x += 0.5 * mod(floor(courses.y), 2.0);
	vec2 slab = floor(courses);
	vec2 seam = abs(fract(courses) - 0.5);
	float seam_distance = 0.5 - max(seam.x, seam.y);
	float seam_weight = 1.0 - smoothstep(0.012, 0.025 + footprint * 2.0, seam_distance);
	seam_weight *= 1.0 - smoothstep(0.03, 0.12, footprint);
	float tone = 0.93 + field_corner(ivec2(slab)) * 0.15;
	float wear = terrain_field(point * 2.2 + vec2(7.4, 10.0));
	float border = smoothstep(0.66 - footprint, 0.68 + footprint, shoulder);
	float stripe = 1.0 - smoothstep(0.014, 0.031 + footprint, abs(shoulder - 0.63));
	stripe *= 1.0 - smoothstep(0.035, 0.10, footprint);
	vec2 grain_uv = abs(fract(point * 0.46) * 2.0 - 1.0) * 0.496 + vec2(0.502, 0.002);
	float grain_scale = min(0.456, 0.009 / footprint);
	vec3 road_grain = textureGrad(atlas_texture, grain_uv, dx * grain_scale, dy * grain_scale).rgb;
	float gray = dot(road_grain, vec3(0.299, 0.587, 0.114));
	vec3 limestone = mix(road_grain, vec3(gray), 0.60) * vec3(1.00, 0.98, 0.88) * tone;
	limestone *= 1.0 - seam_weight * mix(0.30, 0.13, wear);
	vec3 slate = mix(road_grain, vec3(gray), 0.50) * vec3(0.56, 0.66, 0.71) * tone;
	vec3 paving = mix(limestone, slate, border);
	paving = mix(paving, limestone * vec3(1.18, 1.10, 0.95), stripe * mix(0.5, 0.86, wear));
	return mix(ground_color, paving, lane);
}

void fragment() {
	vec2 position = world_position.xz * wang_scale;
	ivec2 cell = ivec2(floor(position));
	int index = edge_color(cell, 0) + 2 * edge_color(cell + ivec2(1, 0), 1)
		+ 4 * edge_color(cell + ivec2(0, 1), 0) + 8 * edge_color(cell, 1);
	vec2 dx = dFdx(position);
	vec2 dy = dFdy(position);
	vec2 local_uv = fract(position);
	vec2 uv = abs(fract(world_position.xz * 0.25) * 2.0 - 1.0) * 0.496 + 0.002;
	vec3 paint;
	float paving = 1.0;
	float road = 0.0;
	if (blend_edges) {
		vec2 ground = world_position.xz;
		ground += vec2(sin(ground.y * 5.1 + ground.x * 2.3), cos(ground.x * 4.7 - ground.y * 2.1)) * 0.035;
		ground -= control_origin;
		vec2 blend_position = floor(ground) + smoothstep(vec2(0.36), vec2(0.64), fract(ground));
		vec4 weights = texture(surface_weights, (blend_position + vec2(0.5 + control_padding)) / control_size);
		float total = dot(weights, vec4(1.0));
		weights = total > 0.001 ? weights / total : vec4(1.0, 0.0, 0.0, 0.0);
		paving = weights.a;
		road = weights.g;
		if (wang_enabled) {
			paint = wang_paint(index, 0, local_uv, dx, dy) * weights.r
				+ texture(atlas_texture, uv + vec2(0.5, 0.0)).rgb * weights.g
				+ wang_paint(index, 1, local_uv, dx, dy) * weights.b
				+ texture(atlas_texture, uv + vec2(0.5)).rgb * weights.a;
		} else {
			paint = texture(atlas_texture, uv).rgb * weights.r
				+ texture(atlas_texture, uv + vec2(0.5, 0.0)).rgb * weights.g
				+ texture(atlas_texture, uv + vec2(0.0, 0.5)).rgb * weights.b
				+ texture(atlas_texture, uv + vec2(0.5)).rgb * weights.a;
		}
	} else if (wang_enabled) {
		paint = wang_paint(index, natural_surface, local_uv, dx, dy);
	} else {
		paint = texture(atlas_texture, uv + quadrant).rgb;
	}
	float gray = dot(paint, vec3(0.299, 0.587, 0.114));
	float variation = sin(world_position.x * 0.37 + world_position.z * 0.29) * sin(world_position.z * 0.53 - world_position.x * 0.19);
	ALBEDO = mix(vec3(gray), paint, 0.72) * vec3(0.88, 0.94, 0.94) * (0.93 + variation * 0.07);
	ROUGHNESS = 1.0;
	if (crown_road) {
		ALBEDO = crown_paving(ALBEDO);
	}
	if (creek_bank) {
		vec2 ground = world_position.xz;
		float silt = 1.0 - smoothstep(-0.27, -0.018, world_position.y - creek_bank_origin.x);
		float wear = terrain_field(ground * 1.86);
		float shoulder = abs(ground.y - creek_bank_origin.y + 0.23 * sin(ground.x * 0.46));
		float path = (1.0 - smoothstep(0.72, 1.68, shoulder + wear * 0.31)) * (1.0 - silt);
		vec3 earth = vec3(gray) * vec3(0.97, 0.83, 0.67) * (0.78 + wear * 0.24);
		ALBEDO = mix(ALBEDO, earth, path * 0.84);
		ALBEDO *= mix(vec3(1.0), vec3(0.59, 0.65, 0.58), silt);
	}
	if (rain_soaked) {
		vec2 ground = world_position.xz;
		float basin = 0.72 * terrain_field(ground * vec2(0.60, 0.72))
			+ 0.28 * terrain_field(ground * vec2(1.43, 1.59) + vec2(50.2, 14.7));
		float pooled = smoothstep(0.47, 0.80, basin);
		ALBEDO *= mix(vec3(0.93, 0.946, 0.96), vec3(0.73, 0.79, 0.82), pooled);
		ROUGHNESS = mix(0.92, 0.43, pooled);
	}
	if (frost_dusting) {
		vec2 field = world_position.xz;
		float sheet = terrain_field(field * vec2(0.44, 0.76) + vec2(18.4, 6.1));
		float edges = terrain_field(field * vec2(2.3, 3.7));
		float dust = smoothstep(0.37, 0.82, 0.71 * sheet + 0.29 * edges) * (1.0 - 0.82 * road);
		vec3 frozen = mix(ALBEDO, vec3(dot(ALBEDO, vec3(0.21, 0.72, 0.07))), 0.33) * vec3(0.98, 1.01, 1.07);
		ALBEDO = mix(frozen, vec3(0.55, 0.61, 0.64) * (0.87 + edges * 0.19), dust * 0.43);
	}
	if (ash_paving) {
		float dust = smoothstep(0.22, 0.84, terrain_field(world_position.xz * vec2(0.43, 0.82) + vec2(11.8, 7.2)));
		vec3 exposed_stone = gray * vec3(0.92, 0.81, 0.73);
		vec3 soot = gray * vec3(0.52, 0.55, 0.59);
		vec3 ash = mix(exposed_stone, soot, dust) * (0.93 + variation * 0.07);
		ALBEDO = mix(ALBEDO, ash, paving);
	}
	if (night_field) {
		float luminance = dot(ALBEDO, vec3(0.21, 0.72, 0.07));
		vec3 pasture = mix(ALBEDO, vec3(luminance), 0.35) * vec3(0.46, 0.63, 0.72);
		vec3 track = mix(ALBEDO, vec3(luminance), 0.62) * vec3(0.72, 0.76, 0.83);
		ALBEDO = mix(pasture, track, road);
	}
	if (ridge_stone) {
		float sight = texture(ridge_sight, (world_position.xz + vec2(0.5)) / ridge_board_size).r;
		float grain = dot(ALBEDO, vec3(0.21, 0.72, 0.07));
		vec3 slate = mix(ALBEDO, vec3(grain), 0.72);
		ALBEDO = slate * mix(vec3(0.19, 0.26, 0.38), vec3(0.55, 0.66, 0.76), sight);
	}
}
