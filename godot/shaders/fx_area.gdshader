// Danger areas on the ground, all in one go: a thin bright rim marks the reach from the first moment, a soft filling
// grows with the warning, and the area lights up when it hits. A fan (heavy strike of an enemy, a cone of a boss) is
// the disc cut to its angle. One instance per area: the scale of the instance is its size, COLOR.rgb its colour,
// COLOR.a its shape (1: disc or fan; below 0.5: a ring whose inner edge lies at 2 * a of the radius; 0.5 to 0.99: a
// strip whose filling runs from its start, UV.x 0, to its end), INSTANCE_CUSTOM: warning 0..1, lit 0..1 (it hits),
// half angle in radians (PI: all around), strength 0..1.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

#include "res://shaders/relief.gdshaderinc"
uniform sampler2D noise_tex : filter_linear, repeat_enable;
varying vec4 v_col;
varying vec4 v_par;
void vertex() {
	float drape = relief_drape(MODEL_MATRIX, VERTEX);
	VERTEX.y += drape / max(length(MODEL_MATRIX[1].xyz), 0.001);
	POSITION = relief_nearer(PROJECTION_MATRIX, MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	v_col = COLOR;
	v_par = INSTANCE_CUSTOM;
}
void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	float n = texture(noise_tex, c * 1.3 + vec2(TIME * 0.05, -TIME * 0.03)).r;
	float mode = v_col.a;
	float rimline;
	float fill;
	float front;
	float body;
	float edge = 0.0;
	if (mode >= 0.99) {
		float r = length(c);
		float ang = abs(atan(c.y, c.x));                            // 0 along the local x axis
		float half_a = v_par.z;
		float in_fan = half_a >= 3.1 ? 1.0 : smoothstep(half_a + 0.02, half_a - 0.02, ang);
		edge = half_a >= 3.1 ? 0.0 : smoothstep(0.05, 0.0, abs(ang - half_a) * r) * step(r, 1.0);
		rimline = smoothstep(0.045, 0.0, abs(r - 0.965)) * in_fan;
		fill = smoothstep(v_par.x + 0.02, v_par.x - 0.04, r) * in_fan;
		front = smoothstep(0.06, 0.0, abs(r - v_par.x)) * in_fan * step(0.02, v_par.x) * step(v_par.x, 0.99);
		body = step(r, 1.0) * in_fan;
	} else if (mode < 0.5) {
		float r = length(c);
		float inner = mode * 2.0;
		float band = max(0.001, 1.0 - inner);
		float q = (r - inner) / band;                                // 0 at the inner edge, 1 at the outer
		body = step(r, 1.0) * step(inner, r);
		rimline = smoothstep(0.035, 0.0, abs(r - 0.975)) + smoothstep(0.035, 0.0, abs(r - inner - 0.01)) * step(0.02, inner);
		float mid = abs(q - 0.5) * 2.0;                              // the filling grows from the middle of the band
		fill = smoothstep(v_par.x + 0.04, v_par.x - 0.06, mid) * body;
		front = smoothstep(0.08, 0.0, abs(mid - v_par.x)) * body * step(0.02, v_par.x) * step(v_par.x, 0.99);
	} else {
		float ax = UV.x;
		float ay = abs(c.y);
		body = 1.0;
		rimline = smoothstep(0.06, 0.0, 1.0 - ay) + smoothstep(0.012, 0.0, min(ax, 1.0 - ax));
		fill = smoothstep(v_par.x + 0.01, v_par.x - 0.02, ax);
		front = smoothstep(0.02, 0.0, abs(ax - v_par.x)) * step(0.02, v_par.x) * step(v_par.x, 0.99);
	}
	float a = rimline * 0.9 + edge * 0.7 + fill * (0.1 + 0.08 * n) + front * 0.35 + body * v_par.y * (0.55 + 0.3 * n);
	ALBEDO = v_col.rgb * (0.8 + v_par.y * 1.4 + rimline * 0.7);
	ALPHA = clamp(a * v_par.w, 0.0, 1.0);
}
