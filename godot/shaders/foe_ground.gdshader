// What the attacks of the horde lay flat on the ground (FoeCraft), many in one draw call: shadows, cracks, puddles,
// burnt places. Matter and shade only, never a drawn mark. Instance matrix: middle, turn, length and width.
// COLOR: tone (linear) and strength. INSTANCE_CUSTOM: x which kind, y how far it has come (0..1), z its own number,
// w its proportion (length by width) for the long ones.
// 0 the shadow under what flies. 1 the shade of what comes down: it closes to the full circle that will be struck.
// 2 a crack that runs along +X. 3 a puddle. 4 burnt ground whose seams glow. 5 cracks round a middle.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
#include "res://shaders/relief.gdshaderinc"
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D cracks_tex : filter_linear_mipmap, repeat_disable;
varying flat vec4 v_own;
varying flat vec4 v_col;

void vertex() {
	float drape = relief_drape(MODEL_MATRIX, VERTEX);
	VERTEX.y += drape / max(length(MODEL_MATRIX[1].xyz), 0.001);
	POSITION = relief_nearer(PROJECTION_MATRIX, MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	v_own = INSTANCE_CUSTOM;
	v_col = COLOR;
}

void fragment() {
	int kind = int(v_own.x + 0.5);
	float p = v_own.y;
	float own = v_own.z;
	vec2 c = UV * 2.0 - 1.0;
	float r = length(c);
	float n = texture(noise_tex, c * 0.31 + vec2(own * 3.7, own * 1.3)).r;
	vec3 col = v_col.rgb;
	float a = 0.0;
	if (kind == 0) {
		a = smoothstep(1.0, 0.15, r);
	} else if (kind == 1) {
		float edge = mix(0.05, 0.86, p);
		a = smoothstep(1.0, edge, r + (n - 0.5) * 0.10) * mix(0.35, 1.0, p);
	} else if (kind == 2) {
		float x = UV.x;
		float along = x * v_own.w;
		float bend = (texture(noise_tex, vec2(along * 0.16, own)).r - 0.5) * 0.9;
		float n2 = texture(noise_tex, vec2(along * 0.45, own + 0.37)).r;
		float wide = mix(0.16, 0.42, n2) * smoothstep(0.0, 0.03, x) * smoothstep(1.0, 0.86, x);
		float d = abs(c.y - bend) - wide;
		float open = smoothstep(p + 0.01, p - 0.03, x);
		float inside = smoothstep(0.05, -0.08, d);
		float lip = smoothstep(0.34, 0.05, d) * (1.0 - inside);      // broken edge beside it: lighter than the ground
		col = mix(col * 2.4, col * 0.22, inside);
		a = open * max(inside * 0.92, lip * 0.45 * smoothstep(0.3, 0.7, n));
	} else if (kind == 3) {
		float shape = r + (n - 0.5) * 0.55;
		float grown = mix(0.35, 0.86, p);
		a = smoothstep(grown, grown - 0.12, shape);
		float rim = smoothstep(grown - 0.24, grown - 0.06, shape);
		float bubble = smoothstep(0.66, 0.74, texture(noise_tex, c * 0.9 + vec2(own, TIME * 0.05)).r);
		vec2 up = c - vec2(-0.18, -0.26);
		float gloss = smoothstep(0.30, 0.05, length(up * vec2(0.8, 1.7)) + (n - 0.5) * 0.3);
		col = col * mix(0.55, 1.15, rim) + col * bubble * 0.7 + vec3(0.8, 1.0, 0.7) * gloss * 0.22;
		a *= mix(0.78, 0.92, rim);
	} else if (kind == 4) {
		float shape = r + (n - 0.5) * 0.5;
		a = smoothstep(0.92, 0.45, shape) * 0.86;
		float seam = texture(cracks_tex, UV).r;
		float beat = 0.7 + 0.3 * sin(TIME * 5.0 + own * 30.0 + n * 9.0);
		vec3 glow = col * seam * smoothstep(0.95, 0.2, shape) * p * beat * 2.2;
		col = vec3(0.02, 0.014, 0.012) + glow;
	} else {
		float seam = texture(cracks_tex, UV).r * smoothstep(p + 0.08, p - 0.10, r);
		a = clamp(seam * 1.5, 0.0, 1.0);
	}
	ALBEDO = col;
	ALPHA = clamp(a * v_col.a, 0.0, 1.0);
}
