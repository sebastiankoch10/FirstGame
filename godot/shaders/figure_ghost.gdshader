// The hero where something hides her: the same sheet as figure.gdshader (same place, same cell of the atlas), drawn
// after everything solid and only where a nearer figure or wall covers her (inverted depth test). She shows as a
// pale silhouette with a bright line round it, so she is found in the densest horde (chosen by the user, 21.12.2026).
// Where she shows anyway, nothing is drawn: this sheet lies a little nearer than her own, so the test fails against
// her own depth.
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, unshaded, blend_mix, depth_draw_never, depth_test_inverted, shadows_disabled;

uniform sampler2D atlas : source_color, filter_nearest, repeat_disable;
uniform vec2 cell = vec2(160.0, 160.0);
uniform vec2 origin = vec2(80.0, 145.0);
uniform vec2 grid = vec2(25.0, 10.0);
uniform float px_scale = 2.0;      // screen pixels per art pixel at 1080 lines (as figure.gdshader)
uniform float pull = 0.51;         // figure.gdshader pulls 0.5 m toward the camera; this sheet a centimetre more
uniform vec4 line_color : source_color = vec4(0.62, 0.9, 1.0, 1.0);
uniform float line_gain = 1.7;        // above the glow threshold: the line shines a little
uniform float fill = 0.62;         // how strongly the shape covers what stands in front of her
uniform float plain = 1.0;         // 1: one pale colour (the silhouette); 0 would show her own colours, fill 0 the line alone
uniform float line_px = 1.0;       // width of the line in image pixels: 2 on a painted figure, so it is as wide on the screen

varying vec2 v_uv;
varying vec2 v_cell0;

void vertex() {
	// the placement of figure.gdshader: INSTANCE_CUSTOM = frame, mirrored, -, lift in art pixels
	float fr = floor(INSTANCE_CUSTOM.x + 0.0001);
	float flip = mod(floor(INSTANCE_CUSTOM.y + 0.5), 2.0);
	float size = length(MODEL_MATRIX[0].xyz);
	vec2 q = UV;
	float col = mod(fr, grid.x);
	float row = floor(fr / grid.x + 0.0001);
	v_uv = (vec2(col, row) + q) / grid;
	v_cell0 = vec2(col, row) / grid;
	vec2 off = vec2(q.x * cell.x - origin.x, origin.y - q.y * cell.y) * size;
	off.x *= 1.0 - 2.0 * flip;         // mirrored around the foot, as figure.gdshaderinc
	off.y += INSTANCE_CUSTOM.w;
	vec3 foot = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	foot *= 1.0 - pull / max(pull + 0.01, length(foot));
	float px_world = -foot.z * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);
	VERTEX = foot + vec3(off * px_scale * (VIEWPORT_SIZE.y / 1080.0) * px_world, 0.0);
}

void fragment() {
	vec4 c = texture(atlas, v_uv);
	if (c.a < 0.5) {
		// the line: an empty pixel next to a painted one of the same cell
		vec2 px = line_px / (grid * cell);
		vec2 lo = v_cell0 + px * 0.5;
		vec2 hi = v_cell0 + 1.0 / grid - px * 0.5;
		float near = texture(atlas, clamp(v_uv + vec2(px.x, 0.0), lo, hi)).a + texture(atlas, clamp(v_uv - vec2(px.x, 0.0), lo, hi)).a
			+ texture(atlas, clamp(v_uv + vec2(0.0, px.y), lo, hi)).a + texture(atlas, clamp(v_uv - vec2(0.0, px.y), lo, hi)).a;
		if (near < 0.5) {
			discard;
		}
		ALBEDO = line_color.rgb * line_gain;
		ALPHA = line_color.a;
	} else {
		if (fill < 0.01) {
			discard;
		}
		ALBEDO = mix(c.rgb * 1.15 + 0.03, line_color.rgb * 0.7, plain);
		ALPHA = fill;
	}
}
