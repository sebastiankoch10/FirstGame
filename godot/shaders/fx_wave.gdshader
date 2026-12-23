// A wave of an element that rolls over the ground (K83: a body that tips over, not a line). One strip mesh for every
// wave: VERTEX.x = 0..1 along the arc, VERTEX.z = 0..1 across the wave from its back (on the ground) over the crest
// to the lip that falls over in front. The shader bends it onto the arc of radius `arc.x` around the node.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_opaque, cull_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear, repeat_enable;
instance uniform vec4 arc = vec4(3.0, 0.0, 1.0, 1.0);     // radius (m), middle angle (rad), half span (rad), strength
instance uniform vec4 form = vec4(0.6, 0.8, 0.0, 1.0);    // height (m), depth (m), seed, how fast it rolls
instance uniform vec4 deep : source_color = vec4(0.1, 0.2, 0.4, 1.0);
instance uniform vec4 body : source_color = vec4(0.3, 0.6, 0.9, 1.0);
instance uniform vec4 lite : source_color = vec4(0.8, 0.9, 1.0, 1.0);

#include "res://shaders/hero_front.gdshaderinc"

varying float v_u;
varying float v_c;

void vertex() {
	float u = VERTEX.x;
	float c = VERTEX.z;                      // 0 back .. 1 lip
	float a = arc.y + (u - 0.5) * 2.0 * arc.z;
	float ends = sin(u * 3.14159);           // the wave thins out to both ends
	float swell = 0.75 + 0.25 * sin(u * 23.0 + form.z + TIME * 5.0 * form.w);
	// profile: rises to the crest at c = 0.68, then curls over and falls
	float rise = c < 0.68 ? pow(c / 0.68, 1.7) : 1.0 - pow((c - 0.68) / 0.32, 2.0) * 0.55;
	float ahead = (c - 0.68) * form.y + (c > 0.68 ? (c - 0.68) * form.y * 0.6 : 0.0);
	float r = arc.x + ahead * (0.4 + 0.6 * ends);
	float roll = (sin(u * 11.0 - TIME * 7.0 * form.w + form.z) * 0.12 + sin(u * 29.0 + TIME * 4.0 * form.w) * 0.06) * c;
	r += sin(u * 17.0 - TIME * 5.0 * form.w + form.z) * 0.12 * c;
	VERTEX = vec3(cos(a) * r, max(0.02, form.x * rise * ends * swell + roll) * arc.w, -sin(a) * r);
	v_u = u;
	v_c = c;
}

void fragment() {
	DEPTH = depth_round_hero(FRAGCOORD.z, VERTEX.z, SCREEN_UV, PROJECTION_MATRIX);
	float n = texture(noise_tex, vec2(v_u * 4.0 + TIME * 0.35, v_c * 1.3 - TIME * 0.9)).r;
	float foam = smoothstep(0.62, 0.9, v_c + (n - 0.5) * 0.55);
	vec3 col = mix(deep.rgb, body.rgb, smoothstep(0.0, 0.7, v_c + (n - 0.5) * 0.3));
	col = mix(col, lite.rgb, foam);
	float a = arc.w * smoothstep(0.0, 0.35, v_c) * (0.55 + 0.45 * foam);
	// the lip breaks into drops
	if (v_c > 0.86 && n < (v_c - 0.86) * 5.0) {
		discard;
	}
	ALBEDO = col;
	ALPHA = clamp(a, 0.0, 1.0);
}
