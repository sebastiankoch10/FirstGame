// The ground of the desert of glass (24.12.2026): the black glass a thunderstorm burnt out of the sand. One looks into it:
// on its surface plates, seams and the clouds of the storm, a hand under it thin glowing cracks, further down more of
// them, four metres down molten pools and cold blue-green veils; everything below slides against the surface as one
// walks (the view bends at the surface). Its maps (bodenkarte.png of the floor plan, gen_map on a generated map):
// red = sand over the glass (its edge melted to a crust), green = smooth clear glass (the ways), blue = thin glass over
// the ember (the crater, round the holes). No ground where a hole with molten glass lies (void_map).
// Slot of the Glutwal: what swims under the glass is a dark body with a glowing rim (swim, swim_dir): a round head, a
// back that grows thin, a fluke that beats, two fins. No figure; the boss brings its own.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/storm_sky.gdshaderinc"

uniform sampler2D g0 : hint_default_black, filter_linear_mipmap_anisotropic, repeat_enable;                // plates: tone, seams, bubbles
uniform sampler2D g1 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;                      // sand
uniform sampler2D r1 : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;   // and its relief
uniform sampler2D g2 : hint_default_black, filter_linear_mipmap_anisotropic, repeat_enable;                // cracks: core, halo, fine net
uniform sampler2D g3 : hint_default_black, filter_linear_mipmap_anisotropic, repeat_enable;                // depth: molten pools, cold veils, slow noise
uniform sampler2D map0 : hint_default_black, filter_linear, repeat_disable;
uniform float tile = 8.0;          // metres of one repeat of a material
uniform float half_m = 42.6667;    // the map covers the square of the world, this far from its middle
uniform sampler2D gen_map : hint_default_black, filter_linear, repeat_disable;
uniform float gen_on = 0.0;
uniform vec4 gen_rect;             // the generated map in metres: west, south, east, north
uniform vec4 block_rect;           // the boss block on it (metres)
uniform vec2 shift;                // metres the block was moved from the floor plan (x east, y north)
uniform sampler2D void_map : hint_default_black, filter_linear, repeat_disable;
uniform float void_on = 0.0;
uniform vec4 void_rect;            // what the map of the holes covers in metres: west, south, east, north
uniform vec4 swim = vec4(0.0);     // what swims under the glass: x, z of the world, its depth in metres, strength (0: nothing)
uniform float swim_rim = 1.0;     // how much of the ember shows along its outline (a pass under her: little, so it is no warning)
uniform vec4 swim_dir = vec4(0.0, 1.0, 7.0, 2.4);   // the way it looks (x, z), half its length and half its width in metres
const vec3 EMBER = vec3(1.0, 0.30, 0.030);
const vec3 GOLD = vec3(1.0, 0.56, 0.12);
const vec3 COLD = vec3(0.007, 0.040, 0.052);
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

vec3 cover(vec2 m) {
	if (gen_on < 0.5) {
		return texture(map0, vec2((m.x + half_m) / (2.0 * half_m), (half_m - m.y) / (2.0 * half_m))).rgb;
	}
	vec3 a = texture(gen_map, vec2((m.x - gen_rect.x) / (gen_rect.z - gen_rect.x), (gen_rect.w - m.y) / (gen_rect.w - gen_rect.y))).rgb;
	vec2 in0 = smoothstep(vec2(0.0), vec2(5.0), m - block_rect.xy) * smoothstep(vec2(0.0), vec2(5.0), block_rect.zw - m);
	float in_block = in0.x * smoothstep(0.0, 5.0, m.y - block_rect.y);      // soft on three sides; in the north the block ends at the rim
	if (in_block > 0.0) {
		vec2 s = m - shift;
		vec3 b = texture(map0, vec2((s.x + half_m) / (2.0 * half_m), (half_m - s.y) / (2.0 * half_m))).rgb;
		a = max(a * (1.0 - in_block * vec3(1.0, 0.0, 0.0)), b * in_block);
	}
	return a;
}

void fragment() {
	vec2 m = vec2(wp.x, -wp.z);
	if (void_on > 0.5) {
		vec2 vuv = vec2((m.x - void_rect.x) / (void_rect.z - void_rect.x), (void_rect.w - m.y) / (void_rect.w - void_rect.y));
		if (texture(void_map, vuv).r > 0.5) {
			discard;
		}
	}
	vec2 p = wp.xz;
	vec3 a = cover(m);
	vec3 vdir = normalize(wp - CAMERA_POSITION_WORLD);
	vec3 under = refract(vdir, vec3(0.0, 1.0, 0.0), 0.69);
	vec2 slip = under.xz / max(-under.y, 0.2);              // metres to the side per metre of depth
	vec4 wide = texture(noise_tex, p * 0.052);
	// ---- the surface: plates that lie a little askew, so each shows another piece of the sky
	vec3 plate = texture(g0, p / tile).rgb;
	float smooth_k = a.g;
	vec2 slope = (wide.rg - 0.5) * 0.16 + vec2(plate.r - 0.5, fract(plate.r * 7.3) - 0.5) * 0.12 * (1.0 - smooth_k);
	vec3 n = normalize(vec3(-slope.x, 1.0, -slope.y));
	float seam = plate.g * (1.0 - 0.8 * smooth_k);
	vec3 sky = storm_sky(reflect(vdir, n));
	float fres = 0.2 + 0.8 * pow(1.0 - clamp(dot(-vdir, n), 0.0, 1.0), 3.0);
	// ---- under it
	float heat = clamp(a.b, 0.0, 1.0);
	float awake = ember_field(p);
	vec3 c1 = texture(g2, (p + slip * 0.28) / tile).rgb;
	vec2 p2 = mat2(vec2(0.82, 0.57), vec2(-0.57, 0.82)) * (p + slip * 1.4);
	vec3 c2 = texture(g2, p2 / (tile * 1.7) + 0.37).rgb;
	vec3 deep = texture(g3, (p + slip * 4.0) / (tile * 2.3) + vec2(TIME * 0.0011, 0.0)).rgb;
	vec3 deep2 = texture(g3, (p + slip * 7.0).yx / (tile * 3.7) - vec2(0.0, TIME * 0.0008)).rgb;
	float breath = 0.68 + 0.32 * sin(TIME * 0.55 + deep.b * 11.0 + p.x * 0.08);
	float melt = smoothstep(0.62, 1.0, heat);               // where the glass itself runs
	float e = (awake * 0.75 + heat * 1.3) * breath * (1.0 - 0.5 * smooth_k * (1.0 - melt));
	// the answer of the glass: the front of an impact and her steps wake the cracks for a moment
	float stir = push_ring(p + slip * 0.28) * 1.5 + step_ring(p + slip * 0.28) * 0.8;
	e += stir * (0.55 + 0.45 * (1.0 - smooth_k));
	float line = smoothstep(0.30, 0.85, c1.r);              // thin and clear, a soft light round it
	float cracks = (line * 0.95 + c1.g * 0.13) * e;
	cracks += (smoothstep(0.35, 0.9, c2.r) * 0.28 + c2.g * 0.07) * (awake * 0.5 + 0.05 + heat * 0.8) * breath;
	float pools = deep.r * deep2.b * (0.10 + awake * 0.22 + heat * 0.7) + melt * (0.35 + 0.5 * deep.b) * breath;
	float swimmer = 0.0;                                    // its heat in the cracks round it
	float body = 0.0;                                       // its outline: nothing glows through it
	float rim = 0.0;                                        // the ember along its outline
	float ribs = 0.0;
	if (swim.w > 0.0) {
		vec2 q = p + slip * swim.z - swim.xy;
		vec2 along = normalize(swim_dir.xy);
		float t = dot(q, along) / swim_dir.z;                // -1 the tail, 1 the head
		float s = dot(q, vec2(-along.y, along.x)) / swim_dir.w;
		s += sin(t * 2.6 - TIME * 2.2) * 0.30 * smoothstep(0.3, -1.2, t);   // the tail beats
		float as = abs(s);
		float w = t > 0.2 ? sqrt(max(0.0, 1.0 - (t - 0.2) * (t - 0.2) / 0.64)) : mix(0.15, 1.0, smoothstep(-0.95, 0.2, t));
		w = max(w, 0.95 * smoothstep(-0.98, -1.30, t));       // the fluke
		float out_d = max(as - w, 0.0) + (max(t - 1.0, 0.0) + max(-1.36 - t, 0.0)) * swim_dir.z / swim_dir.w;
		float in_body = (1.0 - smoothstep(-0.10, 0.03, as - w)) * smoothstep(-1.40, -1.34, t) * (1.0 - smoothstep(0.97, 1.02, t));
		// a fin at each side, swept back
		vec2 fm = vec2(t * swim_dir.z - 0.6, as * swim_dir.w - swim_dir.w * 1.45);
		vec2 fd = vec2(-0.6, 0.8);
		float fin_d = length(vec2(dot(fm, fd) / 2.0, dot(fm, vec2(-fd.y, fd.x)) / 0.58)) - 1.0;
		body = max(in_body, 1.0 - smoothstep(-0.18, 0.04, fin_d));
		out_d = min(out_d, max(fin_d, 0.0) * 0.6);
		rim = exp(-out_d * out_d / 0.05) * (1.0 - body) * swim.w;
		swimmer = exp(-(t * t + s * s * 0.45) * 0.95) * (1.0 - body) * swim.w;
		ribs = pow(0.5 + 0.5 * sin(t * 11.0), 8.0) * in_body * clamp(1.0 - as / max(w, 0.05), 0.0, 1.0) * smoothstep(-0.9, -0.2, t) * swim.w;
	}
	vec3 glow = EMBER * (cracks + pools * 0.55 + stir * (0.05 + 0.10 * c1.g + 0.12 * deep.r));
	glow += GOLD * line * line * (e * 0.7 + melt * 1.4);          // the hottest lines turn yellow
	glow += EMBER * swimmer * swim_rim * (0.07 + 1.5 * line + 0.45 * c1.g + 0.35 * c2.g) + GOLD * line * swimmer * 0.5;
	glow += mix(COLD, vec3(0.045, 0.009, 0.010), world_age.y * 0.9) * (deep.g * 0.55 + deep2.g * 0.35) * (1.0 - melt) * (0.4 + 0.9 * smooth_k);
	glow *= 1.0 - 0.94 * body * min(1.0, swim.w * 2.4);
	glow += (EMBER * 0.85 + GOLD * 0.30) * rim * swim_rim * (0.55 + 0.45 * deep.b) + EMBER * ribs * swim_rim * 0.30;
	glow += EMBER * seam * (heat * 0.30 + swimmer * 0.4);
	// her own light under the glass: she stands out from the black ground
	vec2 to_her = p + slip * 0.5 - glass_at.xy;
	float near = exp(-dot(to_her, to_her) / max(0.01, glass_at.z * glass_at.z)) * glass_at.w;
	glow += vec3(0.008, 0.046, 0.062) * near * (0.75 + 0.5 * plate.r + 0.5 * plate.b + 0.6 * seam);
	vec3 tone = mix(vec3(0.006, 0.008, 0.016), vec3(0.020, 0.026, 0.046), plate.r * 0.7 + wide.b * 0.3);
	glow += vec3(0.022, 0.0035, 0.004) * world_age.y * (0.5 + 0.8 * plate.r + 0.6 * deep.b);     // over the run the depth turns from blue to a dark red (WorldChange)
	tone += vec3(0.05, 0.07, 0.10) * seam * 0.35 + vec3(0.03, 0.04, 0.06) * plate.b * 0.4;
	vec3 light = glow + sky * fres * (0.6 + 0.35 * smooth_k) * (1.0 - 0.42 * storm.x) + vec3(0.10, 0.14, 0.20) * seam * (0.14 + 0.6 * storm.x);
	// ---- sand over it; where it ends the desert is melted to a brown crust
	vec3 sand = texture(g1, p / tile).rgb;
	float grain = dot(sand, vec3(0.34));
	float lie = a.r - a.g * 0.55 + (wide.r - 0.5) * 0.34 + (grain - 0.5) * 0.4;
	float sand_k = smoothstep(0.47, 0.60, lie);
	float crust = smoothstep(0.26, 0.44, lie) * (1.0 - sand_k);
	float foam = smoothstep(0.39, 0.45, lie) * (1.0 - smoothstep(0.46, 0.50, lie));     // and a pale salt along it
	vec3 col = mix(tone, vec3(0.075, 0.046, 0.030) * (0.6 + grain), crust * 0.85);
	col = mix(col, vec3(0.40, 0.38, 0.34) * (0.5 + 0.7 * grain), foam * 0.40);
	col = mix(col, sand * vec3(1.20, 1.22, 1.10), sand_k);
	light *= 1.0 - crust * 0.75;
	light += EMBER * crust * c1.r * 0.35;
	light *= 1.0 - sand_k;
	vec2 sd = texture(r1, p / tile).rg * 2.0 - 1.0;            // the ripples of the sand
	vec3 sn = vec3(sd.x, sqrt(max(0.05, 1.0 - dot(sd, sd))), -sd.y);
	NORMAL = normalize((VIEW_MATRIX * vec4(mix(n, sn, sand_k), 0.0)).xyz);
	ALBEDO = col;
	ROUGHNESS = mix(mix(0.16 + 0.12 * plate.b, 0.09, smooth_k), 0.92, max(sand_k, crust * 0.6));
	SPECULAR = mix(0.75, 0.25, sand_k);
	EMISSION = light;
}
