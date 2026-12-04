shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform vec4 fold : source_color = vec4(0.35, 0.20, 0.23, 1.0);
uniform vec4 highlight : source_color = vec4(1.0, 0.88, 0.66, 1.0);
varying vec2 paper_position;

void vertex() {
 paper_position = VERTEX.xz;
}

void fragment() {
 float across = paper_position.x + 0.018 * sin(paper_position.y * 0.92);
 float fold_light = 1.0 - smoothstep(0.02, 0.55, abs(across + 0.80));
 float shade = 1.0 - smoothstep(0.01, 1.52, abs(across - 0.22));
 float crease = 1.0 - smoothstep(0.018, 0.119, abs(across));
 float ends = smoothstep(0.0, 0.018, min(UV.y, 1.0 - UV.y));
 ALBEDO = mix(fold.rgb, highlight.rgb, fold_light);
 ALPHA = (shade * 0.27 + crease * 0.24 + fold_light * 0.14) * ends;
}
