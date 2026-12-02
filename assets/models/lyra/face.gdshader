shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled, shadows_disabled;

uniform sampler2D face_map : source_color, filter_linear_mipmap;
uniform vec4 skin_tint : source_color = vec4(0.88, 0.65, 0.51, 1.0);
uniform bool eyes_closed = false;
uniform float eye_row = 0.479;
uniform float battle_focus : hint_range(0.0, 1.0) = 0.0;

void fragment() {
 float center_x = UV.x < 0.5 ? 0.380 : 0.620;
 vec2 eye = UV - vec2(center_x, eye_row);
 vec2 sampling_uv = UV;
 if (!eyes_closed && battle_focus > 0.0) {
  float eye_mask = 1.0 - smoothstep(0.39, 1.17, length(eye / vec2(0.123, 0.076)));
  float brow = 1.0 - smoothstep(0.010, 0.028, abs(eye.y + 0.051));
  float inward = eye.x * (UV.x < 0.5 ? 1.0 : -1.0);
  sampling_uv.y += battle_focus * (eye.y * eye_mask * 0.66 - brow * clamp(inward * 11.0, 0.0, 1.0) * 0.012);
 }
 vec3 pigment = texture(face_map, sampling_uv).rgb;
 if (eyes_closed) {
  float eyelid = 1.0 - smoothstep(0.79, 1.0, length(eye / vec2(0.107, 0.040)));
  float streak = (1.0 - smoothstep(0.003, 0.009, abs(eye.y - 0.008 + 1.2 * eye.x * eye.x)));
  vec3 skin = texture(face_map, UV + vec2(0.0, 0.061)).rgb;
  pigment = mix(pigment, mix(skin, skin * 0.34, streak), eyelid);
 }
 ALBEDO = mix(skin_tint.rgb, pigment, COLOR.r);
 ROUGHNESS = 1.0;
}
