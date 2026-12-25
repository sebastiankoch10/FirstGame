// The paper lanterns that drift on the channels of the sunken temple (LanternView): the lit paper, or (halo) the light
// each lays on the water. A push of the fight rocks them away. INSTANCE_CUSTOM: phase, presence.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

#include "res://shaders/world_answer.gdshaderinc"

uniform float halo = 0.0;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
varying vec4 data;
varying float up;

void vertex() {
	data = INSTANCE_CUSTOM;
	up = VERTEX.y;
	vec3 at = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec2 way = push_way(at.xz) * 0.7;
	float t = TIME * 1.3 + data.x * 6.283;
	if (halo < 0.5) {
		VERTEX.x += (up + 0.3) * (0.07 * sin(t) + way.x);
		VERTEX.z += (up + 0.3) * (0.06 * cos(t * 0.8) + way.y);
	}
	VERTEX += vec3(way.x, halo < 0.5 ? 0.03 * sin(t * 1.1) : 0.0, way.y);
}

void fragment() {
	float flick = 0.88 + 0.12 * sin(TIME * 7.0 + data.x * 40.0);
	if (halo > 0.5) {
		float d = length(UV * 2.0 - 1.0);
		float wave = 0.65 + 0.7 * (texture(noise_tex, UV * 0.6 + vec2(TIME * 0.03, data.x)).r - 0.3);
		ALBEDO = vec3(1.0, 0.46, 0.16) * pow(max(0.0, 1.0 - d), 2.0) * wave * flick;
		ALPHA = 0.75 * data.y;
	} else {
		float h = clamp(up / 0.6 + 0.5, 0.0, 1.0);
		float frame = smoothstep(0.40, 0.47, abs(UV.x * 3.0 - floor(UV.x * 3.0) - 0.5));
		vec3 paper = mix(vec3(2.3, 1.25, 0.50), vec3(1.3, 0.42, 0.14), h);
		ALBEDO = paper * (1.0 - frame * 0.6) * flick;
		ALPHA = 0.9 * data.y;
	}
}
