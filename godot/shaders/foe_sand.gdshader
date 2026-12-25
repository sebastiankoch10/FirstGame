// A low blade of sand that runs over the ground (FoeCraft, the attack "sand"): a sickle with a hard front edge whose
// back frays into streaks of blown sand. One strip for every blade: VERTEX.x = 0..1 from horn to horn, VERTEX.z = 0..1
// from the tail on the ground to the front edge. The node stands at the middle of the front edge, +X is its way.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
instance uniform vec4 form = vec4(1.0, 0.2, 0.7, 1.0);     // half its width (m), height (m), how far its back reaches (m), strength
instance uniform float own = 0.0;
const vec3 DEEP = vec3(0.060, 0.020, 0.008);
const vec3 BODY = vec3(0.265, 0.098, 0.030);      // damp and dark: it stands out from the dry sand it runs over
const vec3 EDGE = vec3(0.88, 0.52, 0.20);
varying float v_u;
varying float v_c;

void vertex() {
	float s = (VERTEX.x - 0.5) * 2.0;                 // -1..1 across the way
	float c = VERTEX.z;
	float ends = sqrt(max(0.0, 1.0 - s * s));         // it thins out to its horns
	float bend = (1.0 - sqrt(max(0.0, 1.0 - s * s * 0.86))) * form.x * 1.05;     // the horns trail behind
	float up = c < 0.86 ? pow(c / 0.86, 2.6) : 1.0 - pow((c - 0.86) / 0.14, 1.6);
	float flutter = 0.88 + 0.12 * sin(s * 9.0 + TIME * 17.0 + own);
	float back = (1.0 - c) * form.z * (0.25 + 0.75 * ends);
	VERTEX = vec3(-bend - back, 0.02 + form.y * up * (0.15 + 0.85 * ends) * flutter, s * form.x);
	v_u = s;
	v_c = c;
}

void fragment() {
	float side = v_u * form.x;
	float n = texture(noise_tex, vec2(side * 1.9 + own, v_c * 0.35 - TIME * 1.1)).r;          // streaks along its way
	float fine = texture(noise_tex, vec2(side * 5.0 + own * 2.0, v_c * 1.3 - TIME * 2.3)).g;
	float grain = n * 0.65 + fine * 0.35;
	float solid = smoothstep(0.52, 0.80, v_c);
	float torn = smoothstep(0.62 - v_c * 0.62, 0.86 - v_c * 0.62, grain);
	float crest = smoothstep(0.80, 0.88, v_c) * smoothstep(0.985, 0.92, v_c);
	vec3 col = mix(DEEP, BODY, smoothstep(0.15, 0.8, v_c + (grain - 0.5) * 0.5));
	col = mix(col, EDGE, crest * (0.55 + 0.45 * fine));
	col = mix(col, DEEP, smoothstep(0.93, 1.0, v_c) * 0.75);                                  // the shade under the edge
	float horns = smoothstep(1.0, 0.86, abs(v_u) + (fine - 0.5) * 0.18);
	ALBEDO = col;
	ALPHA = clamp(max(solid, torn * smoothstep(0.0, 0.35, v_c)) * horns * form.w, 0.0, 1.0);
}
