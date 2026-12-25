// Sand that pours over an edge of the golden city or rises round the pyramid: loose strands of grains that run along the
// card (speed > 0 falls, < 0 rises), soft at the sides, thin where one looks through. Falling sand frays into dust a few
// metres under its edge, so the city below stays in sight; a rising stream is a slim swaying column with sparks (glow).
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_disabled, shadows_disabled;

uniform float speed = 1.0;
uniform float glow = 0.0;
uniform float top = 2.5;           // v at the upper end of the card
uniform vec3 sand : source_color = vec3(0.93, 0.77, 0.5);
uniform vec3 shade : source_color = vec3(0.66, 0.47, 0.27);
uniform vec3 spark : source_color = vec3(0.45, 1.0, 0.9);
#include "res://shaders/world_answer.gdshaderinc"

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	float u = UV.x;
	float v = 1.0 - UV.y;                                   // the importer of Godot turns the picture round
	float run = TIME * speed;
	float below = top - v;                                   // from the upper end down
	float body;
	float fade;
	if (speed > 0.0) {
		float side = smoothstep(0.0, 0.22, u) * smoothstep(1.0, 0.78, u);
		float strands = smoothstep(0.32, 0.8, noise(vec2(u * 15.0, 2.0)) * 0.65 + noise(vec2(u * 47.0, 9.0)) * 0.35);
		float flow = noise(vec2(u * 60.0, v * 9.0 + run * 9.0)) * 0.6 + noise(vec2(u * 24.0, v * 4.0 + run * 5.0)) * 0.4;
		body = side * strands * (0.35 + 0.9 * flow);
		fade = exp(-below * 3.4) * 1.15;                     // a third of it is left after four metres
	} else {
		float k = u - 0.5 + 0.10 * sin(v * 5.0 + TIME * 1.1) + 0.05 * sin(v * 13.0 + TIME * 2.3);
		float core = exp(-k * k * 34.0);
		float flow = noise(vec2(u * 30.0, v * 11.0 + run * 11.0)) * 0.55 + noise(vec2(u * 70.0, v * 26.0 + run * 26.0)) * 0.45;
		body = core * smoothstep(0.25, 0.85, flow) * 0.95;
		fade = smoothstep(0.0, 1.2, below) * smoothstep(0.0, 0.5, v);
	}
	float grain = step(0.93, hash(floor(vec2(u * 90.0, v * 60.0 + run * 60.0))));
	vec3 c = mix(shade, sand, clamp(body * 1.3, 0.0, 1.0));
	ALBEDO = c;
	ROUGHNESS = 1.0;
	float lit = glow * (1.0 + 3.0 * world_age.y);               // a rising stream begins to shine as the day goes (WorldChange)
	EMISSION = c * (0.22 + lit) + spark * grain * lit * 2.4;
	ALPHA = clamp(body * fade + grain * body * fade * 0.6, 0.0, 0.82);
}
