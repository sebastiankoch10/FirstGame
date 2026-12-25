// Soft contact shadow under a figure: a flat dark spot, drawn over floor and water.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

#include "res://shaders/relief.gdshaderinc"
uniform float strength = 0.5;
void vertex() {
	float drape = relief_drape(MODEL_MATRIX, VERTEX);
	VERTEX.y += drape / max(length(MODEL_MATRIX[1].xyz), 0.001);
	POSITION = relief_nearer(PROJECTION_MATRIX, MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
}

void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	float r = length(c);
	ALBEDO = vec3(0.0, 0.004, 0.012);
	ALPHA = strength * smoothstep(1.0, 0.25, r) * COLOR.a;
}
