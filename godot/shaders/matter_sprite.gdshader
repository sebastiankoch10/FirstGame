// The moving smoke, fire and dust of FxMatter, many pictures in one go. The scale of an instance is its size (x wide,
// y high), COLOR its smoke, INSTANCE_CUSTOM: x where in its sequence (a fire that stands: how softly its foot ends), y its own number, z the packed colour of its
// fire, w how strongly that burns.
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "res://shaders/matter.gdshaderinc"
#include "res://shaders/hero_front.gdshaderinc"
uniform float stand = 0.0;         // 0 on its middle, 1 on its foot, 2 lies over the ground
uniform bool looped = false;
uniform float turns = 0.3;         // turns a second of a sequence that repeats
varying flat vec4 v_col;
varying flat vec4 v_own;
varying flat vec3 v_fire;
varying flat vec4 v_floor;         // the ground under a picture that lies on it: its direction, its distance

void vertex() {
	vec3 at = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec2 size = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	vec3 up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	v_floor = vec4(up, dot(up, at + up * min(0.5, size.x * 0.12)));
	vec2 o = vec2(VERTEX.x * size.x, (VERTEX.y + (stand == 1.0 ? 0.5 : 0.0)) * size.y);
	if (stand == 0.0) {                               // no two puffs beside each other look the same
		float t = (fract(INSTANCE_CUSTOM.y * 11.3) - 0.5) * 1.5;
		o = vec2(o.x * cos(t) - o.y * sin(t), o.x * sin(t) + o.y * cos(t));
	}
	vec3 v = at + vec3(o, 0.0);
	// drawn nearer to the camera, at the same place of the picture: its lower half does not sink into the ground
	float pull = stand == 1.0 ? 0.5 : size.y * 0.36;
	VERTEX = v * (1.0 - pull / max(pull + 0.01, length(v)));
	NORMAL = vec3(0.0, 0.0, 1.0);
	v_col = COLOR;
	v_own = INSTANCE_CUSTOM;
	float c = INSTANCE_CUSTOM.z;
	vec3 f = vec3(floor(c / 65536.0), floor(mod(c, 65536.0) / 256.0), mod(c, 256.0)) / 255.0;
	v_fire = f * f * (f * 0.305306011 + 0.682171111) + f * 0.012522878;      // the numbers of a colour picker -> light
}

void fragment() {
	float own_depth = FRAGCOORD.z;
	if (stand == 2.0) {
		// dust lies just over the ground: who stands in it stands out of it
		vec3 ray = normalize(VERTEX);
		float d = v_floor.w / min(dot(v_floor.xyz, ray), -0.05);
		vec4 c = PROJECTION_MATRIX * vec4(ray * max(d, 0.5), 1.0);
		own_depth = c.z / c.w;
	}
	DEPTH = depth_round_hero(own_depth, VERTEX.z, SCREEN_UV, PROJECTION_MATRIX);
	vec2 uv = vec2(fract(v_own.y * 7.0) < 0.5 ? UV.x : 1.0 - UV.x, UV.y);
	vec4 m = looped ? matter(uv, TIME * turns * (0.85 + 0.3 * fract(v_own.y * 3.7)) + v_own.y, true) : matter(uv, v_own.x, false);
	if (golden > 0.5 && stand == 1.0) {               // no flat foot: it frays where it stands on the ground
		float low = 1.0 - uv.y;
		float ragged = 0.07 + 0.05 * sin(uv.x * 19.0 + v_own.y * 40.0) + 0.04 * sin(uv.x * 43.0 + v_own.y * 90.0 + TIME * 3.0);
		m *= smoothstep(ragged - 0.06, ragged + 0.07 + 0.38 * v_own.x, low) * smoothstep(0.0, 0.10, uv.x) * smoothstep(1.0, 0.90, uv.x);
	}
	float cover = m.a * v_col.a;
	ALBEDO = matter_smoke(m, v_col.rgb) * cover * (1.0 - m.b) + matter_fire(m.b, v_fire) * m.b * v_own.w;
	ALPHA = cover * (1.0 - 0.45 * m.b);
}
