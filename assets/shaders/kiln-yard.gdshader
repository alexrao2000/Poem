shader_type spatial;
uniform sampler2D district : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D roads : filter_nearest, repeat_disable;
uniform vec2 board_size;
varying vec2 location;
void vertex() {
	location = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}
float route_at(vec2 tile) {
	if (any(lessThan(tile, vec2(0.0))) || any(greaterThanEqual(tile, board_size))) { return 0.0; }
	return texture(roads, (tile + 0.5) / board_size).r;
}
void fragment() {
	vec2 normalized = (location + 0.5) / board_size - 0.5;
	vec2 uv = normalized / 1.77 + 0.5;
	float outside = max(abs(uv.x - 0.5), abs(uv.y - 0.5));
	vec2 reflected = 1.0 - abs(mod(uv, 2.0) - 1.0);
	vec3 pigment = texture(district, clamp(reflected, vec2(0.003), vec2(0.997))).rgb;
	pigment = mix(pigment, vec3(0.10, 0.077, 0.048), smoothstep(0.44, 0.66, outside));
	vec2 cell = floor(location + 0.5);
	vec2 from_center = location - cell;
	// Branching cart lanes meet in a rounded junction instead of a patch of
	// unconnected square tiles. Wheel ruts follow each adjoining road.
	float road = route_at(cell);
	float across = max(route_at(cell + vec2(1.0, 0.0)), route_at(cell - vec2(1.0, 0.0)));
	float along = max(route_at(cell + vec2(0.0, 1.0)), route_at(cell - vec2(0.0, 1.0)));
	float lane = min(abs(from_center.y) + (1.0 - across), abs(from_center.x) + (1.0 - along));
	float width = min(length(from_center), lane);
	float wear = road * (1.0 - smoothstep(0.31, 0.49, width));
	float ruts = road * (1.0 - smoothstep(0.013, 0.053, abs(lane - 0.185)));
	pigment = mix(pigment, pigment * vec3(1.23, 1.15, 1.03) + vec3(0.055,0.039,0.027), wear * 0.84);
	pigment *= 1.0 - ruts * 0.24;
	vec2 to_edge = (0.5 - abs(normalized)) * board_size;
	float edge = min(to_edge.x, to_edge.y);
	float stake = fract((to_edge.x < to_edge.y ? location.y : location.x) + 0.51);
	float chalk = (1.0 - smoothstep(0.015, 0.046, abs(edge-0.045))) * (1.0-smoothstep(0.15,0.22,stake));
	pigment = mix(pigment, vec3(0.47,0.38,0.24), chalk * 0.65);
	ALBEDO = pigment * 0.35;
	EMISSION = pigment * 0.60;
	ROUGHNESS = 0.94;
}
