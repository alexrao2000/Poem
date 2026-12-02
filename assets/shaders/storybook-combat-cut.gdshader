shader_type canvas_item;
render_mode unshaded;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec2 focus = vec2(0.5);
uniform float subject_width = 0.24;
uniform bool illustrated = false;
uniform sampler2D frontispiece : source_color, filter_linear;

float paper_grain(vec2 cell) {
 vec2 point = fract(cell * vec2(0.1031, 0.11369));
 point += dot(point, point.yx + 19.19);
 return fract((point.x + point.y) * point.x);
}

void fragment() {
 vec2 uv = UV;
 float sweep = smoothstep(0.01, 0.58, progress);
 float close = smoothstep(0.59, 0.98, progress);
 float across = uv.y - focus.y;
 float crease = focus.x + (across * 0.065 + across * across * 0.055) * sweep;
 float half_open = mix(mix(1.08, subject_width, sweep), -0.027, close);
 float fibers = paper_grain(floor(uv * vec2(720.0, 540.0)));
 float ragged = (sin(uv.y * 192.0) + (fibers - 0.5) * 1.5) * 0.0024 * sweep;
 float edge = abs(uv.x - crease) - half_open + ragged;
 float opacity = smoothstep(-0.006, 0.008, edge);
 vec3 paper = vec3(0.84, 0.73, 0.56) + (fibers - 0.5) * 0.08;
 paper += 0.020 * sin(uv.x * 34.0 - sin(uv.y * 5.0));
 vec3 ink = vec3(0.14, 0.16, 0.24);
 float wet_edge = 1.0 - smoothstep(0.007, 0.038, edge + sin(uv.y * 65.0) * 0.002);
 float ruling = 1.0 - smoothstep(0.0012, 0.0030, abs(edge - 0.054));
 vec3 page = mix(paper, vec3(0.66, 0.43, 0.24), ruling * 0.68);
 page = mix(page, ink, wet_edge * 0.92);
 page = mix(page, ink, smoothstep(0.84, 1.0, progress));
 if (illustrated) {
  vec2 art_size = vec2(textureSize(frontispiece, 0));
  float aspect = art_size.x * SCREEN_PIXEL_SIZE.x / (art_size.y * SCREEN_PIXEL_SIZE.y);
  vec2 crop = vec2(min(1.0, 1.0 / aspect), min(1.0, aspect));
  vec2 art_uv = (uv - 0.5) * crop + 0.5;
  vec3 art = texture(frontispiece, art_uv).rgb;
  float engraving = smoothstep(0.58, 0.99, progress);
  page = mix(page, art, mix(0.37, 1.0, engraving) * (1.0 - wet_edge * (1.0 - engraving) * 0.92));
 }
 COLOR = vec4(page, opacity);
}
