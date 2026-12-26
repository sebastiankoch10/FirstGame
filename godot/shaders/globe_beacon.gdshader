// A shaft of warm light over the next level of the campaign: it shows behind the curve of the world where the way leads.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;

void vertex() {
	vec3 foot = MODEL_MATRIX[3].xyz;
	vec3 up = normalize(foot);
	vec3 side = normalize(cross(up, CAMERA_POSITION_WORLD - foot));
	VERTEX = (inverse(MODEL_MATRIX) * vec4(foot + side * VERTEX.x + up * VERTEX.y, 1.0)).xyz;
}

void fragment() {
	float x = abs(UV.x - 0.5) * 2.0;
	float up = clamp(1.0 - UV.y, 0.0, 1.0);
	float body = exp(-x * x * 16.0) * 0.55 + exp(-x * x * 90.0) * 0.5;
	float drift = texture(noise_tex, vec2(UV.x * 0.8, UV.y * 1.3 + TIME * 0.05)).r;
	float a = body * pow(1.0 - up, 1.5) * smoothstep(0.0, 0.03, up) * (0.55 + 0.7 * drift);
	a *= smoothstep(30.0, 38.0, -VERTEX.z);
	ALBEDO = vec3(1.0, 0.70, 0.30) * a * 0.85;
}
