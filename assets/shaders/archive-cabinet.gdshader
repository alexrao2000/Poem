shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 finish : source_color;
uniform float surface_roughness = 0.95;
uniform sampler2D visible_tiles : filter_nearest, repeat_disable;
varying vec2 ground;

void vertex() {
 ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
 ivec2 tile = ivec2(floor(ground + vec2(0.5)));
 ivec2 extent = textureSize(visible_tiles, 0);
 float lit = 1.0;
 if (all(greaterThanEqual(tile, ivec2(0))) && all(lessThan(tile, extent))) {
  lit = texelFetch(visible_tiles, tile, 0).r;
 }
 ALBEDO = finish.rgb * mix(vec3(0.30, 0.37, 0.48), vec3(1.0), lit);
 ROUGHNESS = surface_roughness;
}
