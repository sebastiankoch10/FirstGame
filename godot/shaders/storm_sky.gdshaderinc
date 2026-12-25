// The thunderstorm over the desert of glass as its glass shows it: dark violet clouds that drift with the wind, lit
// from inside where a stroke of lightning runs through them (StormView sets storm, WorldView glass_at, every frame).
global uniform vec4 storm;         // x: strength of the flash (0..1, less with reduced flashes), y, z: where in the clouds it stands (as storm_sky measures them), w: seconds of the wind
global uniform vec4 glass_at;      // x, y: her place on the ground in metres (x, z), z: radius of the light under her, w: its strength
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
#include "res://shaders/world_answer.gdshaderinc"

// what of the sky lies in the direction dir (world space, upward)
vec3 storm_sky(vec3 dir) {
	vec2 p = dir.xz / max(dir.y, 0.22);
	vec2 wind = vec2(storm.w * 0.006, storm.w * 0.0022);
	float a = texture(noise_tex, p * 0.17 + wind).r;
	float b = texture(noise_tex, p * 0.43 + wind * 1.9 + a * 0.13).g;
	float c = smoothstep(0.32, 0.74, a * 0.62 + b * 0.38);
	vec3 col = mix(vec3(0.010, 0.012, 0.030), vec3(0.115, 0.105, 0.190), c);
	col += vec3(0.060, 0.012, 0.030) * c * world_age.z;        // the raging storm shows the ember of the ground
	vec2 q = p - storm.yz;
	float lit = exp(-dot(q, q) * 0.55);
	return col + storm.x * vec3(0.95, 0.88, 1.35) * (0.10 + 0.55 * c * b) * (0.25 + 2.6 * lit);
}

// where the ember under the glass is awake (0..1): the same field for the ground and for the feet of what stands on it
float ember_field(vec2 xz) {
	float n = texture(noise_tex, xz * 0.0123 + vec2(0.31, 0.77)).r * 0.65 + texture(noise_tex, xz * 0.031 + vec2(0.11, 0.42)).g * 0.35;
	float rise = world_age.y;                               // over the run more of it wakes (WorldChange)
	return smoothstep(0.54 - 0.17 * rise, 0.76 - 0.12 * rise, n) * (0.62 + 0.50 * rise);
}
