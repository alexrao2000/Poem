shader_type spatial;
render_mode unshaded, cull_disabled;

uniform vec2 tiles = vec2(32.0, 22.0);
uniform vec4 paper : source_color = vec4(0.91, 0.82, 0.64, 1.0);
uniform vec4 dry_ink : source_color = vec4(0.45, 0.30, 0.20, 1.0);
uniform bool ruled = true;

float speckle(vec2 p) {
 return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
 vec2 page = UV;
 vec2 cell = page * tiles;
 float fibers = speckle(floor(page * vec2(530.0, 760.0))) - 0.5;
 float clouds = sin(page.x * 31.0 + sin(page.y * 8.0)) * sin(page.y * 26.0 + page.x * 10.0);
 float outside = min(min(page.x, 1.0 - page.x), min(page.y, 1.0 - page.y));
 float edge = 1.0 - smoothstep(0.004, 0.055, outside);
 float fold = 1.0 - smoothstep(0.0, 0.042, abs(page.x - 0.5));
 float border = smoothstep(0.008, 0.011, outside) * (1.0 - smoothstep(0.013, 0.018, outside));
 vec2 tick = min(fract(cell), 1.0 - fract(cell));
 float grid = ruled ? 1.0 - smoothstep(0.012, 0.034, min(tick.x, tick.y)) : 0.0;
 vec3 color = paper.rgb + fibers * 0.075 + clouds * 0.020;
 color = mix(color, dry_ink.rgb, edge * 0.27 + fold * 0.18 + border * 0.35 + grid * 0.17);
 ALBEDO = color;
}
