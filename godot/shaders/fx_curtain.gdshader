// The light of the Sonnenurteil (K83): not a line from the sky but a hint of a silk curtain that swings once in
// space and is gone. A tube without caps; folds by noise, faint, fading upwards.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D noise_tex : filter_linear, repeat_enable;
instance uniform vec4 tint : source_color = vec4(1.0, 0.85, 0.5, 1.0);
instance uniform vec4 state = vec4(0.0, 1.0, 0.0, 0.0);      // age 0..1, strength, seed

void vertex() {
	float a = atan(VERTEX.z, VERTEX.x);
	float h = VERTEX.y + 0.5;                                  // 0 foot .. 1 top
	float swing = sin(state.x * 3.14159 * 2.0 + h * 2.4) * (1.0 - state.x) * 0.28;
	float fold = 1.0 + 0.16 * sin(a * 9.0 + h * 3.0 + state.x * 6.0) * (0.3 + 0.7 * (1.0 - h));
	VERTEX.xz *= fold;
	VERTEX.x += swing * h;
	VERTEX.z += swing * 0.5 * h * cos(a * 2.0);
}

void fragment() {
	float h = 1.0 - UV.y * 2.0;
	float folds = pow(0.5 + 0.5 * sin(UV.x * 6.28318 * 11.0 + texture(noise_tex, UV * vec2(3.0, 0.7)).r * 5.0), 3.0);
	float up = smoothstep(1.0, 0.15, h) * smoothstep(-0.02, 0.08, h);
	ALBEDO = tint.rgb;
	ALPHA = clamp((0.05 + 0.2 * folds) * up * state.y * sin(clamp(state.x, 0.0, 1.0) * 3.14159), 0.0, 1.0);
}
