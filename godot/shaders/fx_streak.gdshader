// Burning pieces an impact throws (FxCraft.streak): each flies its own curve, drags a tail of what it was a moment
// ago, falls, skids and cools on the ground. The curve is computed here from its start, so one draw call shows them all.
// Instance matrix: origin = start, column 0 = speed (m/s), column 1 = gravity, drag, height of the ground (world),
// column 2 = width (m), length of the tail (s), 0. COLOR: its colour (linear), a: strength.
// INSTANCE_CUSTOM: born, life, own number, how white it is at first.
// smoke: the same curve once more, as the smoke it leaves behind.
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform float now = 0.0;
uniform bool smoke = false;
uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform vec3 air = vec3(1.0);
#include "res://shaders/hero_front.gdshaderinc"
varying flat vec4 v_col;
varying flat vec4 v_own;           // share of its life, own number, white, age
varying vec2 v_uv;
varying float v_old;               // seconds since the piece passed here

vec3 path(vec3 p0, vec3 v, vec3 m, float t) {
	float k = max(m.y, 0.01);
	vec3 p = p0 + v * (1.0 - exp(-k * t)) / k + vec3(0.0, 0.5 * m.x * t * t, 0.0);
	p.y = max(p.y, m.z + 0.05);
	return p;
}

void vertex() {
	vec3 p0 = MODEL_MATRIX[3].xyz;
	vec3 v = MODEL_MATRIX[0].xyz;
	vec3 m = MODEL_MATRIX[1].xyz;
	vec2 w = MODEL_MATRIX[2].xy;
	float age = now - INSTANCE_CUSTOM.x;
	float life = INSTANCE_CUSTOM.y;
	float u = VERTEX.x;                              // 0 head .. 1 end of the tail
	float fly = smoke ? min(age, life * 0.45) : age;  // the smoke follows only while it burns
	float tail = smoke ? fly : min(w.y, max(age, 0.02));
	float t = max(0.0, fly - u * tail);
	vec3 p = path(p0, v, m, t);
	vec3 q = path(p0, v, m, t + 0.012) - path(p0, v, m, max(0.0, t - 0.012));
	v_old = age - t;
	float wide = w.x;
	if (smoke) {
		wide *= 2.2 + v_old * 7.0;
		p.y += v_old * v_old * 0.5 + v_old * 0.25;
		p.xz += vec2(sin(u * 9.0 + INSTANCE_CUSTOM.z * 40.0), cos(u * 7.0 + INSTANCE_CUSTOM.z * 60.0)) * v_old * 0.12;
	} else {
		float s = clamp(age / life, 0.0, 1.0);
		wide *= (1.0 - u * 0.75) * (1.0 - 0.6 * s);
	}
	vec3 c = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
	vec2 along = (mat3(VIEW_MATRIX) * q).xy;
	float len = length(along);
	along = len > 0.002 ? along / len : vec2(1.0, 0.0);
	c.xy += vec2(-along.y, along.x) * VERTEX.z * wide;
	if (!smoke) {
		c.xy += along * (0.5 - u) * wide * (1.0 - smoothstep(0.0, 0.12, len) * 0.7);   // one that lies still is a dot
	}
	c *= 1.0 - 0.3 / max(0.31, length(c));
	VERTEX = (age < 0.0 || age >= life) ? vec3(0.0) : c;
	NORMAL = vec3(0.0, 0.0, 1.0);
	v_uv = UV;
	v_col = COLOR;
	v_own = vec4(clamp(age / life, 0.0, 1.0), INSTANCE_CUSTOM.z, INSTANCE_CUSTOM.w, age);
}

void fragment() {
	DEPTH = depth_round_hero(FRAGCOORD.z, VERTEX.z, SCREEN_UV, PROJECTION_MATRIX);
	float side = abs(v_uv.y - 0.5) * 2.0;
	float s = v_own.x;
	if (smoke) {
		float n = texture(noise_tex, vec2(v_uv.x * 1.6 + v_own.y, v_uv.y * 0.7 + v_own.y * 3.0 - v_old * 0.3)).r;
		float a = smoothstep(1.0, 0.25, side + (0.5 - n) * 1.1) * v_col.a;
		a *= smoothstep(0.0, 0.08, v_old) * pow(1.0 - s, 1.4) * (1.0 - v_uv.x * 0.55);
		vec3 c = v_col.rgb * mix(0.55, 1.25, n) * air;
		ALBEDO = c * a;
		ALPHA = a;
	} else {
		float n = texture(noise_tex, vec2(v_uv.x * 0.8 + v_own.y * 5.0 + v_own.w * 1.5, v_uv.y * 0.4 + v_own.y)).r;
		float heat = clamp((1.0 - s) * (1.0 - v_uv.x * 0.8), 0.0, 1.0);
		float u = v_uv.x;                             // a drop: round at its head, drawn out and torn at its end
		float shape = sqrt(clamp(u / 0.14, 0.0, 1.0)) * pow(1.0 - u, 0.7);
		side = side / max(0.02, shape) + (n - 0.5) * u * 1.4;
		float body = pow(clamp(1.0 - side, 0.0, 1.0), 1.3) * smoothstep(0.0, 0.25, heat - (n - 0.5) * u * 1.3);
		vec3 hue = v_col.rgb / max(0.001, max(max(v_col.r, v_col.g), v_col.b));
		vec3 c = mix(hue * hue * 0.5, hue * 1.7, smoothstep(0.1, 0.6, heat));
		c = mix(c, mix(hue, vec3(1.0, 0.93, 0.8), 0.75) * 2.6, smoothstep(0.55, 0.95, heat) * v_own.z * smoothstep(0.85, 0.2, side));
		c *= 0.8 + 0.2 * sin(v_own.w * 40.0 + v_own.y * 90.0);
		ALBEDO = c * body * v_col.a;
		ALPHA = body * v_col.a * 0.8 * v_own.z;        // it covers what is behind it: orange stays orange over blue stone
	}
}
