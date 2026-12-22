// A thin ring of light that runs outward over the ground: the sword circles of the finale, the landing of an elite.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear, repeat_enable;
instance uniform vec4 tint = vec4(1.0);
instance uniform vec4 ring = vec4(0.5, 0.05, 1.0, 0.0);      // radius 0..1 of the quad, width, strength, wake behind the front
void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	float r = length(c);
	float d = r - ring.x;
	float line = smoothstep(ring.y, 0.0, abs(d));
	float wake = smoothstep(-ring.w, 0.0, d) * step(d, 0.0) * 0.35;
	float n = texture(noise_tex, vec2(atan(c.y, c.x) * 0.6, r * 2.0 - TIME * 0.6)).r;
	ALBEDO = tint.rgb * 0.65;
	ALPHA = clamp((line + wake * (0.5 + n)) * ring.z, 0.0, 1.0) * tint.a;
}
