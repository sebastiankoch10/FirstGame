// Shards of ice and glass of a boss attack: one still picture each, standing on its foot (see boss_flame.gdshader).
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, skip_vertex_transform;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
#include "res://shaders/boss_matter.gdshaderinc"

void fragment() {
	vec4 t = texture(tex, UV);
	float n = texture(noise_tex, vec2(UV.x * 0.45 + v_seed, UV.y * 0.6 + TIME * (0.9 + 0.8 * v_lick) + v_seed * 3.0)).g;
	float a = t.a * mix(1.0, smoothstep(0.18, 0.5, n + UV.y * 0.55 - 0.3 * v_lick), v_lick);
	ALBEDO = v_col.rgb * mix(vec3(1.0), t.rgb, 0.4);
	ALPHA = a * v_col.a;
}
