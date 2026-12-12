shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec3 shadow_color : source_color = vec3(0.14, 0.16, 0.20);
uniform vec4 body_shape = vec4(0.0, 0.0, 0.52, 0.62);
uniform vec4 foot_shape = vec4(0.0, 0.0, 0.24, 0.30);
uniform float foot_strength = 1.0;
uniform float body_strength = 1.0;
uniform float defeat_visibility = 1.0;
varying vec2 floor_point;

void vertex() {
	floor_point = VERTEX.xz;
}

float soft_contact(vec2 point, vec4 shape) {
	vec2 distance_from_center = (point - shape.xy) / shape.zw;
	return 1.0 - smoothstep(0.05, 1.0, dot(distance_from_center, distance_from_center));
}

void fragment() {
	float body = soft_contact(floor_point, body_shape) * 0.30 * body_strength;
	float foot = soft_contact(floor_point, foot_shape) * 0.23 * foot_strength;
	ALBEDO = shadow_color;
	ALPHA = (body + foot * (1.0 - body)) * defeat_visibility;
}
