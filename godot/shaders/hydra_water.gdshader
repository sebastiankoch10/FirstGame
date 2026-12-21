// The water of the hydra (hydra_fx_surfaces, hydra_fx_pool_build, hydra_fx_flood_build, hydra_fx_wall_build and
// hydra_pool_draw of the GameMaker version), lit with the world. mode 0: its pool, deep water in an ellipse round the
// boss point that ends at the diameter of the arena, foam on its rim and rings where the necks leave it. mode 1: the
// flood, the floor of the hall under water except the half circle of the arena, foam along its edge. mode 2: the ring
// wave, a swell with its crest in foam (UV.y: share of its height).
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform int mode = 0;
uniform vec4 deep : source_color = vec4(0.133, 0.251, 0.29, 1.0);
uniform vec4 foam : source_color = vec4(0.73, 0.855, 0.886, 1.0);
uniform vec2 pool_c = vec2(0.0);        // middle of the pool (x, z in metres)
uniform vec2 pool_r = vec2(1.0);        // its half axes
uniform vec4 arena = vec4(0.0, 0.0, 6.0, 0.0);   // middle of the diameter (x, z), radius (metres)
uniform float strength = 1.0;           // how much it stands (alpha)
uniform vec4 roots[5];                  // where the necks leave the water: x, z, 1 if alive, phase
uniform float now = 0.0;
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = wp.xz;
	float n = texture(noise_tex, p * 0.21 + vec2(now * 0.03, now * 0.02)).r;
	float n2 = texture(noise_tex, p * 0.53 - vec2(now * 0.05, -now * 0.04)).g;
	float u = 1.0;                       // distance to its rim (metres)
	float ring = 0.0;
	if (mode < 2) {
		// where a neck leaves the water: a collar of foam round it and rings running out
		for (int i = 0; i < 5; i++) {
			vec4 r = roots[i];
			if (r.z < 0.5) {
				continue;
			}
			float dc = length(p - r.xy);
			float ph = fract((now + float(i) * 0.53) / 1.7);
			float d = dc - (28.0 + 28.0 * ph) / 48.0;
			ring += exp(-d * d * 900.0) * 0.6 * (1.0 - ph);
			float c = dc - (0.5 + 0.08 * (n - 0.5));
			ring += exp(-c * c * 260.0) * (0.55 + 0.4 * n2);
		}
	}
	if (mode == 0) {
		vec2 q = (p - pool_c) / pool_r;
		float e = length(q);
		if (e > 1.0 || p.y > arena.y) {
			discard;
		}
		u = min((1.0 - e) * pool_r.y, arena.y - p.y);
	} else if (mode == 1) {
		vec2 d = p - arena.xy;
		if (p.y >= arena.y) {
			float dist = length(d);
			if (dist < arena.z) {
				discard;
			}
			u = dist - arena.z;
		} else {
			u = sqrt(pow(max(0.0, abs(d.x) - arena.z), 2.0) + pow(arena.y - p.y, 2.0));
		}
	} else {
		u = (1.0 - UV.y) * 0.9;
	}
	float edge = smoothstep(0.32, 0.0, u - (n - 0.5) * 0.22);
	float fleck = smoothstep(0.7, 0.86, n2) * 0.18;
	float f = clamp(edge * (0.55 + 0.6 * n2) + fleck * (mode == 2 ? 1.0 : 0.4) + ring, 0.0, 1.0);
	vec3 body = deep.rgb * (0.85 + 0.3 * n);
	if (mode == 2) {
		// the swell is lit through from the crest down, so its face is never a flat dark band
		body = mix(body, mix(deep.rgb, foam.rgb, 0.4), smoothstep(0.1, 0.95, UV.y) * (0.7 + 0.3 * n2));
		EMISSION = body * 0.22;
	}
	ALBEDO = mix(body, foam.rgb, f);
	ROUGHNESS = mix(0.12, 0.7, f);
	SPECULAR = 0.6;
	ALPHA = strength * mix(mode == 2 ? 0.88 : 0.74, 1.0, f);
}
