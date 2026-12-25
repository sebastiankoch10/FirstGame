// The matter of a boss attack (K81 package 3): many upright tongues of fire that stand on their foot, face the camera
// and lick each for itself (Boss-Design B2/B3: the attack shows itself, no mark on the ground). Since 25.12.2026 a
// computed flame (matter.gdshaderinc), dyed by the element; also the fire of the bowls and candles of the worlds.
// One instance per tongue: its scale is its size (x wide, y high), COLOR its colour (brighter than white glows) and
// strength, INSTANCE_CUSTOM.x its lean in radians, .y its own seed, .z how much it licks (0 still, 1 a flame).
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "res://shaders/matter.gdshaderinc"
#include "res://shaders/boss_matter.gdshaderinc"
uniform float turns = 0.62;        // turns of the sequence a second

void fragment() {
	// the picture leaves room round the flame: its foot stands on the ground, its width is that of the tongue
	vec2 uv = own_uv(vec2(mix(0.17, 0.83, UV.x), mix(0.14, 0.985, UV.y)));
	vec4 m = matter(uv, TIME * turns * (0.8 + 0.4 * fract(v_seed * 5.3)) + v_seed, true);
	float power = max(max(v_col.r, v_col.g), max(v_col.b, 0.001));
	vec3 hue = pow(v_col.rgb / power, vec3(1.7));             // the bosses' tones are pale (they were made to add up)
	float k = v_col.a * clamp(power, 0.0, 1.25);
	ALBEDO = matter_fire(m.b, hue) * m.b * k;
	ALPHA = m.a * smoothstep(0.02, 0.5, m.b) * 0.75 * v_col.a;
}
