// Her own effects never lie over the heroine (user 23.12.2026: she stays visible in the brightest impact): where a
// piece of one would cover her figure, it is drawn just behind her sheet instead. Only the materials of her own
// effects set behind_hero (Fx); hostile shots and the effects of bosses stay where they are.
// WorldView.clear_round_hero sets hero_front every frame.
global uniform vec4 hero_front;   // x, y: the middle of her body in the picture (-1..1, y up), z: distance of her sheet from the camera (m), w: 1 on
global uniform float clear_aspect;
uniform bool behind_hero = false;
uniform float hero_room = 1.0;    // how far round her this holds: more for a body that is wider than a spark

// The depth a fragment of an effect is tested and written with: its own, or a little behind her sheet.
float depth_round_hero(float own_depth, float view_z, vec2 screen_uv, mat4 projection) {
	if (!behind_hero || hero_front.w < 0.5 || -view_z >= hero_front.z) {
		return own_depth;
	}
	vec2 q = (vec2(screen_uv.x * 2.0 - 1.0, 1.0 - screen_uv.y * 2.0) - hero_front.xy) * vec2(clear_aspect, 1.0) / vec2(0.09, 0.14);
	if (dot(q, q) > hero_room * hero_room) {
		return own_depth;          // beside her nothing changes: effects keep lying over what stands in front of her
	}
	vec4 c = projection * vec4(0.0, 0.0, -(hero_front.z + 0.03), 1.0);
	return c.z / c.w;
}
