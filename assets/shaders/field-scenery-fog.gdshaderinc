uniform bool field_scenery_fog = false;
uniform sampler2D field_scenery_sight : filter_linear, repeat_disable;
uniform vec2 field_scenery_origin = vec2(0.0);
uniform vec2 field_scenery_size = vec2(1.0);

vec3 shade_scenery_for_fog(vec3 paint, vec2 ground) {
 if (!field_scenery_fog) {
  return paint;
 }
 vec2 tile = ground - field_scenery_origin + vec2(0.5);
 vec2 outside = max(max(-tile, tile - field_scenery_size), vec2(0.0));
 float rim = 1.0 - smoothstep(0.0, 5.0, max(outside.x, outside.y));
 float sight = texture(field_scenery_sight, tile / field_scenery_size).r;
 float shade = (1.0 - sight) * rim;
 return paint * mix(vec3(1.0), vec3(0.22, 0.33, 0.40), shade);
}
