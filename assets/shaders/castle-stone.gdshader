shader_type spatial;

uniform sampler2D atlas_texture : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 tint : source_color;
uniform vec2 apron_center = vec2(0.0);
uniform vec2 apron_half_extent = vec2(0.0);
uniform bool tower_courses = false;

varying vec3 world_position;
varying vec3 world_normal;

void vertex() {
 world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
 world_normal = MODEL_NORMAL_MATRIX * NORMAL;
}

void fragment() {
 vec3 axis = abs(world_normal);
 vec2 face = world_position.xy;
 if (axis.y > max(axis.x, axis.z)) {
  face = world_position.xz;
 } else if (axis.x > axis.z) {
  face = world_position.zy;
 }
 vec2 weathering = face * vec2(0.42, 0.68);
 vec2 atlas_uv = vec2(0.516) + abs(fract(weathering) * 2.0 - 1.0) * 0.468;
 vec2 dx = dFdx(weathering) * 0.936;
 vec2 dy = dFdy(weathering) * 0.936;
 float inset = min(1.0, 0.01 / max(0.0001, max(length(dx), length(dy))));
 vec3 swatch = textureGrad(atlas_texture, atlas_uv, dx * inset, dy * inset).rgb;
 float grain = dot(swatch, vec3(0.299, 0.587, 0.114));

 // Half-length offsets join alternating courses across adjacent wall pieces.
 vec2 courses = face / vec2(0.91, 0.32);
 vec2 footprint = max(fwidth(courses), vec2(0.001));
 courses.x += mod(floor(courses.y), 2.0) * 0.5;
 vec2 cell = fract(courses);
 vec2 edge = min(cell, 1.0 - cell);
 vec2 brick_faces = smoothstep(vec2(0.018), vec2(0.018) + footprint, edge);
 float joints = (1.0 - brick_faces.x * brick_faces.y) * (1.0 - smoothstep(0.15, 0.40, max(footprint.x, footprint.y)));
 vec3 stone = tint.rgb * (0.82 + 0.32 * grain) * (1.0 - joints * 0.24);
 if (tower_courses) {
  // The round tower has physical joints. Its UV retains the original course height.
  float damp = (1.0 - smoothstep(0.18, 0.81, UV.y + (grain - 0.5) * 0.46)) * 0.72;
  float streak = smoothstep(0.44, 0.78, grain) * smoothstep(0.23, 0.86, UV.y);
  stone = tint.rgb * (0.70 + 0.49 * grain + 0.10 * COLOR.r);
  stone = mix(stone, stone * vec3(0.57, 0.68, 0.63), damp);
  stone = mix(stone, stone * vec3(1.19, 1.15, 1.06), streak * 0.58);
 }
 if (apron_half_extent.x > 0.0) {
  vec2 beyond = max(abs(world_position.xz - apron_center) - apron_half_extent, vec2(0.0));
  float shadow = smoothstep(0.0, 8.0, length(beyond));
  stone = mix(stone, tint.rgb * vec3(0.28, 0.33, 0.36), shadow);
 }
 ALBEDO = stone;
 ROUGHNESS = 0.96;
}
