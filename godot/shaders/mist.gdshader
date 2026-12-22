shader_type spatial;
// The mist of the closing level (Course, dwp_* of the GameMaker version): a few soft sheets over the whole level, one
// over another, clear inside the zone round the boss place and thick beyond its edge. The edge is not a line: two
// drifting noises push it in and out, so the mist rolls in; where a sheet meets the ground or a wall it fades out
// over a short depth, so it never shows a cut. In the GameMaker version the world sinks into the violet of
// w3 mist_col beyond the edge (sh_w3_world, strength .62) and pixel banks stand at the edge (w3_pix_mist); here the
// stacked sheets give both at once, as soft haze (K81: effects may be soft particles and light).
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

uniform vec4 zone = vec4(0.0, 0.0, 1000.0, 0.0);   // centre x, z (m), radius of the clear ground (m), presence 0..1
uniform vec3 col : source_color = vec3(0.2, 0.14, 0.3);
uniform float alpha = 0.24;       // share of this sheet; four sheets add up to the strength of the template
uniform float layer = 0.0;        // a number of its own per sheet, so the sheets do not drift alike
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture, filter_linear;

varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = wp.xz;
	float t = TIME;
	float n1 = texture(noise_tex, p * 0.031 + vec2(t * 0.011, -t * 0.007) + layer * 0.37).r;
	float n2 = texture(noise_tex, p * 0.087 + vec2(-t * 0.019, t * 0.014) + layer * 0.71).r;
	float n = n1 * 0.65 + n2 * 0.35;
	// distance beyond the edge (metres), the edge pushed in and out by the noise
	float d = distance(p, zone.xy) - zone.z + (n - 0.5) * 3.2;
	float edge = smoothstep(-1.2, 2.8, d);
	float body = mix(0.5, 1.0, smoothstep(0.25, 0.75, n));
	// near the edge the mist stands in pale banks (w3_pix_mist), deep in it only the dark haze
	float bank = edge * (1.0 - smoothstep(3.0, 9.0, d)) * smoothstep(0.35, 0.8, n2);
	// soft where it meets what stands below it
	float depth = texture(depth_tex, SCREEN_UV).r;
	vec4 scene = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	scene.xyz /= scene.w;
	float soft = clamp((VERTEX.z - scene.z) / 0.4, 0.0, 1.0);
	ALBEDO = mix(col * mix(0.85, 1.2, n2), col * 2.6 + vec3(0.03), bank);
	ALPHA = clamp(edge * body * soft * zone.w * alpha * (1.0 + 0.3 * bank), 0.0, 1.0);
}
