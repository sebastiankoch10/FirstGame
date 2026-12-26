// The ground under a portal (PortalView): its light lies on it, and what it draws in leaves streaks that wind towards it.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float now = 0.0;
uniform float grow = 1.0;
uniform float greed = 0.0;
uniform vec3 glow = vec3(0.5, 0.3, 1.0);

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = max(length(p), 0.01);
	float lr = log(r);
	float w = atan(p.y, p.x) / 6.2831853 + lr * 0.26;
	float n = texture(noise_tex, vec2(w * 3.0 - now * 0.03, lr * 0.35 + now * (0.16 + 0.5 * greed))).r;
	float n2 = texture(noise_tex, vec2(w * 8.0 + 0.3, lr * 0.8 + now * (0.30 + 0.9 * greed))).r;
	float streak = smoothstep(0.52, 0.80, n * 0.55 + n2 * 0.5);
	float fall = pow(clamp(1.0 - r, 0.0, 1.0), 1.7);
	ALBEDO = glow * (streak * 0.75 + 0.20) * fall * grow * (0.8 + 1.4 * greed);
}
