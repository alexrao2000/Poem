shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled, shadows_disabled;

uniform sampler2D face_map : source_color, filter_linear_mipmap;
uniform vec4 skin_tint : source_color = vec4(0.88, 0.65, 0.51, 1.0);

void fragment() {
 ALBEDO = mix(skin_tint.rgb, texture(face_map, UV).rgb, COLOR.r);
 ROUGHNESS = 1.0;
}
