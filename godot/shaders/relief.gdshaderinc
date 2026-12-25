// The height of the ground of a generated map (MapRelief, StageBuilder.relief) for what lies flat on it: every corner of
// a flat piece takes the height of the ground under it. The piece itself stands at the height of its middle.
global uniform sampler2D relief_map : filter_linear, repeat_disable;
global uniform float relief_on;

vec2 relief_uv(vec2 xz) {
	return ((xz * 48.0 + vec2(2048.0 + 1152.0)) / 36.0 + 0.5) / 257.0;
}

// How far (metres) the ground at the corner lies over the ground at the middle of its piece.
float relief_drape(mat4 model, vec3 vertex) {
	if (relief_on < 0.5) {
		return 0.0;
	}
	vec2 at = (model * vec4(vertex, 1.0)).xz;
	return textureLod(relief_map, relief_uv(at), 0.0).r - textureLod(relief_map, relief_uv(model[3].xz), 0.0).r;
}

// The clip position of a flat piece on uneven ground: where it stands, but with the depth of a point 12 cm nearer to the
// camera, so the curve of the ground between two corners does not swallow it.
vec4 relief_nearer(mat4 projection, vec4 view_pos) {
	vec4 at = projection * view_pos;
	if (relief_on > 0.5) {
		float d = length(view_pos.xyz);
		vec4 near = projection * vec4(view_pos.xyz * (1.0 - 0.12 / max(d, 1.0)), 1.0);
		at.z = near.z / near.w * at.w;
	}
	return at;
}
