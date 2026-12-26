// A soft bank of mist that always faces the eye and drifts in itself.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec4 tone : source_color = vec4(0.5, 0.56, 0.68, 1.0);
varying float seed;

void vertex() {
	vec3 mid = MODEL_MATRIX[3].xyz;
	float size = length(MODEL_MATRIX[0].xyz);
	vec3 up = normalize(mid);
	vec3 to = normalize(CAMERA_POSITION_WORLD - mid);
	vec3 side = normalize(cross(up, to));
	vec3 w = mid + (side * VERTEX.x + normalize(cross(to, side)) * VERTEX.y * 0.42) * size;
	seed = fract(dot(mid, vec3(0.131, 0.217, 0.173)));
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
}

void fragment() {
	vec2 p = UV - 0.5;
	float n = texture(noise_tex, UV * vec2(0.5, 0.22) + vec2(seed * 7.0 + TIME * 0.008, seed * 3.0)).r;
	float m = texture(noise_tex, UV * vec2(1.1, 0.5) + vec2(seed * 5.0 - TIME * 0.012, seed)).g;
	float a = smoothstep(0.5, 0.05, length(p * vec2(1.0, 1.08))) * smoothstep(0.28, 0.75, n * 0.65 + m * 0.45);
	float z = texture(depth_tex, SCREEN_UV).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
	a *= smoothstep(0.0, 2.2, VERTEX.z - v.z / v.w) * smoothstep(4.0, 9.0, -VERTEX.z);
	ALBEDO = tone.rgb;
	ALPHA = a * tone.a;
}
