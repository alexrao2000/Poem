shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;

uniform vec3 travel;
uniform float arc;
uniform vec2 span;
uniform float half_width;
uniform float opacity;
uniform vec4 tint : source_color = vec4(0.98, 0.94, 0.79, 1.0);

void vertex() {
	float t = mix(span.x, span.y, UV.x);
	vec3 upright = vec3(0.0, 1.0, 0.0);
	vec3 tangent = travel + upright * cos(min(t, 1.0) * PI) * PI * arc;
	vec3 point = travel * min(t, 1.0) + upright * sin(min(t, 1.0) * PI) * arc;
	point += tangent * max(t - 1.0, 0.0);
	vec3 world_point = (MODEL_MATRIX * vec4(point, 1.0)).xyz;
	vec3 across = cross(tangent, CAMERA_POSITION_WORLD - world_point);
	float width = half_width * mix(0.18, 1.0, UV.x);
	VERTEX = point + across * inversesqrt(max(dot(across, across), 0.0001)) * width * (UV.y * 2.0 - 1.0);
}

void fragment() {
	float edge = 1.0 - smoothstep(0.12, 1.0, abs(UV.y * 2.0 - 1.0));
	ALBEDO = tint.rgb;
	ALPHA = tint.a * opacity * pow(UV.x, 1.35) * edge;
}
