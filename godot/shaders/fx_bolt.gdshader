// A stroke of lightning between two points: a thin white-hot line in a soft halo of its colour. It is jagged and
// thrown anew many times a second while it lives, so it crackles instead of standing still. One strip per stroke.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform float pull = 0.6;
instance uniform vec3 from_p = vec3(0.0);
instance uniform vec3 to_p = vec3(1.0, 0.0, 0.0);
instance uniform vec4 tint = vec4(1.0);                       // rgb: colour of the halo (brighter than white allowed), a: strength
instance uniform vec4 shape = vec4(0.1, 0.25, 0.0, 22.0);     // width and jag in metres, seed, throws per second
instance uniform float hot = 1.0;                             // strength of the white-hot core (0: only the halo)

#include "res://shaders/hero_front.gdshaderinc"

float hash11(float p) {
	return fract(sin(p * 127.1 + 311.7) * 43758.5453);
}

void vertex() {
	float u = VERTEX.x;                // 0..1 along the stroke
	float side = VERTEX.z - 0.5;       // across it
	vec3 a = (VIEW_MATRIX * vec4(from_p, 1.0)).xyz;
	vec3 b = (VIEW_MATRIX * vec4(to_p, 1.0)).xyz;
	a *= 1.0 - pull / max(pull + 0.01, length(a));
	b *= 1.0 - pull / max(pull + 0.01, length(b));
	vec3 p = mix(a, b, u);
	vec2 d = b.xy - a.xy;
	vec2 perp = length(d) > 0.0001 ? normalize(vec2(-d.y, d.x)) : vec2(1.0, 0.0);
	float tick = floor(TIME * shape.w);
	float col = floor(u * 16.0 + 0.5);
	float j = (hash11(col * 3.7 + shape.z * 17.3 + tick * 5.1) - 0.5) * 2.0;
	float env = sin(u * 3.14159);      // both ends stay where they are
	p.xy += perp * (j * shape.y * env + side * shape.x);
	VERTEX = p;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	DEPTH = depth_round_hero(FRAGCOORD.z, VERTEX.z, SCREEN_UV, PROJECTION_MATRIX);
	float dd = abs(UV.y - 0.5) * 2.0;
	float core = smoothstep(0.3, 0.05, dd);
	float halo = pow(max(0.0, 1.0 - dd), 2.5);
	ALBEDO = tint.rgb * halo * 0.6 + mix(vec3(1.0), tint.rgb, 0.55) * core * 1.5 * hot;
	ALPHA = clamp(core * hot + halo * 0.6, 0.0, 1.0) * tint.a;
}
