// Shafts of light (FxCraft.shaft): a bundle of rays, white for a moment, that narrows and goes out. It falls from the
// sky, stands on a place or lies on the ground like the rays of a star. All of them in one draw call, by the clock.
// Instance matrix: origin = its foot, column 0 = the way to its far end, column 1 = width at its foot (m), how many times
// as wide its far end is, how bright its far end stays (0..1). COLOR: its colour, a: strength.
// INSTANCE_CUSTOM: born, life, own number, seconds until it has come down from its far end to its foot.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform float now = 0.0;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
#include "res://shaders/hero_front.gdshaderinc"
varying flat vec4 v_col;
varying flat vec4 v_own;           // share of its life, own number, how far it has come down, brightness of its far end
varying flat float v_age;
varying flat float v_foot;          // how far its round foot reaches up, as a share of its length
varying vec2 v_uv;

void vertex() {
	float age = now - INSTANCE_CUSTOM.x;
	float life = INSTANCE_CUSTOM.y;
	float s = clamp(age / life, 0.0, 1.0);
	vec3 m = MODEL_MATRIX[1].xyz;
	vec3 p = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz;
	vec3 d = mat3(VIEW_MATRIX) * MODEL_MATRIX[0].xyz;
	vec2 across = length(d.xy) > 0.001 ? normalize(vec2(-d.y, d.x)) : vec2(1.0, 0.0);
	float wide = m.x * mix(1.0, m.y, VERTEX.x) * (1.0 - 0.62 * s * s) * (0.55 + 0.45 * smoothstep(0.0, 0.05, age));
	vec3 v = p + d * VERTEX.x + vec3(across * VERTEX.z * wide, 0.0);
	v *= 1.0 - 0.35 / max(0.36, length(v));
	v_foot = min(0.45, 0.30 * wide / max(0.05, length(d)));
	VERTEX = (age < 0.0 || age >= life) ? vec3(0.0) : v;
	NORMAL = vec3(0.0, 0.0, 1.0);
	v_uv = UV;
	v_col = COLOR;
	v_age = age;
	v_own = vec4(s, INSTANCE_CUSTOM.z, INSTANCE_CUSTOM.w > 0.0 ? age / INSTANCE_CUSTOM.w : 2.0, m.z);
}

void fragment() {
	DEPTH = depth_round_hero(FRAGCOORD.z, VERTEX.z, SCREEN_UV, PROJECTION_MATRIX);
	if (1.0 - v_uv.x > v_own.z) {
		discard;
	}
	float side = clamp((v_uv.y - 0.5) * 2.0, -1.0, 1.0);        // past the edge pow() would be no number and burn white
	float along = clamp(v_uv.x, 0.0, 1.0);
	float rays = texture(noise_tex, vec2(v_uv.y * 0.9 + v_own.y * 7.0, v_uv.x * 0.10 - v_age * 0.22 + v_own.y)).r;
	float fine = texture(noise_tex, vec2(v_uv.y * 2.6 + v_own.y * 3.0, v_uv.x * 0.06 + v_age * 0.15)).r;
	float body = pow(1.0 - abs(side), 1.15) * (0.18 + 1.05 * smoothstep(0.38, 0.72, rays * 0.6 + fine * 0.45));
	float heart = smoothstep(0.34, 0.0, abs(side)) * 0.55;
	float white = exp(-max(v_age, 0.0) * 20.0);
	float far = mix(pow(1.0 - along, 1.25), 1.0, v_own.w * (1.0 - along * 0.5)) * smoothstep(1.0, 0.90, along);
	float edge = v_foot * (1.0 - sqrt(max(0.0, 1.0 - side * side)));      // a wide one stands on a round, soft foot
	far *= smoothstep(edge, edge + v_foot * 0.9 + 0.004, along);
	float k = pow(1.0 - v_own.x, 1.3) * smoothstep(0.0, 0.03, v_age);
	vec3 c = mix(v_col.rgb, vec3(1.0, 0.98, 0.93), 0.10 + 0.55 * white) * (0.9 + 1.0 * white);
	ALBEDO = (c * heart + v_col.rgb * body) * far * k * v_col.a;
}
