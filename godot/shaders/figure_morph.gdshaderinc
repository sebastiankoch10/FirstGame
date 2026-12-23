// The shared body of figure_morph.gdshader and figure_morph_edge.gdshader (EDGE: its soft rim): a big painted figure
// that moves without drawn in-between pictures (the dragon Aschenfluegel, view/dragon_figure.gd). Every key pose is one
// picture with named points (mouth, wing tips, feet ...). The points move every frame; the picture follows them, and in
// a change of pose the old and the new picture follow the same points while one fades into the other. Flat 2D: only
// the place where a picture is read moves. Placed in the world like figure.gdshaderinc.
const int POINTS = 14;

uniform sampler2D atlas : source_color, filter_linear, repeat_disable;
uniform vec4 rect_a = vec4(0.0);            // the picture of a pose in the atlas: x, y, w, h in image pixels
uniform vec4 rect_b = vec4(0.0);
uniform vec4 foot_a = vec4(0.0);            // its foot inside the picture, z: 1 if it is shown mirrored; w of b: its share
uniform vec4 foot_b = vec4(0.0);
uniform vec4 pts_a[POINTS];                 // xy: where the point is now, zw: what base leaves over to its place in the
uniform vec4 pts_b[POINTS];                 // picture; image pixels right / up from the foot
uniform vec4 base_a = vec4(1.0, 0.0, 0.0, 1.0);    // the turn and stretch of the whole body on its way into another
uniform vec4 base_b = vec4(1.0, 0.0, 0.0, 1.0);    // pose (two columns) and its shift, from the figure into the picture
uniform vec2 shift_a = vec2(0.0);
uniform vec2 shift_b = vec2(0.0);
uniform vec4 box = vec4(-640.0, -140.0, 1280.0, 1000.0);   // the drawn area around the foot
uniform float lift = 0.0;                   // image pixels over the ground
uniform float flash = 0.0;
uniform float dissolve = 0.0;
uniform float embers = 0.5;                 // how strong its glowing cracks and wing edges shine
uniform vec4 heat = vec4(0.0);              // xy: middle of a second glow (breast, mouth), z: its size, w: its strength
uniform float pull = 0.5;                   // metres toward the camera, as every figure
uniform float self_light = 0.3;
uniform float light_cap = 1.25;
uniform float vivid = 1.25;                 // its colours against the haze and the colour grading of the arena

varying vec2 v_a;
varying vec2 v_b;
varying vec2 v_off;

// Where the picture is read for a point of the figure: the body moves as a whole, and every named point pulls its
// surroundings along.
vec2 source(vec2 p, vec4 pts[POINTS], vec4 base, vec2 shift) {
	vec2 sum = vec2(0.0);
	float all = 0.0;
	for (int i = 0; i < POINTS; i++) {
		vec2 d = p - pts[i].xy;
		float w = 1.0 / (dot(d, d) + 500.0);
		w *= w;
		sum += pts[i].zw * w;
		all += w;
	}
	return mat2(base.xy, base.zw) * p + shift + sum / all;
}

void vertex() {
	vec2 off = vec2(box.x + UV.x * box.z, box.y + (1.0 - UV.y) * box.w);
	v_off = off;
	v_a = source(off, pts_a, base_a, shift_a);
	v_b = source(off, pts_b, base_b, shift_b);
	off.y += lift;
	vec3 foot = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	// unlike the small figures it keeps its size in the world, not on the screen: so big an animal shrinks with the
	// ground far off, and its jaws stay where its fire starts (two image pixels per world unit, 48 units per metre)
	float near = 1.0 - pull / max(pull + 0.01, length(foot));
	foot *= near;
	vec2 out_m = off * near / 96.0;
	VERTEX = foot + vec3(out_m, 0.0);
	// what lies below its foot in the picture (the front feet of the view from above) stands on the ground before it,
	// so it comes nearer along its ray: the picture stays, the ground does not cut the claws off; what lies above it
	// comes nearer too, as if it stood upright (tan of the camera's pitch), else its head sank into the wall behind it
	VERTEX *= 1.0 - (max(out_m.y, 0.0) * 1.28 - min(out_m.y, 0.0) * 0.86) / max(-foot.z, 1.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
}

vec4 picture(vec2 p, vec4 rect, vec4 foot) {
	vec2 q = foot.xy + vec2(p.x * (1.0 - 2.0 * step(0.5, foot.z)), -p.y);
	if (q.x < 1.0 || q.y < 1.0 || q.x > rect.z - 1.0 || q.y > rect.w - 1.0) {
		return vec4(0.0);
	}
	vec4 c = textureLod(atlas, (rect.xy + q) / vec2(textureSize(atlas, 0)), 0.0);
	// a mirrored picture keeps its light from the upper left
	c.rgb *= 1.0 - 0.13 * step(0.5, foot.z) * clamp(p.x / 260.0, -1.0, 1.0);
	return vec4(c.rgb * c.a, c.a);
}

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	float t = foot_b.w;
	vec4 c = t < 0.999 ? picture(v_a, rect_a, foot_a) : vec4(0.0);
	if (t > 0.001) {
		c = mix(c, picture(v_b, rect_b, foot_b), t);
	}
	if (c.a < 0.03 || hash21(floor(v_off)) < dissolve) {
		discard;
	}
	c.rgb /= c.a;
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
	float form = mix(0.5, 1.0, smoothstep(0.04, 0.5, dot(c.rgb, vec3(0.3, 0.59, 0.11))));
	c.rgb = max(mix(vec3(dot(c.rgb, vec3(0.3, 0.59, 0.11))), c.rgb, vivid), vec3(0.0));
	ALBEDO = c.rgb * (1.0 - fl * 0.9);
	// what is painted glowing really glows: embers by their colour, more where its heat gathers
	float ember = smoothstep(0.18, 0.5, c.r - c.b) * smoothstep(0.35, 0.75, c.r);
	vec2 h = (v_off - heat.xy) / max(heat.z, 1.0);
	float near = heat.w * exp(-dot(h, h) * 2.0);
	vec3 glow = c.rgb * ember * (embers + near * 2.2) + vec3(1.0, 0.36, 0.08) * near * 0.16;
	EMISSION = (c.rgb * self_light + glow) * (1.0 - fl) + vec3(0.98, 0.95, 0.9) * fl * 0.95 * form;
	ROUGHNESS = 1.0;
}

void light() {
	// coloured lamps only tint it: under violet and orange light its green would turn grey
	vec3 lamp = mix(LIGHT_COLOR, vec3(dot(LIGHT_COLOR, vec3(0.3, 0.59, 0.11))), 0.75);
	DIFFUSE_LIGHT = min(DIFFUSE_LIGHT + ATTENUATION * lamp / PI, vec3(light_cap));
}
