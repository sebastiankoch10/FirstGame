// A soft puff that faces the camera (smoke, cloud, flame of an ability): not additive, so it has a body and no glare.
// Like StandardMaterial3D unshaded, alpha, billboard with kept scale; a shader of its own so that it can give way to
// the heroine (hero_front.gdshaderinc).
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, skip_vertex_transform;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 albedo : source_color = vec4(1.0);

#include "res://shaders/hero_front.gdshaderinc"

void vertex() {
	vec3 centre = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz;
	VERTEX = centre + vec3(VERTEX.x * length(MODEL_MATRIX[0].xyz), VERTEX.y * length(MODEL_MATRIX[1].xyz), 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	DEPTH = depth_round_hero(FRAGCOORD.z, VERTEX.z, SCREEN_UV, PROJECTION_MATRIX);
	vec4 t = texture(tex, UV);
	ALBEDO = albedo.rgb * t.rgb;
	ALPHA = albedo.a * t.a;
}
