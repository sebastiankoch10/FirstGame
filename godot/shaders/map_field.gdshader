shader_type canvas_item;
// The plan of the level made soft (MapLand): walls and pillars drawn hard come in, a smooth field goes out whose middle
// value is the edge of what one can walk on. The map draws its outline along that value, so it stays a clean, round line
// at every scale. r: walkable, g: paths, b: the boss place.
render_mode blend_disabled, unshaded;

uniform sampler2D plan : filter_linear, repeat_disable;
uniform float step_px = 1.25;

void fragment() {
	vec2 px = step_px * TEXTURE_PIXEL_SIZE;
	px = step_px / vec2(textureSize(plan, 0));
	vec4 sum = vec4(0.0);
	float all = 0.0;
	for (int y = -3; y <= 3; y++) {
		for (int x = -3; x <= 3; x++) {
			float w = exp(-float(x * x + y * y) / 6.0);
			sum += texture(plan, UV + vec2(float(x), float(y)) * px) * w;
			all += w;
		}
	}
	COLOR = vec4((sum / all).rgb, 1.0);
}
