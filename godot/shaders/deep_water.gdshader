// Water in the depth of a world (DepthView): the glowing brook in the ravine of the forest, the cistern under the
// temple, the clear sea round the islands of the sunken temple. One plane under the whole map; the ground hides it
// everywhere but in the depth. It is dark and clear, shows a net of light and drifting veils of glow that wake over the
// run (world_age.y), and an impact near its edge sends a ring through it (world_answer.gdshaderinc).
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_burley, specular_schlick_ggx, shadows_disabled;

#include "res://shaders/world_answer.gdshaderinc"

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(0.01, 0.05, 0.07, 1.0);
uniform vec4 glow : source_color = vec4(0.1, 0.9, 0.8, 1.0);
uniform float glow_k = 0.5;          // strength of the veils of glow at the start of the run
uniform float glow_late = 1.0;       // what the end of the run adds
uniform float body = 0.75;           // how much of the ground of the depth the water hides
uniform float net = 0.35;            // strength of the net of light
uniform float flow = 0.0;            // metres a second along its bed (0: it stands)
uniform float turn_x = 100000.0;     // the brook runs north and south within 5 m of this line, else east and west
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = wp.xz;
	float down = 1.0 - smoothstep(3.5, 5.0, abs(p.x - turn_x));
	vec2 along = mix(vec2(1.0, 0.0), vec2(0.0, 1.0), step(0.5, down));
	vec2 q = p - along * flow * TIME;
	vec2 stretch = flow > 0.0 ? mix(vec2(0.35, 1.0), vec2(1.0, 0.35), step(0.5, down)) : vec2(1.0);
	vec2 n1 = texture(noise_tex, q * stretch * 0.16 + vec2(TIME * 0.006, 0.0)).rg - 0.5;
	vec2 n2 = texture(noise_tex, q * stretch * 0.37 - vec2(0.0, TIME * 0.011)).gb - 0.5;
	vec2 slope = n1 * 0.2 + n2 * 0.14;
	float hit = push_ring(p);
	slope += hit * 0.25;
	float c1 = texture(noise_tex, (q + slope) * stretch * 0.31).r;
	float c2 = texture(noise_tex, (q - slope) * stretch * 0.31 + vec2(0.37, 0.61)).g;
	float lines = pow(clamp(1.0 - abs(c1 - c2) * 5.0, 0.0, 1.0), 2.5);
	float veil = smoothstep(0.42, 0.72, texture(noise_tex, q * stretch * 0.055 + slope * 0.1).r);
	float k = glow_k + glow_late * world_age.y;
	ALBEDO = tint.rgb;
	EMISSION = glow.rgb * (veil * 0.5 * k + lines * net * (0.35 + 0.65 * veil) * (0.6 + k) + hit * 0.8);
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(-slope.x, 1.0, -slope.y)), 0.0)).xyz);
	ROUGHNESS = 0.12;
	SPECULAR = 0.7;
	ALPHA = clamp(body + lines * net * 0.5 + veil * k * 0.2, 0.0, 1.0);
}
