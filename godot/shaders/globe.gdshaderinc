// The round world of the level choice (WorldGlobe, tests/tools/world3d/weltkugel.py): a flat sheet bent round the ball.
// u runs along the way, v across it (metres); the sheet's own z points against the way, so its faces look outwards.
uniform float radius = 44.0;
uniform float around = 276.46;
uniform float half_w = 26.0;
uniform float h_low = -6.0;
uniform float h_span = 24.0;
uniform sampler2D height_tex : filter_nearest, repeat_enable;
instance uniform vec2 stretch = vec2(0.0, 27.646);      // where the sheet begins along the way, and its length

vec2 along(vec2 sheet) {
	return vec2(stretch.x + (1.0 - sheet.y) * stretch.y, (sheet.x - 0.5) * 2.0 * half_w);
}

vec2 map_uv(vec2 uv) {
	return vec2(uv.x / around, uv.y / (2.0 * half_w) + 0.5);
}

float h_at(ivec2 c, ivec2 size) {
	vec3 t = texelFetch(height_tex, ivec2((c.x + size.x) % size.x, clamp(c.y, 0, size.y - 1)), 0).rgb;
	return (floor(t.r * 255.0 + 0.5) * 256.0 + floor(t.g * 255.0 + 0.5)) / 65535.0 * h_span + h_low;
}

float height(vec2 uv) {
	ivec2 size = textureSize(height_tex, 0);
	vec2 p = map_uv(uv) * vec2(size) - 0.5;
	ivec2 c = ivec2(floor(p));
	vec2 f = p - floor(p);
	return mix(mix(h_at(c, size), h_at(c + ivec2(1, 0), size), f.x), mix(h_at(c + ivec2(0, 1), size), h_at(c + ivec2(1, 1), size), f.x), f.y);
}

vec3 up_at(vec2 uv) {
	float a = uv.x / radius, b = uv.y / radius;
	return vec3(sin(b), cos(b) * cos(a), -cos(b) * sin(a));
}

vec3 fore_at(vec2 uv) {
	float a = uv.x / radius;
	return vec3(0.0, -sin(a), -cos(a));
}

vec3 side_at(vec2 uv) {
	float a = uv.x / radius, b = uv.y / radius;
	return vec3(cos(b), -sin(b) * cos(a), sin(b) * sin(a));
}
