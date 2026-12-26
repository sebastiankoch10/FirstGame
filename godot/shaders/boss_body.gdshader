// Solid things the attacks of the bosses put into the world (BossCraft.thing; Boss-Design E6): the stone moon, the
// swelling mushroom, the cocoon, the pane of glass, the bubble. Real bodies in the light of the world; what glows in
// them is their element. One draw call a kind. The heroine is never hidden behind them.
// COLOR: tone of the body (linear), a: how strongly its element glows in it. INSTANCE_CUSTOM: x its own number, y a white
// flash (it was struck or is about to burst), z how far it has crumbled, w free by kind (mushroom: how taut its cap is;
// vine: whole part its curl in eighths, rest how far it has come out of the ground; wave: how high it still stands;
// rope: z how thick it is, w how far it sags, both metres).
shader_type spatial;
render_mode cull_disabled;
#include "res://shaders/hero_front.gdshaderinc"
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform int kind = 0;              // 0 moon, 1 mushroom, 2 cocoon, 3 pane, 4 bubble, 5 vine, 6 wave, 7 rope, 8 gush, 9 a stroke of a sign
uniform vec3 inner = vec3(1.0, 0.72, 0.36);     // the light of its element
varying flat vec4 v_col;
varying flat vec4 v_own;
varying vec3 v_at;
varying vec3 v_out;
varying flat float v_long;

float rough(vec3 p) {
	return texture(noise_tex, p.xy * 0.62 + p.z * 0.31).r * 0.5 + texture(noise_tex, p.zy * 0.62 + p.x * 0.27).r * 0.5;
}

void vertex() {
	v_col = COLOR;
	v_own = INSTANCE_CUSTOM;
	v_at = VERTEX;
	v_out = NORMAL;
	if (kind == 0) {
		float h = rough(VERTEX * 1.3 + v_own.x * 7.0);
		VERTEX += NORMAL * (h - 0.5) * 0.20;
	} else if (kind == 1) {
		float cap = smoothstep(0.42, 0.60, UV.y);
		VERTEX += NORMAL * cap * (0.05 * v_own.w + 0.02 * sin(UV.x * 37.7 + v_own.x * 20.0));
		VERTEX.xz *= 1.0 + 0.04 * sin(TIME * (3.0 + 9.0 * v_own.w) + v_own.x * 9.0) * cap;
	} else if (kind == 2) {
		VERTEX += NORMAL * (rough(VERTEX * 2.0 + v_own.x) - 0.5) * 0.10;
	} else if (kind == 4) {
		VERTEX += NORMAL * 0.05 * sin(TIME * 5.0 + VERTEX.y * 7.0 + v_own.x * 9.0);
	} else if (kind == 5) {                            // a root that comes out of the ground, writhes and curls over
		float y = UV.y;
		float a = UV.x * 6.28318;
		float grown = fract(v_own.w) / 0.99;
		float curl = floor(v_own.w) / 8.0 + 0.12 + (0.30 * sin(TIME * 2.1 + v_own.x * 40.0) + 0.16 * sin(TIME * 4.7 + v_own.x * 90.0 + y * 3.0)) * y;
		float s = y * grown;
		float turn = curl * s;
		vec3 mid = vec3((1.0 - cos(turn)) / curl, sin(turn) / curl, 0.05 * sin(y * 7.0 + v_own.x * 30.0));
		vec3 out_ = vec3(cos(turn), -sin(turn), 0.0);
		float thorn = pow(max(0.0, sin(y * 44.0 + v_own.x * 50.0) * cos(a * 2.0 + y * 17.0)), 6.0);
		float wide = (0.050 + 0.035 * fract(v_own.x * 7.3)) * (pow(1.0 - y, 0.75) + 0.03) * smoothstep(0.0, 0.12, grown);
		wide *= 1.0 + 0.30 * (texture(noise_tex, vec2(y * 1.7 + v_own.x, UV.x)).r - 0.5) + thorn * 1.5;
		vec3 n = out_ * cos(a) + vec3(0.0, 0.0, 1.0) * sin(a);
		VERTEX = mid + n * wide;
		NORMAL = n;
		v_out = n;
	} else if (kind == 9) {                            // cut into the ground: flat, worn thin at both ends
		float y = UV.y;
		float a = UV.x * 6.28318;
		v_long = length(MODEL_MATRIX[1].xyz);
		float ends = smoothstep(0.0, 0.10, y * v_long + 0.03) * smoothstep(0.0, 0.10, (1.0 - y) * v_long + 0.03);
		float wide = v_own.z * (0.55 + 0.9 * texture(noise_tex, vec2(y * v_long * 0.23 + v_own.x, v_own.x * 0.7)).r) * mix(0.35, 1.0, ends);
		VERTEX = vec3(cos(a) * wide * 0.22, y, sin(a) * wide);
		NORMAL = vec3(1.0, 0.0, 0.0);
	} else if (kind == 7) {                            // from its foot to its end along local y; x and z are one metre long
		float y = UV.y;
		float a = UV.x * 6.28318;
		v_long = length(MODEL_MATRIX[1].xyz);
		float wide = v_own.z * (0.8 + 0.5 * texture(noise_tex, vec2(y * v_long * 0.35 + v_own.x, v_own.x)).r);
		float hang = 4.0 * y * (1.0 - y);
		VERTEX = vec3(cos(a) * wide - hang * v_own.w + sin(y * 3.14159) * 0.10 * v_own.y * sin(TIME * 75.0 + v_own.x * 9.0), y, sin(a) * wide);
		NORMAL = vec3(cos(a), 0.0, sin(a));
	} else if (kind == 6) {                            // a wall of mud or water that rolls along local x
		float side = 1.0 - pow(abs(UV.x * 2.0 - 1.0), 5.0);
		float h = 0.72 + 0.5 * texture(noise_tex, vec2(UV.x * 0.9 + v_own.x, TIME * 0.22)).r;
		VERTEX.y *= h * side * v_own.w;
		VERTEX.x += (texture(noise_tex, vec2(UV.x * 1.3 + 0.4 + v_own.x, TIME * 0.31)).r - 0.5) * 0.55 * UV.y - (1.0 - side) * 0.8;
	} else if (kind == 8) {                            // water that shoots up: lumps run up its skin, the crown sways
		float lump = texture(noise_tex, vec2(UV.x * 2.0 + v_own.x, UV.y * 0.9 - TIME * 1.5)).r - 0.45;
		lump += 0.5 * (texture(noise_tex, vec2(UV.x * 5.0 + v_own.x * 1.7, UV.y * 1.3 - TIME * 2.2)).g - 0.45);
		VERTEX.xz *= 1.0 + lump * (0.7 + 1.1 * UV.y);
		VERTEX.x += 0.10 * sin(TIME * 9.0 + v_own.x * 30.0 + UV.y * 4.0) * UV.y;
		VERTEX.y += lump * 0.22 * smoothstep(0.5, 1.0, UV.y);
	}
}

void fragment() {
	DEPTH = depth_round_hero(FRAGCOORD.z, VERTEX.z, SCREEN_UV, PROJECTION_MATRIX);
	vec3 p = v_at + v_own.x * 3.1;
	float n1 = rough(p * 1.3);
	float n2 = rough(p * 3.7 + 1.7);
	if (kind != 7 && kind != 9 && v_own.z > 0.0 && n2 * 0.7 + n1 * 0.3 < v_own.z) {
		discard;
	}
	if (kind == 6 && UV.y < 0.36) {                    // behind, a wave has no hem: it runs out in strands of foam
		float strand = texture(noise_tex, vec2(UV.x * 3.4 + v_own.x, UV.y * 0.7 - TIME * 0.4)).r * 0.6 + texture(noise_tex, vec2(UV.x * 11.0, UV.y * 1.6 - TIME * 0.7)).r * 0.4;
		if (strand < 0.28 + 0.46 * smoothstep(0.36, 0.06, UV.y)) {
			discard;
		}
	}
	vec3 body = v_col.rgb;
	vec3 glow = vec3(0.0);
	float shine = 0.0;
	ROUGHNESS = 0.92;
	if (kind == 0) {                                   // grey stone, pits, cracks in which it glows
		float n3 = rough(p * 7.9 + 4.3);
		float pit = smoothstep(0.42, 0.34, n1);
		float brim = smoothstep(0.34, 0.42, n1) * smoothstep(0.50, 0.44, n1);
		float vein = 1.0 - smoothstep(0.0, 0.016 + 0.014 * n3, abs(n1 - 0.545 + (n2 - 0.5) * 0.10));
		vein *= smoothstep(0.44, 0.56, n2);
		body *= mix(0.45, 1.30, smoothstep(0.32, 0.64, n2 * 0.6 + n3 * 0.4)) * mix(1.0, 0.38, pit) * (1.0 + 0.45 * brim);
		body = mix(body, vec3(dot(body, vec3(0.333))) * vec3(1.05, 1.0, 0.94), 0.6);
		glow = inner * vein * 1.5 * v_col.a + body * 0.10;
	} else if (kind == 1) {                            // a pale stalk, a cap with warts, gills that glow
		float cap = smoothstep(0.44, 0.50, UV.y);
		float gill = smoothstep(0.42, 0.47, UV.y) * (1.0 - smoothstep(0.52, 0.60, UV.y));
		vec3 stalk = mix(vec3(0.24, 0.21, 0.13), vec3(0.50, 0.46, 0.30), n2);
		float wart = smoothstep(0.60, 0.72, texture(noise_tex, vec2(UV.x * 5.0, UV.y * 4.0) + v_own.x).g) * smoothstep(0.58, 0.72, UV.y);
		vec3 skin = mix(body * 0.28, body * 1.05, smoothstep(0.50, 1.0, UV.y) * 0.55 + n2 * 0.45);
		skin = mix(skin, vec3(0.42, 0.40, 0.24), wart * 0.65);
		body = mix(stalk, skin, cap);
		body = mix(body, body * 0.35, gill);
		float veins = 1.0 - smoothstep(0.0, 0.07, abs(n1 - 0.5));
		glow = inner * (gill * (0.7 + 0.6 * abs(sin(UV.x * 75.0))) + cap * veins * v_own.w * 0.55 + wart * v_own.w * 0.25) * v_col.a;
		ROUGHNESS = 0.85;
	} else if (kind == 2) {                            // wound silk
		float wound = abs(sin((UV.y * 34.0 + sin(UV.x * 12.566) * 2.6 + n1 * 5.0)));
		body *= mix(0.55, 1.15, wound) * mix(0.8, 1.1, n2);
		glow = inner * smoothstep(0.52, 0.70, n1) * v_col.a * 0.8;
		ROUGHNESS = 0.55;
	} else if (kind == 3) {                            // coloured glass with leading
		float lead = 1.0 - smoothstep(0.0, 0.05, abs(n1 - 0.47));
		vec3 other = mix(vec3(0.78, 0.46, 0.10), vec3(0.42, 0.03, 0.07), step(0.5, fract(v_own.x * 0.37)));
		body = mix(body, other, smoothstep(0.55, 0.60, n1) * 0.75) * mix(1.0, 0.06, lead) * mix(0.7, 1.15, n2);
		glow = body * v_col.a * 1.9 * (1.0 - lead);
		body *= 0.42;                                    // the colour is light that comes through it, not paint
		SPECULAR = 0.35;
		shine = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 2.0);
		ROUGHNESS = 0.12;
	} else if (kind == 5) {                            // wet bark, ridges along it, its sap glows in the furrows
		float ridge = texture(noise_tex, vec2(UV.x * 2.0 + v_own.x, UV.y * 0.7)).r;
		body *= mix(0.45, 1.55, smoothstep(0.30, 0.68, ridge)) * mix(1.0, 0.65, UV.y);
		glow = inner * (1.0 - smoothstep(0.0, 0.05, abs(ridge - 0.42))) * v_col.a * (1.0 - 0.6 * UV.y);
		ROUGHNESS = 0.42;
	} else if (kind == 9) {                            // light in a furrow: white hot along its middle, its edge crumbles
		float s = abs(sin(UV.x * 6.28318));
		float grain = texture(noise_tex, vec2(UV.y * v_long * 0.85 + v_own.x, sin(UV.x * 6.28318) * 0.12 + v_own.x)).r;
		if (s > 0.55 + 0.75 * (grain - 0.22)) {
			discard;
		}
		float run = texture(noise_tex, vec2(UV.y * v_long * 0.22 + v_own.x * 1.3 - TIME * 0.10, v_own.x)).g;
		float core = 1.0 - smoothstep(0.05, 0.75, s);
		glow = mix(inner * 0.30, inner + vec3(0.35), core * core) * v_col.a * (0.30 + 1.15 * smoothstep(0.34, 0.66, run));
		body *= 0.10;
	} else if (kind == 7) {                            // spun silk: fibres wound round each other, light caught in them
		float twist = 0.5 + 0.5 * sin(UV.x * 12.566 + UV.y * v_long * 16.0 + v_own.x * 20.0);
		body *= mix(0.55, 1.25, twist);
		glow = inner * body * v_col.a * (0.35 + 0.65 * twist);
		ROUGHNESS = 0.4;
	} else if (kind == 6) {                            // it streams up its face; the crest breaks into foam
		float run = texture(noise_tex, vec2(UV.x * 2.6 + v_own.x, UV.y * 0.8 - TIME * 0.55)).r;
		float fine = texture(noise_tex, vec2(UV.x * 7.0, UV.y * 2.0 - TIME * 0.9)).r;
		float crest = smoothstep(0.30, 0.48, UV.y) * (1.0 - smoothstep(0.62, 0.86, UV.y));
		body *= mix(0.40, 1.35, run) * mix(0.7, 1.0, smoothstep(0.95, 0.5, UV.y));
		vec3 foam = mix(body * 2.6, vec3(0.62, 0.66, 0.60), 0.35 * clamp(2.0 - v_col.a, 0.0, 1.0));      // thick mud foams in its own colour
		body = mix(body, foam, crest * smoothstep(0.44, 0.62, run * 0.55 + fine * 0.45));
		glow = inner * smoothstep(0.62, 0.78, run) * v_col.a * 0.20 + body * 0.32;      // light comes through it from behind
		ROUGHNESS = 0.22;
	} else if (kind == 8) {                            // strands of water shoot up; toward its crown it tears into spray
		float run = texture(noise_tex, vec2(UV.x * 5.0 + v_own.x, UV.y * 0.55 - TIME * 1.5)).r;
		float fine = texture(noise_tex, vec2(UV.x * 13.0 + v_own.x, UV.y * 1.5 - TIME * 2.4)).r;
		float strand = run * 0.45 + fine * 0.55;
		if (strand < 0.30 + 0.34 * smoothstep(0.45, 1.0, UV.y)) {
			discard;
		}
		float edge = 1.0 - abs(dot(normalize(NORMAL), VIEW));
		if (fine < 0.62 * smoothstep(0.62, 1.0, edge)) {
			discard;
		}
		float torn = smoothstep(0.52, 0.70, strand + 0.08 * UV.y);
		body *= mix(0.22, 0.95, smoothstep(0.30, 0.66, run));
		body = mix(body, vec3(0.30, 0.56, 0.62), torn * 0.62);
		glow = inner * (0.05 + 0.24 * smoothstep(0.52, 0.72, run)) * v_col.a + body * 0.16;
		ROUGHNESS = 0.16;
	} else {                                           // a skin of slime
		float rim = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 1.6);
		body *= 0.5 + 0.7 * rim;
		glow = inner * (rim * 0.5 + 0.12) * v_col.a;
		ROUGHNESS = 0.15;
	}
	vec3 rim = body * pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 3.0) * 0.5;
	ALBEDO = clamp(body, 0.0, 1.0);
	EMISSION = glow + rim + inner * shine * 0.6 + vec3(1.0, 0.95, 0.85) * v_own.y * (kind == 7 || kind == 9 ? 0.3 : 1.8) + (kind == 7 || kind == 9 ? 0.0 : 1.0) * inner * step(0.001, v_own.z) * smoothstep(0.10, 0.0, n2 * 0.7 + n1 * 0.3 - v_own.z) * (kind == 0 ? 0.4 : 2.0);
	NORMAL = normalize(NORMAL + (vec3(n1, n2, n1 * n2) - 0.45) * (kind == 0 ? 1.1 : 0.45));
}
