// Bent air over the finished picture: the front of pressure of an impact pushes the picture outward for a moment,
// heat lets it shimmer. Adds no colour and no line; where nothing bends, the picture stays untouched.
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform vec4 waves[6];             // centre (uv), radius of the front (screen heights), strength
uniform vec4 heats[4];             // centre (uv), radius (screen heights), strength
uniform float aspect = 1.7778;
uniform float squash = 0.79;       // a circle on the ground is this much flatter in the picture

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 off = vec2(0.0);
	for (int i = 0; i < 6; i++) {
		vec4 w = waves[i];
		if (w.w <= 0.0) {
			continue;
		}
		vec2 d = vec2((uv.x - w.x) * aspect, (uv.y - w.y) / squash);
		float dist = length(d);
		float ring = smoothstep(w.z * 0.5, w.z, dist) * (1.0 - smoothstep(w.z, w.z * 1.1 + 0.004, dist));
		off -= normalize(d + 0.00001) * ring * w.w * 0.014;
	}
	for (int i = 0; i < 4; i++) {
		vec4 h = heats[i];
		if (h.w <= 0.0) {
			continue;
		}
		vec2 d = vec2((uv.x - h.x) * aspect, uv.y - h.y);
		float m = 1.0 - smoothstep(0.0, h.z, length(d));
		vec2 n = texture(noise_tex, uv * vec2(aspect, 1.0) * 3.0 + vec2(0.0, TIME * 0.9)).rg - 0.5;
		off += n * m * m * h.w * 0.008;
	}
	off.x /= aspect;
	off.y *= squash;
	COLOR = vec4(texture(screen_tex, uv + off).rgb, 1.0);
}
