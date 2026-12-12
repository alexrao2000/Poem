shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded, shadows_disabled;

uniform float progress = 0.0;

void fragment() {
	vec2 page = UV * 2.0 - 1.0;
	float grain = sin(page.x * 11.0 + page.y * 17.0 + UV2.x * 8.0);
	float edge = 0.08 * grain + 0.045 * sin(page.x * 23.0 - page.y * 10.0);
	float front = length(vec2(page.x * 0.83, (page.y + 0.45) * 0.77)) + edge;
	float spreading = clamp((progress - UV2.x * 0.10) * 2.6, 0.0, 1.0);
	float wet = 1.0 - smoothstep(spreading - 0.08, spreading + 0.02, front);
	float border = smoothstep(spreading - 0.22, spreading - 0.046, front);
	float margin = 1.0 - smoothstep(0.78, 1.0, max(abs(page.x), abs(page.y)));
	float feather = 1.0 - smoothstep(0.77, 1.08, length(page * vec2(0.88, 0.96)) + edge * 0.68);
	float end = 1.0 - smoothstep(0.61, 1.0, progress);
	ALBEDO = mix(vec3(0.14, 0.056, 0.22), vec3(0.59, 0.31, 0.48), border);
	ALPHA = wet * margin * feather * end * (0.86 + grain * 0.045) * smoothstep(0.0, 0.055, progress);
}
