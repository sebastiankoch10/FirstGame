// Air, dust or shadow that whirls (FxCraft.swirl): a torn sheet of streaks that runs round a middle. Flat it is the disc
// of a whirling blade, drawn up a funnel of wind, cut open the sweep of a claw. Many in one draw call.
// Instance matrix: x and z = its outer radius, y = its height (the sheet climbs from its inner to its outer rim).
// COLOR: its colour (linear), a: strength. INSTANCE_CUSTOM: x own number, y inner radius as a share, z the share of the
// full circle it covers, w: whole part = (turns a second + 10) * 10, broken part = how much it covers what lies behind.
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform float now = 0.0;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
#include "res://shaders/hero_front.gdshaderinc"
varying flat vec4 v_col;
varying flat vec4 v_own;           // own number, share of the circle, turns a second, cover
varying flat float v_high;

void vertex() {
	float arc = INSTANCE_CUSTOM.z;
	float whole = floor(INSTANCE_CUSTOM.w);
	float a = UV.x * arc * 6.2831853;
	float r = mix(INSTANCE_CUSTOM.y, 1.0, UV.y);
	v_high = length(MODEL_MATRIX[1].xyz);
	vec2 sway = v_high > 0.3 ? vec2(sin(now * 2.7 + UV.y * 5.0 + INSTANCE_CUSTOM.x * 40.0), cos(now * 2.1 + UV.y * 4.0 + INSTANCE_CUSTOM.x * 70.0)) * 0.10 * UV.y : vec2(0.0);
	VERTEX = vec3(cos(a) * r + sway.x, UV.y, -sin(a) * r + sway.y);
	v_col = COLOR;
	v_own = vec4(INSTANCE_CUSTOM.x, arc, whole / 10.0 - 10.0, (INSTANCE_CUSTOM.w - whole) / 0.9);
}

void fragment() {
	DEPTH = depth_round_hero(FRAGCOORD.z, VERTEX.z, SCREEN_UV, PROJECTION_MATRIX);
	float arc = v_own.y;
	float spin = v_own.z;
	float u = UV.x * arc;                             // turns round the middle
	float v = clamp(UV.y, 0.0, 1.0);
	float tall = smoothstep(0.3, 1.0, v_high);
	float way = sign(spin);
	float n1 = texture(noise_tex, vec2(u * 2.0 - now * spin * 2.0 + v * 0.9 * way, v * mix(0.8, 0.5, tall) + v_own.x)).r;
	float n2 = texture(noise_tex, vec2(u * 3.0 - now * spin * 4.0 + v * 1.4 * way, v * 3.2 + v_own.x * 3.0)).r;
	float torn = smoothstep(mix(0.40, 0.50, tall), 0.72, n1 * 0.55 + n2 * 0.55);
	float env = mix(smoothstep(0.0, 0.30, v) * smoothstep(1.0, 0.86, v), smoothstep(0.0, 0.10, v) * pow(1.0 - v, 1.1), tall);
	float cut = 1.0;
	if (arc < 0.99) {                                 // open: it has a head, and thins out behind it
		float w = clamp(way > 0.0 ? UV.x : 1.0 - UV.x, 0.0, 1.0);
		cut = pow(w, 1.4) * smoothstep(1.0, 0.955, w);
		env = smoothstep(0.0, 0.42, v - (1.0 - w) * 0.35) * smoothstep(1.0, 0.90, v);
	}
	float rim = smoothstep(0.70, 0.90, v) * smoothstep(1.0, 0.94, v) * smoothstep(0.40, 0.72, n1 * 0.45 + n2 * 0.6) * (1.0 - tall);
	float a = clamp((torn * 0.85 + rim * 0.55 + (arc < 0.99 ? 0.20 : 0.0)) * env * cut, 0.0, 1.0) * v_col.a;
	vec3 lite = v_col.rgb * 1.5 + vec3(0.12) * v_own.w;
	vec3 c = mix(v_col.rgb * 0.55, lite, clamp(torn * n2 * 1.3 + rim * 0.5 + (arc < 0.99 ? smoothstep(0.6, 0.95, v) * 0.5 : 0.0), 0.0, 1.0));
	c *= mix(1.0, 0.62, tall);
	ALBEDO = c * a;
	ALPHA = a * v_own.w;
}
