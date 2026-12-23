// The floor of the running level for flat light lying on it (WorldView._floor_map): r = floor height (m), g = open
// ground. Light that would run into a wall, a pillar or over an edge ends softly there instead of being cut off.
global uniform sampler2D floor_map : filter_linear, repeat_disable;
global uniform vec4 floor_rect;      // x, y, width, height in world units

float floor_fade(vec3 at) {
	if (floor_rect.z <= 0.0) {
		return 1.0;
	}
	vec2 u = (at.xz * 48.0 + vec2(2048.0) - floor_rect.xy) / floor_rect.zw;
	vec2 f = texture(floor_map, u).rg;
	return smoothstep(0.45, 0.95, f.g) * (1.0 - smoothstep(0.3, 0.7, abs(at.y - f.r)));
}
