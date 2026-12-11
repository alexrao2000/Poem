shader_type spatial;

uniform sampler2D slate_atlas : source_color, filter_linear_mipmap;
varying vec3 site;

void vertex() {
	site = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float slate_grain(vec2 coordinate) {
	vec2 tile = abs(fract(coordinate) * 2.0 - 1.0) * 0.494 + vec2(0.503, 0.003);
	vec3 stone = texture(slate_atlas, tile).rgb;
	return dot(stone, vec3(0.22, 0.70, 0.08));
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
	ROUGHNESS = 0.96;
}
