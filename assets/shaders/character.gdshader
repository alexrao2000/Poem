shader_type spatial;
render_mode diffuse_toon, specular_toon, cull_disabled;
uniform sampler2D materials_atlas : source_color, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec2 quadrant;
uniform float texture_repeat = 1.0;
// Optional contrast reduction around the selected atlas tile’s linear average.
// Keep the palette/brightness while allowing finer-looking authored fabric.
uniform float fabric_detail : hint_range(0.0, 1.0) = 1.0;
uniform vec3 paint_average = vec3(0.661445, 0.568573, 0.449824);
uniform float metal = 0.0;
// Optional world-floor contact for cloth attached to an authored falling rig.
uniform bool cloth_floor_enabled = false;
uniform float cloth_floor_y = 0.0;
uniform sampler2D cape_mark : filter_linear_mipmap;
uniform vec4 cape_trim : source_color = vec4(0.78, 0.68, 0.45, 1.0);
uniform bool garden_robe = false;
uniform vec3 garden_wool : source_color = vec3(0.42, 0.51, 0.36);
uniform vec3 garden_thread : source_color = vec3(0.77, 0.67, 0.46);
#include "res://assets/shaders/cape-motion.gdshaderinc"
void vertex() {
 if (cloth_amount > 0.0) {
  NORMAL = cape_normal(VERTEX, NORMAL);
  VERTEX = cape_position(VERTEX);
 }
 if (cloth_floor_enabled) {
   vec4 world = MODEL_MATRIX * vec4(VERTEX, 1.0);
   if (world.y < cloth_floor_y) {
    world.y = cloth_floor_y;
    mat4 inverse_model = inverse(MODEL_MATRIX);
    VERTEX = (inverse_model * world).xyz;
    NORMAL = normalize(transpose(mat3(MODEL_MATRIX)) * vec3(0.0, 1.0, 0.0));
   }
 }
}

vec3 garden_weave(vec2 uv, vec3 linen) {
 float edge = min(uv.x, 1.0 - uv.x);
 float lining = smoothstep(0.132, 0.154, edge);
 float crease = 0.5 + 0.5 * sin(uv.x * TAU * 8.0 + PI * 0.25);
 float fold = mix(1.0, 0.81 + 0.25 * crease, smoothstep(0.04, 0.85, uv.y));
 vec3 fabric = mix(linen * 1.1, garden_wool, lining) * fold;

 vec2 pixel = max(fwidth(uv), vec2(0.001));
 float facing = 1.0 - smoothstep(0.004, 0.004 + pixel.x, abs(edge - 0.151));
 float band = smoothstep(0.792, 0.805, uv.y) * (1.0 - smoothstep(0.903, 0.914, uv.y));
 fabric = mix(fabric, garden_wool * 0.69, band * lining);

 // Alternate slanted leaves on a continuous vine close to the hem.
 float repeat = fract(uv.x * 27.0);
 float side = mix(-1.0, 1.0, step(0.5, repeat));
 vec2 sprig = vec2(fract(repeat * 2.0) - 0.5, (uv.y - 0.853) * 22.0);
 float leaf = abs(sprig.x + sprig.y * side * 0.35) * 1.95 + abs(sprig.y - side * 0.36);
 float embroidery = 1.0 - smoothstep(0.37, 0.60, leaf);
 float stem = 1.0 - smoothstep(0.0025, 0.0025 + pixel.y, abs(uv.y - 0.853));
 float stitches = max(facing * 0.78, max(embroidery, stem * 0.70) * band * lining);
 return mix(fabric, garden_thread, stitches);
}

void fragment() {
 vec2 detail_uv = fract(UV * texture_repeat) * 0.496 + 0.002 + quadrant;
 vec3 paint = texture(materials_atlas, detail_uv).rgb;
 paint = mix(paint_average, paint, fabric_detail);
 vec3 dye = tint.rgb;
 if (cloth_amount > 0.0 && FRONT_FACING) {
  float thread = texture(cape_mark, UV).a;
  dye = mix(dye, cape_trim.rgb, thread * 0.92);
 }
 if (garden_robe) dye = garden_weave(UV, dye);
 ALBEDO = paint * dye;
 ROUGHNESS = mix(0.9, 0.46, metal);
 METALLIC = metal * 0.45;
 SPECULAR = 0.25;
}
