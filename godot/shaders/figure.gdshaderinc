// The shared body of the figure shaders: figure.gdshader (pixel figures), figure_painted.gdshader (painted figures,
// which define PAINTED before they include this file) and figure_painted_edge.gdshader (PAINTED and EDGE: their soft rim).
// figure_cut.gdshader (PAINTED and CUT: the heads of the Chor) cuts the picture at a water line: INSTANCE_CUSTOM.w is
// then the line in art pixels below the foot instead of a lift; figure_glow.gdshader (CUT and GLOW) draws the white of
// a picture in the colour COLOR.rgb, as strong as its cover and INSTANCE_CUSTOM.z. figure_living.gdshader (PAINTED and
// LIVING: the Samurai) bends and joins its picture in figure_living.gdshaderinc, lights it by the slope of its surface and
// stands upright in the shadow map (figure_shadow.gdshader is what throws her shadow).
#ifdef LIVING
#include "res://shaders/figure_living.gdshaderinc"
uniform float relief = 1.0;                      // 0: flat like every other figure, 1: light shows the form
uniform vec3 to_sun = vec3(0.0, 1.0, 0.0);       // world direction to sun or moon
uniform vec3 stand_right = vec3(1.0, 0.0, 0.0);  // her upright sheet runs along this line on the ground
varying vec2 v_at;
varying vec2 v_from;
varying float v_turn;
varying float v_running;
varying vec3 v_stand;
#endif
#ifdef PAINTED
uniform sampler2D atlas : source_color, filter_linear, repeat_disable;
#else
uniform sampler2D atlas : source_color, filter_nearest, repeat_disable;
#endif
uniform vec2 cell = vec2(160.0, 160.0);
uniform vec2 origin = vec2(80.0, 145.0);
uniform vec2 grid = vec2(25.0, 10.0);
uniform float px_scale = 2.0;      // screen pixels per art pixel at 1080 lines
uniform float texels = 1.0;        // image pixels per art pixel: 1 for a pixel figure, 2 for a painted one drawn at half size
uniform float pull = 0.5;          // metres toward the camera: feet and blade tips stay above the floor
uniform float self_light = 0.3;    // share of the own colours that never goes dark
uniform float light_gain = 1.0;
uniform float light_cap = 1.25;   // lamps and effect lights add up to no more than this: a pale figure never burns out white
uniform float light_hue = 1.0;     // how much of the hue of a light falls on the figure: the heroine takes less, so a red hit leaves her her colours
uniform float wade_px = 6.0;
uniform vec4 water_tint : source_color = vec4(0.05, 0.13, 0.2, 0.6);
uniform vec4 rim_color : source_color = vec4(1.0, 0.66, 0.2, 1.0);   // outline of an elite, the leader of a yellow pack
uniform vec4 rim_blue : source_color = vec4(0.16, 0.42, 1.0, 1.0);    // ... of a blue pack

varying vec2 v_uv;
varying vec2 v_px;
varying float v_flash;
varying float v_dissolve;
varying vec3 v_tint;
varying float v_wade;
varying float v_row;
varying float v_rim;
varying vec2 v_cell0;
varying float v_cut;

void vertex() {
	// INSTANCE_CUSTOM: frame + dissolve * 0.9, mirrored (+2: wading, +4: outline of an elite, +16: of a blue pack,
	// +20: of the followers of a yellow one), white flash, lift in art pixels. COLOR: tint, a = tilt (radians). The scale of the instance transform is the drawn size of the figure.
	float fr = floor(INSTANCE_CUSTOM.x + 0.0001);
	v_dissolve = (INSTANCE_CUSTOM.x - fr) / 0.9;
	float bits = floor(INSTANCE_CUSTOM.y + 0.5);
	float flip = mod(bits, 2.0);
	v_wade = mod(floor(bits / 2.0), 2.0);
	v_rim = mod(floor(bits / 4.0), 2.0) + 2.0 * mod(floor(bits / 16.0), 2.0);
	float size = length(MODEL_MATRIX[0].xyz);
	v_flash = INSTANCE_CUSTOM.z;
	v_tint = COLOR.rgb;
	vec2 q = UV;
#ifdef LIVING
	q = (q * (cell + 2.0 * LIVING_PAD) - LIVING_PAD) / cell;
	v_at = q * cell;
	v_running = step(7.5, bits);
	v_turn = 1.0 - 2.0 * flip;
#endif
	float col = mod(fr, grid.x);
	float row = floor(fr / grid.x + 0.0001);
	v_uv = (vec2(col, row) + q) / grid;
	v_cell0 = vec2(col, row) / grid;
	v_px = floor(q * cell / texels) + fr * 7.0;
	v_row = q.y * cell.y;
	vec2 off = vec2(q.x * cell.x - origin.x, origin.y - q.y * cell.y);      // art pixels right / up from the foot
	off.x *= 1.0 - 2.0 * flip;         // a mirrored figure turns around its foot, wherever the foot is in the cell
#ifdef LIVING
	off += torso_shift * v_running;
	v_from = off;
	v_row = origin.y - off.y;
#endif
	float tilt = COLOR.a;
	off = vec2(off.x * cos(tilt) + off.y * sin(tilt), -off.x * sin(tilt) + off.y * cos(tilt));
	off *= size;
#ifdef CUT
	v_cut = origin.y + INSTANCE_CUSTOM.w * texels;   // image row of the water line
#else
	off.y += INSTANCE_CUSTOM.w;
#endif
	vec3 foot = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
#ifdef LIVING
	// where this part of her stands in truth: upright over the foot (96 image pixels a metre), a hand toward the sun, so
	// that her own shadow never falls on her
	v_stand = foot + (VIEW_MATRIX * vec4((stand_right * off.x + vec3(0.0, max(off.y, 2.0), 0.0)) / 48.0 + to_sun * 0.24, 0.0)).xyz;
#endif
	foot *= 1.0 - pull / max(pull + 0.01, length(foot));
	float px_world = -foot.z * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);
	VERTEX = foot + vec3(off * px_scale * (VIEWPORT_SIZE.y / 1080.0) * px_world, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
}

#ifdef LIVING
// how bright a part of her is by the way it faces, against a flat figure under the same light: 1 on the whole (measured
// in films with and without, EVEN makes up for the sides that turn away)
const float EVEN = 1.08;

float in_air(float face) {
	return mix(0.58, 1.4, smoothstep(-0.35, 0.95, face));
}

float in_light(float face) {
	return mix(0.72, 1.18, smoothstep(-0.35, 0.9, face));
}
#endif

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

#ifdef ECHO
float soft_noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

float cover(vec2 off) {              // of the picture, `off` image pixels aside, never out of its cell
	vec2 one = 1.0 / (grid * cell);
	return texture(atlas, clamp(v_uv + off * one, v_cell0 + 0.5 * one, v_cell0 + 1.0 / grid - 0.5 * one)).a;
}
#endif

void fragment() {
#ifdef BEHIND
	DEPTH = depth_round_hero(FRAGCOORD.z, VERTEX.z, SCREEN_UV, PROJECTION_MATRIX);
#endif
#ifdef LIVING
	vec3 slope;
	vec4 c = living(atlas, v_at, cell, origin, v_cell0, grid, v_from, v_turn, v_running, slope);
	NORMAL = slope;
	LIGHT_VERTEX = v_stand;
#else
	vec4 c = texture(atlas, v_uv);
#endif
	if (hash21(floor(v_px)) < v_dissolve) {
		discard;
	}
#ifdef ECHO
#if defined(STILL)
	// who stands with the clock: from its own colours (INSTANCE_CUSTOM.z 0) to a pale violet shape one sees through (1)
	if (c.a < 0.2) {
		discard;
	}
	float grey = dot(c.rgb, vec3(0.3, 0.59, 0.11));
	vec3 pale = v_tint * mix(0.10, 0.92, smoothstep(0.01, 0.5, grey));
	ALBEDO = mix(c.rgb * 0.8, pale, v_flash);
	ALPHA = clamp(c.a * 1.6, 0.0, 1.0) * mix(1.0, 0.52, v_flash);
#elif defined(HALO)
	float near_a = 0.0, far_a = 0.0;
	for (int i = 0; i < 12; i++) {
		vec2 way = vec2(cos(float(i) * 0.5236), sin(float(i) * 0.5236));
		vec2 between = vec2(cos(float(i) * 0.5236 + 0.2618), sin(float(i) * 0.5236 + 0.2618));
		near_a += (cover(way * 3.0) + cover(between * 6.0)) / 24.0;
		far_a += (cover(way * 9.5) + cover(between * 13.0)) / 24.0;
	}
	ALBEDO = v_tint * (1.0 + 1.6 * near_a);
	ALPHA = clamp((near_a * 0.62 + far_a * 0.42) * v_flash, 0.0, 1.0);
#else
	float gone = abs(v_flash);
	vec2 at = (v_uv - v_cell0) * grid * cell;                                    // image pixels in its cell
	float cut = (at.y - origin.y + 84.0) + (at.x - origin.x) * 0.55;             // from the slope of the cut, above it negative
	if (cut * sign(v_flash) > 0.0 || c.a < 0.03) {
		discard;
	}
	float n = soft_noise(at * 0.085) * 0.65 + soft_noise(at * 0.24 + 7.0) * 0.35;
	float left = n * 0.62 + clamp(abs(cut) / 120.0, 0.0, 1.0) * 0.52 - smoothstep(0.26, 1.0, gone) * 1.2;
	if (left < 0.0) {
		discard;
	}
	float lum = dot(c.rgb, vec3(0.3, 0.59, 0.11));
	vec3 silk = mix(vec3(0.16, 0.004, 0.012), vec3(0.80, 0.13, 0.09), smoothstep(0.01, 0.9, lum));     // red silk: it stands out of a dark crowd
	silk = mix(silk, c.rgb * 0.8, 0.18 * (1.0 - gone));
	float rim = 0.0;                   // the outer edge only: past a small gap in the drawing there is more of her
	for (int i = 0; i < 4; i++) {
		vec2 way = vec2(cos(float(i) * 1.5708), sin(float(i) * 1.5708));
		rim = max(rim, 1.0 - max(cover(way * 3.0), max(cover(way * 9.0), cover(way * 16.0))));
	}
	float burn = exp(-left * 13.0) * smoothstep(0.18, 0.34, gone);
	float slit = exp(-abs(cut) * 0.32) * (1.0 - smoothstep(0.0, 0.55, gone));
	ALBEDO = silk + v_tint * (rim * 1.5 + burn * 2.6) + mix(v_tint, vec3(1.0, 0.92, 0.8), 0.7) * slit * 3.0;
	ALPHA = clamp(c.a * 1.6, 0.0, 1.0) * smoothstep(0.0, 0.05, left) * (1.0 - smoothstep(0.75, 1.0, gone)) * 0.94;
#endif
#else
#ifdef CUT
	if (v_row > v_cut) {
		discard;
	}
#endif
#ifdef GLOW
	if (c.a < 0.02) {
		discard;
	}
	ALBEDO = v_tint;
	ALPHA = c.a * clamp(v_flash, 0.0, 1.0);
#else
	bool body = c.a >= 0.5;
#ifdef EDGE
	// the soft edge of a painted figure, drawn after everything solid: only the thin rim the solid pass cut away
	if (body || c.a < 0.03 || v_rim > 0.5) {
		discard;
	}
	body = true;
	ALPHA = c.a * 2.0;
#endif
	if (!body) {
		// the outline of an elite: an empty pixel next to a painted one of the same cell
		if (v_rim < 0.5) {
			discard;
		}
		vec2 px = texels / (grid * cell);
		vec2 lo = v_cell0 + 0.5 / (grid * cell);
		vec2 hi = v_cell0 + 1.0 / grid - 0.5 / (grid * cell);
		float near = texture(atlas, clamp(v_uv + vec2(px.x, 0.0), lo, hi)).a + texture(atlas, clamp(v_uv - vec2(px.x, 0.0), lo, hi)).a
			+ texture(atlas, clamp(v_uv + vec2(0.0, px.y), lo, hi)).a + texture(atlas, clamp(v_uv - vec2(0.0, px.y), lo, hi)).a;
#ifdef PAINTED
		// a painted edge is round: the corners of the line are filled too
		near += texture(atlas, clamp(v_uv + px * 0.7, lo, hi)).a + texture(atlas, clamp(v_uv - px * 0.7, lo, hi)).a
			+ texture(atlas, clamp(v_uv + vec2(px.x, -px.y) * 0.7, lo, hi)).a + texture(atlas, clamp(v_uv + vec2(-px.x, px.y) * 0.7, lo, hi)).a;
#endif
		if (near < 0.5 && v_rim > 1.5) {       // a pack must be told from the horde at a glance: its line is twice as wide
			vec2 p2 = px * 2.0;
			near = texture(atlas, clamp(v_uv + vec2(p2.x, 0.0), lo, hi)).a + texture(atlas, clamp(v_uv - vec2(p2.x, 0.0), lo, hi)).a
				+ texture(atlas, clamp(v_uv + vec2(0.0, p2.y), lo, hi)).a + texture(atlas, clamp(v_uv - vec2(0.0, p2.y), lo, hi)).a;
		}
		if (near < 0.5) {
			discard;
		}
		ALBEDO = vec3(0.0);
		EMISSION = v_rim < 1.5 ? rim_color.rgb * 1.6 : (v_rim < 2.5 ? rim_blue.rgb * 2.2 : rim_color.rgb * vec3(0.62, 0.50, 0.40));
		ROUGHNESS = 1.0;
	} else {
	vec3 base = c.rgb * v_tint;
#ifdef LIVING
	// the air shows the form too, a little warmer toward the sun and cooler away from it: bright halls and dark cellars
	// would wash it out if only the sun did
	vec3 sun = normalize((VIEW_MATRIX * vec4(to_sun, 0.0)).xyz);
	float sunny = clamp(EVEN * in_air(dot(slope, sun)) / in_air(sun.z), 0.76, 1.75);      // her dark clothes never sink into black
	vec3 tone = mix(vec3(0.95, 1.0, 1.14), vec3(1.04, 1.0, 0.95), smoothstep(0.7, 1.3, sunny));
	base *= mix(vec3(1.0), tone * sunny * (1.0 + 0.1 * slope.y), relief);
#endif
	// ankle-deep in the water of the court: what stands below the water line takes the colour of the water
	base = mix(base, water_tint.rgb, v_wade * step(origin.y - wade_px * texels, v_row) * water_tint.a);
	// a hit shows as a white figure of fixed brightness: lights around it must not blow it up. The dark pixels of the
	// figure stay a step darker, so its form reads and a struck crowd does not melt into one white patch
	float fl = clamp(v_flash, 0.0, 1.0);
	float form = mix(0.5, 1.0, smoothstep(0.04, 0.5, dot(c.rgb, vec3(0.3, 0.59, 0.11))));
	ALBEDO = base * (1.0 - fl * 0.9);
	EMISSION = base * self_light * (1.0 - fl) + vec3(0.98, 0.95, 0.9) * fl * 0.95 * form;
	ROUGHNESS = 1.0;
	}
#endif
#endif
}

#ifndef ECHO
#ifndef GLOW
void light() {
	vec3 lit = mix(vec3(dot(LIGHT_COLOR, vec3(0.3, 0.59, 0.11))), LIGHT_COLOR, light_hue);
#ifdef LIVING
	// light shows the form: more on what faces it, less on what turns away (as bright as a flat figure on the whole), a
	// bright rim where it comes from behind
	float face = dot(normalize(NORMAL), normalize(LIGHT));
	float edge = 1.0 - clamp(NORMAL.z, 0.0, 1.0);
	float k = mix(1.0, in_light(face) / in_light(normalize(LIGHT).z) + 0.6 * edge * edge * max(face, 0.0), relief);
	DIFFUSE_LIGHT = min(DIFFUSE_LIGHT + ATTENUATION * lit / PI * light_gain * k, vec3(light_cap * mix(1.0, 1.3, relief)));
#else
	DIFFUSE_LIGHT = min(DIFFUSE_LIGHT + ATTENUATION * lit / PI * light_gain, vec3(light_cap));
#endif
}
#endif
#endif
