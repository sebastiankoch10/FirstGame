// The painted necks of the Chor (user 24.12.2026): a strip of painted skin bent along the curve of each neck, always
// facing the camera (scripts/view/hydra_view.gd builds the mesh in world coordinates). UV: across the strip, along it
// (it runs back and forth, fixed to the head, so a neck that stretches comes out of its collar). UV2: height over the
// floor (metres) of this edge of it, shade. Below the water nothing is drawn. EDGE: the soft rim, a second pass.
uniform sampler2D strip : source_color, filter_linear_mipmap, repeat_disable;
uniform float water_h = 0.0;      // height of the water over the floor (metres)
uniform float flash = 0.0;
uniform float self_light = 0.3;
uniform float light_cap = 1.25;
varying float v_h;
varying float v_shade;

void vertex() {
	v_h = UV2.x;
	v_shade = UV2.y;
}

void fragment() {
	// where it goes into the water: a thin lapping rim of foam (screen pixels), not a cut
	float lap = (v_h - water_h) / max(fwidth(v_h), 1e-5) - 2.5 - 1.6 * sin(UV.x * 9.0 + TIME * 4.0) - 1.1 * sin(UV.x * 23.0 - TIME * 6.0);
	if (lap < 0.0) {
		discard;
	}
	vec4 c = texture(strip, vec2(UV.x, abs(mod(UV.y, 2.0) - 1.0)));
#ifdef EDGE
	if (c.a >= 0.5 || c.a < 0.03) {
		discard;
	}
	ALPHA = c.a * 2.0;
#else
	if (c.a < 0.5) {
		discard;
	}
#endif
	vec3 base = c.rgb * v_shade;
	base = mix(base, vec3(0.30, 0.52, 0.80), 0.75 * (1.0 - smoothstep(1.5, 5.0, lap)));
	base *= mix(0.45, 1.0, smoothstep(3.0, 26.0, lap));
	float form = mix(0.5, 1.0, smoothstep(0.04, 0.5, dot(c.rgb, vec3(0.3, 0.59, 0.11))));
	ALBEDO = base * (1.0 - flash * 0.9);
	EMISSION = base * self_light * (1.0 - flash) + vec3(0.98, 0.95, 0.9) * flash * 0.95 * form;
	NORMAL = vec3(0.0, 0.0, 1.0);
	ROUGHNESS = 1.0;
}

void light() {
	DIFFUSE_LIGHT = min(DIFFUSE_LIGHT + ATTENUATION * LIGHT_COLOR / PI, vec3(light_cap));
}
