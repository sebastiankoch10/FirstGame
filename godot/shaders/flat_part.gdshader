// A picture that lies flat on uneven ground (moss, leaves, puddles, cracks; StageBuilder on a map with heights): each
// corner takes the height of the ground under it.
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/relief.gdshaderinc"

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);

void vertex() {
	// the pieces keep the axes of Blender: their own z is up in the world
	vec3 up = normalize((inverse(MODEL_MATRIX) * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	VERTEX += up * relief_drape(MODEL_MATRIX, VERTEX) / max(length((MODEL_MATRIX * vec4(up, 0.0)).xyz), 0.001);
	POSITION = relief_nearer(PROJECTION_MATRIX, MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
}

void fragment() {
	vec4 t = texture(albedo_tex, UV) * tint;
	ALBEDO = t.rgb;
	ROUGHNESS = 0.82;
	SPECULAR = 0.35;
	ALPHA = t.a;
}
