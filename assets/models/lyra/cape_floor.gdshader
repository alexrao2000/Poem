shader_type spatial;
render_mode cull_disabled;

uniform float floor_y = 0.018;
uniform float cloth_roughness = 0.94;
uniform float trim_metallic = 0.0;

void vertex() {
 vec4 world = MODEL_MATRIX * vec4(VERTEX, 1.0);
 if (world.y < floor_y) {
  world.y = floor_y;
  VERTEX = (inverse(MODEL_MATRIX) * world).xyz;
  NORMAL = normalize(transpose(mat3(MODEL_MATRIX)) * vec3(0.0, 1.0, 0.0));
 }
}

void fragment() {
 ALBEDO = COLOR.rgb;
 ROUGHNESS = cloth_roughness;
 METALLIC = trim_metallic;
}
