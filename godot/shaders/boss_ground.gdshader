// What a boss attack does to the ground (BossCraft; Boss-Design E6): before the blow the element itself shows where it
// will come (cracks that begin to glow, frost that creeps outwards), then it burns or freezes, and what it did to the
// ground stays (soot with cooling cracks, rime). One instance per place, one draw call for all.
// The quad covers the shape with a rim of `pad` metres. COLOR: r how strongly the place glows now, g how far the
// signs have spread (0..1; 2: it is over, only the trace of it: no bright edge, frayed, dull), b how much the ground has changed (soot, rime), a its own number.
// INSTANCE_CUSTOM: x shape + 8 * matter, y z w by shape: 0 disc; 1 ring (inner share, half gap, gap angle, radians);
// 2 fan (half span); 3 strip (which way the signs run: 0 from its start, 1 from its middle).
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
#include "res://shaders/relief.gdshaderinc"
uniform sampler2D ground_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D plate_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 air = vec3(1.0);
uniform float pad = 0.5;
uniform float slabs = 1.0;         // vast fire, too, breaks the ground into slabs; 0: into winding cracks (the twins)
uniform vec3 hot[16];              // the light of the signs, by matter
uniform vec3 deep[16];             // the ground under the blow
uniform vec4 left[16];             // what stays: its colour, how much it covers
uniform float frost[16];           // 0 the ground cracks, 1 ferns grow over it, 2 it stands in a pool
varying flat vec4 v_col;
varying flat vec4 v_own;
varying vec2 v_at;                 // metres from the middle, along its own axes
varying flat vec2 v_half;          // half its size in metres, without the rim
varying vec3 v_world;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec2 size = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[2].xyz));
	v_at = VERTEX.xz * size;
	v_half = size * 0.5 - vec2(pad);
	v_world = w;
	v_col = COLOR;
	v_own = INSTANCE_CUSTOM;
	VERTEX.y += relief_drape(MODEL_MATRIX, VERTEX);
	vec4 seen = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	POSITION = PROJECTION_MATRIX * seen;
	// it stands where it is, but with the depth of a point 14 cm nearer to the camera: no inlay of the floor and no swell
	// of the ground between two corners hides a warning
	vec4 near = PROJECTION_MATRIX * vec4(seen.xyz * (1.0 - 0.14 / max(length(seen.xyz), 1.0)), 1.0);
	POSITION.z = near.z / near.w * POSITION.w;
}

float away(float a, float b) {
	return abs(mod(a - b + PI, TAU) - PI);
}

void fragment() {
	int kind = int(v_own.x + 0.5);
	int shape = kind % 8;
	int m = kind / 8;
	vec2 p = v_at;
	float n = texture(noise_tex, v_world.xz * 0.21 + v_col.a).r;
	float n2 = texture(noise_tex, v_world.xz * 0.63 - v_col.a * 3.0).g;
	float d;                        // metres inside its edge
	float way;                      // 0..1: how late the signs reach this place
	float r = length(p);
	if (shape == 3) {
		d = min(v_half.x - abs(p.x), v_half.y - abs(p.y));
		way = v_own.y < 0.5 ? p.x / (2.0 * v_half.x) + 0.5 : abs(p.x) / v_half.x;
	} else {
		float R = v_half.x;
		d = R - r;
		way = r / R;
		float a = atan(-p.y, p.x);
		if (shape == 1) {
			float inner = v_own.y * R;
			d = min(d, r - inner);
			way = (r - inner) / max(0.1, R - inner);
			if (v_own.z > 0.0) {
				d = min(d, (away(a, v_own.w) - v_own.z) * r);
			}
		} else if (shape == 2) {
			d = min(d, (v_own.y - abs(a)) * r);
		}
	}
	float ragged = d + (n - 0.5) * 0.52 + (n2 - 0.5) * 0.26;       // the element does not end on a drawn line
	float coarse = texture(noise_tex, v_world.xz * 0.083 + v_col.a * 1.7).r;
	float past = step(1.5, v_col.g);
	float wide = shape == 3 ? min(v_half.x, v_half.y) : (shape == 1 ? v_half.x * (1.0 - v_own.y) * 0.5 : v_half.x);
	float fray = clamp(wide * 0.55, 0.3, 1.0);
	ragged = mix(ragged, d - 0.16 * fray + ((coarse - 0.46) * 2.2 + (n - 0.5) * 0.9) * fray, past);      // a trace has no shape left
	// a vast place is no carpet: it glows in fields, between them dark crust
	float vast = smoothstep(4.6, 7.5, wide);
	float field = mix(1.0, 0.10 + 1.25 * smoothstep(0.36, 0.64, texture(noise_tex, v_world.xz * 0.037 + v_col.a * 2.3).r * 0.65 + coarse * 0.35), vast);
	vec4 g = texture(ground_tex, v_world.xz / 4.6 + v_col.a * 0.37);
	// and all but plain fire and ice break it into great slabs with straight edges: few wide cracks, splinters only
	// beside them, brighter toward its edge than in its middle
	float huge = shape == 1 ? smoothstep(9.0, 12.0, v_half.x) : vast;
	float calm = huge * max(step(1.5, float(m)), slabs * step(float(m), 0.5)) * (1.0 - step(0.5, frost[m]));
	vec4 great = texture(plate_tex, v_world.xz / 13.0 + v_col.a * 0.53);
	float open = smoothstep(0.30, 0.62, texture(noise_tex, v_world.xz * 0.11 + v_col.a * 0.9).g);           // some breaks gape, others stay shut
	float beside = smoothstep(0.30, 0.95, great.r) * open;
	float gap = smoothstep(mix(0.985, 0.84, open), mix(1.02, 0.96, open), great.r);
	float chip = smoothstep(0.90, 0.99, great.g) * smoothstep(0.45, 0.85, great.r) * open;
	float rim = exp(-max(d, 0.0) / 2.6);
	float inside = smoothstep(-0.02, mix(0.10, 0.45, past), ragged);
	if (d < -0.48) {
		discard;
	}
	inside = max(inside, smoothstep(0.93, 0.99, g.r) * smoothstep(-0.46, 0.0, d) * (1.0 - min(frost[m], 1.0)));   // great cracks run on past the edge
	float spread = min(v_col.g, 1.0) * 1.35;
	float here = smoothstep(0.0, 0.22, spread - way * 0.85 - g.b * 0.18);
	float pool = step(1.5, frost[m]);
	float fern = frost[m] * (1.0 - pool);
	float glow = v_col.r;
	// signs: cracks through which it glows, or frost that creeps out with a pale front
	float thin = mix(0.90, 0.72, clamp(glow, 0.0, 1.0));
	float crack = smoothstep(thin, 0.985, g.r) + 0.35 * smoothstep(0.90, 1.0, g.g) * smoothstep(0.35, 0.9, glow);
	crack = mix(crack, (0.95 * gap + 0.45 * chip) * (0.46 + 0.75 * rim), calm);
	crack *= 0.30 + 1.05 * smoothstep(0.34, 0.66, n);                                               // hot patches between dark crust
	float ice = pow(g.a, 1.25) * 1.15 + 0.10;
	ice *= mix(mix(0.42, 1.18, smoothstep(0.36, 0.62, coarse)), 0.30, past);                        // thick and thin, no painted beam
	float sign = mix(crack, ice, fern) * here * inside * field;
	// or a pool that spreads: a slow skin of light and dark, bubbles that swell and burst, a wet gleam
	float w1 = texture(noise_tex, v_world.xz * 0.31 + vec2(TIME * 0.018, -TIME * 0.013)).r;
	float w2 = texture(noise_tex, v_world.xz * 0.74 + vec2(-TIME * 0.03, TIME * 0.021) + w1 * 0.25).g;
	vec2 cell = v_world.xz * 1.9;
	vec2 own = fract(sin(vec2(dot(floor(cell), vec2(12.99, 78.23)), dot(floor(cell), vec2(39.35, 11.14)))) * 43758.5);
	float beat = fract(TIME * (0.35 + 0.4 * own.x) + own.y);
	float br = length(fract(cell) - 0.3 - 0.4 * own) / (0.06 + 0.22 * beat);
	float bubble = (exp(-pow((br - 0.85) / 0.16, 2.0)) + 0.35 * step(br, 0.85)) * (1.0 - smoothstep(0.78, 0.94, beat)) * step(0.45, own.x) * (1.0 - past);
	float skin = smoothstep(0.34, 0.70, w1 * 0.55 + w2 * 0.45);
	float gleam = smoothstep(0.60, 0.74, w2) * smoothstep(0.42, 0.60, w1);
	// far out it is black water: only patches of slime on it still shine
	float slick = mix(1.0, 0.10 + 0.95 * smoothstep(0.47, 0.66, coarse * 0.6 + w1 * 0.4), huge);
	sign = mix(sign, (0.16 + 0.42 * skin + 0.55 * bubble) * slick * mix(1.0, 0.35, past) * here * inside, pool);
	// a seam where it ends: a ragged thread of embers or a brim of frost
	float torn = smoothstep(0.40, 0.62, n2 * 0.6 + g.b * 0.25 + n * 0.25);                          // it breaks off again and again
	float seam = exp(-pow(ragged / mix(0.085, 0.06, fern), 2.0)) * (0.05 + 0.60 * torn) * smoothstep(0.15, 0.7, v_col.g);
	seam += exp(-pow(ragged / 0.20, 2.0)) * 0.16 * v_col.g;
	seam *= mix(0.40, 1.0, smoothstep(0.18, 0.6, glow)) * mix(1.0, 0.16, fern) * mix(1.0, 0.38, pool) * (1.0 - past) * mix(1.0, 0.55, vast);      // frost has no outline: it thins out; only what still hurts has an edge
	// a narrow track of light (glass, runes) is no pair of seams: it is brightest along its middle
	float narrow = shape == 3 && (m == 4 || m == 8) ? 1.0 - smoothstep(0.55, 1.4, wide) : 0.0;
	seam *= 1.0 - 0.88 * narrow;
	float beam = narrow * smoothstep(-0.05, wide * 0.95, d + (n - 0.5) * 0.14) * (1.0 - past) * here;
	float front = exp(-pow((spread - way * 0.85 - g.b * 0.18) / 0.07, 2.0)) * step(v_col.g, 0.98) * inside * fern;
	float breath = 0.86 + 0.14 * sin(TIME * 7.0 + n * 14.0);
	vec3 tone = mix(deep[m], hot[m], clamp(sign * 0.9 + 0.25 * glow, 0.0, 1.0));
	vec3 light = tone * sign * (0.35 + 1.5 * glow) * breath;
	light += hot[m] * seam * (0.35 + 1.0 * glow);
	light += hot[m] * beam * beam * (0.05 + 1.15 * glow * glow) * (0.75 + 0.5 * n);
	light += hot[m] * front * (m == 3 ? 0.035 : 0.22);                    // silk creeps without a pale brim
	light += deep[m] * calm * beside * (0.35 + 0.65 * rim) * inside * here * (0.25 + 0.9 * glow) * (1.0 - past);      // the ground glows along them
	light += deep[m] * field * mix(1.0, 0.7, vast) * inside * here * (0.05 + 0.30 * max(0.0, glow - 0.45)) * (0.6 + 0.8 * n) * (1.0 - 0.7 * past);
	light *= smoothstep(0.0, 0.06, glow + 0.02);
	light *= mix(1.0, 0.12 + 0.88 * smoothstep(0.05, 0.45, glow), past * calm);      // the great cracks go out: a trace is no warning
	// what stays
	float worn = smoothstep(0.0, mix(0.55, 0.95 * fray, past), ragged + 0.05 + (n - 0.5) * 0.5) * v_col.b;
	float cover = left[m].a * worn * mix(mix(0.72 + 0.35 * g.r, 0.42 + 0.75 * g.a, fern), 0.80 + 0.25 * skin, pool);
	vec3 rest = left[m].rgb * (0.8 + 0.35 * g.b) * air;
	rest *= mix(1.0, 0.45 + 0.75 * smoothstep(0.30, 0.70, coarse), vast * slabs);                 // drifts, not one even coat
	cover *= mix(1.0, 0.45 + 0.75 * smoothstep(0.34, 0.64, coarse * 0.5 + n * 0.5), vast * past * slabs);
	rest += (hot[m] * 0.10 + 0.05) * gleam * pool * worn * air;
	cover = clamp(cover, 0.0, 0.94);
	ALBEDO = light + rest * cover;
	ALPHA = clamp(cover + (1.0 - cover) * clamp(glow, 0.0, 1.0) * 0.30 * inside * here, 0.0, 0.96);
}
