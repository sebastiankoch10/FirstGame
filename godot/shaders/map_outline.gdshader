shader_type canvas_item;
// The map of a run as a glowing outline (user 26.12.2026: "wie in Path of Exile oder in Diablo", "das soll Nebel sein"):
// the edge of what she can walk on as a clean line of the same width at every scale, a breath of light on the ground
// inside, and mist over all she has not seen. Used twice: over the running game (veil 0: nothing behind it, the mist only
// a drifting band at the border of what she knows) and in the minimap (veil 1: a dark ground, the mist closed).
render_mode unshaded, blend_mix;

uniform sampler2D field : filter_linear, repeat_disable;     // MapLand: r walkable, g paths, b the boss place
uniform sampler2D seen : filter_linear, repeat_disable;      // per cell: r seen, g how near something seen is
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec2 middle = vec2(0.5);      // the point of the land in the middle of the picture (0..1)
uniform vec2 size_px = vec2(1920.0, 1080.0);
uniform vec2 per_px = vec2(0.0005);   // land (0..1) per picture point, across and down
uniform vec2 seen_cells = vec2(44.0);
uniform vec2 seen_span = vec2(1.0);   // land (0..1) -> the picture of the cells, which reaches a little past the land
uniform float veil = 0.0;
uniform float width = 2.6;            // of the line, picture points
uniform float strength = 1.0;
uniform float clock = 0.0;
uniform float wild = 0.0;              // how far a noise bends the edge (land 0..1): woods and rock are never straight
uniform vec4 line_col : source_color = vec4(0.80, 0.90, 1.0, 0.96);
uniform vec4 floor_col : source_color = vec4(0.42, 0.55, 0.78, 1.0);
uniform vec4 path_col : source_color = vec4(0.86, 0.80, 0.62, 1.0);
uniform vec4 boss_col : source_color = vec4(0.95, 0.52, 0.30, 1.0);
uniform vec4 mist_col : source_color = vec4(0.50, 0.57, 0.72, 1.0);
uniform vec4 keep_off[4];             // boxes of the HUD the map fades at (x0, y0, x1, y1), picture points

vec2 cells(vec2 uv) {                 // soft between the cells (bicubic B-spline in four reads)
	vec2 p = uv * seen_cells - 0.5;
	vec2 f = fract(p);
	p -= f;
	vec2 f2 = f * f, f3 = f2 * f;
	vec2 w0 = (1.0 - f) * (1.0 - f) * (1.0 - f) / 6.0;
	vec2 w1 = (4.0 - 6.0 * f2 + 3.0 * f3) / 6.0;
	vec2 w2 = (1.0 + 3.0 * f + 3.0 * f2 - 3.0 * f3) / 6.0;
	vec2 w3 = f3 / 6.0;
	vec2 g0 = w0 + w1, g1 = w2 + w3;
	vec2 a = (p - 0.5 + w1 / g0) / seen_cells, b = (p + 1.5 + w3 / g1) / seen_cells;
	return (texture(seen, vec2(a.x, a.y)).rg * g0.x + texture(seen, vec2(b.x, a.y)).rg * g1.x) * g0.y
		+ (texture(seen, vec2(a.x, b.y)).rg * g0.x + texture(seen, vec2(b.x, b.y)).rg * g1.x) * g1.y;
}

void fragment() {
	vec2 q = UV * size_px;
	vec2 land = middle + (q - size_px * 0.5) * per_px;
	float inside = step(0.0, min(min(land.x, land.y), min(1.0 - land.x, 1.0 - land.y)));
	vec2 bend = vec2(textureLod(noise_tex, land * 4.0, 3.0).r, textureLod(noise_tex, land.yx * 4.0 + 0.37, 3.0).r) - 0.5;
	vec4 F = texture(field, land + bend * wild);
	float slope = max(length(vec2(dFdx(F.r), dFdy(F.r))), 0.0005);
	float d = (F.r - 0.5) / slope;                      // picture points from the edge, inside positive
	// the mist: what she has seen, its border frayed by two drifting noises
	float n1 = texture(noise_tex, land * 5.0 + vec2(clock * 0.006, -clock * 0.004)).r;
	float n2 = texture(noise_tex, land * 13.0 + vec2(-clock * 0.011, clock * 0.008)).r;
	float n = n1 * 0.62 + n2 * 0.38;
	vec2 S = cells(land * seen_span);
	float open = smoothstep(0.26, 0.70, S.r + (n - 0.5) * 0.5);
	// where her knowledge ends on open ground: a thinner line, so the part she has seen is a shape even without walls
	float known = S.r + (n1 - 0.5) * 0.34 - 0.40;
	float rim_px = known / max(length(vec2(dFdx(known), dFdy(known))), 0.0008);
	float walk = smoothstep(-0.8, 0.8, d) * inside;
	float line = (1.0 - smoothstep(width * 0.5 - 0.35, width * 0.5 + 0.75, abs(d))) * inside;
	float shade = exp(-abs(d) * 0.34) * inside;          // a dark hem: the line reads on bright ground
	float glow = exp(-max(d, 0.0) * 0.16) * walk;        // light falls inward from the line
	float rim = (1.0 - smoothstep(0.7, 2.3, abs(rim_px - 1.2))) * walk * mix(0.86, 0.34, veil);
	float rim_glow = exp(-max(rim_px, 0.0) * 0.07) * walk * smoothstep(-1.0, 1.0, rim_px);
	vec3 ground = mix(floor_col.rgb, path_col.rgb, smoothstep(0.2, 0.7, F.g) * mix(0.55, 0.45, veil));
	ground = mix(ground, boss_col.rgb, smoothstep(0.3, 0.7, F.b) * 0.8);
	float ga = walk * (0.22 + 0.24 * glow + 0.16 * rim_glow + 0.13 * smoothstep(0.2, 0.7, F.g) + 0.12 * smoothstep(0.3, 0.7, F.b)) * mix(1.0, 2.5, veil);
	// from the back to the front: hem, ground, line
	vec3 c = vec3(0.015, 0.02, 0.04);
	float a = max(shade * 0.7, walk * mix(0.26, 0.36, veil));
	c = mix(c, ground, ga / max(ga + a * (1.0 - ga), 0.001));
	a = ga + a * (1.0 - ga);
	c = mix(c, line_col.rgb, line * line_col.a / max(line * line_col.a + a * (1.0 - line * line_col.a), 0.001));
	a = line * line_col.a + a * (1.0 - line * line_col.a);
	a *= open;
	c = mix(c, line_col.rgb, rim / max(rim + a * (1.0 - rim), 0.001));
	a = rim + a * (1.0 - rim);
	// the mist itself
	float body = smoothstep(0.30, 0.78, n);
	float band = smoothstep(0.0, 0.9, S.g + (n - 0.5) * 0.3);
	float m = (1.0 - open) * mix(band * (0.34 + 0.52 * body), 0.42 + 0.30 * body, veil);
	vec3 mc = mix(mist_col.rgb * 0.34, mist_col.rgb * mix(1.0, 0.62, veil), body * mix(1.0, 0.7, veil));
	vec2 border = min(land, 1.0 - land) / per_px;       // picture points from the end of the land: the mist runs out past it
	m *= mix(smoothstep(-110.0, 0.0, min(border.x, border.y)), 1.0, veil);
	c = mix(c, mc, m / max(m + a * (1.0 - m), 0.001));
	a = m + a * (1.0 - m);
	if (veil < 0.5) {                                   // over the game: it thins out at the rim and round the HUD
		vec2 e = min(q, size_px - q);
		a *= smoothstep(0.0, 90.0, min(e.x, e.y));
		for (int i = 0; i < 4; i++) {
			vec4 k = keep_off[i];
			if (k.z > k.x) {
				vec2 o = max(max(k.xy - q, q - k.zw), vec2(0.0));
				a *= smoothstep(0.0, 70.0, length(o));
			}
		}
	}
	COLOR = vec4(c, a * strength);
}
