// The way through (PortalView): what stands inside the ring. A deep whirl in the colours of the matter it is made of,
// seen through its opening: the layers behind each other shift with the eye. grow 0..1: it tears open from a slit.
shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float now = 0.0;
uniform float grow = 1.0;
uniform float greed = 0.0;         // 1: it takes her, the whirl races and glows
uniform vec3 deep = vec3(0.02, 0.01, 0.05);
uniform vec3 glow = vec3(0.5, 0.3, 1.0);
uniform vec3 hot = vec3(1.4, 1.2, 2.0);
varying vec3 v_eye;

void vertex() {
	vec3 eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	v_eye = eye - VERTEX;
}

vec3 layer(vec2 p, float z, float spin, float k) {
	float r = max(length(p), 0.004);
	float lr = log(r);
	float w = atan(p.y, p.x) / 6.2831853 + lr * 0.30 - now * spin;
	float n1 = texture(noise_tex, vec2(w * 2.0 + z, lr * 0.22 + now * (0.10 + 0.5 * greed))).r;
	float n2 = texture(noise_tex, vec2(w * 5.0 - z * 1.7, lr * 0.60 + now * (0.22 + 1.1 * greed) + n1 * 0.12)).r;
	float arm = 0.5 + 0.5 * cos((w * 3.0 + n1 * 0.5 + z) * 6.2831853);
	float torn = smoothstep(0.50, 0.92, n1 * 0.4 + n2 * 0.4 + arm * 0.3);
	float hair = smoothstep(0.62, 0.80, n2) * smoothstep(0.55, 1.0, arm);
	return (glow * torn * torn + hot * hair * hair * 0.50) * k * (0.30 + 0.9 * smoothstep(0.15, 1.1, r));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	p.y = -p.y;
	float open_x = smoothstep(0.0, 1.0, grow);
	float open_y = smoothstep(0.0, 0.55, grow);
	vec2 q = vec2(p.x / max(0.02, open_x), p.y / max(0.02, open_y));
	float r = length(q);
	float w = atan(q.y, q.x) / 6.2831853;
	float torn = texture(noise_tex, vec2(w * 3.0 + now * 0.05, now * 0.22)).r;
	float a = 1.0 - smoothstep(0.86 + 0.10 * torn, 0.97 + 0.06 * torn, r);
	if (a < 0.004) {
		discard;
	}
	vec3 eye = normalize(v_eye);
	vec2 shift = -eye.xy / max(0.25, abs(eye.z));
	float mid = exp(-r * r * (5.0 - 2.5 * greed));
	vec3 col = deep;
	col += layer(q * 1.55 + shift * 0.42, 0.61, 0.05 + 0.2 * greed, 0.40);
	col += layer(q * 1.22 + shift * 0.20, 0.27, 0.09 + 0.4 * greed, 0.70);
	col += layer(q, 0.0, 0.15 + 0.7 * greed, 1.0) * smoothstep(0.05, 0.6, r);
	col *= mix(1.0, 0.35, smoothstep(0.55, 0.0, r) * (1.0 - greed));        // the middle is a dark depth
	col += hot * mid * (0.05 + 2.2 * greed) + (glow * 0.8 + hot * 0.55 * torn * torn) * smoothstep(0.74, 1.0, r);
	ALBEDO = col * a;
	ALPHA = a;
}
