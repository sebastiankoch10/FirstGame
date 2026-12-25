// The shower of the temple (RainView): streaks that fall (ring 0) and rings where drops meet the ground (ring 1). Every
// instance keeps its place in a square of the world that travels with her, so the rain stands still when she walks.
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded, shadows_disabled;

#include "res://shaders/relief.gdshaderinc"

uniform float ring = 0.0;
uniform vec3 mid;                 // her place (metres)
uniform float t = 0.0;            // seconds of the game
uniform float k = 0.0;            // strength of the shower
const vec2 SPAN = vec2(34.0, 30.0);
varying float show;
varying float age;

void vertex() {
	vec4 h = INSTANCE_CUSTOM;
	float turn = t * (ring > 0.5 ? 1.7 : 1.25) * (0.85 + 0.3 * h.w) + h.z * 7.0;
	age = fract(turn);
	vec2 home = fract(h.xy + floor(turn) * vec2(0.618, 0.755)) * SPAN;      // every drop falls somewhere else
	vec2 xz = mod(home - mid.xz, SPAN) - SPAN * 0.5 + mid.xz + vec2(0.0, -3.0);
	show = step(h.w, 0.25 + 0.75 * k);
	float floor_y = relief_on > 0.5 ? textureLod(relief_map, relief_uv(xz), 0.0).r : 0.0;
	if (ring > 0.5) {
		VERTEX = vec3(xz.x, floor_y + 0.04, xz.y) + VERTEX * (0.25 + 0.75 * age);
	} else {
		vec3 right = INV_VIEW_MATRIX[0].xyz;
		vec3 top = vec3(xz.x - 0.9 * (1.0 - age), floor_y + 13.0 * (1.0 - age), xz.y);
		VERTEX = top + right * VERTEX.x + vec3(-0.07, 1.0, 0.0) * VERTEX.y;
	}
}

void fragment() {
	if (show < 0.5) {
		discard;
	}
	if (ring > 0.5) {
		float d = length(UV - 0.5) * 2.0;
		ALBEDO = vec3(0.78, 0.86, 0.9);
		ALPHA = exp(-pow((d - 0.8) * 9.0, 2.0)) * (1.0 - age) * 0.17 * k;
	} else {
		ALBEDO = vec3(0.78, 0.86, 0.92);
		ALPHA = smoothstep(0.0, 0.5, UV.y) * smoothstep(1.0, 0.85, UV.y) * 0.34 * k;
	}
}
