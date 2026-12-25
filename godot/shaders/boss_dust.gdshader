// Dust, smoke, earth and foam of a boss attack: clouds that roll in themselves (matter.gdshaderinc) and stand on the
// ground like the tongues of boss_flame. What hardly licks (below 0.2) is a body and keeps one still picture.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, skip_vertex_transform;
#include "res://shaders/matter.gdshaderinc"
#include "res://shaders/boss_matter.gdshaderinc"
uniform sampler2D still_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float turns = 0.16;

void fragment() {
	if (v_lick < 0.2) {
		vec4 t = texture(still_tex, UV);
		ALBEDO = v_col.rgb * mix(vec3(1.0), t.rgb, 0.4);
		ALPHA = t.a * v_col.a;
	} else {
		vec2 uv = own_uv(mix(vec2(0.12), vec2(0.88), UV));
		vec4 m = matter(uv, TIME * turns * (0.7 + 0.6 * fract(v_seed * 5.3) + 0.5 * v_lick) + v_seed, true);
		ALBEDO = matter_smoke(m, v_col.rgb);
		ALPHA = m.a * v_col.a;
	}
}
