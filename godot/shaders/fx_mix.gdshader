// Thin matter that covers a little: steam, dust, smoke. Lit by the lights around it through its colour only.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, skip_vertex_transform;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float pull = 0.6;
#include "res://shaders/hero_front.gdshaderinc"

void vertex() {
	VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX *= 1.0 - pull / max(pull + 0.01, length(VERTEX));
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	DEPTH = depth_round_hero(FRAGCOORD.z, VERTEX.z, SCREEN_UV, PROJECTION_MATRIX);
	vec4 t = texture(tex, UV);
	ALBEDO = COLOR.rgb * t.rgb;
	ALPHA = t.a * COLOR.a;
}
