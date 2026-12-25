// The mirror of a smooth ground (AirView): one sheet over the whole picture, drawn before all effects. Where the
// picture shows level ground it lays the reflection of what stands on it (mirror.gdshaderinc); dark, smooth ground
// mirrors more than bright, sandy one.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "res://shaders/mirror.gdshaderinc"
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float strength = 0.5;
uniform vec2 dark = vec2(0.10, 0.34);      // from this brightness of the ground on it mirrors less, from that not at all
uniform float rough = 0.05;                // how much its unevenness bends the picture

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0);
}

void fragment() {
	vec3 p = mirror_view_pos(SCREEN_UV, INV_PROJECTION_MATRIX);
	vec3 up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	vec3 n = normalize(cross(dFdx(p), dFdy(p)));
	float level = smoothstep(0.93, 0.99, abs(dot(n, up)));
	vec3 base = textureLod(mirror_screen, SCREEN_UV, 2.0).rgb;
	float smooth_k = 1.0 - smoothstep(dark.x, dark.y, dot(base, vec3(0.3, 0.55, 0.15)));
	float a = 0.0;
	vec3 c = vec3(0.0);
	if (level * smooth_k > 0.01 && length(p) < 60.0) {
		vec2 at = (INV_VIEW_MATRIX * vec4(p, 1.0)).xz;
		vec2 bend = (texture(noise_tex, at * 0.37).rg - 0.5) * rough + (texture(noise_tex, at * 1.7).gb - 0.5) * rough * 0.5;
		vec3 bent = normalize(up + (VIEW_MATRIX * vec4(bend.x, 0.0, bend.y, 0.0)).xyz);
		vec4 m = mirror_at(p, bent, PROJECTION_MATRIX, INV_PROJECTION_MATRIX);
		c = m.rgb;
		a = m.a * level * smooth_k * strength;
	}
	ALBEDO = c;
	ALPHA = a;
}
