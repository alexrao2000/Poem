shader_type spatial;

uniform sampler2D atlas : source_color, filter_linear_mipmap;
uniform sampler2D skyline : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 arena_center;
uniform float radius;
uniform float horizon;
uniform float vertical_span;
uniform float panorama_offset;
uniform vec3 grass_tint = vec3(0.84, 0.89, 0.88);
uniform vec2 fade_depth = vec2(23.0, 39.0);
varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 grass_uv = abs(fract(world_position.xz * 0.25) * 2.0 - 1.0) * 0.496 + 0.002;
	vec3 grass = texture(atlas, grass_uv).rgb;
	float luminance = dot(grass, vec3(0.299, 0.587, 0.114));
	grass = mix(vec3(luminance), grass, 0.72) * grass_tint;
	vec3 position = world_position - arena_center;
	float fade = smoothstep(fade_depth.x, fade_depth.y, -position.z);
	ALBEDO = grass * (1.0 - fade);
	ROUGHNESS = 1.0;
	if (fade > 0.0) {
		// Sample the same sightline where it meets the painted cylinder.
		vec3 eye = CAMERA_POSITION_WORLD - arena_center;
		vec3 ray = position - eye;
		float a = dot(ray.xz, ray.xz);
		float b = dot(eye.xz, ray.xz);
		float c = dot(eye.xz, eye.xz) - radius * radius;
		float t = (sqrt(max(0.0, b * b - a * c)) - b) / max(0.001, a);
		vec3 point = eye + ray * t;
		float bearing = atan(point.x, -point.z);
		float elevation = atan(point.y - 1.8, length(point.xz));
		float u = 1.0 - abs(mod(0.5 + bearing / PI + panorama_offset, 2.0) - 1.0);
		float v = horizon - elevation / vertical_span;
		EMISSION = texture(skyline, vec2(u, v)).rgb * (0.93 * fade);
	}
}
