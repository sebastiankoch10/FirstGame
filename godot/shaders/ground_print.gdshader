// What stays on the ground of a world where someone stepped or landed (WorldAnswer): a footprint, or the shallow dish
// of a heavy landing. Flat, lit by the world like the ground, it fades over its life. One instance per print:
// INSTANCE_CUSTOM = seconds of the world when it was made, kind (0 a foot, 1 a dish), strength, seconds it stays.
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, shadows_disabled, specular_disabled;

#include "res://shaders/relief.gdshaderinc"

uniform float now = 0.0;
uniform vec4 dark : source_color = vec4(0.20, 0.13, 0.07, 0.45);     // the pressed ground and how much of it shows
uniform vec3 rim : source_color = vec3(0.95, 0.80, 0.55);            // what was thrown up round it
varying vec4 data;

void vertex() {
	float drape = relief_drape(MODEL_MATRIX, VERTEX);
	VERTEX.y += drape / max(length(MODEL_MATRIX[1].xyz), 0.001);
	POSITION = relief_nearer(PROJECTION_MATRIX, MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	data = INSTANCE_CUSTOM;
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float left = clamp(1.0 - (now - data.x) / max(data.w, 0.01), 0.0, 1.0);
	float fade = smoothstep(0.0, 0.4, left) * data.z;
	float press;
	float up;
	if (data.y < 0.5) {
		float ball = length((q - vec2(0.0, -0.30)) / vec2(0.60, 0.62));
		float heel = length((q - vec2(0.0, 0.54)) / vec2(0.44, 0.38));
		float d = min(ball, heel);
		press = 1.0 - smoothstep(0.7, 1.0, d);
		up = smoothstep(0.85, 1.05, d) * (1.0 - smoothstep(1.05, 1.4, d)) * 0.35;
	} else {
		float r = length(q);
		float ragged = 0.06 * sin(atan(q.y, q.x) * 7.0 + data.x * 3.0);
		press = (1.0 - smoothstep(0.42, 0.70 + ragged, r)) * 0.8;
		up = smoothstep(0.55, 0.74 + ragged, r) * (1.0 - smoothstep(0.76 + ragged, 0.98, r)) * 0.5;
	}
	ALBEDO = mix(dark.rgb, rim, up / max(press + up, 0.001));
	ROUGHNESS = 1.0;
	ALPHA = clamp(press * dark.a + up * 0.5, 0.0, 1.0) * fade;
}
