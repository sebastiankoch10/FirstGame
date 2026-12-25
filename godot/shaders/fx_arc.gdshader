// The path of a blade: a thin, very bright edge that runs along the cut, with a short fading wake behind it.
// Lies flat at blade height. Arc: sweep between two angles on a radius. Thrust: a straight streak.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform sampler2D tex : filter_linear, repeat_disable;       // u along the cut (0 tail, 1 head), v across (1 outer rim)
uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform float pull = 0.6;
instance uniform vec4 shape = vec4(0.0, 1.0, 1.0, 2.8);      // arc: angle from, angle to, inner radius, outer radius; thrust: angle, 0, width, length
instance uniform vec4 anim = vec4(0.0, 1.0, 1.0, 0.0);       // head 0..1, fade 1..0, wake (share of the cut), thrust 0/1
instance uniform vec4 tint = vec4(1.0);
void vertex() {
	vec3 p;
	if (anim.w > 0.5) {
		vec2 d = vec2(cos(shape.x), -sin(shape.x));
		vec2 n = vec2(-d.y, d.x);
		vec2 q = d * (0.5 + UV.x * shape.w) + n * (UV.y - 0.5) * shape.z;
		p = vec3(q.x, 0.0, q.y);
	} else {
		float a = mix(shape.x, shape.y, UV.x);
		float r = mix(shape.z, shape.w, UV.y);
		p = vec3(cos(a) * r, 0.0, -sin(a) * r);
	}
	VERTEX = (MODELVIEW_MATRIX * vec4(p, 1.0)).xyz;
	VERTEX *= 1.0 - pull / max(pull + 0.01, length(VERTEX));
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	float head = anim.x;
	float wake = max(0.05, anim.z);
	float rel = (UV.x - (head - wake)) / wake;            // 0 end of the wake, 1 head
	float inside = step(0.0, rel) * step(rel, 1.0);
	float v = anim.w > 0.5 ? (1.0 - abs(UV.y - 0.5) * 2.0) * 0.86 : UV.y;
	vec4 t = texture(tex, vec2(clamp(rel, 0.0, 1.0), v));
	float n = texture(noise_tex, vec2(UV.x * 3.0, UV.y * 0.7 + TIME * 0.4)).r;
	// the head runs out softly (arc) or in a point (thrust) instead of ending in a cut edge
	float to_head = min(1.0 - rel, (1.0 - UV.x) / wake);   // to the head or to the end of the cut, in wake lengths
	float tip = anim.w > 0.5
		? 1.0 - smoothstep(0.0, 1.0, abs(UV.y - 0.5) * 2.0 - to_head * 6.0)
		: smoothstep(0.0, 0.16, to_head);
	ALBEDO = tint.rgb * t.rgb * 0.75;
	ALPHA = clamp(t.a * inside * tip * anim.y * (0.8 + 0.4 * n), 0.0, 1.0) * tint.a;
}
