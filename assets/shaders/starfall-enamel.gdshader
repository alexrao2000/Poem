shader_type spatial;
render_mode shadows_disabled;

uniform vec3 enamel : source_color = vec3(0.18, 0.36, 0.42);
uniform vec3 brass : source_color = vec3(0.76, 0.61, 0.36);
uniform vec3 star_gold : source_color = vec3(0.93, 0.81, 0.54);
uniform vec3 engraved_stars[16];
uniform vec4 constellation_lines[10];

float incised(float distance_to_mark, float thickness, float feather) {
	return 1.0 - smoothstep(thickness, thickness + feather, distance_to_mark);
}

float distance_to_line(vec2 point, vec4 line) {
	vec2 direction = line.zw - line.xy;
	float along = clamp(dot(point - line.xy, direction) / max(dot(direction, direction), 0.00001), 0.0, 1.0);
	return length(point - line.xy - direction * along);
}

void fragment() {
	// Repeat the chart on opposite faces. The seam stays between constellations.
	vec2 chart = vec2(2.0 * fract(UV.x * 2.0 + 0.5) - 1.0, 1.0 - UV.y * 2.0);
	float latitude = abs(chart.y);
	float feather = clamp(max(4.0 * fwidth(UV.x), 2.0 * fwidth(UV.y)) * 0.45, 0.006, 0.06);
	float horizon = incised(abs(latitude - 0.43), 0.014, feather);
	float rim = incised(abs(latitude - 0.77), 0.026, feather);
	float graduation = incised(abs(sin(UV.x * TAU * 12.0)), 0.15, 0.14);
	graduation *= smoothstep(0.60, 0.64, latitude) * (1.0 - smoothstep(0.73, 0.76, latitude));
	float inlay = max(max(rim, horizon * 0.72), graduation * 0.65);

	float etched_lines = 0.0;
	for (int index = 0; index < 10; index++) {
		float distance_to_mark = distance_to_line(chart, constellation_lines[index]);
		etched_lines = max(etched_lines, incised(distance_to_mark, 0.012, feather));
	}
	float stars = 0.0;
	for (int index = 0; index < 16; index++) {
		vec3 star = engraved_stars[index];
		vec2 offset = abs(chart - star.xy);
		float diamond = offset.x * 0.86 + offset.y * 1.2;
		stars = max(stars, incised(diamond, star.z, feather));
	}

	float grain = sin(UV.x * TAU * 11.0 + sin(chart.y * 34.0)) * sin(chart.y * 72.0);
	vec3 glaze = enamel * (0.95 + 0.07 * grain + 0.13 * (1.0 - latitude));
	float polar_cap = smoothstep(0.89, 0.96, latitude);
	float gilt = max(max(inlay, polar_cap * 0.68), etched_lines * 0.7);
	ALBEDO = mix(mix(glaze, brass, gilt), star_gold, stars);
	METALLIC = max(gilt, stars) * 0.36;
	ROUGHNESS = mix(0.65, 0.48, max(gilt, stars));
}
