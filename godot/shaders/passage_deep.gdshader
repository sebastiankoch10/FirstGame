// What lies behind the broken picture (Passage): a dark whirl that turns and draws inward, its arms torn like smoke, with
// a glowing eye in the middle, and the picture of the game itself wound into it. Drawn over the whole picture at the far
// plane. pull: how far it has drawn in; eye: radius of the eye; lit 0..1 how much the arms glow.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D picture : source_color, filter_linear_mipmap, repeat_disable;
uniform float wound = 0.0;         // how far the picture is wound in: 0 it does not show here, 1 torn to threads
uniform float keep = 0.0;          // how much of its colours the whirl carries
uniform float clear = 0.0;         // 1: nothing but the picture as it was, not yet a whirl
uniform vec2 from = vec2(0.0);     // the point of the picture that lies in the eye
uniform float turns = 0.0;         // how far it has turned
uniform float pull = 0.0;
uniform vec2 mid = vec2(0.0);
uniform float aspect = 1.7778;
uniform float eye = 0.0;
uniform float lit = 0.5;
uniform vec3 deep : source_color = vec3(0.035, 0.015, 0.08);
uniform vec3 glow : source_color = vec3(0.45, 0.24, 0.95);
uniform vec3 hot : source_color = vec3(0.93, 0.88, 1.0);
varying vec2 v_p;

void vertex() {
	v_p = VERTEX.xy * 2.0;
	POSITION = vec4(v_p, 0.0000001, 1.0);
}

float smoke(vec2 p) {
	return texture(noise_tex, p).r;
}

void fragment() {
	vec2 p = vec2(v_p.x * aspect, v_p.y) - mid * vec2(1.0, -1.0);        // here y runs down the picture
	float r = max(length(p), 0.0015);
	float lr = log(r);
	float a = atan(p.y, p.x) / 6.2831853;
	float wind = a + lr * 0.34 - turns;                                 // the arms: a spiral that winds up
	float n1 = smoke(vec2(wind * 2.0, lr * 0.16 + pull));
	float n2 = smoke(vec2(wind * 3.0 + 0.37, lr * 0.42 + pull * 2.1 + n1 * 0.10));
	float n3 = smoke(vec2(wind * 7.0 + 0.11, lr * 0.95 + pull * 3.6 + n2 * 0.12));
	float arms = 0.5 + 0.5 * cos((wind * 3.0 + n1 * 0.45) * 6.2831853);
	float torn = smoothstep(0.30, 0.80, n1 * 0.45 + n2 * 0.35 + arms * 0.30);
	float hair = smoothstep(0.50, 0.78, n3) * smoothstep(0.35, 0.85, arms * 0.6 + n2 * 0.5);
	float near = exp(-r * 1.55);
	// the picture as the whirl carries it: turned the more the nearer to the middle, drawn out along the arms
	float tw = wound * (1.1 / (r + 0.22) + 1.4) + (n1 - 0.5) * 0.5 * wound;
	float out_r = r * (1.0 + 1.3 * wound) + (n2 - 0.5) * 0.35 * wound;
	float b = a * 6.2831853 - tw;
	vec2 pq = vec2(cos(b), sin(b)) * out_r + from * vec2(1.0, -1.0);
	pq = vec2(pq.x / aspect, pq.y);
	pq = 1.0 - abs(mod(pq + 1.0, 4.0) - 2.0);                            // beyond its edge it is mirrored
	vec3 plain = textureLod(picture, pq * 0.5 + 0.5, (2.0 + 2.5 * wound) * (1.0 - clear)).rgb;
	vec3 pic = plain * (0.6 + 1.5 * torn) + plain * hair * 2.6;
	vec3 col = deep * (0.25 + 0.7 * n1);
	col += glow * torn * (0.03 + 0.55 * near) * lit;
	col += mix(glow, hot, 0.5) * hair * (0.04 + 1.0 * near) * lit;
	col += pic * keep;
	float shade = smoothstep(0.66, 0.34, n2) * 0.8;
	col *= 1.0 - shade * (1.0 - near * 0.5);
	col *= 0.55 + 0.45 * smoothstep(2.4, 0.4, r);
	if (eye > 0.001) {
		float q = r / eye;
		float ring = exp(-pow((q - 1.0) * 3.2, 2.0)) * (0.55 + 0.9 * n2);
		col += mix(glow, hot, 0.5) * ring * 1.5 + hot * exp(-q * q * 2.4) * 1.5 + glow * exp(-q * 1.0) * 0.6;
	}
	ALBEDO = mix(col, plain, clear);
}
