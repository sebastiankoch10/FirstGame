// The clear sea round the islands of the sunken temple (Weltregel WR5, 25.12.2026): one plane over the whole map. How much
// it hides and its colour come from the way the eye goes through it, so the drowned city shows under it; light draws a net
// on the ground of the shallows, lace of foam runs along every shore. An impact and her steps send rings through it; at
// night (world_age.y) they glow. The sky it mirrors follows the share of the run (world_age.x).
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/world_answer.gdshaderinc"

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 shallow : source_color = vec4(0.05, 0.62, 0.62, 1.0);
uniform vec4 deep : source_color = vec4(0.004, 0.17, 0.30, 1.0);
uniform vec4 glow : source_color = vec4(0.16, 0.95, 0.85, 1.0);
uniform float clear_m = 4.6;       // metres after which two thirds of the ground are hidden
uniform vec4 ripples[12];          // x, z (world), start time, strength
uniform float now = 0.0;
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

vec3 sky(float age) {
	vec3 day = vec3(0.34, 0.52, 0.62);
	vec3 dusk = vec3(0.78, 0.38, 0.36);
	vec3 night = vec3(0.05, 0.10, 0.24);
	return age < 0.5 ? mix(day, dusk, smoothstep(0.12, 0.5, age)) : mix(dusk, night, smoothstep(0.5, 0.7, age));
}

void fragment() {
	float z = texture(depth_tex, SCREEN_UV).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
	vec3 bottom = (INV_VIEW_MATRIX * vec4(v.xyz / v.w, 1.0)).xyz;
	float way = max(0.0, distance(bottom, wp));              // metres of water the eye looks through
	float down = max(0.0, wp.y - bottom.y);
	vec2 p = wp.xz;
	vec2 n1 = texture(noise_tex, p * 0.085 + vec2(TIME * 0.010, TIME * 0.006)).rg - 0.5;
	vec2 n2 = texture(noise_tex, p * 0.21 - vec2(TIME * 0.015, -TIME * 0.011)).gb - 0.5;
	vec2 slope = n1 * 0.16 + n2 * 0.10;
	float lift = 0.0;
	for (int i = 0; i < 12; i++) {
		vec4 r = ripples[i];
		float age = now - r.z;
		if (r.w <= 0.0 || age < 0.0 || age > 2.2) {
			continue;
		}
		vec2 d = p - r.xy;
		float dist = length(d);
		float w = (dist - age * 3.0) * 5.0;
		vec2 dn = d / max(dist, 0.001);
		float broken = 0.25 + 1.4 * smoothstep(0.32, 0.68, texture(noise_tex, r.xy * 0.13 + dn * 0.21).b);
		float env = exp(-w * w * 0.22) * exp(-age * 2.0) * r.w * broken / (1.0 + dist * 0.6);
		slope += dn * sin(w * 1.7) * env * 0.5;
		lift += abs(env);
	}
	float hit = push_ring(p);
	slope += push_way(p) * 0.22;
	// the net of light lies on the ground, so it is drawn where the eye meets the ground
	vec2 q = mix(p, bottom.xz, 0.85) + slope * 0.6;
	float c1 = texture(noise_tex, q * 0.19 + vec2(TIME * 0.020, TIME * 0.013)).r;
	float c2 = texture(noise_tex, q * 0.19 + vec2(0.37, 0.61) - vec2(TIME * 0.016, -TIME * 0.012)).g;
	float net = pow(clamp(1.0 - abs(c1 - c2) * 5.0, 0.0, 1.0), 2.2) * exp(-down * 0.32);
	// foam: a seam at the very edge and two pale lines that run up the shore
	float lace = texture(noise_tex, p * 0.55 + slope * 1.4 + vec2(TIME * 0.02, 0.0)).g;
	float edge = down + (lace - 0.5) * 0.05;
	float run = fract(down * 9.0 + TIME * 0.16 + (texture(noise_tex, p * 0.05).r - 0.5) * 1.2);
	float foam = (1.0 - smoothstep(0.0, 0.045, edge)) * 0.85;
	foam += smoothstep(0.80, 0.97, run) * (1.0 - smoothstep(0.05, 0.17, down)) * smoothstep(0.38, 0.62, lace) * 0.55;
	foam = clamp(foam, 0.0, 1.0);

	float hidden = 1.0 - exp(-way / clear_m);
	vec3 body = mix(shallow.rgb, deep.rgb, 1.0 - exp(-way * 0.24));
	float fres = pow(1.0 - clamp(dot(normalize(VIEW), normalize((VIEW_MATRIX * vec4(normalize(vec3(-slope.x, 1.0, -slope.y)), 0.0)).xyz)), 0.0, 1.0), 3.0);
	float cloud = smoothstep(0.40, 0.70, texture(noise_tex, p * 0.012 + slope * 0.12 + vec2(TIME * 0.0012, 0.0)).r);
	float night = world_age.y;
	ALBEDO = mix(body + vec3(0.62, 0.78, 0.72) * net * 0.34, vec3(0.90, 0.95, 0.93), foam);
	EMISSION = sky(world_age.x) * (fres * 0.42 + cloud * 0.055);
	EMISSION += glow.rgb * night * ((lift * 1.6 + hit * 0.9 + step_ring(p) * 0.8) * (0.45 + lace) + foam * 0.30 + net * 0.05);
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(-slope.x, 1.0, -slope.y)), 0.0)).xyz);
	ROUGHNESS = 0.13;
	SPECULAR = 0.7;
	ALPHA = clamp(hidden + 0.17 + net * 0.20 + fres * 0.3 + cloud * 0.06 + foam * 0.7 + night * (lift + hit) * 0.5, 0.0, 0.97) * smoothstep(0.0, 0.012, down);
}
