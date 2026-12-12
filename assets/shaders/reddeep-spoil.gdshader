shader_type spatial;
render_mode specular_disabled;

uniform sampler2D atlas_texture : source_color, filter_linear_mipmap, repeat_disable;
varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 grain_point = world_position.xz * vec2(0.29, 0.41);
	vec2 uv = abs(fract(grain_point) * 2.0 - 1.0) * 0.464 + vec2(0.518);
	vec3 stone = textureGrad(atlas_texture, uv, dFdx(grain_point) * 0.928, dFdy(grain_point) * 0.928).rgb;
	float grain = dot(stone, vec3(0.299, 0.587, 0.114));
	ALBEDO = COLOR.rgb * (0.71 + grain * 0.58);
	ROUGHNESS = 0.96;
}
