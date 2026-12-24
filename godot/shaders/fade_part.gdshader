// Crowns of trees and overhangs (the roles krone and ueberhang of a world's placement) thin out round the heroine
// (clear_round_her.gdshaderinc).
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/clear_round_her.gdshaderinc"

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float cut = 0.0;           // alpha test of leaves; 0: an opaque material
uniform vec4 glow_col : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform sampler2D glow_tex : hint_default_black, filter_linear_mipmap, repeat_enable;
varying vec4 clip;

void vertex() {
	clip = clear_vp * (MODEL_MATRIX * vec4(VERTEX, 1.0));
}

void fragment() {
	vec4 t = texture(albedo_tex, UV);
	if (cut > 0.0 && t.a < cut) {
		discard;
	}
	if (thins_out(clip, FRAGCOORD.xy)) {
		discard;
	}
	ALBEDO = t.rgb;
	ROUGHNESS = 0.82;
	SPECULAR = 0.35;
	EMISSION = texture(glow_tex, UV).rgb * glow_col.rgb;
}
