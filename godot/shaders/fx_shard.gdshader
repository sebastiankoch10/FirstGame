// Splinters of an element that shoot up out of the ground, stand for a moment and break (FxCraft.shard): real bodies
// with cut faces, deep at the foot, pale at the tip, with veins of light inside. Hundreds in one draw call; they live
// by the clock `now`, so nothing has to move them. COLOR: tone of the element (linear), a: how much it shines (ice 1,
// rock 0). INSTANCE_CUSTOM: x when it is born, y its life, z its own number, w seconds it takes to break at the end.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform float now = 0.0;
uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform vec3 air = vec3(1.0);
#include "res://shaders/hero_front.gdshaderinc"
varying flat vec4 v_col;
varying flat vec3 v_own;           // age, how far it is broken, its own number
varying vec3 v_at;

void vertex() {
	float age = now - INSTANCE_CUSTOM.x;
	float left = INSTANCE_CUSTOM.y - age;
	float up = clamp(age / 0.11, 0.0, 1.0);
	up = 1.0 - pow(1.0 - up, 3.0);
	up *= 1.0 + 0.2 * sin(up * 3.14159);              // a touch past its size and back
	float gone = 1.0 - clamp(left / max(0.01, INSTANCE_CUSTOM.w), 0.0, 1.0);
	v_at = VERTEX;
	v_own = vec3(age, gone, INSTANCE_CUSTOM.z);
	v_col = COLOR;
	VERTEX *= vec3(up * (1.0 - 0.35 * gone * gone), mix(0.6, 1.0, up), mix(0.6, 1.0, up));
	if (age < 0.0 || left <= 0.0) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	DEPTH = depth_round_hero(FRAGCOORD.z, VERTEX.z, SCREEN_UV, PROJECTION_MATRIX);
	float grain = texture(noise_tex, vec2(v_at.x * 0.9 + v_own.z, atan(v_at.y, v_at.z) * 0.32)).r;
	if (v_own.y > 0.0 && grain * 0.75 + (1.0 - v_at.x) * 0.25 < v_own.y) {
		discard;
	}
	vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	if (dot(n, VIEW) < 0.0) {
		n = -n;
	}
	vec3 l = normalize(vec3(-0.45, 0.72, 0.52));
	float d = clamp(dot(n, l), 0.0, 1.0);
	float shine = v_col.a;
	vec3 body = v_col.rgb;
	vec3 deep = body * body * 0.55 + body * 0.06;
	vec3 lite = mix(body, vec3(0.92, 0.98, 1.0), mix(0.35, 0.82, shine));
	float x = v_at.x + (grain - 0.5) * 0.35;
	vec3 c = mix(deep, body, smoothstep(0.02, 0.5, x));
	c = mix(c, lite, smoothstep(0.5, 1.02, x) * mix(0.35, 0.85, shine));
	c *= 0.42 + 0.78 * d;
	c += lite * smoothstep(0.60, 0.74, grain) * 0.16 * shine;                                  // veins
	c += lite * pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 2.2) * mix(0.10, 0.34, shine);        // its edge against the light
	c += vec3(1.0) * pow(clamp(dot(reflect(-l, n), VIEW), 0.0, 1.0), 22.0) * 0.75 * shine;     // a cut face that flashes
	c *= mix(air, vec3(1.0), 0.55 * shine);                                                    // rock takes the light of the world
	c *= mix(1.0, 0.58, smoothstep(0.08, 0.30, v_own.x) * shine);                              // it goes dim as soon as it stands
	c += lite * exp(-max(v_own.x, 0.0) * 22.0) * 1.1 * shine;                                  // born white
	c += lite * v_own.y * 0.4 * shine;
	ALBEDO = c;
}
