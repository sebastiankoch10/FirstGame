// The mist of a world (AirView, 25.12.2026): it lies low over the ground, drifts in banks and lets the lamps, the fire
// and the moon shine in it. It follows the ground of the generated maps. Above it a thin haze carries the shafts of
// light between the crowns and the walls.
shader_type fog;
#include "res://shaders/relief.gdshaderinc"
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(0.6, 0.7, 0.8);
uniform float thick = 0.12;        // density of the banks at the ground
uniform float haze = 0.004;        // density of the air above them
uniform float top = 1.2;           // height of the banks (metres)
uniform float ground = 0.0;        // the ground where no relief is
uniform vec2 drift = vec2(0.10, 0.04);
uniform float now = 0.0;

void fog() {
	vec3 p = WORLD_POSITION;
	float floor_y = relief_on > 0.5 ? textureLod(relief_map, relief_uv(p.xz), 0.0).r : ground;
	float up = p.y - floor_y;
	vec2 at = p.xz * 0.031 + drift * now * 0.05;
	float n = textureLod(noise_tex, at, 0.0).g * 0.62 + textureLod(noise_tex, at * 2.7 - drift * now * 0.09 + p.y * 0.05, 0.0).r * 0.38;
	float bank = smoothstep(0.42, 0.72, n);
	float low = 1.0 - smoothstep(0.05, top * (0.45 + 0.9 * bank), up);
	vec3 q = abs(UVW - 0.5) * 2.0;                    // the box itself has no edge
	float rim = (1.0 - smoothstep(0.7, 1.0, q.x)) * (1.0 - smoothstep(0.7, 1.0, q.z)) * (1.0 - smoothstep(0.75, 1.0, UVW.y));
	DENSITY = (thick * low * bank + haze) * rim;
	ALBEDO = tint;
}
