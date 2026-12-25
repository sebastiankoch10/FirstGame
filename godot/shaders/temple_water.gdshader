// The water of the temple's spouts and basins. falls 1: it pours down its card in strands that swell after the rain
// (world_age.y); falls 0: it stands in a basin, rings run out from where it is struck, drops fall in the shower
// (world_age.z), an impact near it sends a ring through it (world_answer.gdshaderinc). For the eye only.
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_schlick_ggx, shadows_disabled;

#include "res://shaders/world_answer.gdshaderinc"

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float falls = 1.0;
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float drops(vec2 p, float t) {
	vec2 cell = floor(p);
	vec3 h = fract(sin(vec3(dot(cell, vec2(127.1, 311.7)), dot(cell, vec2(269.5, 183.3)), dot(cell, vec2(419.2, 371.9)))) * 43758.5453);
	float a = fract(t + h.z);
	float d = length(fract(p) - 0.25 - 0.5 * h.xy);
	return exp(-pow((d - a * 0.42) * 26.0, 2.0)) * (1.0 - a);
}

void fragment() {
	float swell = 0.55 + 0.45 * world_age.y;
	if (falls > 0.5) {
		float u = UV.x;
		float v = 1.0 - UV.y;
		float side = smoothstep(0.0, 0.16, fract(u)) * smoothstep(1.0, 0.84, fract(u));
		side = mix(side, 1.0, step(1.01, abs(u)));
		float a = texture(noise_tex, vec2(u * 0.55 + wp.x * 0.07, v * 0.30 + TIME * 0.85)).r;
		float b = texture(noise_tex, vec2(u * 1.30 - wp.z * 0.05, v * 0.55 + TIME * 1.35)).g;
		float strands = smoothstep(0.62 - 0.34 * swell, 0.95 - 0.2 * swell, a * 0.6 + b * 0.55);
		float foam = smoothstep(0.55, 0.95, b * 0.7 + strands * 0.5);
		ALBEDO = mix(vec3(0.30, 0.62, 0.66), vec3(0.92, 0.98, 1.0), foam);
		EMISSION = ALBEDO * 0.16;
		ROUGHNESS = 0.25;
		ALPHA = side * clamp(0.22 * swell + strands * 0.75, 0.0, 0.92);
	} else {
		vec2 p = wp.xz;
		vec2 n1 = texture(noise_tex, p * 0.22 + vec2(TIME * 0.025, TIME * 0.012)).rg - 0.5;
		vec2 n2 = texture(noise_tex, p * 0.51 - vec2(TIME * 0.02, TIME * 0.035)).gb - 0.5;
		vec2 slope = n1 * 0.35 + n2 * 0.25;
		float rain = world_age.z > 0.02 ? (drops(p * 2.6, TIME * 1.6) + drops(p * 3.7 + 7.3, TIME * 1.9)) * world_age.z : 0.0;
		float hit = push_ring(p);
		float c1 = texture(noise_tex, (p + slope) * 0.42).r;
		float c2 = texture(noise_tex, (p - slope) * 0.42 + vec2(0.37, 0.61)).g;
		float lines = pow(clamp(1.0 - abs(c1 - c2) * 5.0, 0.0, 1.0), 2.5);
		ALBEDO = vec3(0.02, 0.13, 0.15);
		EMISSION = vec3(0.12, 0.5, 0.48) * lines * 0.35 + vec3(0.5, 0.7, 0.72) * (rain * 0.5 + hit * 0.4);
		NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(-slope.x - rain, 1.0, -slope.y)), 0.0)).xyz);
		ROUGHNESS = 0.08;
		SPECULAR = 0.8;
		ALPHA = clamp(0.72 + lines * 0.2 + rain + hit, 0.0, 1.0);
	}
}
