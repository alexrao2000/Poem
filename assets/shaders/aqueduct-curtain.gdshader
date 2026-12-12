shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

void fragment() {
 float descent = sqrt(UV.y + 0.10) - sqrt(0.10);
 float stream = UV.x + 0.019 * sin(descent * 31.0 - TIME * 3.2);
 float strands = pow(0.5 + 0.5 * sin(stream * 65.0 + descent * 5.0), 6.0);
 float surges = sin(descent * 34.0 - TIME * 7.4 + stream * 15.0);
 surges += 0.46 * sin(descent * 53.0 - TIME * 11.0 - stream * 24.0);
 float streaks = strands * smoothstep(-0.22, 1.13, surges);
 float broken_base = smoothstep(0.68, 0.97, UV.y) * smoothstep(-0.16, 0.86, surges);
 float brightness = min(0.91, 0.11 + 0.72 * streaks + 0.47 * broken_base);
 float hem = min(UV.x, 1.0 - UV.x);
 float edge = smoothstep(0.0, 0.17, hem);
 ALBEDO = mix(vec3(0.17, 0.36, 0.37), vec3(0.77, 0.86, 0.79), brightness);
 ALPHA = edge * (0.36 + 0.44 * brightness) * (1.0 - smoothstep(0.96, 1.0, UV.y));
 ROUGHNESS = 0.27;
 SPECULAR = 0.47;
}
