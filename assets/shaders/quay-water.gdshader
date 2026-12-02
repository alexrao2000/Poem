shader_type spatial;
render_mode diffuse_burley;

uniform vec3 beacon_position;
uniform float beacon_strength : hint_range(0.0, 1.0) = 1.0;
uniform vec4 deep_color : source_color = vec4(0.149, 0.235, 0.353, 1.0);
uniform vec4 sky_reflection : source_color = vec4(0.34, 0.46, 0.62, 1.0);
uniform vec4 fire_reflection : source_color = vec4(0.98, 0.60, 0.29, 1.0);

varying vec3 world_position;

void vertex() {
 world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
 vec2 p = world_position.xz;
 vec2 first_wave = vec2(1.38, 4.61);
 vec2 second_wave = vec2(-1.87, 7.43);
 float first = dot(p, first_wave) - TIME * 1.33;
 float second = dot(p, second_wave) + TIME * 0.87;
 float swell = 0.5 + 0.5 * sin(dot(p, vec2(0.54, 0.88)) - TIME * 0.44);
 vec2 slope = first_wave * cos(first) * 0.012 + second_wave * cos(second) * 0.006;
 vec3 water_normal = normalize(vec3(-slope.x, 1.0, -slope.y));
 vec3 toward_camera = normalize(CAMERA_POSITION_WORLD - world_position);
 float grazing = pow(1.0 - clamp(dot(water_normal, toward_camera), 0.0, 1.0), 2.5);
 float ripple = 0.5 + 0.5 * sin(first + 0.42 * sin(second));
 float cool_mix = 0.08 + 0.10 * swell + 0.08 * ripple + 0.27 * grazing;

 vec2 view_axis = CAMERA_POSITION_WORLD.xz - beacon_position.xz;
 view_axis /= max(length(view_axis), 0.001);
 vec2 origin = p - beacon_position.xz;
 float reach = dot(origin, view_axis);
 float across = dot(origin, vec2(-view_axis.y, view_axis.x));
 float width = 0.41 + max(reach, 0.0) * 0.14;
 float streak = exp(-pow(abs(across + slope.x * 1.6) / width, 1.62));
 float distance_fade = smoothstep(-0.5, 0.35, reach) * (1.0 - smoothstep(2.0, 9.0, length(origin)));
 float broken_reflection = smoothstep(0.28, 1.0, 0.62 * ripple + 0.38 * (sin(second) * 0.5 + 0.5));
 float reflected = streak * distance_fade * broken_reflection * beacon_strength;

 ALBEDO = mix(mix(deep_color.rgb, sky_reflection.rgb, cool_mix), fire_reflection.rgb, reflected * 0.38);
 EMISSION = sky_reflection.rgb * 0.025 + fire_reflection.rgb * reflected * 0.18;
 NORMAL_MAP = vec3(0.5 + slope * 0.40, 1.0);
 ROUGHNESS = 0.50;
 SPECULAR = 0.22;
}
