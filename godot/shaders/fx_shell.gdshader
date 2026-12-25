// The shell of a shield around the hero: almost nothing while it holds (a pale edge lit from above, a few facets that
// glint), bright for a moment when it takes a hit or closes again. Faces the camera; the scale of the node is its size.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform float pull = 0.75;
instance uniform vec4 tint = vec4(1.0);
instance uniform vec4 state = vec4(1.0, 0.0, 0.0, 0.0);       // charge 0..1, flash 0..1

void vertex() {
	vec3 centre = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz;
	centre *= 1.0 - pull / max(pull + 0.01, length(centre));
	VERTEX = centre + vec3(VERTEX.x * length(MODEL_MATRIX[0].xyz), VERTEX.y * length(MODEL_MATRIX[1].xyz), 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	float r = length(c);
	float rim = smoothstep(0.7, 0.97, r) * smoothstep(1.0, 0.97, r);
	float up = 0.2 + 0.8 * smoothstep(0.7, -0.7, c.y);           // lit from above, fading toward the ground
	float n = texture(noise_tex, c * 0.7 + vec2(TIME * 0.035, TIME * 0.02)).r;
	float facet = smoothstep(0.6, 0.66, n) * smoothstep(0.72, 0.66, n) * (1.0 - r * r);
	// a hit lights the edge and the facets, never the whole shell: she stays readable inside
	float cracks = smoothstep(0.5, 0.56, n) * smoothstep(0.64, 0.56, n) * (1.0 - r * r);
	float body = rim * (0.45 + 0.55 * up) + cracks * 0.5 + (1.0 - r) * 0.05;
	float a = rim * up * (0.08 + 0.2 * state.x) + facet * 0.16 * state.x + state.y * body;
	ALBEDO = tint.rgb * (0.7 + state.y * 0.8);
	ALPHA = clamp(a, 0.0, 1.0) * tint.a * step(r, 1.0);
}
