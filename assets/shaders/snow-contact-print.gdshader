shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform bool hoof = false;
uniform float coverage = 1.0;
varying vec2 sole;

void vertex() {
	sole = VERTEX.xz;
}

float ellipse(vec2 point, vec2 radius) {
	return length(point / radius);
}

void fragment() {
	float edge;
	float groove;
	if (hoof) {
		edge = ellipse(sole - vec2(0.0, 0.045), vec2(0.34, 0.39));
		groove = 1.0 - smoothstep(0.67, 1.0, ellipse(sole + vec2(0.0, 0.145), vec2(0.22, 0.29)));
	} else {
		float toe = ellipse(sole - vec2(0.016, 0.15), vec2(0.31, 0.27));
		float heel = ellipse(sole + vec2(0.035, 0.165), vec2(0.23, 0.22));
		edge = min(toe, heel);
		groove = smoothstep(0.01, 0.17, abs(sole.y + 0.032));
	}
	float press = (1.0 - smoothstep(0.68, 0.98, edge)) * (0.7 + groove * 0.3);
	float powder = (1.0 - smoothstep(1.01, 1.22, edge)) * smoothstep(0.71, 1.02, edge);
	if (hoof) press *= 1.0 - groove * 0.90;
	ALBEDO = mix(vec3(0.28, 0.38, 0.46), vec3(0.86, 0.92, 0.97), powder);
	ALPHA = max(press * 0.58, powder * 0.42) * coverage;
}
