// The sea round the sunken temple on the round world: clear and turquoise at the shore, dark where it is deep, a net of
// light in the shallows, lace of foam at every edge.
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, specular_schlick_ggx;

#include "res://shaders/globe.gdshaderinc"

uniform sampler2D shore_tex : filter_linear, repeat_enable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float sea = 0.0;
varying vec2 at;

void vertex() {
	at = along(UV);
	vec3 n = up_at(at);
	VERTEX = n * (radius + sea);
	NORMAL = n;
	TANGENT = side_at(at);
	BINORMAL = fore_at(at);
}

void fragment() {
	float deep = texture(shore_tex, map_uv(at)).r;
	vec2 a = texture(noise_tex, at * 0.11 + vec2(TIME * 0.012, TIME * 0.008)).rg - 0.5;
	vec2 b = texture(noise_tex, at * 0.29 - vec2(TIME * 0.019, -TIME * 0.013)).gb - 0.5;
	vec2 slope = a * 0.34 + b * 0.22;
	float net = pow(1.0 - abs(texture(noise_tex, at * 0.16 + slope * 0.4 + vec2(TIME * 0.014)).r - texture(noise_tex, at * 0.19 - slope * 0.4 - vec2(0.0, TIME * 0.012)).g), 14.0);
	float edge = texture(noise_tex, at * 0.42 + vec2(TIME * 0.03, 0.0)).r;
	float wash = 0.05 + 0.035 * sin(TIME * 0.8 + at.x * 0.3);
	float foam = smoothstep(wash + 0.06, wash, deep + (edge - 0.5) * 0.09) * smoothstep(0.0, 0.01, deep);
	vec3 col = mix(vec3(0.05, 0.50, 0.48), vec3(0.004, 0.10, 0.19), smoothstep(0.05, 0.95, deep));
	col += vec3(0.20, 0.75, 0.66) * net * 0.35 * (1.0 - smoothstep(0.1, 0.8, deep));
	NORMAL = normalize(normalize(NORMAL) + normalize(TANGENT) * slope.y + normalize(BINORMAL) * slope.x);
	ALBEDO = mix(col, vec3(0.86, 0.95, 0.94), foam);
	EMISSION = col * 0.22;
	ROUGHNESS = mix(0.10, 0.8, foam);
	SPECULAR = 0.6;
	ALPHA = step(0.002, deep) * clamp(0.52 + deep * 0.42 + foam * 0.5, 0.0, 1.0);
}
