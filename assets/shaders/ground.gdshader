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
uniform bool ash_paving = false;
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
	if (rain_soaked) {
		vec2 ground = world_position.xz;
		float basin = 0.72 * terrain_field(ground * vec2(0.60, 0.72))
			+ 0.28 * terrain_field(ground * vec2(1.43, 1.59) + vec2(50.2, 14.7));
		float pooled = smoothstep(0.47, 0.80, basin);
		ALBEDO *= mix(vec3(0.93, 0.946, 0.96), vec3(0.73, 0.79, 0.82), pooled);
		ROUGHNESS = mix(0.92, 0.43, pooled);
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
