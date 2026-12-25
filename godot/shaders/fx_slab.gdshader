// The ground breaks (FxCraft.slab): plates of it are thrown up, tilt, stand, sink back and close again. Each wears the
// piece of ground it was cut from (the material of the world, 8 m a repeat), its broken sides are the rock below; under
// it the hole is dark. VERTEX colour: r 1 = the hole (stays flat), g 1 = a broken side.
// Instance matrix: place, turn and size of the plate as it lies. COLOR: light of the element on its edges, a: how much.
// INSTANCE_CUSTOM: born, life, how far it tilts (radians), how high it is thrown (m).
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform float now = 0.0;
uniform sampler2D top_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform vec3 dust = vec3(0.5, 0.45, 0.35);
varying vec3 v_world;              // where this point of the plate lay in the ground
varying vec2 v_part;               // hole, side
varying flat vec4 v_col;
varying flat vec2 v_own;           // age, how far it is closed again
varying float v_up;

void vertex() {
	float age = now - INSTANCE_CUSTOM.x;
	float left = INSTANCE_CUSTOM.y - age;
	float k = clamp(age / 0.13, 0.0, 1.0);
	k = 1.0 - pow(1.0 - k, 3.0);
	float settle = 1.0 + 0.35 * sin(clamp(age / 0.42, 0.0, 1.0) * 3.14159);      // thrown higher than it comes to rest
	float close = 1.0 - clamp(left / 0.55, 0.0, 1.0);
	float hold = k * (1.0 - close * close);
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_part = COLOR.rg;
	v_col = vec4(1.0);
	v_own = vec2(age, close);
	if (COLOR.r < 0.5) {
		if (length(VERTEX.xz) > 0.05) {                                           // no two plates break alike
			float corner = floor(atan(VERTEX.z, VERTEX.x) / 1.0472 + 0.5);
			vec2 h = fract(sin(vec2(corner * 12.9898, corner * 78.233 + 1.7) + MODEL_MATRIX[3].xz * 3.7) * 437.585);
			VERTEX.xz *= 0.72 + 0.62 * h.x;
			VERTEX.y *= 0.7 + 0.8 * h.y;
		}
		float a = INSTANCE_CUSTOM.z * hold * settle;
		vec3 p = VERTEX + vec3(0.5, 0.0, 0.0);                                    // it turns about its inner edge
		p = vec3(p.x * cos(a) - p.y * sin(a), p.x * sin(a) + p.y * cos(a), p.z);
		VERTEX = p - vec3(0.5, 0.0, 0.0);
		VERTEX.y += INSTANCE_CUSTOM.w * hold * settle - 0.06 * (1.0 - hold);
		NORMAL = vec3(NORMAL.x * cos(a) - NORMAL.y * sin(a), NORMAL.x * sin(a) + NORMAL.y * cos(a), NORMAL.z);
	} else {
		VERTEX.xz *= 0.5 + 0.62 * hold;
	}
	v_up = VERTEX.y;
	if (age < 0.0 || left <= 0.0) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	float n = texture(noise_tex, v_world.xz * 0.45).r;
	if (v_part.x > 0.5) {                               // the hole: dark earth with a torn rim
		float r = length(UV * 2.0 - 1.0);
		if (r + (n - 0.5) * 0.7 > 0.92 - 0.6 * v_own.y * v_own.y) {
			discard;
		}
		ALBEDO = dust * dust * 0.22;
		ROUGHNESS = 1.0;
		SPECULAR = 0.0;
	} else {
		vec3 top = texture(top_tex, v_world.xz / 8.0).rgb;
		vec3 rock = texture(rock_tex, vec2(v_world.x + v_world.z, v_world.y * 2.0 + v_world.x * 0.2) / 2.2).rgb * mix(vec3(0.75), dust * 1.3, 0.45);
		float side = clamp(v_part.y + (n - 0.5) * 0.5, 0.0, 1.0);
		vec3 c = mix(top, rock, smoothstep(0.35, 0.6, side));
		c = mix(c, dust * 1.15, smoothstep(0.55, 0.8, n) * 0.35);                    // dust lies on it
		float rim = smoothstep(0.30, 0.46, side) * smoothstep(0.66, 0.5, side);
		ALBEDO = c * (0.9 + 0.5 * rim);
		ROUGHNESS = 0.92;
		SPECULAR = 0.25;
	}
}
