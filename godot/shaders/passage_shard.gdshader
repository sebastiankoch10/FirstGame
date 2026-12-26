// The picture of the game as glass (Passage): pieces of it that break loose, turn and are wound into the middle. One
// mesh for the whole picture; every corner knows the middle of its piece (UV2), the axis it turns about and a number of
// its own (CUSTOM0), how far inside its piece it lies and what it is (CUSTOM1: x way to the rim, y 0 front 1 side 2 back
// 3 dust, z size of the piece). The plane of the picture is z = 0, two high, as wide as the picture. t runs forward as
// it breaks and backward as it comes together.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D picture : source_color, filter_linear, repeat_disable;
uniform float t = 0.0;
uniform vec2 hit = vec2(0.0);      // where it breaks: her
uniform vec2 mid = vec2(0.0);      // where everything goes
uniform float flash = 1.0;         // how much the running crack shines; little where it closes again
uniform vec3 tint : source_color = vec3(0.72, 0.62, 1.0);
varying float v_in;
varying flat vec4 v_own;           // kind, size, number, how far it is loose
varying float v_go;                // how far on its way
varying vec3 v_n;
varying float v_crack;             // seconds since the crack came by
varying vec2 v_at;                 // place on its own piece, for the gleam that runs over it

mat3 about(vec3 a, float w) {
	float c = cos(w);
	float s = sin(w);
	float o = 1.0 - c;
	return mat3(vec3(o * a.x * a.x + c, o * a.x * a.y + a.z * s, o * a.x * a.z - a.y * s),
		vec3(o * a.x * a.y - a.z * s, o * a.y * a.y + c, o * a.y * a.z + a.x * s),
		vec3(o * a.x * a.z + a.y * s, o * a.y * a.z - a.x * s, o * a.z * a.z + c));
}

void vertex() {
	vec2 piv = UV2;
	vec3 off = VERTEX - vec3(piv, 0.0);
	float rnd = CUSTOM0.w;
	float kind = CUSTOM1.y;
	float d = distance(piv, hit);
	float crack = t - 0.02 - d * 0.075;                                  // the crack runs out from her
	float loose = smoothstep(0.10, 0.62, crack);
	float own = fract(atan(piv.y - hit.y, piv.x - hit.x) / 6.2831853 * 5.0 + log(d + 0.05) * 0.55);      // they go in arms
	float go = 0.42 + d * 0.13 + own * 0.20;
	float len = 1.25;
	float k = clamp((t - go) / len, 0.0, 1.0);
	float e = k * k * (1.7 - 0.7 * k);
	vec2 m = mix(hit, mid, smoothstep(0.3, 1.3, t));
	vec2 v = piv - m;
	float r = length(v);
	float far = 1.0 - e;
	float turn = e * (3.6 + 2.6 * e) + 0.9 * e / (0.25 + r);
	float ct = cos(turn);
	float st = sin(turn);
	mat3 roll = mat3(vec3(ct, st, 0.0), vec3(-st, ct, 0.0), vec3(0.0, 0.0, 1.0));
	vec2 dir = v / max(r, 0.001);
	vec3 way = roll * vec3(dir, 0.0) * r * far;
	way.xy += dir * loose * 0.035 * (0.4 + rnd) * (1.0 - e);             // it opens like a flower before it goes
	way.z = loose * (0.05 + 0.24 * rnd * rnd) * (1.0 - e) - e * e * 3.4;
	mat3 spin = about(normalize(CUSTOM0.xyz + vec3(0.0001)), loose * (rnd - 0.35) * 0.95 + e * (5.0 + 6.0 * rnd));
	off *= mix(1.0, 0.42, e) * (1.0 - smoothstep(0.93, 1.0, e));
	VERTEX = vec3(m, 0.0) + way + roll * spin * off;
	v_n = normalize(roll * spin * NORMAL);
	if (kind > 2.5) {                                                    // dust of glass: before the picture, faster
		VERTEX.z += 0.35 * loose * (1.0 - e) + 0.02;
	}
	v_own = vec4(kind, CUSTOM1.z, rnd, loose);
	v_in = CUSTOM1.x;
	v_go = e;
	v_crack = crack;
	v_at = UV * vec2(2.0, -2.0) * vec2(1.7, 1.0) + vec2(-1.7, 1.0) - piv;
}

void fragment() {
	vec3 n = normalize(v_n);
	n = n.z < 0.0 ? -n : n;
	float hitl = flash * exp(-max(v_crack, 0.0) * 9.0) * step(0.0, v_crack);     // the crack shines as it runs
	float broken = step(0.0, v_crack);
	vec3 light = normalize(vec3(-0.35, 0.75, 0.55));
	vec3 nb = normalize(n + vec3(v_at * 1.3, 0.0));                      // glass is never quite flat: the gleam is a stripe
	float band = dot(nb, normalize(light + vec3(0.0, 0.0, 1.0)));
	float gl = smoothstep(0.985, 1.0, band) * 0.7 + smoothstep(0.9965, 1.0, band);
	float fres = pow(1.0 - clamp(n.z, 0.0, 1.0), 2.0);
	vec3 col;
	if (v_own.x < 0.5) {
		float thin = min(0.0018 + 0.0035 * fract(v_own.z * 5.0), v_own.y * 0.035);
		float rim = 1.0 - smoothstep(thin * 0.4, thin, v_in);
		float bevel = 1.0 - smoothstep(0.0, 0.035, v_in);
		vec2 uv = UV + n.xy * vec2(-0.012, 0.012) * bevel * broken;      // the ground rim bends the picture
		uv = 1.0 - abs(1.0 - mod(uv, 2.0));                              // what lay beyond the edge is mirrored
		vec3 a = texture(picture, uv).rgb;
		if (broken > 0.5) {
			a.r = mix(a.r, texture(picture, uv + n.xy * 0.004 * bevel).r, bevel);
			a.b = mix(a.b, texture(picture, uv - n.xy * 0.004 * bevel).b, bevel);
		}
		col = a * mix(1.0, 0.55 + 0.6 * n.z, v_own.w);
		col += mix(tint, vec3(1.0), 0.4) * (fres * 0.10 + gl * 0.42) * v_own.w;
		col += mix(tint, vec3(1.0), 0.6) * (rim * (0.135 + 0.16 * v_own.w + 0.8 * hitl) + bevel * bevel * 0.35 * hitl) * broken;
	} else if (v_own.x < 1.5) {
		col = mix(tint * 0.16, vec3(0.75, 0.85, 1.0), 0.18 + 0.7 * gl) * (0.4 + 0.9 * fract(v_own.z * 7.0)) * 0.4;
	} else if (v_own.x < 2.5) {
		vec3 a = texture(picture, UV).rgb;
		col = a * 0.55 + tint * (0.03 + gl * 1.0 + fres * 0.12);
	} else {
		col = mix(tint, vec3(1.0), 0.5) * (0.35 + 2.4 * gl + 0.7 * fract(v_own.z * 13.0 + t * 1.7));
		if (v_crack < 0.0) {
			discard;
		}
	}
	col = mix(col, tint * (0.5 + 0.9 * dot(col, vec3(0.3, 0.6, 0.1))), smoothstep(0.75, 1.0, v_go) * 0.6);
	ALBEDO = col;
}
