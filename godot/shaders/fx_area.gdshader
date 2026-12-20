// Danger areas on the ground, all in one go: a thin bright rim marks the reach from the first moment, a soft filling
// grows from the middle with the warning, and the area lights up when it hits. A fan (heavy strike of an enemy) is
// the same picture cut to its angle. One instance per area: the scale of the instance is its radius,
// COLOR.rgb its colour, INSTANCE_CUSTOM: warning 0..1, lit 0..1 (it hits), half angle in radians (PI: all around),
// strength 0..1.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear, repeat_enable;
varying vec4 v_col;
varying vec4 v_par;
void vertex() {
	v_col = COLOR;
	v_par = INSTANCE_CUSTOM;
}
void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	float r = length(c);
	float ang = abs(atan(c.y, c.x));                            // 0 along the local x axis
	float half_a = v_par.z;
	float in_fan = half_a >= 3.1 ? 1.0 : smoothstep(half_a + 0.02, half_a - 0.02, ang);
	float edge = half_a >= 3.1 ? 0.0 : smoothstep(0.05, 0.0, abs(ang - half_a) * r) * step(r, 1.0);
	float rimline = smoothstep(0.045, 0.0, abs(r - 0.965)) * in_fan;
	float fill = smoothstep(v_par.x + 0.02, v_par.x - 0.04, r) * in_fan;
	float front = smoothstep(0.06, 0.0, abs(r - v_par.x)) * in_fan * step(0.02, v_par.x) * step(v_par.x, 0.99);
	float n = texture(noise_tex, c * 1.3 + vec2(TIME * 0.05, -TIME * 0.03)).r;
	float body = step(r, 1.0) * in_fan;
	float a = rimline * 0.9 + edge * 0.7 + fill * (0.1 + 0.08 * n) + front * 0.35 + body * v_par.y * (0.55 + 0.3 * n);
	ALBEDO = v_col.rgb * (1.0 + v_par.y * 2.5 + rimline * 1.2);
	ALPHA = clamp(a * v_par.w, 0.0, 1.0);
}
