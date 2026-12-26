// The passage over the game (Passage): opaque it covers it, then a hole opens from its middle with a torn, glowing rim,
// and the game stands behind it. open: radius of the hole (the picture is two high), 0 none.
shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float open = 0.0;
uniform float t = 0.0;
uniform float aspect = 1.7778;
uniform vec2 mid = vec2(0.0);
uniform float veil = 1.0;
uniform vec3 glow : source_color = vec3(0.50, 0.28, 1.0);
uniform vec3 hot : source_color = vec3(0.95, 0.90, 1.0);

void fragment() {
	vec3 col = texture(TEXTURE, UV).rgb;
	float a = 1.0;
	if (open > 0.0) {
		vec2 p = vec2((UV.x * 2.0 - 1.0) * aspect, 1.0 - UV.y * 2.0) - mid;
		float r = length(p);
		float w = atan(p.y, p.x) / 6.2831853;
		float n = texture(noise_tex, vec2(w * 2.0 + t * 0.35 + r * 0.25, r * 0.22 - t * 0.5)).r;
		float n2 = texture(noise_tex, vec2(w * 5.0 - t * 0.6, r * 0.5 - t * 0.9)).r;
		float edge = open * (0.90 + 0.30 * n);
		float s = r - edge;
		a = smoothstep(0.0, 0.02 + 0.03 * open, s);
		float rim = exp(-max(s, 0.0) * (13.0 / (0.35 + open))) * a;
		float lick = exp(-max(-s, 0.0) * 22.0) * (1.0 - a) * smoothstep(0.35, 0.8, n2);
		col += mix(glow, hot, exp(-max(s, 0.0) * 40.0)) * rim * (0.6 + 1.2 * n2);
		vec3 inner = mix(glow, hot, 0.4) * lick * 0.9;
		col = col * a + inner;
	}
	COLOR = vec4(col, a) * veil;
}
