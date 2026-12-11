shader_type spatial;
render_mode cull_disabled, specular_disabled;

uniform vec4 pigment : source_color = vec4(0.70, 0.56, 0.38, 1.0);
uniform vec4 edging : source_color = vec4(0.48, 0.31, 0.22, 1.0);
uniform vec2 dimensions = vec2(29.0, 5.3);
uniform bool ink_road = false;
uniform bool gilded = false;
uniform bool lit = false;

float grain(vec2 cell) {
 return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
 vec2 point = UV * dimensions;
 float edge = min(UV.y, 1.0 - UV.y);
 float tooth = (grain(floor(point * vec2(23.0, 78.0))) - 0.5) * 0.006;
 float stroke = sin(point.x * 1.29 + point.y * 3.1) * sin(point.x * 0.73 - point.y * 4.2);
 edge += 0.006 * sin(point.x * 4.1) + tooth;

 vec3 ink = pigment.rgb * (1.0 + 0.10 * stroke);
 ink *= 0.95 + 0.10 * grain(floor(point * vec2(34.0, 91.0)));
 if (ink_road) {
  float pools = sin(point.x * 0.42 + sin(point.y * 1.5)) * sin(point.y * 2.65 - point.x * 0.8);
  float brush = sin(point.y * 33.0 + 0.76 * sin(point.x * 2.0));
  ink *= 1.02 + 0.14 * pools + 0.05 * brush;
 }
 float rim = 1.0 - smoothstep(0.009, 0.027, edge);
 float rule = smoothstep(0.060, 0.067, edge) * (1.0 - smoothstep(0.072, 0.084, edge));
 ALBEDO = mix(ink, edging.rgb, 0.52 * rim + 0.53 * rule);
 if (gilded) {
  float notch = abs(fract(point.x / 1.55) - 0.5);
  float stamp = 1.0 - smoothstep(0.15, 0.20, notch + abs(edge - 0.116) * 8.0);
  ALBEDO = mix(ALBEDO, edging.rgb, 0.8 * stamp);
  if (lit) {
   EMISSION = edging.rgb * (0.24 * rule + 0.19 * stamp);
  }
 }
 ROUGHNESS = 0.98;
}
