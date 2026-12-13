shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;

uniform vec4 pigment : source_color = vec4(0.6, 0.3, 0.2, 1.0);
uniform float spread : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 point = (UV - 0.5) * vec2(1.0, 1.24);
	float angle = atan(point.y, point.x);
	float radius = length(point);
	float wave = mix(0.08, 0.44, spread) + 0.014 * sin(angle * 5.0 + 1.3);
	float edge = abs(radius - wave);
	float rim = 1.0 - smoothstep(0.003, 0.014, edge);
	float outline = 1.0 - smoothstep(0.017, 0.036, edge);
	float inner = 1.0 - smoothstep(0.006, 0.016, abs(radius - wave * 0.66));
	inner *= smoothstep(-0.18, 0.5, sin(angle * 3.0 - 1.1));
	ALBEDO = mix(pigment.rgb * 0.30, vec3(0.91, 0.72, 0.45), max(rim, inner));
	ALPHA = max(outline * 0.86, inner * 0.68) * (1.0 - spread);
}
