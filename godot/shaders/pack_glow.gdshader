// The light of a pack (PackCraft): a soft glow behind each of its bodies in the colour of the pack, many in one draw
// call. Instance matrix: foot, width and height. COLOR: tone (linear) and strength. INSTANCE_CUSTOM.x: its own number.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
varying flat vec4 v_col;
varying flat float v_own;

void vertex() {
	vec3 at = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec2 size = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	vec3 v = at + vec3(VERTEX.x * size.x, (VERTEX.y + 0.42) * size.y, 0.0);
	VERTEX = v * (1.0 + 0.45 / max(0.5, length(v)));      // a little behind the body, at the same place of the picture
	NORMAL = vec3(0.0, 0.0, 1.0);
	v_col = COLOR;
	v_own = INSTANCE_CUSTOM.x;
}

void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	float n = texture(noise_tex, vec2(c.x * 0.35 + v_own, c.y * 0.22 + TIME * 0.35)).r;
	float r = length(c * vec2(1.0, 0.94)) + (n - 0.5) * 0.35 * smoothstep(0.2, -0.8, c.y);
	float a = pow(clamp(1.0 - r, 0.0, 1.0), 1.7);
	ALBEDO = v_col.rgb * a * v_col.a;
}
