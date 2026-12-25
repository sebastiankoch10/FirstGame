// The shadow of a living figure (LivingHero): seen by no camera, only drawn into the shadow maps. An upright sheet over
// the foot with the picture she shows; the figure itself is lit where it stands upright, a hand nearer to the light
// (v_stand in figure.gdshaderinc), so it never lies in its own shadow. It falls on ground, steps and walls like every other.
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, unshaded;

#include "res://shaders/figure_living.gdshaderinc"
uniform sampler2D atlas : source_color, filter_linear, repeat_disable;
uniform vec2 cell = vec2(160.0, 160.0);
uniform vec2 origin = vec2(80.0, 145.0);
uniform vec2 grid = vec2(25.0, 10.0);
uniform vec3 stand_right = vec3(1.0, 0.0, 0.0);

varying vec2 v_at;
varying vec2 v_from;
varying vec2 v_cell0;
varying float v_turn;
varying float v_running;

void vertex() {
	// INSTANCE_CUSTOM and COLOR.a as in figure.gdshaderinc
	float fr = floor(INSTANCE_CUSTOM.x + 0.0001);
	float bits = floor(INSTANCE_CUSTOM.y + 0.5);
	v_turn = 1.0 - 2.0 * mod(bits, 2.0);
	v_running = step(7.5, bits);
	v_at = UV * (cell + 2.0 * LIVING_PAD) - LIVING_PAD;
	v_cell0 = vec2(mod(fr, grid.x), floor(fr / grid.x + 0.0001)) / grid;
	vec2 off = vec2((v_at.x - origin.x) * v_turn, origin.y - v_at.y) + torso_shift * v_running;
	v_from = off;
	float tilt = COLOR.a;
	off = vec2(off.x * cos(tilt) + off.y * sin(tilt), -off.x * sin(tilt) + off.y * cos(tilt));
	off = off * length(MODEL_MATRIX[0].xyz) + vec2(0.0, INSTANCE_CUSTOM.w);
	vec3 foot = MODEL_MATRIX[3].xyz;
	vec3 at = foot + (stand_right * off.x + vec3(0.0, off.y, 0.0)) / 48.0;
	VERTEX = (VIEW_MATRIX * vec4(at, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	vec3 slope;
	// what is thinner than a hand throws no shadow (the blade alone would lie on the ground as a dotted line), and small
	// points of hair and cape grow round
	float full = 0.0;
	for (int i = 0; i < 8; i++) {
		vec2 d = vec2(cos(float(i) * 0.7854), sin(float(i) * 0.7854)) * (i % 2 == 0 ? 5.0 : 3.0);
		full += living(atlas, v_at + d, cell, origin, v_cell0, grid, v_from + vec2(d.x * v_turn, -d.y), v_turn, v_running, slope).a;
	}
	if (full < 4.6) {
		discard;
	}
	ALBEDO = vec3(0.0);
}
