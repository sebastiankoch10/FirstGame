// A point of light facing the camera: the hot core of an impact, the head of a shot. Brighter than white, so the
// picture blooms around it; almost no area of its own.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float pull = 0.65;
instance uniform vec4 tint = vec4(1.0);
#include "res://shaders/hero_front.gdshaderinc"

void vertex() {
	vec3 centre = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz;
	centre *= 1.0 - pull / max(pull + 0.01, length(centre));
	VERTEX = centre + vec3(VERTEX.x * length(MODEL_MATRIX[0].xyz), VERTEX.y * length(MODEL_MATRIX[1].xyz), 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	DEPTH = depth_round_hero(FRAGCOORD.z, VERTEX.z, SCREEN_UV, PROJECTION_MATRIX);
	vec4 t = texture(tex, UV);
	ALBEDO = tint.rgb * t.rgb * 0.6;
	ALPHA = t.a * tint.a * 0.5;
}
