// The light a boss attack throws on the ground it burns (K81 package 3), breathing in moving noise. One instance per
// glow: its scale is its size, COLOR its colour (brighter than white glows) and strength, INSTANCE_CUSTOM.x its kind:
// 0 a soft glow without an edge (while an attack warns, and under lines), 1 a burning disc whose bright rim is the
// edge of the blow, 2 a burning square cell with such a rim (the board). The rim is the ground glowing where the fire
// ends, not a mark laid before it (Boss-Design B2/B3): kinds 1 and 2 are drawn only while the block strikes. They take
// away part of the floor beneath: light only added to blue stone turns cream instead of fire.
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
varying vec3 v_world;
varying float v_kind;

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_kind = INSTANCE_CUSTOM.x;
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float n = texture(noise_tex, v_world.xz * 0.11 + vec2(TIME * 0.05, -TIME * 0.04)).b;
	float a;
	float lum = 1.0;
	float cover = 0.0;
	if (v_kind < 0.5) {
		a = pow(max(0.0, 1.0 - length(q)), 1.6) * (0.55 + 0.9 * n);
	} else {
		// the block fills to 1/1.12 of the quad, so its glow can fall off just outside the edge
		float r = (v_kind < 1.5 ? length(q) : max(abs(q.x), abs(q.y))) * 1.12;
		float inside = 1.0 - smoothstep(0.97, 1.03, r);
		float rim = exp(-pow((r - 0.98) / (r < 0.98 ? 0.045 : 0.014), 2.0));      // soft inward, sharp where the blow ends
		float halo = exp(-max(0.0, r - 1.0) * 14.0) * step(1.0, r);
		// the inside smoulders dim and uneven in the colour's own hue, the rim burns bright
		float n2 = texture(noise_tex, v_world.xz * 0.37 + vec2(-TIME * 0.11, TIME * 0.08)).g;
		// a disc reads by its rim; the cells of a board touch each other, so there the burning fill tells them apart
		float cell = step(1.5, v_kind);
		float fill = mix(0.06 + 0.32 * n * n2, 0.26 + 0.38 * n * n2, cell);
		a = inside * fill + rim * mix(0.7 + 0.35 * n, 0.32 + 0.2 * n, cell) + halo * mix(0.12, 0.06, cell);
		lum = mix(0.75, 1.15, clamp(rim + halo, 0.0, 1.0));
		cover = clamp(inside * mix(0.12, 0.5, cell) + rim * 0.6, 0.0, 0.75);
	}
	ALBEDO = COLOR.rgb * lum * 0.7 * clamp(a, 0.0, 1.0) * COLOR.a;
	ALPHA = cover * COLOR.a;
}
