shader_type spatial;

varying vec2 shore_position;

void vertex() {
 shore_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
 vec2 gravel = shore_position * vec2(14.0, 17.0);
 float stone = sin(gravel.x + sin(gravel.y * 1.8)) * cos(gravel.y + sin(gravel.x * 1.7));
 float weathering = sin(shore_position.x * 3.7 + shore_position.y * 4.1);
 float detail = 1.0 - smoothstep(0.28, 1.45, max(fwidth(gravel.x), fwidth(gravel.y)));
 ALBEDO = COLOR.rgb * (0.92 + detail * (0.21 * stone + 0.08 * weathering));
 ROUGHNESS = 0.92;
}
