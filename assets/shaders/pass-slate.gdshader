shader_type spatial;

uniform sampler2D slate_atlas : source_color, filter_linear_mipmap;
uniform bool ravine_weathering = false;
uniform bool frost_dusting = false;
uniform float frost_cover = 1.0;
varying vec3 site;

void vertex() {
	site = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float slate_grain(vec2 coordinate) {
	vec2 tile = abs(fract(coordinate) * 2.0 - 1.0) * 0.494 + vec2(0.503, 0.003);
	vec3 stone = texture(slate_atlas, tile).rgb;
	return dot(stone, vec3(0.22, 0.70, 0.08));
}

float seam_noise(vec2 cell) {
	return fract(sin(dot(cell, vec2(52.93, 113.47))) * 43758.5453);
}

float weathering(vec2 position) {
	vec2 cell = floor(position);
	vec2 fraction = smoothstep(vec2(0.0), vec2(1.0), fract(position));
	float low = mix(seam_noise(cell), seam_noise(cell + vec2(1.0, 0.0)), fraction.x);
	float high = mix(seam_noise(cell + vec2(0.0, 1.0)), seam_noise(cell + vec2(1.0)), fraction.x);
	return mix(low, high, fraction.y);
}

void fragment() {
	vec3 normal = abs((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 weights = pow(normal, vec3(3.0));
	weights /= max(dot(weights, vec3(1.0)), 0.001);
	float grain = dot(weights, vec3(
		slate_grain(site.zy * vec2(0.23, 0.41)),
		slate_grain(site.xz * vec2(0.24, 0.30)),
		slate_grain(site.xy * vec2(0.21, 0.39))
	));
	float folded = site.y + 0.08 * site.x + 0.024 * site.z
		+ 0.13 * sin(site.x * 0.71 + site.z * 0.82) + 0.05 * sin(site.x * 2.6 + site.z);
	float fracture = sin(folded * 10.8 + 0.67 * sin(site.x * 0.86));
	float wet = smoothstep(0.26, 0.64, grain);
	float feldspar = smoothstep(0.42, 0.86, sin(site.x * 0.49 + site.z * 0.34));
	float bedding = 0.80 + 0.23 * grain + 0.049 * fracture + 0.06 * feldspar - 0.052 * wet;
	ALBEDO = mix(COLOR.rgb * bedding, vec3(0.36, 0.39, 0.35), feldspar * 0.11);
	if (ravine_weathering) {
		vec2 face = vec2(site.x + site.z * 0.58, folded);
		float weather = weathering(face * vec2(1.16, 2.80));
		float specks = weathering(face * vec2(6.4, 9.6));
		float bedding_line = abs(sin((face.y + 0.18 * weather) * 39.0));
		float seam = (1.0 - smoothstep(0.022, 0.29, bedding_line)) * smoothstep(0.33, 0.71, weather);
		float joints = abs(sin((face.x + face.y * 0.91 + weather * 0.31) * 6.25));
		seam += (1.0 - smoothstep(0.045, 0.20, joints)) * smoothstep(0.41, 0.82, specks);
		float lichen = smoothstep(0.53, 0.78, weather * 0.77 + specks * 0.24) * (0.31 + 0.69 * normal.y);
		vec3 shale = ALBEDO * (0.67 + weather * 0.27 + specks * 0.14 - seam * 0.21);
		ALBEDO = mix(shale, vec3(0.25, 0.27, 0.16), lichen * 0.59);
	}
	if (frost_dusting) {
		float drift = weathering(vec2(site.x * 0.71 + site.z * 0.34, folded * 1.78));
		float exposed = smoothstep(0.40, 0.82, normal.y + 0.16 * drift);
		vec3 powder = vec3(0.58, 0.65, 0.69) * (0.80 + 0.38 * grain);
		ALBEDO = mix(ALBEDO, powder, frost_cover * exposed * (0.38 + 0.46 * smoothstep(0.21, 0.83, drift)));
	}
	ROUGHNESS = 0.96;
}
