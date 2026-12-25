// The ground of a world without slabs (forest, temple, castle; the ground mix of sh_w3_world in the GameMaker version):
// its base material and up to four layers over it, each laid by its cover in the two maps of the world (map 0 red,
// green, blue, map 1 red), every material repeating every 8 m. No ground where the world has an opening (the descent of
// the temple, the abyss of the castle). On a generated map (gen_on) the cover comes from its plan (gen_map); the boss
// block there keeps the two maps of the floor plan, moved with it, and the paths of the plan lie over them.
// The golden city has no ground where its depth lies open (void_map: white = depth, over void_rect).
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D g0 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D g1 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D g2 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D g3 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D g4 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D map0 : hint_default_black, filter_linear, repeat_disable;
uniform sampler2D map1 : hint_default_black, filter_linear, repeat_disable;
uniform int layers = 0;
uniform float tile = 8.0;          // metres of one repeat of a material
uniform float half_m = 42.6667;    // the maps cover the square of the world, this far from its middle
uniform vec4 holes[4];             // openings: west, south, east, north edge in metres (x east, y north); unused: x > z
uniform sampler2D gen_map : hint_default_black, filter_linear, repeat_disable;
uniform float gen_on = 0.0;
uniform vec4 gen_rect;             // the generated map in metres: west, south, east, north
uniform vec4 block_rect;           // the boss block on it (metres)
uniform vec2 shift;                // metres the block was moved from the floor plan (x east, y north)
uniform sampler2D void_map : hint_default_black, filter_linear, repeat_disable;
uniform float void_on = 0.0;
uniform vec4 void_rect;            // what the map of the depth covers in metres: west, south, east, north
uniform sampler2D bed_map : hint_default_black, filter_linear, repeat_disable;    // height of the drawn ground (MapRelief, metres)
uniform float bed_on = 0.0;
uniform sampler2D cliff_tex : source_color, hint_default_black, filter_linear_mipmap_anisotropic, repeat_enable;   // where it falls steeply
varying vec3 wp;

#include "res://shaders/relief.gdshaderinc"

float bed(vec2 xz) {
	return textureLod(bed_map, relief_uv(xz), 0.0).r;
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (bed_on > 0.5) {
		float h = bed(wp.xz);
		VERTEX.y += h;
		wp.y += h;
		NORMAL = normalize(vec3(bed(wp.xz - vec2(0.7, 0.0)) - bed(wp.xz + vec2(0.7, 0.0)), 1.4, bed(wp.xz - vec2(0.0, 0.7)) - bed(wp.xz + vec2(0.0, 0.7))));
	}
}

void fragment() {
	vec2 m = vec2(wp.x, -wp.z);
	for (int i = 0; i < 4; i++) {
		vec4 h = holes[i];
		if (h.x < h.z && m.x > h.x && m.x < h.z && m.y > h.y && m.y < h.w) {
			discard;
		}
	}
	if (void_on > 0.5) {
		vec2 vuv = vec2((m.x - void_rect.x) / (void_rect.z - void_rect.x), (void_rect.w - m.y) / (void_rect.w - void_rect.y));
		if (texture(void_map, vuv).r > 0.5) {
			discard;
		}
	}
	vec2 tuv = wp.xz / tile;
	vec3 a;
	float b;
	if (gen_on > 0.5) {
		vec2 guv = vec2((m.x - gen_rect.x) / (gen_rect.z - gen_rect.x), (gen_rect.w - m.y) / (gen_rect.w - gen_rect.y));
		a = texture(gen_map, guv).rgb;
		b = 0.0;
		if (m.x > block_rect.x && m.x < block_rect.z && m.y > block_rect.y && m.y < block_rect.w) {
			vec2 s = m - shift;
			vec2 muv = vec2((s.x + half_m) / (2.0 * half_m), (half_m - s.y) / (2.0 * half_m));
			a = max(a, texture(map0, muv).rgb);
			b = texture(map1, muv).r;
		}
	} else {
		vec2 muv = vec2((m.x + half_m) / (2.0 * half_m), (half_m - m.y) / (2.0 * half_m));
		a = texture(map0, muv).rgb;
		b = texture(map1, muv).r;
	}
	vec3 c = texture(g0, tuv).rgb;
	if (layers > 0) c = mix(c, texture(g1, tuv).rgb, a.r);
	if (layers > 1) c = mix(c, texture(g2, tuv).rgb, a.g);
	if (layers > 2) c = mix(c, texture(g3, tuv).rgb, a.b);
	if (layers > 3) c = mix(c, texture(g4, tuv).rgb, b);
	if (bed_on > 0.5) {
		// steep ground is bare rock, its picture laid from the side it faces; the depth of a ravine is dim
		vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
		float steep = smoothstep(0.86, 0.66, n.y);
		if (steep > 0.0) {
			vec3 side = abs(n.x) > abs(n.z) ? texture(cliff_tex, vec2(wp.z, -wp.y) / 6.0).rgb : texture(cliff_tex, vec2(wp.x, -wp.y) / 6.0).rgb;
			c = mix(c, side, steep);
		}
		c *= mix(1.0, 0.45, smoothstep(-1.5, -5.0, wp.y - textureLod(relief_map, relief_uv(wp.xz), 0.0).r));
	}
	ALBEDO = c;
	ROUGHNESS = 0.88;
	SPECULAR = 0.3;
}
