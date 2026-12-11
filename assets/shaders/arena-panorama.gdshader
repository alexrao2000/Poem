shader_type spatial;
render_mode unshaded, cull_front;

uniform sampler2D skyline : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 arena_center;
uniform float horizon = 0.54;
uniform float vertical_span = 1.50;
uniform float panorama_offset = 0.0;
varying vec3 arena_position;

void vertex() {
	arena_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - arena_center;
}

void fragment() {
	// Reflect the outer edges behind the scene so side shots can pan on one continuous surface.
	float bearing = atan(arena_position.x, -arena_position.z);
	float elevation = atan(arena_position.y - 1.8, length(arena_position.xz));
	float u = 1.0 - abs(mod(0.5 + bearing / PI + panorama_offset, 2.0) - 1.0);
	float v = horizon - elevation / vertical_span;
	ALBEDO = texture(skyline, vec2(u, v)).rgb * 0.93;
}
