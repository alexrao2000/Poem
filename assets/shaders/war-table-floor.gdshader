shader_type spatial;
render_mode cull_back;

uniform vec2 table_center;
uniform sampler2D timber_atlas : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 oak_light : source_color = vec4(0.29, 0.204, 0.166, 1.0);
uniform vec4 oak_dark : source_color = vec4(0.184, 0.126, 0.113, 1.0);
varying vec2 world_floor;

float plank_seed(vec2 tile) {
 return fract(sin(dot(tile, vec2(89.7, 143.3))) * 3821.47);
}

void vertex() {
 world_floor = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
 vec2 course = world_floor / vec2(6.4, 0.91);
 course.x += plank_seed(vec2(floor(course.y), 11.0));
 vec2 board = floor(course);
 vec2 grain = fract(course);
 vec2 edge = min(grain, 1.0 - grain);
 vec2 pixel = min(fwidth(course), vec2(0.028, 0.085));
 float seam = smoothstep(0.005, 0.016 + pixel.x, edge.x)
            * smoothstep(0.012, 0.036 + pixel.y, edge.y);
 float tone = plank_seed(board);
 float ribbon = sin(grain.y * 52.0 + sin(grain.x * 13.0 + tone * 8.0) * 1.8);
 ribbon *= 1.0 - smoothstep(0.015, 0.045, pixel.y);
 vec3 oak = mix(oak_dark.rgb, oak_light.rgb, 0.22 + tone * 0.57 + ribbon * 0.046);
 vec2 grain_scale = world_floor * vec2(0.211, 0.327);
 vec2 sample_uv = vec2(0.022, 0.522) + abs(fract(grain_scale) * 2.0 - 1.0) * 0.456;
 vec3 painted_grain = textureGrad(timber_atlas, sample_uv, dFdx(grain_scale) * 0.912, dFdy(grain_scale) * 0.912).rgb;
 oak = mix(oak, painted_grain * vec3(0.24, 0.184, 0.152), 0.23);
 float pool = exp(-dot((world_floor - table_center) * 0.042, (world_floor - table_center) * 0.042));
 ALBEDO = mix(oak_dark.rgb * 0.72, oak, 0.59 + 0.41 * seam) * (0.62 + 0.38 * pool);
 ROUGHNESS = 0.87;
}
