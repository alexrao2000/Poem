shader_type spatial;
render_mode cull_disabled, unshaded;

uniform float opening : hint_range(0.0, 1.0) = 1.0;

void vertex() {
	// UV2.x is the fold line in the page. The glue tab has no rotation.
	float raised = smoothstep(UV.x, 1.0, opening);
	float angle = -1.2 * (1.0 - raised) * UV.y;
	vec2 cross_section = vec2(VERTEX.y, VERTEX.z - UV2.x);
	float c = cos(angle);
	float s = sin(angle);
	VERTEX.y = max(0.0, c * cross_section.x - s * cross_section.y);
	VERTEX.z = UV2.x + s * cross_section.x + c * cross_section.y;
}

void fragment() {
	ALBEDO = COLOR.rgb;
}
