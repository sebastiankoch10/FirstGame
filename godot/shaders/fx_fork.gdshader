// Strands of lightning (FxCraft.strand): every strand follows one of 64 broken paths laid down in `paths`, the same
// table the game reads, so its branches grow out of the very corners of the strand they belong to.
// Instance matrix: origin = start, column 0 = the way to its end, column 1 = width (m), how far it breaks out (m), row of
// the path, column 2 = how much it thins out, how white its heart is. COLOR: its colour, a: strength.
// INSTANCE_CUSTOM: born, life, own number, seconds it takes to reach its end.
// A row from 64 on is no lightning but a wisp (FxCraft.wisp): a soft thread of shadow or light that sways and never breaks.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform float now = 0.0;
uniform sampler2D paths : filter_nearest, repeat_disable;
#include "res://shaders/hero_front.gdshaderinc"
varying flat vec4 v_col;
varying flat vec4 v_own;
varying vec2 v_uv;
varying flat float v_wisp;
varying flat float v_white;        // near white for a tenth of a second at most (user 25.12.2026), then it is blue

vec3 at(int i, vec3 p0, vec3 d, vec3 n1, vec3 n2, float jag, int row) {
	i = clamp(i, 0, 31);
	vec2 o;
	if (row >= 64) {
		float f = float(i) / 31.0;
		float w = float(row) * 1.73;
		o = vec2(sin(f * 7.0 + now * 3.1 + w) + 0.5 * sin(f * 13.0 - now * 4.3 + w * 2.0), cos(f * 6.0 - now * 2.7 + w) + 0.5 * sin(f * 11.0 + now * 3.7 + w)) * 0.6 * sin(f * 3.14159);
	} else {
		o = texelFetch(paths, ivec2(i, row), 0).rg;
	}
	return p0 + d * (float(i) / 31.0) + (n1 * o.x + n2 * o.y) * jag;
}

void vertex() {
	vec3 p0 = MODEL_MATRIX[3].xyz;
	vec3 d = MODEL_MATRIX[0].xyz;
	vec3 m = MODEL_MATRIX[1].xyz;
	vec2 t = MODEL_MATRIX[2].xy;
	float age = now - INSTANCE_CUSTOM.x;
	float life = INSTANCE_CUSTOM.y;
	int i = int(VERTEX.x * 31.0 + 0.5);
	int row = int(m.z + 0.5);
	vec3 n1 = normalize(cross(d, abs(d.y) > 0.9 * length(d) ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0)));
	vec3 n2 = normalize(cross(n1, d));
	vec3 p = (VIEW_MATRIX * vec4(at(i, p0, d, n1, n2, m.y, row), 1.0)).xyz;
	vec2 q = (mat3(VIEW_MATRIX) * (at(i + 1, p0, d, n1, n2, m.y, row) - at(i - 1, p0, d, n1, n2, m.y, row))).xy;
	q = length(q) > 0.0001 ? normalize(q) : vec2(1.0, 0.0);
	p *= 1.0 - 1.5 / max(1.51, length(p));           // drawn over the bodies it strikes, at the same place of the picture
	float nearer = 1.0 - 1.5 / max(1.51, length(p) + 1.5);
	p.xy += vec2(-q.y, q.x) * VERTEX.z * m.x * nearer * (1.0 - t.x * VERTEX.x);
	VERTEX = (age < 0.0 || age >= life) ? vec3(0.0) : p;
	NORMAL = vec3(0.0, 0.0, 1.0);
	v_uv = UV;
	v_col = COLOR;
	v_wisp = row >= 64 ? 1.0 : 0.0;
	v_white = exp(-max(age, 0.0) * 22.0) * clamp(t.y, 0.0, 1.0);
	v_own = vec4(age / life, t.y, INSTANCE_CUSTOM.w > 0.0 ? age / INSTANCE_CUSTOM.w : 2.0, INSTANCE_CUSTOM.z);
}

void fragment() {
	DEPTH = depth_round_hero(FRAGCOORD.z, VERTEX.z, SCREEN_UV, PROJECTION_MATRIX);
	if (v_uv.x > v_own.z) {
		discard;
	}
	float side = abs(v_uv.y - 0.5) * 2.0;
	float k = pow(1.0 - v_own.x, 1.3) * (0.78 + 0.22 * sin(v_own.x * 26.0 + v_own.w * 50.0));
	if (v_wisp > 0.5) {
		k = pow(sin(clamp(v_own.x, 0.0, 1.0) * 3.14159), 0.7) * smoothstep(0.0, 0.10, v_uv.x) * smoothstep(1.0, 0.85, v_uv.x);
	}
	float heart = smoothstep(0.26, 0.06, side) * mix(0.55, 1.0, v_white);
	float halo = pow(max(0.0, 1.0 - side), 3.0);
	vec3 white = mix(v_col.rgb, vec3(1.0), 0.22 + 0.6 * v_white) * (0.85 + 1.3 * v_white);
	ALBEDO = (white * heart + v_col.rgb * v_col.rgb * halo * 0.95) * v_col.a * k;
}
