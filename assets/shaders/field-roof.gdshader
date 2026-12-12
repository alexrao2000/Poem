shader_type spatial;

#include "res://assets/shaders/field-scenery-fog.gdshaderinc"

varying vec2 ground;

void vertex() {
 ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
 ALBEDO = shade_scenery_for_fog(COLOR.rgb, ground);
 ROUGHNESS = 0.95;
}
