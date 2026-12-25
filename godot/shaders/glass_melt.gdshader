// Molten glass in the holes, bowls and basins of the desert of glass: it flows slowly under a skin that tears open.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
#include "res://shaders/world_answer.gdshaderinc"
uniform float energy = 1.0;
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = wp.xz * 0.16;
	vec2 bend = texture(noise_tex, p * 0.7 + vec2(TIME * 0.006, -TIME * 0.004)).rg - 0.5;
	float a = texture(noise_tex, p + bend * 0.5 + vec2(TIME * 0.011, TIME * 0.005)).r;
	float b = texture(noise_tex, p * 2.6 - bend * 0.7 - vec2(TIME * 0.008, 0.0)).g;
	float skin = smoothstep(0.44, 0.66, a * 0.62 + b * 0.38);                         // the dark skin
	float tear = pow(clamp(1.0 - abs(a - b) * 3.4, 0.0, 1.0), 3.0);                   // and where it tears
	float hot = clamp((1.0 - skin) * 0.8 + tear * 0.7, 0.0, 1.0);
	vec3 c = mix(vec3(0.30, 0.030, 0.006), vec3(1.0, 0.30, 0.045), hot);
	c = mix(c, vec3(1.0, 0.66, 0.24), smoothstep(0.72, 1.0, hot));
	ALBEDO = vec3(0.02, 0.012, 0.01);
	ROUGHNESS = 0.25;
	EMISSION = c * (0.45 + 1.9 * hot) * energy * (0.85 + 0.55 * world_age.y);
}
