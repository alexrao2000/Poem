shader_type spatial;
render_mode cull_disabled;

uniform float floor_y = 0.018;
uniform float cloth_roughness = 0.94;
uniform float trim_metallic = 0.0;
#include "res://assets/shaders/company-surface.gdshaderinc"

void vertex() {
 vec4 world = MODEL_MATRIX * vec4(VERTEX, 1.0);
 if (world.y < floor_y) {
  world.y = floor_y;
  VERTEX = (inverse(MODEL_MATRIX) * world).xyz;
  NORMAL = normalize(transpose(mat3(MODEL_MATRIX)) * vec3(0.0, 1.0, 0.0));
 }
}

void fragment() {
 vec3 grain = company_surface(UV, trim_metallic > 0.0 ? 2 : 0);
 ALBEDO = COLOR.rgb * grain.x;
 ROUGHNESS = clamp(cloth_roughness + (grain.x - 1.0) * 0.28, 0.0, 1.0);
 METALLIC = trim_metallic;
 NORMAL_MAP = vec3(vec2(0.5) + grain.yz, 1.0);
 NORMAL_MAP_DEPTH = 0.84;
}
