// Light of an element that runs over the ground without a line: a soft, ragged front (frost creeping out, the heat of
// a big blast) and a thin veil behind it that fades. Never a clean circle: the own effects draw no ring lines.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

#include "res://shaders/relief.gdshaderinc"
uniform sampler2D noise_tex : filter_linear, repeat_enable;
instance uniform vec4 tint = vec4(1.0);
instance uniform vec4 wave = vec4(0.5, 0.3, 1.0, 0.2);        // front radius 0..1, width of the front, its strength, veil behind it
#include "res://shaders/floor_fade.gdshaderinc"

varying vec3 v_world;

void vertex() {
	float drape = relief_drape(MODEL_MATRIX, VERTEX);
	VERTEX.y += drape / max(length(MODEL_MATRIX[1].xyz), 0.001);
	POSITION = relief_nearer(PROJECTION_MATRIX, MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	float r = length(c);
	float n1 = texture(noise_tex, c * 0.8 + vec2(0.13, 0.57)).r;
	float n2 = texture(noise_tex, c * 2.1 + vec2(TIME * 0.04, -TIME * 0.03)).g;
	float n3 = texture(noise_tex, c * 3.7 + vec2(0.71, 0.29)).r;
	// the noise moves the front in and out, so its edge is a row of tongues and not a circle
	float d = r + (n1 - 0.5) * 0.42 - wave.x;
	// most of the front is dark: single tongues carry the light, so it never reads as a filled disc
	float gap = smoothstep(0.4, 0.7, n3);
	float front = smoothstep(wave.y, 0.0, abs(d)) * (0.03 + 1.5 * n2 * n2 * gap) * wave.z;
	float veil = smoothstep(0.04, -0.06, d) * (0.1 + 0.9 * n2 * n2) * wave.w;
	float inside = smoothstep(1.0, 0.82, r);
	ALBEDO = tint.rgb * 0.6;
	ALPHA = clamp(front + veil, 0.0, 1.0) * tint.a * inside * floor_fade(v_world);
}
