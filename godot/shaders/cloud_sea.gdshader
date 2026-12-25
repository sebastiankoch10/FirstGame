// The sea of clouds under the castle (Weltregel WR5, 25.12.2026): sheets one over the other (CloudView), the lowest
// closed, the upper ones torn, all lit by the sun of the world and drifting at speeds of their own. Rock that stands in
// them fades into them. An impact blows a hole; at night a northern light moves through them (world_age.y).
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_lambert_wrap, specular_disabled, shadows_disabled;

#include "res://shaders/world_answer.gdshaderinc"

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float closed = 1.0;        // 1 the closed lowest sheet, 0 torn wisps
uniform vec2 drift = vec2(0.012, 0.004);
uniform float grain = 0.02;
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float puff(vec2 p) {
	vec2 t = drift * TIME;
	float a = texture(noise_tex, p * grain + t).r;
	float b = texture(noise_tex, p * grain * 2.7 - t * 1.6 + a * 0.12).g;
	float c = texture(noise_tex, p * grain * 7.1 + t * 2.4).b;
	return a * 0.55 + b * 0.32 + c * 0.13;
}

void fragment() {
	float z = texture(depth_tex, SCREEN_UV).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
	float behind = max(0.0, VERTEX.z - v.z / v.w);           // metres to what stands in the cloud
	vec2 p = wp.xz + push_way(wp.xz) * 1.5;
	float h = puff(p);
	float hx = puff(p + vec2(0.9, 0.0)) - h;
	float hy = puff(p + vec2(0.0, 0.9)) - h;
	vec3 n = normalize(vec3(-hx * 5.5, 1.0, -hy * 5.5));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float full = smoothstep(0.30, 0.62, h);
	ALBEDO = mix(vec3(0.60, 0.68, 0.80), vec3(1.0, 0.99, 0.97), full);
	float cover = mix(smoothstep(0.47, 0.70, h) * 0.62, 0.97, closed);
	ALPHA = cover * smoothstep(0.0, mix(1.2, 2.6, closed), behind) * (1.0 - 0.6 * clamp(push_ring(wp.xz), 0.0, 1.0));
	// northern light: curtains of green and violet that wander through the clouds
	float night = world_age.y;
	if (night > 0.0) {
		float way = wp.x * 0.035 + wp.z * 0.012 + 1.6 * texture(noise_tex, wp.xz * 0.004 + TIME * 0.0016).r * 3.0;
		float band = pow(0.5 + 0.5 * sin(way * 3.1 + TIME * 0.10), 5.0);
		float fold = 0.55 + 0.9 * texture(noise_tex, vec2(way * 0.8, wp.z * 0.004) + TIME * 0.006).g;
		vec3 light = mix(vec3(0.10, 0.95, 0.55), vec3(0.42, 0.28, 0.98), smoothstep(0.35, 0.75, texture(noise_tex, wp.xz * 0.006 - TIME * 0.002).b));
		EMISSION = light * band * fold * (0.35 + 0.65 * full) * night * mix(0.55, 0.85, closed);
	}
}
