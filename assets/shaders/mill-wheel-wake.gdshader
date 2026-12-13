shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform float wheel_phase = 0.0;
uniform vec3 foam_color : source_color = vec3(0.82, 0.87, 0.78);

void fragment() {
	float downstream = UV.y;
	float across = UV.x * 2.0 - 1.0;
	float spread = mix(0.50, 0.94, downstream);
	float fringe = 1.0 - smoothstep(spread - 0.17, spread, abs(across));
	float length_fade = smoothstep(0.02, 0.19, downstream) * (1.0 - smoothstep(0.56, 0.99, downstream));
	// Ten paddle contacts per revolution. Each curve bends away from the axle.
	float band = downstream * 4.1 + across * across * 0.44 - wheel_phase * 10.0 / TAU;
	float ripple = abs(fract(band) - 0.5);
	float edge = clamp(fwidth(band) * 0.74, 0.03, 0.16);
	float crest = 1.0 - smoothstep(0.10, 0.10 + edge, ripple);
	float broken = 0.58 + 0.42 * smoothstep(-0.48, 0.57, sin(across * 23.0 + band * TAU * 2.0));
	ALBEDO = foam_color;
	ALPHA = fringe * length_fade * (0.16 + 0.68 * crest * broken);
}
