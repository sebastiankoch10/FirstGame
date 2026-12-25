// The body of figure_ghost.gdshader and figure_ghost_living.gdshader (LIVING: the joined, bent picture of LivingHero).
#ifdef LIVING
#include "res://shaders/figure_living.gdshaderinc"
varying vec2 v_at;
varying vec2 v_from;
varying float v_turn;
varying float v_running;
uniform sampler2D atlas : source_color, filter_linear, repeat_disable;      // as the samplers living() shares it with
#else
uniform sampler2D atlas : source_color, filter_nearest, repeat_disable;
#endif
uniform vec2 cell = vec2(160.0, 160.0);
uniform vec2 origin = vec2(80.0, 145.0);
uniform vec2 grid = vec2(25.0, 10.0);
uniform float px_scale = 2.0;      // screen pixels per art pixel at 1080 lines (as figure.gdshader)
uniform float pull = 0.51;         // figure.gdshader pulls 0.5 m toward the camera; this sheet a centimetre more
uniform vec4 line_color : source_color = vec4(0.5, 0.72, 0.9, 1.0);
uniform float line_gain = 1.2;        // above the glow threshold: the line shines a little
uniform float fill = 0.35;         // how strongly the shape covers what stands in front of her
uniform float plain = 1.0;         // 1: one pale colour (the silhouette); 0 would show her own colours, fill 0 the line alone
uniform float line_px = 1.0;       // width of the line in image pixels: 2 on a painted figure, so it is as wide on the screen
uniform float patch_px = 9.0;      // radius of the patch that is judged, in screen pixels at 1080 lines
uniform float patch_share = 0.27;  // share of the patch that must be covered for the silhouette to show
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;

varying vec2 v_uv;
varying vec2 v_cell0;

void vertex() {
	// the placement of figure.gdshader: INSTANCE_CUSTOM = frame, mirrored, -, lift in art pixels
	float fr = floor(INSTANCE_CUSTOM.x + 0.0001);
	float flip = mod(floor(INSTANCE_CUSTOM.y + 0.5), 2.0);
	float size = length(MODEL_MATRIX[0].xyz);
	vec2 q = UV;
#ifdef LIVING
	q = (q * (cell + 2.0 * LIVING_PAD) - LIVING_PAD) / cell;
	v_at = q * cell;
	v_turn = 1.0 - 2.0 * flip;
	v_running = step(7.5, INSTANCE_CUSTOM.y);
#endif
	float col = mod(fr, grid.x);
	float row = floor(fr / grid.x + 0.0001);
	v_uv = (vec2(col, row) + q) / grid;
	v_cell0 = vec2(col, row) / grid;
	vec2 off = vec2(q.x * cell.x - origin.x, origin.y - q.y * cell.y);
	off.x *= 1.0 - 2.0 * flip;         // mirrored around the foot, as figure.gdshaderinc
#ifdef LIVING
	off += torso_shift * v_running;
	v_from = off;
	off = vec2(off.x * cos(COLOR.a) + off.y * sin(COLOR.a), -off.x * sin(COLOR.a) + off.y * cos(COLOR.a));
#endif
	off *= size;
	off.y += INSTANCE_CUSTOM.w;
	vec3 foot = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	foot *= 1.0 - pull / max(pull + 0.01, length(foot));
	float px_world = -foot.z * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);
	VERTEX = foot + vec3(off * px_scale * (VIEWPORT_SIZE.y / 1080.0) * px_world, 0.0);
}

// How much of the patch round a pixel lies under something nearer than this sheet: 0 free .. 1 all covered.
float covered(vec2 uv, vec2 px, mat4 inv_projection, float own_z) {
	float n = 0.0;
	for (int i = 0; i < 17; i++) {
		float r = sqrt(float(i) / 16.0);
		float a = float(i) * 2.39996;             // golden angle: no sample falls into the grid of the dithering
		vec2 at = uv + vec2(cos(a), sin(a)) * r * px;
		vec4 v = inv_projection * vec4(at * 2.0 - 1.0, textureLod(depth_tex, at, 0.0).r, 1.0);
		n += step(own_z + 0.002, v.z / v.w);
	}
	return n / 17.0;
}

vec4 picture(vec2 step_px) {
#ifdef LIVING
	vec3 slope;
	return living(atlas, v_at + step_px * vec2(v_turn, 1.0), cell, origin, v_cell0, grid, v_from + step_px * vec2(1.0, -1.0), v_turn, v_running, slope);
#else
	vec2 px = line_px / (grid * cell);
	return texture(atlas, clamp(v_uv + step_px / (grid * cell), v_cell0 + px * 0.5, v_cell0 + 1.0 / grid - px * 0.5));
#endif
}

void fragment() {
	vec2 px = patch_px * (VIEWPORT_SIZE.y / 1080.0) / VIEWPORT_SIZE;
	if (covered(SCREEN_UV, px, INV_PROJECTION_MATRIX, VERTEX.z) < patch_share) {
		discard;
	}
	vec4 c = picture(vec2(0.0));
	if (c.a < 0.5) {
		// the line: an empty pixel next to a painted one of the same cell
		float near = picture(vec2(line_px, 0.0)).a + picture(vec2(-line_px, 0.0)).a + picture(vec2(0.0, line_px)).a + picture(vec2(0.0, -line_px)).a;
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
