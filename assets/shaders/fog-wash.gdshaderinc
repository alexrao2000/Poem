uniform vec2 wash_origin;
uniform float wash_radius = -1.0;

float wash_edge(vec2 ground) {
	return length(ground - wash_origin) - wash_radius
		+ 0.08 * sin(ground.x * 33.0 + sin(ground.y * 41.0));
}

vec4 lantern_wash(vec2 ground, vec4 fog) {
	if (wash_radius <= -1.0) {
		return fog;
	}
	float edge = wash_edge(ground);
	float light = 1.0 - smoothstep(0.05, 0.48, abs(edge));
	vec3 pigment = mix(fog.rgb, vec3(0.74, 0.58, 0.32), light * 0.57);
	return vec4(pigment, fog.a * smoothstep(-0.30, 0.20, edge));
}
