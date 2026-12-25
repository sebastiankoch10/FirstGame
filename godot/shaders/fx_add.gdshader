// Light that adds to the picture: sparks, embers, flames. For particles (COLOR is the colour of the particle).
// Drawn a little toward the camera, like the figures, so an effect at a figure's feet shows in front of it.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float intensity = 4.0;
uniform bool turn = false;         // the image runs along x, the particle along y
uniform float pull = 0.6;
#include "res://shaders/hero_front.gdshaderinc"

void vertex() {
	VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX *= 1.0 - pull / max(pull + 0.01, length(VERTEX));
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	DEPTH = depth_round_hero(FRAGCOORD.z, VERTEX.z, SCREEN_UV, PROJECTION_MATRIX);
	vec4 t = texture(tex, turn ? UV.yx : UV);
	ALBEDO = COLOR.rgb * t.rgb * intensity * 0.55;
	ALPHA = t.a * COLOR.a;
}
