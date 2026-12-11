shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform vec2 board_size;
uniform vec4 dusk : source_color = vec4(0.062, 0.103, 0.18, 1.0);
uniform vec4 drift : source_color = vec4(0.17, 0.23, 0.32, 1.0);
#include "res://assets/shaders/fog-wash.gdshaderinc"
varying vec2 ground;

void vertex() {
	ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec2 cell = ground + vec2(0.5);
	vec2 margin = min(cell, board_size - cell);
	float bank = min(margin.x, margin.y);
	float tide = sin(dot(ground, vec2(0.31, 0.64)) + sin(ground.x * 0.27) - TIME * 0.20);
	float breeze = sin(dot(ground, vec2(-0.34, 0.25)) + TIME * 0.13);
	float mist = smoothstep(-0.2, 1.1, tide * 0.62 + breeze * 0.38);
	float water = step(0.5, COLOR.r);
	float coast = smoothstep(0.0, 2.6, bank);
	vec3 pigment = mix(dusk.rgb, drift.rgb, mist * 0.65);
	vec4 fog = lantern_wash(ground, vec4(pigment, COLOR.a * mix(1.0, 0.34 * coast, water)));
	ALBEDO = fog.rgb;
	ALPHA = fog.a;
}
