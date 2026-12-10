shader_type spatial;
render_mode unshaded, cull_front;

uniform sampler2D skyline : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 arena_center;
varying vec3 court_position;

void vertex() {
	court_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - arena_center;
}

void fragment() {
	// One painted half of the court faces the play space. Fold the outer edges
	// back behind the camera so the courtyard stays continuous in side shots.
	float bearing = atan(court_position.x, -court_position.z);
	float elevation = atan(court_position.y - 1.8, length(court_position.xz));
	float u = 1.0 - abs(mod(0.5 + bearing / PI, 2.0) - 1.0);
	float v = 0.54 - elevation / 1.50;
	ALBEDO = texture(skyline, vec2(u, v)).rgb * 0.93;
}
