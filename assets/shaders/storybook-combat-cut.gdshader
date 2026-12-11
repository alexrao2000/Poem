shader_type canvas_item;
render_mode unshaded;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec2 focus = vec2(0.5);
uniform float subject_width = 0.24;
uniform bool illustrated = false;
uniform sampler2D frontispiece : source_color, filter_linear;
uniform vec4 crossing_pigment : source_color = vec4(0.0);
uniform bool crossing_lit = false;

float paper_grain(vec2 cell) {
 vec2 point = fract(cell * vec2(0.1031, 0.11369));
 point += dot(point, point.yx + 19.19);
 return fract((point.x + point.y) * point.x);
}

vec4 turn_illustration(vec2 uv, vec2 screen_pixel, float fibers) {
 vec2 art_size = vec2(textureSize(frontispiece, 0));
 float aspect = art_size.x * screen_pixel.x / (art_size.y * screen_pixel.y);
 vec2 crop = vec2(min(1.0, 1.0 / aspect), min(1.0, aspect));
 float turn = 1.0 - progress;
 float lift = sin(turn * PI);
 float edge = mix(1.018, -0.19, turn);
 edge += lift * (0.16 * (uv.y - 0.5) + 0.12 * pow(abs(uv.y - 0.57), 1.7));
 float distance_to_edge = edge - uv.x;
 float width = mix(0.004, 0.17, lift);
 float curl = clamp(distance_to_edge / width, 0.0, 1.0);
 float bent_x = uv.x + (1.0 - curl) * (1.0 - curl) * width * 0.68;
 vec2 art_uv = (vec2(bent_x, uv.y) - 0.5) * crop + 0.5;
 vec3 facing = texture(frontispiece, art_uv).rgb;
 facing *= mix(1.0 - lift * 0.24, 1.0, smoothstep(0.37, 1.0, curl));
 vec3 reverse = vec3(0.77, 0.61, 0.43) + vec3(fibers - 0.5) * 0.075;
 float ruling = 1.0 - smoothstep(0.018, 0.035, abs(curl - 0.17));
 reverse *= 0.68 + 0.30 * sin(curl * PI) + 0.19 * (1.0 - smoothstep(0.0, 0.16, curl));
 reverse -= ruling * vec3(0.12, 0.10, 0.07) * lift;
 float backside = (1.0 - smoothstep(0.34, 0.56, curl)) * smoothstep(0.03, 0.29, lift);
 vec3 leaf = mix(facing, reverse, backside);
 float paper = smoothstep(-0.002, 0.002, distance_to_edge);
 float shadow = lift * 0.48 * (1.0 - smoothstep(0.0, width * 0.67, -distance_to_edge));
 return vec4(mix(vec3(0.19, 0.11, 0.16), leaf, paper), max(paper, shadow));
}

vec4 combat_wipe(vec2 uv, float fibers) {
 float sweep = smoothstep(0.01, 0.58, progress);
 float close = smoothstep(0.59, 0.98, progress);
 float across = uv.y - focus.y;
 float crease = focus.x + (across * 0.065 + across * across * 0.055) * sweep;
 float half_open = mix(mix(1.08, subject_width, sweep), -0.027, close);
 float ragged = (sin(uv.y * 192.0) + (fibers - 0.5) * 1.5) * 0.0024 * sweep;
 float edge = abs(uv.x - crease) - half_open + ragged;
 float opacity = smoothstep(-0.006, 0.008, edge);
 vec3 paper = vec3(0.84, 0.73, 0.56) + (fibers - 0.5) * 0.08;
 paper += 0.020 * sin(uv.x * 34.0 - sin(uv.y * 5.0));
 vec3 ink = vec3(0.14, 0.16, 0.24);
 ink = mix(ink, ink * 0.58 + crossing_pigment.rgb * 0.32, crossing_pigment.a);
 float wet_edge = 1.0 - smoothstep(0.007, 0.038, edge + sin(uv.y * 65.0) * 0.002);
 float ruling = 1.0 - smoothstep(0.0012, 0.0030, abs(edge - 0.054));
 vec3 edge_pigment = mix(vec3(0.66, 0.43, 0.24), crossing_pigment.rgb, crossing_pigment.a);
 float bristles = (0.5 + 0.5 * sin(uv.y * 345.0 + fibers * 2.7)) * 0.020;
 float stain = (1.0 - smoothstep(0.015, 0.13 + bristles, edge)) * crossing_pigment.a;
 vec3 page = mix(paper, mix(paper, edge_pigment, 0.67), stain);
 page = mix(page, edge_pigment, ruling * 0.68);
 page = mix(page, ink, wet_edge * 0.92);
 if (crossing_lit) {
  float gold_line = 1.0 - smoothstep(0.0010, 0.0048, abs(edge - 0.022 - bristles * 0.20));
  page = mix(page, vec3(0.99, 0.80, 0.47), gold_line * 0.88 * sweep);
 }
 page = mix(page, ink, smoothstep(0.84, 1.0, progress));
 return vec4(page, opacity);
}

void fragment() {
 float fibers = paper_grain(floor(UV * vec2(720.0, 540.0)));
 if (illustrated) {
  COLOR = turn_illustration(UV, SCREEN_PIXEL_SIZE, fibers);
 } else {
  COLOR = combat_wipe(UV, fibers);
 }
}
