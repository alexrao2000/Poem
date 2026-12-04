shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform vec4 ink : source_color = vec4(0.23, 0.15, 0.25, 1.0);
uniform vec4 stroke : source_color = vec4(0.12, 0.08, 0.17, 1.0);
uniform vec2 wash_origin;
uniform float wash_radius = -1.0;
varying vec2 page;

void vertex() {
 page = VERTEX.xz;
}

void fragment() {
 float diagonal = (page.x * 0.84 + page.y) * 5.0 + sin(page.y * 7.0) * 0.07;
 float distance_to_stroke = abs(fract(diagonal) - 0.5);
 float feather = clamp(fwidth(diagonal), 0.025, 0.22);
 float hatch = (1.0 - smoothstep(0.045, 0.045 + feather, distance_to_stroke)) * 0.47;
 float opacity = COLOR.a;
 if (wash_radius > -1.0) {
  float edge = length(page - wash_origin) - wash_radius;
  edge += 0.08 * sin(page.x * 33.0 + sin(page.y * 41.0));
  opacity *= smoothstep(-0.30, 0.20, edge);
  hatch = max(hatch, (1.0 - smoothstep(0.03, 0.29, abs(edge))) * 0.45);
 }
 ALBEDO = mix(ink.rgb, stroke.rgb, hatch);
 ALPHA = opacity;
}
