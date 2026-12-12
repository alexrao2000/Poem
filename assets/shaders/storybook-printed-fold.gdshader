shader_type spatial;
render_mode unshaded, cull_disabled;

varying vec2 paper_position;

void vertex() {
	paper_position = VERTEX.xy;
}

void fragment() {
	vec2 page = paper_position;
	float fine = fract(sin(dot(floor(page * vec2(1100.0, 520.0)), vec2(127.1, 311.7))) * 43758.5453);
	float pulp = sin(page.x * 74.0 + sin(page.y * 54.0)) * sin(page.y * 92.0);
	float rule_height = (UV.y - 0.29) * 8.0;
	float row = floor(rule_height + 0.5);
	float span = UV.x + 0.005 * sin(page.y * 90.0 + page.x * 45.0);
	float y_blur = max(0.026, fwidth(rule_height));
	float rule = 1.0 - smoothstep(0.026, 0.026 + y_blur, abs(rule_height - row));
	float right_edge = row == 0.0 ? 0.65 : 0.84;
	float edge = smoothstep(0.10, 0.14, span) * (1.0 - smoothstep(right_edge, right_edge + 0.04, span));
	float print_ink = step(0.0, row) * step(row, 3.0) * rule * edge;
	ALBEDO = COLOR.rgb * (0.965 + (fine - 0.5) * 0.08 + pulp * 0.035 - print_ink * 0.20);
}
