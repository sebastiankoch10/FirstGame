// Many small lights facing the camera in one go: hostile shots (a white-hot bead in a ring of its colour, with a dark
// rim so it reads over bright ground) and the particles of experience (soft dots). One instance per light:
// COLOR.rgb its colour (may be brighter than white), COLOR.a its strength; the scale of the instance is its size.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, skip_vertex_transform;
uniform float pull = 0.65;
uniform float rim = 1.0;          // 1: dark rim around the bead (shots), 0: a soft dot
uniform float hot = 2.4;          // strength of the white-hot middle (the particles: lower, so their element shows)
varying vec4 v_col;
void vertex() {
	vec3 centre = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	centre *= 1.0 - pull / max(pull + 0.01, length(centre));
	VERTEX = centre + vec3(VERTEX.xy * length(MODEL_MATRIX[0].xyz), 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
	v_col = COLOR;
}
void fragment() {
	float r = length(UV * 2.0 - 1.0);
	float core = smoothstep(0.34, 0.1, r);                      // white-hot middle
	float body = smoothstep(0.62, 0.3, r);                      // the bead in its colour
	float halo = pow(max(0.0, 1.0 - r), 2.2) * 0.55;            // soft light around it
	float dark = smoothstep(0.86, 0.6, r) * rim;                // dark rim under the bead
	vec3 lit = v_col.rgb * (body * 1.4 + halo) + vec3(1.0, 0.97, 0.9) * core * hot;
	float cover = clamp(max(dark * 0.7, body + halo + core), 0.0, 1.0);
	ALBEDO = lit / max(cover, 0.001) * min(1.0, body + halo + core);
	ALPHA = cover * v_col.a;
}
