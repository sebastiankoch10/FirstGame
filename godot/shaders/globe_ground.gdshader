// The ground of the round world: twelve grounds of the levels by weight, black glass with lightning in its cracks, small
// lights along the way as far as it is open.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;

#include "res://shaders/globe.gdshaderinc"

uniform sampler2D normal_map : filter_linear, repeat_enable;
uniform sampler2D shore_tex : filter_linear, repeat_enable;
uniform sampler2D weights_0 : filter_linear, repeat_enable;
uniform sampler2D weights_1 : filter_linear, repeat_enable;
uniform sampler2D weights_2 : filter_linear, repeat_enable;
uniform sampler2D weights_3 : filter_linear, repeat_enable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D ground_0 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ground_1 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ground_2 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ground_3 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ground_4 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ground_5 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ground_6 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ground_7 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ground_8 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ground_9 : filter_linear_mipmap_anisotropic, repeat_enable;    // black glass: plates in red, cracks in green
uniform sampler2D ground_10 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ground_11 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief_0 : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D relief_1 : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D relief_2 : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D relief_3 : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D relief_4 : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D relief_5 : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D relief_6 : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D relief_7 : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D relief_8 : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D relief_10 : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D relief_11 : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform float open_to = 0.0;       // metres of the way whose lights burn
uniform float way_end = 221.2;
varying vec2 at;

void vertex() {
	at = along(UV);
	vec3 n = up_at(at);
	VERTEX = n * (radius + height(at));
	NORMAL = n;
	TANGENT = side_at(at);
	BINORMAL = fore_at(at);
}

#define LAY(i, w, size) if (w > 0.01) { vec2 q = at.yx / size; vec3 d = textureGrad(relief_##i, q, dx / size, dy / size).rgb; col += textureGrad(ground_##i, q, dx / size, dy / size).rgb * w; bump += (d.rg * 2.0 - 1.0) * w; rough += d.b * w; }

void fragment() {
	vec2 m = map_uv(at);
	vec3 w0 = texture(weights_0, m).rgb;
	vec3 w1 = texture(weights_1, m).rgb;
	vec3 w2 = texture(weights_2, m).rgb;
	vec3 w3 = texture(weights_3, m).rgb;
	vec2 dx = dFdx(at.yx), dy = dFdy(at.yx);
	vec3 col = vec3(0.0);
	vec2 bump = vec2(0.0);
	float rough = 0.0;
	LAY(0, w0.r, 3.6)
	LAY(1, w0.g, 3.6)
	LAY(2, w0.b, 2.9)
	LAY(3, w1.r, 3.3)
	LAY(4, w1.g, 3.6)
	LAY(5, w1.b, 3.3)
	LAY(6, w2.r, 3.3)
	LAY(7, w2.g, 3.6)
	LAY(8, w2.b, 4.0)
	LAY(10, w3.g, 4.0)
	LAY(11, w3.b, 3.2)
	vec3 glow = vec3(0.0);
	if (w3.r > 0.01) {
		vec4 g = textureGrad(ground_9, at.yx / 7.0, dx / 7.0, dy / 7.0);
		float run = texture(noise_tex, at / 9.0 + vec2(TIME * 0.05, 0.0)).r;
		col += mix(vec3(0.010, 0.012, 0.028), vec3(0.045, 0.05, 0.11), g.r) * w3.r;
		glow += vec3(0.38, 0.20, 1.0) * g.g * w3.r * (0.12 + 1.6 * smoothstep(0.52, 0.8, run));
		rough += 0.16 * w3.r;
	}
	// broad light and dark patches, so no ground repeats itself
	float broad = texture(noise_tex, at / 31.0).r;
	col *= 0.72 + 0.56 * broad;
	vec3 shore = texture(shore_tex, m).rgb;
	col *= mix(1.0, 0.45, smoothstep(0.02, 0.6, shore.r));
	// the lights of the way: one a step, warm where it is open, a pale stone where it is not
	float off = shore.g * 8.0;
	if (at.x < way_end) {
		vec2 c = vec2((fract(at.x / 0.9) - 0.5) * 0.9, off);
		float d = length(c);
		float lit = step(at.x, open_to);
		float dot_ = smoothstep(0.12, 0.07, d);
		col = mix(col, mix(vec3(0.30, 0.31, 0.34), vec3(0.95, 0.70, 0.28), lit), dot_ * 0.9);
		float beat = 0.75 + 0.25 * sin(at.x * 0.9 - TIME * 2.4);
		glow += vec3(1.0, 0.62, 0.20) * lit * beat * (dot_ * 1.5 + 0.10 * exp(-d * d * 14.0));
	}
	vec3 n = texture(normal_map, m).rgb * 2.0 - 1.0;
	vec3 up = normalize(NORMAL), side = normalize(TANGENT), fore = normalize(BINORMAL);
	n.xy += bump * 0.75;
	NORMAL = normalize(side * n.x + fore * n.y + up * n.z);
	ALBEDO = col;
	ROUGHNESS = clamp(rough, 0.12, 1.0);
	SPECULAR = 0.4;
	EMISSION = glow;
}
