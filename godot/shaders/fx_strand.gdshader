// Strands: thin lit bands (threads, chains, the rays of a beam), one instance per piece. COLOR.rgb its colour (may be
// brighter than white), COLOR.a its strength; CUSTOM.r how much of it is soft halo (0..1).
// A piece in the world (CUSTOM.g 0): the first axis of the instance is the piece itself (from its middle, both ends),
// the length of the second its thickness in metres; it turns about its own axis toward the camera, so a strand reads
// as one unbroken line from any side.
// A piece that rises like a figure (CUSTOM.g 1): from CUSTOM.b to CUSTOM.a art pixels straight up the screen above the
// foot at the origin of the instance, placed as figure.gdshaderinc places the figures, so a thread meets a painted
// thing hanging on it; the length of the second axis is then its thickness in art pixels.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, skip_vertex_transform;
uniform float pull = 0.3;          // drawn a little toward the camera, like the lights (fx_orb)
uniform float px_scale = 2.0;      // as the figures: screen pixels per art pixel at 1080 lines
uniform float fig_pull = 0.5;      // as the figures: metres toward the camera
#include "res://shaders/hero_front.gdshaderinc"
varying vec4 v_col;
varying float v_halo;
void vertex() {
	float t = length(MODEL_MATRIX[1].xyz);
	vec3 c = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	if (INSTANCE_CUSTOM.g > 0.5) {
		c *= 1.0 - fig_pull / max(fig_pull + 0.01, length(c));
		float px_world = -c.z * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);
		float k = px_scale * (VIEWPORT_SIZE.y / 1080.0) * px_world;
		float up = mix(INSTANCE_CUSTOM.b, INSTANCE_CUSTOM.a, VERTEX.x + 0.5);
		VERTEX = c + vec3(VERTEX.y * t * k, up * k, 0.0);
	} else {
		vec3 ax = (MODELVIEW_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz;
		vec3 side = cross(ax, normalize(c));
		float sl = length(side);
		side = sl > 1e-5 ? side / sl * t : vec3(0.0, t, 0.0);
		vec3 v = c + ax * VERTEX.x + side * VERTEX.y;
		v *= 1.0 - pull / max(pull + 0.01, length(v));
		VERTEX = v;
	}
	NORMAL = vec3(0.0, 0.0, 1.0);
	v_col = COLOR;
	v_halo = INSTANCE_CUSTOM.r;
}
void fragment() {
	// a ray along the floor she stands on runs behind her legs; one that passes clearly in front of her stays there
	DEPTH = -VERTEX.z > hero_front.z - 0.4 ? depth_round_hero(FRAGCOORD.z, VERTEX.z, SCREEN_UV, PROJECTION_MATRIX) : FRAGCOORD.z;
	float d = abs(UV.y * 2.0 - 1.0);
	float core = smoothstep(0.5, 0.1, d) * (1.0 - v_halo);
	float halo = pow(max(0.0, 1.0 - d), 2.0) * mix(0.35, 1.0, v_halo);
	float cover = clamp(core + halo, 0.0, 1.0);
	ALBEDO = v_col.rgb * mix(0.6, 0.95, core);
	ALPHA = cover * v_col.a;
}
