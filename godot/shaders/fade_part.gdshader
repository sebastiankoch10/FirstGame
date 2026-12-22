// Crowns of trees and overhangs (the roles krone and ueberhang of a world's placement) thin out round the heroine, so
// she is never hidden under them (w3_fade_point and sh_w3_world of the GameMaker version: a clearing of 0.46 half
// heights of the picture round her middle, strength 0.92, dithered). The clearing is measured in the picture of the
// game's camera (clear_vp) in every pass, so the shadow of what thins out goes with it.
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float cut = 0.0;           // alpha test of leaves; 0: an opaque material
uniform vec4 glow_col : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform sampler2D glow_tex : hint_default_black, filter_linear_mipmap, repeat_enable;
global uniform vec4 hero_clear;    // x, y: her middle in the picture (-1..1), z: radius in half heights, w: strength
global uniform mat4 clear_vp;      // projection and view of the game's camera
global uniform float clear_aspect; // width / height of the picture
varying vec4 clip;

float bayer2(vec2 a) {
	a = floor(a);
	return fract(dot(a, vec2(0.5, a.y * 0.75)));
}

float bayer4(vec2 a) {
	return bayer2(0.5 * a) * 0.25 + bayer2(a);
}

void vertex() {
	clip = clear_vp * (MODEL_MATRIX * vec4(VERTEX, 1.0));
}

void fragment() {
	vec4 t = texture(albedo_tex, UV);
	if (cut > 0.0 && t.a < cut) {
		discard;
	}
	if (hero_clear.w > 0.0 && clip.w > 0.0) {
		vec2 d = (clip.xy / clip.w - hero_clear.xy) * vec2(clear_aspect, 1.0);
		float k = (1.0 - smoothstep(0.45 * hero_clear.z, hero_clear.z, length(d))) * hero_clear.w;
		if (bayer4(FRAGCOORD.xy) < k) {
			discard;
		}
	}
	ALBEDO = t.rgb;
	ROUGHNESS = 0.82;
	SPECULAR = 0.35;
	EMISSION = texture(glow_tex, UV).rgb * glow_col.rgb;
}
