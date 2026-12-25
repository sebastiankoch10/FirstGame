// A creature that swims in the depth of a world, seen from above (DepthView): a soft body of light that winds as it
// goes, with fins and a long veil of a tail. UV.y runs from its head (0) to the end of its tail (1).
// INSTANCE_CUSTOM: phase, speed of the winding, kind (0 carp, 1 ray), presence. COLOR: its light.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

varying vec4 data;

void vertex() {
	data = INSTANCE_CUSTOM;
}

float bump(float x, float at, float w) {
	float d = (x - at) / w;
	return exp(-d * d);
}

void fragment() {
	float y = UV.y;
	float wind = sin(y * 6.0 - TIME * data.y + data.x) * 0.13 * smoothstep(0.1, 1.0, y);
	float x = (UV.x * 2.0 - 1.0) - wind;
	float w;
	float fins;
	if (data.z < 0.5) {                                 // a carp: a full body, two pairs of fins, a split veil
		w = 0.02 + 0.24 * bump(y, 0.26, 0.17) + 0.07 * bump(y, 0.5, 0.16);
		fins = bump(y, 0.33, 0.05) * smoothstep(0.62, 0.2, abs(x)) * 0.5 + bump(y, 0.56, 0.04) * smoothstep(0.38, 0.1, abs(x)) * 0.35;
		fins += smoothstep(0.62, 0.78, y) * (1.0 - smoothstep(0.86, 1.0, y)) * bump(abs(x), 0.1 + (y - 0.6) * 0.6, 0.12) * 0.7;
	} else {                                            // a ray: wide wings that beat, a thin tail
		float beat = 0.72 + 0.16 * sin(TIME * data.y * 0.5 + data.x);
		w = 0.02 + beat * bump(y, 0.3, 0.13);
		fins = bump(x, 0.0, 0.035) * smoothstep(0.4, 0.5, y) * (1.0 - smoothstep(0.8, 1.0, y));
	}
	float body = 1.0 - smoothstep(w * 0.35, w, abs(x));
	float spine = bump(x, 0.0, 0.05) * body;
	float a = (body * 0.55 + fins + spine * 0.7) * smoothstep(0.0, 0.05, y) * (1.0 - smoothstep(0.93, 1.0, y));
	ALBEDO = COLOR.rgb * (0.7 + spine);
	ALPHA = clamp(a, 0.0, 1.0) * data.w;
}
