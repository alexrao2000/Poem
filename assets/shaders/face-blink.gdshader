shader_type spatial;
render_mode diffuse_toon, cull_disabled;
#include "res://assets/shaders/portrait-ink.gdshaderinc"

void fragment() {
 vec4 ink = portrait_ink(UV, OUTPUT_IS_SRGB);
 ALBEDO = ink.rgb;
 ALPHA = ink.a;
 ALPHA_SCISSOR_THRESHOLD = 0.22;
 ROUGHNESS = 1.0;
}
