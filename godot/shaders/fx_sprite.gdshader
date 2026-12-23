// Many small upright pictures in one go that stand on their lower edge and face the camera: the ice that grows at
// the feet of a frozen enemy. One instance per picture: its scale is its size (x wide, y high), COLOR its colour
// (brighter than white glows) and strength, INSTANCE_CUSTOM.x its lean in radians.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, skip_vertex_transform;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float pull = 0.62;
#include "res://shaders/hero_front.gdshaderinc"

varying vec4 v_col;

void vertex() {
	vec3 foot = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	foot *= 1.0 - pull / max(pull + 0.01, length(foot));
	vec2 o = vec2(VERTEX.x * length(MODEL_MATRIX[0].xyz), (VERTEX.y + 0.5) * length(MODEL_MATRIX[1].xyz));
	float lean = INSTANCE_CUSTOM.x;
	o = vec2(o.x * cos(lean) + o.y * sin(lean), -o.x * sin(lean) + o.y * cos(lean));
	VERTEX = foot + vec3(o, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
	v_col = COLOR;
}

void fragment() {
	DEPTH = depth_round_hero(FRAGCOORD.z, VERTEX.z, SCREEN_UV, PROJECTION_MATRIX);
	vec4 t = texture(tex, UV);
	ALBEDO = v_col.rgb * t.rgb * 0.6;
	ALPHA = t.a * v_col.a;
}
