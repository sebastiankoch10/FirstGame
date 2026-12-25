// Moving smoke, fire and dust (25.12.2026): 64 pictures of a computed gas (tests/tools/vfx, Blender), 8 x 8, row by
// row. The picture holds no colours, so every element dyes the same matter: red light from above left on it, green
// light from below, blue how hot it burns, alpha how much it covers.
uniform sampler2D tex : filter_linear_mipmap, repeat_disable;
uniform vec3 air = vec3(1.0);      // the light of the world on the smoke (FxMatter.lit_by)
uniform float golden = 0.0;        // 1: a warm fire stays golden in its heart instead of turning pale (her spells)

vec4 _matter_cell(vec2 uv, float i) {
	return texture(tex, (vec2(mod(i, 8.0), floor(i / 8.0)) + clamp(uv, 0.006, 0.994)) / 8.0);
}

// The matter at a share 0..1 of its sequence; looped: any time, one turn a whole number. Two pictures fade into each other.
vec4 matter(vec2 uv, float at, bool looped) {
	float f = looped ? fract(at) * 64.0 : clamp(at, 0.0, 1.0) * 63.0;
	float i = min(floor(f), 63.0);
	return mix(_matter_cell(uv, i), _matter_cell(uv, looped ? mod(i + 1.0, 64.0) : min(i + 1.0, 63.0)), f - i);
}

// Smoke in a colour: cool in its shade, warm where the light falls, in soft steps as a brush lays them.
vec3 matter_smoke(vec4 m, vec3 col) {
	float s = m.r * 3.0;
	float l = mix(m.r, (floor(s) + smoothstep(0.3, 0.7, fract(s))) / 3.0, 0.55);
	return (mix(col * vec3(0.40, 0.42, 0.52), col * vec3(1.32, 1.28, 1.2), l) + col * m.g * 0.12) * air;
}

// Fire in a colour: a deep rim, a full body, a pale heart that does not burn out.
vec3 matter_fire(float heat, vec3 col) {
	float top = max(max(col.r, col.g), max(col.b, 0.001));
	vec3 hue = col / top;
	vec3 c = mix(hue * hue * 0.45, hue * 1.1, smoothstep(0.08, 0.55, heat));
	vec3 heart = mix(vec3(1.0, 0.86, 0.62), vec3(1.0, 0.70, 0.16), golden * step(hue.b * 2.0, hue.r));
	return mix(c, mix(hue, heart, 0.45 + 0.2 * golden) * 1.25, smoothstep(0.62, 1.0, heat));
}
