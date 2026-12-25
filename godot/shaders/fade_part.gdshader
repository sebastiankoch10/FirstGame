// Crowns of trees and overhangs (the roles krone and ueberhang of a world's placement) thin out round the heroine
// (clear_round_her.gdshaderinc).
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/clear_round_her.gdshaderinc"
#include "res://shaders/world_answer.gdshaderinc"

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D surface_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float rough_from = 0.0;    // 1: how rough it is stands in the blue of the relief
uniform float cut = 0.0;           // alpha test of leaves; 0: an opaque material
uniform vec4 glow_col : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform sampler2D glow_tex : hint_default_black, filter_linear_mipmap, repeat_enable;
varying vec4 clip;
varying float high;

void vertex() {
	// a crown shakes as the front of an impact passes (WorldAnswer): the higher over the ground, the further
	vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec2 way = push_way(at.xz) * clamp(at.y * 0.16, 0.0, 0.5);
	at.xz += way;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(at, 1.0)).xyz;
	high = at.y;
	clip = clear_vp * vec4(at, 1.0);
}

void fragment() {
	vec4 t = texture(albedo_tex, UV);
	if (cut > 0.0 && t.a < cut) {
		discard;
	}
	if (may_hide(clip, high) && thins_out(clip, FRAGCOORD.xy)) {
		discard;
	}
	ALBEDO = t.rgb;
	vec4 r = texture(surface_tex, UV);
	NORMAL_MAP = vec3(r.rg, 1.0);
	ROUGHNESS = mix(0.82, r.b, rough_from);
	SPECULAR = 0.35;
	EMISSION = texture(glow_tex, UV).rgb * glow_col.rgb;
}
