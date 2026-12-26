// The shared body of figure_pieces.gdshader, figure_pieces_edge.gdshader (EDGE: its soft rim)
// and figure_pieces_glow.gdshader (GLOW: the halo of the light in his helmet): a big painted figure put
// together out of cut pieces (the Erzrivale, view/rival_figure.gd). The net comes ready every frame: VERTEX.xy is the place
// in the picture, image pixels right / up from his feet, VERTEX.z the layer of the piece, COLOR.r the light in his helmet
// (a quarter of it), COLOR.b 0 where a blade goes into the ground, UV2 the way from that light. Flat 2D, placed in the world like figure_morph.gdshaderinc.
uniform sampler2D atlas : source_color, filter_linear, repeat_disable;
uniform float lift = 0.0;                   // image pixels over the ground
uniform float flash = 0.0;
uniform float dissolve = 0.0;
uniform float pull = 0.5;                   // metres toward the camera, as every figure
uniform float self_light = 0.34;
uniform float light_cap = 1.25;
uniform float vivid = 1.2;
uniform float shadows = 0.78;               // under 1: what is painted dark comes up

varying vec2 v_off;

void vertex() {
	vec2 off = VERTEX.xy;
	float layer = VERTEX.z;
	v_off = off;
	off.y += lift;
	vec3 foot = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float near = 1.0 - pull / max(pull + 0.01, length(foot));
	foot *= near;
	vec2 out_m = off * near / 96.0;          // two image pixels per world unit, 48 units per metre
	VERTEX = foot + vec3(out_m, 0.0);
	// upright: a true plane, so a big plain piece and the fine net of the cape keep their layers
	VERTEX /= 1.0 + (max(out_m.y, 0.0) * 1.28 - min(out_m.y, 0.0) * 0.86) / max(-foot.z, 1.0);
	VERTEX *= 1.0 - layer * 0.0006;          // a nearer piece lies over a farther one
	NORMAL = vec3(0.0, 0.0, 1.0);
}

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

#ifdef GLOW
// The light that stands round his helmet: a soft halo, and a thin cross of rays while it flares.
void fragment() {
	float power = COLOR.r * 4.0;
	float r = length(UV2);
	float soft = 1.0 - smoothstep(60.0, 170.0, r);
	float halo = exp(-r / 30.0) * 0.16 * power;
	float rays = (exp(-abs(UV2.y) / 1.6 - abs(UV2.x) / 46.0) + exp(-abs(UV2.x) / 1.6 - abs(UV2.y) / 24.0)) * smoothstep(1.05, 1.9, power) * 0.8 * step(0.9, COLOR.g);      // seen from behind only the halo
	ALBEDO = vec3(0.80, 0.90, 1.0) * (halo + rays) * soft * COLOR.g * (1.0 - dissolve);
}
#else
void fragment() {
	vec4 c = textureLod(atlas, UV, 0.0);
	if (c.a < 0.03 || hash21(floor(v_off)) < dissolve) {
		discard;
	}
	// a blade in the ground ends in torn earth, not in a clean cut
	float x = v_off.x / 7.0;
	float earth = mix(hash21(vec2(floor(x), 3.0)), hash21(vec2(floor(x) + 1.0, 3.0)), smoothstep(0.0, 1.0, fract(x)));
	float deep = 1.0 - COLOR.b;
	if (deep > 1.0 - 0.28 * earth) {
		discard;
	}
#ifdef EDGE
	if (c.a >= 0.5) {
		discard;
	}
	ALPHA = c.a * 2.0;
#else
	if (c.a < 0.5) {
		discard;
	}
#endif
	float fl = clamp(flash, 0.0, 1.0);
	float grey = dot(c.rgb, vec3(0.3, 0.59, 0.11));
	float form = mix(0.5, 1.0, smoothstep(0.04, 0.5, grey));
	c.rgb = max(mix(vec3(grey), c.rgb, vivid), vec3(0.0));
	c.rgb = pow(c.rgb, vec3(shadows)) + vec3(0.0035, 0.0045, 0.007);      // black iron in a dark place: its plates stay readable
	c.rgb *= 1.0 - 0.75 * smoothstep(0.35, 0.95, deep + 0.2 * earth);
	// the one light in his helmet: it goes out when he sleeps and flares up before a blow
	float power = COLOR.r * 4.0;
	float here = 1.0 - smoothstep(20.0, 30.0, length(UV2));
	float white = here * smoothstep(0.3, 0.8, grey);
	c.rgb *= 1.0 - white * (1.0 - min(power, 1.0)) * 0.96;
	float shine = exp(-dot(UV2, UV2) / 2600.0) * max(power - 0.15, 0.0) * step(length(UV2), 900.0) * 0.4;
	ALBEDO = c.rgb * (1.0 - fl * 0.9);
	EMISSION = (c.rgb * (self_light + shine * vec3(1.0, 1.15, 1.35)) + white * power * vec3(1.35, 1.45, 1.6)) * (1.0 - fl)
		+ vec3(0.98, 0.95, 0.9) * fl * 0.95 * form;
	ROUGHNESS = 1.0;
}

void light() {
	vec3 lamp = mix(LIGHT_COLOR, vec3(dot(LIGHT_COLOR, vec3(0.3, 0.59, 0.11))), 0.6);
	DIFFUSE_LIGHT = min(DIFFUSE_LIGHT + ATTENUATION * lamp / PI, vec3(light_cap));
}
#endif
