shader_type spatial;
render_mode cull_disabled;

uniform bool awning_breeze = false;
varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (awning_breeze) {
		float billow = sin(TIME * TAU / 3.0 + UV.x);
		float ripple = cos(TIME * TAU / 1.8 - UV.x * 0.86);
		float lift = UV.y * (0.076 * billow + 0.019 * ripple);
		VERTEX += (inverse(MODEL_MATRIX) * vec4(0.0, lift, 0.0, 0.0)).xyz;
	}
}

void fragment() {
	vec2 cloth = vec2(world_position.x, world_position.z + world_position.y * 0.72);
	vec2 thread = cloth * vec2(42.0, 36.0);
	vec2 footprint = 1.0 - smoothstep(vec2(0.10), vec2(0.55), fwidth(thread));
	float warp = sin(thread.x * TAU) * footprint.x;
	float weft = sin(thread.y * TAU) * footprint.y;
	float weave = warp * weft * 0.035 + (warp + weft) * 0.020;
	float fading = sin(cloth.x * 8.6 + sin(cloth.y * 10.1) * 1.2)
		* sin(cloth.y * 9.0 - cloth.x * 2.3) * 0.045;
	ALBEDO = COLOR.rgb * (0.86 + fading + weave);
	ROUGHNESS = 0.97;
	SPECULAR = 0.15;
}
