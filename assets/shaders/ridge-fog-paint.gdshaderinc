vec3 ridge_fog_pigment(vec2 world_site, vec3 dark_ink, vec3 pale_ink, float elapsed) {
 float ridge = sin(dot(world_site, vec2(0.39, 0.59)) + sin(world_site.x * 0.26) * 1.05 - elapsed * 0.17);
 float drift = sin(dot(world_site, vec2(0.22, -0.94)) + elapsed * 0.11);
 float veil = smoothstep(0.23, 0.95, ridge * 0.76 + drift * 0.24);
 return mix(dark_ink, pale_ink, veil);
}

float ridge_fog_opacity(float near_scouted) {
 return 1.0 - smoothstep(0.28, 0.50, near_scouted);
}
