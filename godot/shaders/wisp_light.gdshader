// The soft light behind the flame of a will-o'-the-wisp (WorldView, WISP_LIGHT), many in one draw call. It lies in the
// picture like the figure it belongs to (figure.gdshaderinc: upright on the screen, pulled off the ground), the wide shine a hair behind it, the small one of the flame before it.
// Instance matrix: foot, width and height in pixels of the 1080 lines. COLOR: tone (linear) and strength. INSTANCE_CUSTOM:
// its own number, how high its middle is above the foot in the same pixels, 1 before the figure.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float pull = 0.47;         // figures are pulled 0.5
varying flat vec4 v_col;
varying flat float v_own;

void vertex() {
	vec3 foot = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float near = pull + 0.06 * INSTANCE_CUSTOM.z;
	foot *= 1.0 - near / max(near + 0.01, length(foot));
	float px_world = -foot.z * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);
	vec2 off = VERTEX.xy * vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz)) + vec2(0.0, INSTANCE_CUSTOM.y);
	VERTEX = foot + vec3(off * (VIEWPORT_SIZE.y / 1080.0) * px_world, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
	v_col = COLOR;
	v_own = INSTANCE_CUSTOM.x;
}

void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	float n = texture(noise_tex, vec2(c.x * 0.35 + v_own, c.y * 0.22 + TIME * 0.3)).r;
	float a = pow(clamp(1.0 - length(c) - (n - 0.5) * 0.25, 0.0, 1.0), 1.8);
	ALBEDO = v_col.rgb * a * v_col.a;
}
