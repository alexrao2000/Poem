shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform vec2 book_size = vec2(35.0, 25.0);
uniform vec4 lit_wood : source_color = vec4(0.31, 0.21, 0.23, 1.0);
uniform vec4 dark_wood : source_color = vec4(0.12, 0.085, 0.13, 1.0);
varying vec2 desk_position;

void vertex() {
 desk_position = VERTEX.xz;
}

void fragment() {
 vec2 p = desk_position;
 float grain = sin(p.x * 3.6 + 1.7 * sin(p.x * 0.39 + p.y * 0.12) + 0.28 * sin(p.y * 0.66));
 grain += 0.3 * sin(14.2 * p.x + p.y * 0.25);
 float light = 1.0 - smoothstep(0.0, 1.1, length((p + vec2(2.4, 4.0)) / book_size));
 vec2 edge = abs(p - vec2(0.44, 0.71)) - book_size * 0.5;
 float contact = 1.0 - smoothstep(-0.3, 1.73, max(edge.x, edge.y));
 vec3 wood = mix(dark_wood.rgb, lit_wood.rgb, light);
 ALBEDO = wood * (0.98 + grain * 0.051) * (1.0 - contact * 0.55);
}
