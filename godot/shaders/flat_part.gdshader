// A picture that lies flat on uneven ground (moss, leaves, puddles, cracks; StageBuilder on a map with heights): each
// corner takes the height of the ground under it.
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/relief.gdshaderinc"

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform sampler2D surface_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float rough_from = 0.0;    // 1: how rough it is stands in the blue of the relief

void vertex() {
	// the pieces keep the axes of Blender: their own z is up in the world
	vec3 up = normalize((inverse(MODEL_MATRIX) * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	VERTEX += up * relief_drape(MODEL_MATRIX, VERTEX) / max(length((MODEL_MATRIX * vec4(up, 0.0)).xyz), 0.001);
	POSITION = relief_nearer(PROJECTION_MATRIX, MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
}

void fragment() {
	vec4 t = texture(albedo_tex, UV) * tint;
	ALBEDO = t.rgb;
	vec4 r = texture(surface_tex, UV);
	NORMAL_MAP = vec3(r.rg, 1.0);
	ROUGHNESS = mix(0.82, r.b, rough_from);
	SPECULAR = 0.35;
	ALPHA = t.a;
}
