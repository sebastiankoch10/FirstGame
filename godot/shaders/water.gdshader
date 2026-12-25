// Ankle-deep water of the court: dark and clear. It shows itself through light: a fine net of light on the stone
// under it (brighter wherever a fire or an effect shines), glints on its surface, and rings that an impact or a
// step sends through both (no drawn ring). Where a world has a water map (the brook of the forest, the basin of the
// temple) it lies only where that map is white, with a soft bank.
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/mirror.gdshaderinc"

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float mirror = 0.0;        // how strongly it mirrors what stands in it and round it (AirView: only on "Hoch")
uniform vec4 tint : source_color = vec4(0.03, 0.09, 0.13, 1.0);
uniform float clarity = 0.4;
uniform float net = 0.2;           // strength of the net of light
uniform vec4 ripples[12];          // x, z (world), start time, strength
uniform float now = 0.0;
uniform sampler2D mask_tex : hint_default_white, filter_linear, repeat_disable;
uniform float use_mask = 0.0;
uniform float half_m = 42.6667;    // the mask covers the square of the world, this far from its middle
varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz;
	vec2 n1 = texture(noise_tex, p * 0.11 + vec2(TIME * 0.012, TIME * 0.008)).rg - 0.5;
	vec2 n2 = texture(noise_tex, p * 0.27 - vec2(TIME * 0.017, -TIME * 0.011)).gb - 0.5;
	vec2 slope = n1 * 0.16 + n2 * 0.1;
	float lift = 0.0;
	for (int i = 0; i < 12; i++) {
		vec4 r = ripples[i];
		float age = now - r.z;
		if (r.w <= 0.0 || age < 0.0 || age > 2.2) {
			continue;
		}
		vec2 d = p - r.xy;
		float dist = length(d);
		float front = age * 3.0;                       // metres per second
		float w = (dist - front) * 5.0;
		// a soft swell, broken up along its front so it never reads as a drawn ring
		vec2 dn = normalize(d + 0.0001);
		float b1 = texture(noise_tex, r.xy * 0.13 + dn * 0.21).b;
		float b2 = texture(noise_tex, r.xy * 0.31 - dn * 0.57).r;
		float broken = 0.15 + 1.6 * smoothstep(0.32, 0.68, b1) * (0.45 + b2);
		float env = exp(-w * w * 0.22) * exp(-age * 2.0) * r.w * broken / (1.0 + dist * 0.6);
		slope += normalize(d + 0.0001) * sin(w * 1.7) * env * 0.5;
		lift += cos(w * 1.7) * env;
	}
	// the net of light on the stone: thin bright lines where two drifting fields meet; a ring bends it
	vec2 q = p + slope * 0.6;
	float c1 = texture(noise_tex, q * 0.23 + vec2(TIME * 0.021, TIME * 0.014)).r;
	float c2 = texture(noise_tex, q * 0.23 + vec2(0.37, 0.61) - vec2(TIME * 0.017, -TIME * 0.012)).g;
	float caust = pow(clamp(1.0 - abs(c1 - c2) * 5.5, 0.0, 1.0), 2.0);
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(-slope.x, 1.0, -slope.y)), 0.0)).xyz);
	ALBEDO = tint.rgb + vec3(0.55, 0.75, 0.8) * caust * net * (1.0 + clamp(lift, -0.6, 1.5));
	ROUGHNESS = 0.14;
	METALLIC = 0.0;
	SPECULAR = 0.8;
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	float bank = 1.0;
	if (use_mask > 0.5) {
		vec2 muv = vec2((p.x + half_m) / (2.0 * half_m), (half_m + p.y) / (2.0 * half_m));
		bank = smoothstep(0.3, 0.7, texture(mask_tex, muv).r);
		if (bank <= 0.001) {
			discard;
		}
	}
	ALPHA = clamp(clarity + fres * 0.4 + caust * net * 0.35, 0.0, 1.0);
	if (mirror > 0.0) {
		vec4 m = mirror_at(VERTEX, NORMAL, PROJECTION_MATRIX, INV_PROJECTION_MATRIX);
		float k = m.a * mirror;
		ALBEDO *= 1.0 - k;
		EMISSION = m.rgb * k / max(mix(ALPHA, 1.0, k * 0.7), 0.05);      // it adds to the water and does not hide its floor
		ALPHA = mix(ALPHA, 1.0, k * 0.7);
	}
	ALPHA *= bank;
}
