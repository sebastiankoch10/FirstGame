// A solid body of an ability (K83: told apart by its shape, not by a light). Flat faces lit from above, a thin rim in
// the light tone of the element, nothing burns out. The vertex colour says which tone a face takes: r 0 = deep,
// 0.5 = body, 1 = light of the element; g = how much it shines by itself (embers, eyes).
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
instance uniform vec4 deep = vec4(0.1, 0.1, 0.12, 1.0);
instance uniform vec4 body = vec4(0.45, 0.45, 0.5, 1.0);
instance uniform vec4 lite = vec4(0.8, 0.82, 0.85, 1.0);
instance uniform float gone = 0.0;                  // 0 whole .. 1 crumbled away

#include "res://shaders/hero_front.gdshaderinc"

float hash31(vec3 p) {
	return fract(sin(dot(floor(p * 38.0), vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

varying vec3 v_local;
void vertex() {
	v_local = VERTEX;
}

void fragment() {
	DEPTH = depth_round_hero(FRAGCOORD.z, VERTEX.z, SCREEN_UV, PROJECTION_MATRIX);
	if (gone > 0.0 && hash31(v_local) < gone) {
		discard;
	}
	vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));      // flat faces whatever the mesh says
	if (dot(n, VIEW) < 0.0) {
		n = -n;
	}
	float d = clamp(dot(n, normalize(vec3(-0.45, 0.72, 0.52))), 0.0, 1.0);
	float rim = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 2.5);
	float t = COLOR.r;
	vec3 base = t < 0.5 ? mix(deep.rgb, body.rgb, t * 2.0) : mix(body.rgb, lite.rgb, (t - 0.5) * 2.0);
	ALBEDO = base * (0.42 + 0.72 * d) + lite.rgb * rim * 0.28 + base * COLOR.g * 0.9;
}
