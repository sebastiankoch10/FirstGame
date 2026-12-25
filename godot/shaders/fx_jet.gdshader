// Fire that streams in a direction (FxCraft.jet: the comet of a fireball, a breath, a whip): the moving flame of
// FxMatter laid along the instance's x axis (its length) and turned to the camera about it; its foot is the head.
// COLOR.rgb: its fire (linear), a: strength. INSTANCE_CUSTOM: x own number, y pictures a second it runs through.
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "res://shaders/matter.gdshaderinc"
#include "res://shaders/hero_front.gdshaderinc"
varying flat vec4 v_col;
varying flat vec4 v_own;

void vertex() {
	vec3 p = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz;
	vec3 d = mat3(VIEW_MATRIX) * MODEL_MATRIX[0].xyz;
	vec2 across = length(d.xy) > 0.001 ? normalize(vec2(-d.y, d.x)) : vec2(1.0, 0.0);
	vec3 v = p + d * VERTEX.x + vec3(across * VERTEX.z * length(MODEL_MATRIX[1].xyz), 0.0);
	v *= 1.0 - 0.45 / max(0.46, length(v));
	VERTEX = v;
	NORMAL = vec3(0.0, 0.0, 1.0);
	v_col = COLOR;
	v_own = INSTANCE_CUSTOM;
}

void fragment() {
	DEPTH = depth_round_hero(FRAGCOORD.z, VERTEX.z, SCREEN_UV, PROJECTION_MATRIX);
	vec2 uv = vec2(fract(v_own.x * 7.0) < 0.5 ? UV.y : 1.0 - UV.y, 1.0 - UV.x);
	vec4 m = matter(uv, TIME * v_own.y + v_own.x, true);
	vec3 c = matter_fire(m.b, v_col.rgb) * m.b * v_col.a;
	ALBEDO = c * 1.15;
	ALPHA = m.a * 0.5 * v_col.a * (1.0 - UV.x);
}
