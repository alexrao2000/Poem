// Fade fibres before they become smaller than a screen pixel.
float joined_grain(vec2 phase) {
	vec2 footprint = fwidth(phase);
	return 1.0 - smoothstep(0.35, 0.85, max(footprint.x, footprint.y));
}

// X is the pigment multiplier. Y/Z are the tangent-space normal offsets.
// The existing UVs keep the grain attached to each animated garment.
vec3 company_surface(vec2 uv, int kind) {
	if (kind == 0) {
		vec2 yarn = uv * vec2(47.0, 56.0);
		float detail = joined_grain(yarn);
		vec2 phase = yarn * TAU;
		float alternate = cos(phase.x) * cos(phase.y);
		float twill = sin(phase.y * 0.52 + phase.x * 0.36);
		float heather = sin(uv.x * 49.7 + cos(uv.y * 41.0) * 0.64)
			* sin(uv.y * 33.0 - uv.x * 11.0);
		return vec3(1.0 + 0.055 * heather + detail * (0.085 * alternate + 0.045 * twill),
			vec2(sin(phase.x) * cos(phase.y), cos(phase.x) * sin(phase.y)) * detail * 0.095);
	}
	if (kind == 1) {
		vec2 hide = uv * vec2(29.0, 37.0);
		float detail = joined_grain(hide);
		vec2 phase = hide * TAU;
		float knot = sin(phase.x + sin(phase.y * 0.31)) * cos(phase.y - sin(phase.x * 0.42));
		float crease = cos(uv.y * 68.0 + sin(uv.x * 24.0) * 1.55);
		return vec3(1.0 + 0.105 * crease + knot * detail * 0.075,
			vec2(knot * detail, crease) * 0.084);
	}
	if (kind == 3) {
		float bend = uv.x + 0.031 * sin(uv.y * 7.2 + uv.x * 4.1);
		vec2 fibres = vec2(bend * 37.0, uv.y * 7.0);
		float detail = joined_grain(fibres);
		float strand = sin(fibres.x * TAU + sin(fibres.y * 0.62) * 0.52);
		float fine_strand = cos(fibres.x * TAU * 1.56 + 0.23);
		float sheen = pow(max(0.0, sin(uv.y * 8.3 + bend * 3.2)), 2.0);
		float bundles = cos(bend * 55.0 + sin(uv.y * 8.1) * 0.85);
		float pigment = 0.98 + sheen * 0.16 + bundles * 0.064;
		pigment += detail * (strand * 0.068 + fine_strand * 0.035);
		return vec3(pigment, detail * strand * 0.061, bundles * 0.025);
	}
	vec2 steel = uv * vec2(39.0, 84.0);
	float detail = joined_grain(steel);
	vec2 phase = steel * TAU;
	float brush = sin(phase.y + sin(phase.x * 0.19));
	float patch = cos(uv.x * 33.0 + uv.y * 17.0) * sin(uv.y * 39.0);
	return vec3(1.0 + 0.112 * patch + 0.063 * brush * detail,
		vec2(patch * 0.058, brush * detail * 0.08));
}
