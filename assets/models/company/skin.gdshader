shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled, shadows_disabled;

uniform vec4 skin_tint : source_color;

void fragment() {
 ALBEDO = skin_tint.rgb;
 ROUGHNESS = 1.0;
}
