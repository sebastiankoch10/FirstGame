shader_type canvas_item;
// The game behind an open window: softly out of focus, darker and a little paler, so nothing of it is read as text.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float amount : hint_range(0.0, 1.0) = 1.0;
uniform float bright : hint_range(0.0, 1.0) = 0.4;

void fragment() {
	vec3 sum = vec3(0.0);
	float n = 0.0;
	for (int y = -2; y <= 2; y++) {
		for (int x = -2; x <= 2; x++) {
			float w = exp(-0.28 * float(x * x + y * y));
			sum += textureLod(screen, SCREEN_UV + vec2(float(x), float(y)) * SCREEN_PIXEL_SIZE * 11.0 * amount, 3.4 * amount).rgb * w;
			n += w;
		}
	}
	vec3 c = sum / n;
	c = mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, mix(1.0, 0.8, amount));
	float edge = smoothstep(0.25, 0.95, length((SCREEN_UV - vec2(0.5, 0.45)) * vec2(1.15, 1.0)));
	COLOR = vec4(c * mix(1.0, bright * (1.0 - 0.55 * edge), amount), 1.0);
}
