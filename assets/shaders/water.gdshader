shader_type spatial;
render_mode diffuse_burley;
uniform vec4 deep_color : source_color = vec4(0.12, 0.27, 0.32, 1.0);
uniform vec4 crest_color : source_color = vec4(0.44, 0.64, 0.65, 1.0);
uniform vec2 flow_direction = vec2(0.0, 1.0);
uniform vec2 sample_shift = vec2(0.0);
uniform vec2 wave_scale = vec2(1.0);
uniform float wave_speed = 1.0;
uniform float crest_strength = 0.36;
uniform bool harbor_swell = false;
uniform vec4 bank_edges = vec4(0.0);
uniform vec4 bank_corners = vec4(0.0);
uniform vec4 silt_color : source_color = vec4(0.50, 0.46, 0.33, 1.0);
varying vec3 world_position;
void vertex() { world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

float shore_distance(vec2 uv) {
 // Cardinal joins share an edge. Diagonal joins are rounded around the dry tile's corner.
 vec2 near = uv;
 vec2 far = 1.0 - uv;
 vec4 edges = mix(vec4(1.0), vec4(near.x, far.x, near.y, far.y), bank_edges);
 vec4 corners = vec4(length(near), length(vec2(far.x, near.y)),
                      length(vec2(near.x, far.y)), length(far));
 corners = mix(vec4(1.0), corners, bank_corners);
 vec4 distances = min(edges, corners);
 return min(min(distances.x, distances.y), min(distances.z, distances.w));
}

vec3 riverbed(vec2 point, float clock) {
 vec2 grid = point * vec2(9.0, 11.0);
 vec2 cell = floor(grid);
 float grain = fract(dot(cell, vec2(0.75487766, 0.56984029)));
 vec2 offset = vec2(fract(grain * 5.7), fract(grain * 9.1)) * 0.30 - 0.15;
 float pebble = 1.0 - smoothstep(0.15, 0.33, length(fract(grid) - 0.5 + offset));
 float detail = 1.0 - smoothstep(0.3, 1.0, max(fwidth(grid.x), fwidth(grid.y)));
 float sand = sin(point.x * 18.0 + sin(point.y * 12.0) * 1.8) * 0.04;
 float glint = pow(0.5 + 0.5 * sin(point.x * 20.0 + sin(point.y * 16.0 - clock) * 2.0), 4.0);
 return silt_color.rgb * (0.84 + detail * (sand + pebble * (0.35 * grain - 0.16)) + glint * 0.13);
}

void fragment() {
 vec2 lateral = vec2(flow_direction.y, -flow_direction.x);
 vec2 point = world_position.xz + sample_shift;
 vec2 p = vec2(dot(point, lateral), dot(point, flow_direction)) * wave_scale;
 float clock = TIME * wave_speed;
 float broad = sin(p.x * 1.7 + p.y * 2.2 + clock * 0.75) * 0.5 + 0.5;
 float crest_phase = p.y * 16.0 + sin(p.x * 5.0 + clock * 0.6) * 1.6 - clock * 1.8;
 float broken = smoothstep(0.20, 0.75, sin(p.x * 9.0 + p.y * 2.0 + clock * 0.4));
 if (harbor_swell) {
  crest_phase += sin(p.x * 1.1 + p.y * 0.57) * 1.2 + sin(p.x * 2.8 - p.y * 0.91) * 0.58;
  float swell = smoothstep(-0.45, 0.60, sin(p.y * 2.6 + sin(p.x * 2.8) * 1.21 + clock * 0.57));
  broken *= 0.17 + 0.83 * swell;
 }
 float crest = smoothstep(0.87, 1.0, sin(crest_phase)) * broken;
 ALBEDO = mix(deep_color.rgb, crest_color.rgb, broad * 0.15 + crest * crest_strength);
 ROUGHNESS = 0.38;
 SPECULAR = 0.3;
 if (dot(bank_edges + bank_corners, vec4(1.0)) > 0.0) {
  float distance = shore_distance(UV);
  float roll = sin(point.x * 9.7 + point.y * 7.8) * sin(point.y * 5.5 - point.x * 6.6);
  float shallow = 1.0 - smoothstep(0.025, 0.28, distance + roll * 0.022);
  ALBEDO = mix(ALBEDO, riverbed(point, clock) + crest_color.rgb * crest * 0.09, shallow * 0.78);
  ROUGHNESS += shallow * 0.19;
  SPECULAR -= shallow * 0.10;
 }
 NORMAL_MAP = vec3(0.5+sin(p.x*5.0+clock)*0.025, 0.5+cos(p.y*7.0-clock)*0.025, 1.0);
}
