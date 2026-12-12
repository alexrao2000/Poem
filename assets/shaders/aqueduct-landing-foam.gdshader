shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

void fragment() {
 vec2 pool = (UV - vec2(0.5)) * 2.0;
 float distance_from_fall = length(pool);
 float direction = atan(pool.y, pool.x + 0.0001);
 float scatter = 0.5 + 0.5 * sin(direction * 7.0 + distance_from_fall * 16.0 + TIME * 2.6);
 float ripple = 0.5 + 0.5 * sin(distance_from_fall * 23.0 - TIME * 6.1 + scatter * 1.07);
 float foam = smoothstep(0.64, 1.0, ripple) * smoothstep(0.13, 0.68, scatter);
 float envelope = 1.0 - smoothstep(0.29, 1.0, distance_from_fall);
 float landing = 1.0 - smoothstep(0.0, 0.38, distance_from_fall);
 ALBEDO = vec3(0.66, 0.80, 0.76);
 ALPHA = envelope * (0.38 * foam + 0.20 * landing);
 ROUGHNESS = 0.42;
}
