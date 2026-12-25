// Reflections of what stands on a smooth ground, for a camera that looks down steeply (25.12.2026): the engine's own
// screen reflections follow the strength real glass has at this angle and are all but invisible here. A ray leaves the
// ground, walks over the depth of the picture and takes the colour it meets, softer the farther it had to go.
uniform sampler2D mirror_screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D mirror_depth : hint_depth_texture, repeat_disable, filter_nearest;
const int MIRROR_STEPS = 18;
const float MIRROR_REACH = 5.0;        // metres

vec3 mirror_view_pos(vec2 uv, mat4 inv_projection) {
	vec4 v = inv_projection * vec4(uv * 2.0 - 1.0, textureLod(mirror_depth, uv, 0.0).r, 1.0);
	return v.xyz / v.w;
}

// p: the point on the ground, n: which way it looks (both as the camera sees them). rgb: what it mirrors, a: how much.
vec4 mirror_at(vec3 p, vec3 n, mat4 projection, mat4 inv_projection) {
	vec3 r = reflect(normalize(p), n);
	float t = 0.06;
	float last = 0.0;
	for (int i = 0; i < MIRROR_STEPS; i++) {
		vec3 q = p + r * t;
		vec4 c = projection * vec4(q, 1.0);
		vec2 uv = c.xy / c.w * 0.5 + 0.5;
		if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
			return vec4(0.0);
		}
		float behind = mirror_view_pos(uv, inv_projection).z - q.z;      // > 0: something stands before the ray
		if (behind > 0.0 && behind < 0.35 + (t - last) * 1.5) {
			float near = last;                         // between the last two steps: halve the way until the place is exact
			float beyond = t;
			for (int k = 0; k < 5; k++) {
				t = (near + beyond) * 0.5;
				q = p + r * t;
				c = projection * vec4(q, 1.0);
				uv = c.xy / c.w * 0.5 + 0.5;
				behind = mirror_view_pos(uv, inv_projection).z - q.z;
				if (behind > 0.0) {
					beyond = t;
				} else {
					near = t;
				}
			}
			float sure = 1.0 - smoothstep(0.03, 0.14, abs(behind));      // the edge of a thing: nothing is there to see
			// what floats shows its upper side to the camera: a ray from below meets that from within, it sees nothing
			vec2 dot_size = 1.0 / vec2(textureSize(mirror_depth, 0));
			vec3 at = mirror_view_pos(uv, inv_projection);
			vec3 side = cross(mirror_view_pos(uv + vec2(dot_size.x, 0.0), inv_projection) - at, mirror_view_pos(uv + vec2(0.0, dot_size.y), inv_projection) - at);
			side = normalize(side) * (dot(side, at) > 0.0 ? -1.0 : 1.0);
			sure *= smoothstep(0.05, 0.35, -dot(side, r));
			// a blade, a splinter: too thin to be met by every ray, its picture would be a comb. Only what is solid round
			// the place shows.
			float solid = 0.0;
			for (int k = 0; k < 6; k++) {
				float turn = float(k) * 1.0472;
				vec2 off = vec2(cos(turn) * 0.0056, sin(turn) * 0.010);
				solid += step(abs(mirror_view_pos(uv + off, inv_projection).z - at.z), 0.2);
			}
			sure *= smoothstep(4.9, 6.0, solid);
			vec2 rim = smoothstep(vec2(0.0), vec2(0.06), uv) * smoothstep(vec2(0.0), vec2(0.06), 1.0 - uv);
			float far = 1.0 - t / MIRROR_REACH;
			return vec4(min(textureLod(mirror_screen, uv, 2.0 + t * 0.9).rgb, vec3(2.0)), clamp(far, 0.0, 1.0) * sure * rim.x * rim.y);
		}
		last = t;
		t += 0.07 + t * 0.21;
	}
	return vec4(0.0);
}
