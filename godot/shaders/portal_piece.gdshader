// What circles a portal and what it draws in (PortalView): splinters, thorns, drops, flakes. One draw call; every piece
// finds its own way from its number: rounds of the ring (INSTANCE_CUSTOM.w < 0.5) or comes in from outside along a
// spiral and vanishes in the middle (>= 0.5). x: number, y: where on the ring, z: size.
shader_type spatial;
render_mode blend_mix, cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform float now = 0.0;
uniform float grow = 1.0;
uniform float greed = 0.0;
uniform vec2 oval = vec2(1.45, 2.1);
uniform float slim = 0.25;
uniform float long = 0.25;         // length of a piece (metres)
uniform float speed = 0.05;
uniform vec3 body : source_color = vec3(0.4);
uniform vec3 tip : source_color = vec3(0.9);
uniform vec3 hot = vec3(1.0);
uniform float glows = 0.4;
uniform float shine = 0.6;
varying float v_t;
varying float v_fade;

mat3 about(vec3 a, float w) {
	float c = cos(w);
	float s = sin(w);
	float o = 1.0 - c;
	return mat3(vec3(o * a.x * a.x + c, o * a.x * a.y + a.z * s, o * a.x * a.z - a.y * s),
		vec3(o * a.x * a.y - a.z * s, o * a.y * a.y + c, o * a.y * a.z + a.x * s),
		vec3(o * a.x * a.z + a.y * s, o * a.y * a.z - a.x * s, o * a.z * a.z + c));
}

void vertex() {
	float own = INSTANCE_CUSTOM.x;
	float h1 = fract(own * 17.31);
	float h2 = fract(own * 43.17);
	float h3 = fract(own * 91.73);
	float size = INSTANCE_CUSTOM.z * long;
	vec3 at;
	float k = 1.0;
	if (INSTANCE_CUSTOM.w < 0.5) {
		float w = (INSTANCE_CUSTOM.y + now * speed * (0.6 + 0.8 * h1)) * 6.2831853;
		float d = 1.0 + (h2 - 0.42) * 0.34 + 0.03 * sin(now * (1.0 + h3) + own * 40.0);
		at = vec3(cos(w) * oval.x * d, sin(w) * oval.y * d, (h3 - 0.5) * 0.5);
		k = smoothstep(0.55 + 0.35 * h1, 0.75 + 0.35 * h1, grow * 1.1);
	} else {
		float life = fract(now * (0.22 + 0.16 * h1) * (1.0 + 2.0 * greed) + h2);
		float w = (h3 + life * life * 0.9 + own * 7.0) * 6.2831853;
		float d = mix(2.4, 0.0, life * life * (1.6 - 0.6 * life));
		at = vec3(cos(w) * oval.x * d, sin(w) * oval.y * d * 0.9, 0.9 * (1.0 - life) * (h1 - 0.1));
		at.y = max(at.y, -oval.y + 0.05);
		k = smoothstep(0.0, 0.18, life) * smoothstep(1.0, 0.72, life) * smoothstep(0.7, 1.0, grow);
	}
	vec3 axis = normalize(vec3(h1 - 0.5, h2 - 0.5, h3 - 0.5) + 0.001);
	mat3 turn = about(axis, now * (0.8 + 2.2 * h2) + own * 60.0);
	VERTEX = at + turn * (VERTEX * vec3(slim, 1.0, slim) * size * k);
	NORMAL = normalize(turn * NORMAL);
	v_t = UV.y;
	v_fade = k;
}

void fragment() {
	float fres = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.0);
	ALBEDO = mix(body, tip, v_t * 0.7 + 0.3 * fres);
	ROUGHNESS = mix(0.8, 0.12, shine);
	EMISSION = hot * (0.12 + fres) * glows;
}
