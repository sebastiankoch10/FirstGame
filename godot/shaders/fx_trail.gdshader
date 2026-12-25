// The air a flying thing drags behind it (Trail3D of Godot 4.8, FxTrail): a broad, soft ribbon that frays into wisps
// towards its end and never thins out to a line. UV.x 0 at the thing, 1 at the end; UV.y across.
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
#include "res://shaders/hero_front.gdshaderinc"
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float pull = 0.35;
instance uniform vec4 tint = vec4(1.0);            // the body of the ribbon; w: how strong
instance uniform vec4 heart = vec4(1.0);           // its light close to the thing; w: how much of it adds light
instance uniform float own = 0.0;

void vertex() {
	// CUSTOM0: the direction of the trail and its half width (the way of the engine's own trail shader)
	if (dot(CUSTOM0.xyz, CUSTOM0.xyz) > 0.0) {
		vec3 eye = (inverse(MODELVIEW_MATRIX) * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
		vec3 side = normalize(cross(VERTEX - eye, CUSTOM0.xyz) + vec3(0.0, 1e-5, 0.0));
		float wave = sin(UV.x * 7.0 - TIME * 9.0 + own * 40.0) * 0.18 * UV.x;       // its end flutters
		VERTEX += side * (CUSTOM0.w * smoothstep(-0.12, 0.1, UV.x) * mix(1.0, 0.62, UV.x) + wave * abs(CUSTOM0.w));
		VERTEX += normalize(eye - VERTEX) * pull;
	}
}

void fragment() {
	DEPTH = depth_round_hero(FRAGCOORD.z, VERTEX.z, SCREEN_UV, PROJECTION_MATRIX);
	float across = abs(UV.y - 0.5) * 2.0;
	float n = texture(noise_tex, vec2(UV.x * 0.8 - TIME * 0.7 + own, UV.y * 0.28 + own * 3.0)).g;
	float n2 = texture(noise_tex, vec2(UV.x * 2.1 - TIME * 1.3, UV.y * 0.7 + own)).r;
	float body = 1.0 - across * across;
	// what is left of it: whole at the thing, torn at its end
	float torn = smoothstep(0.25, 0.75, n * 0.65 + n2 * 0.35) - 0.5;
	float left = body * (1.0 - UV.x * 0.9) * 0.85 + torn * (0.75 + 0.6 * UV.x);
	float a = smoothstep(0.1, 0.95, left) * (1.0 - smoothstep(0.55, 1.0, UV.x)) * smoothstep(0.0, 0.12, UV.x) * body;
	float core = smoothstep(0.6, 1.2, left) * (1.0 - UV.x);
	vec3 c = mix(tint.rgb, heart.rgb, core * 0.8);
	ALBEDO = c * a * tint.a;
	ALPHA = a * tint.a * (1.0 - heart.w * (0.45 + 0.4 * core));
}
