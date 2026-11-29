shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled, shadows_disabled;

uniform sampler2D face_map : source_color, filter_linear_mipmap;
uniform vec4 skin_tint : source_color = vec4(0.88, 0.65, 0.51, 1.0);
uniform bool eyes_closed = false;
uniform float eye_row = 0.479;

void fragment() {
 vec3 pigment = texture(face_map, UV).rgb;
 if (eyes_closed) {
  float center_x = UV.x < 0.5 ? 0.380 : 0.620;
  vec2 eye = UV - vec2(center_x, eye_row);
  float eyelid = 1.0 - smoothstep(0.79, 1.0, length(eye / vec2(0.107, 0.040)));
  float streak = (1.0 - smoothstep(0.003, 0.009, abs(eye.y - 0.008 + 1.2 * eye.x * eye.x)));
  vec3 skin = texture(face_map, UV + vec2(0.0, 0.061)).rgb;
  pigment = mix(pigment, mix(skin, skin * 0.34, streak), eyelid);
 }
 ALBEDO = mix(skin_tint.rgb, pigment, COLOR.r);
 ROUGHNESS = 1.0;
}
