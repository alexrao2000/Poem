shader_type spatial;
render_mode diffuse_burley, cull_disabled;

uniform int finish = 0;
uniform float surface_roughness = 0.9;
uniform float surface_metallic = 0.0;
#include "res://assets/shaders/company-surface.gdshaderinc"

void fragment() {
	vec3 grain = company_surface(UV, finish);
	ALBEDO = COLOR.rgb * grain.x;
	ROUGHNESS = clamp(surface_roughness + (grain.x - 1.0) * 0.28, 0.0, 1.0);
	METALLIC = surface_metallic;
	SPECULAR = mix(0.36, 0.53, surface_metallic);
	NORMAL_MAP = vec3(vec2(0.5) + grain.yz, 1.0);
	NORMAL_MAP_DEPTH = 0.84;
}
