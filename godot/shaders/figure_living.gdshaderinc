// A painted figure that breathes and runs on while it strikes (LivingHero, the Samurai): one picture made of the
// torso of the run or a blow over the running legs, bent softly before it is read. Shared by the figure itself
// (figure.gdshaderinc with LIVING), her pale shape (figure_ghost_living) and her shadow (figure_shadow).
// form atlas (tests/tools/godot/build_living.py): R, G slope of the surface, B belongs to the torso, A how far it swings.
uniform sampler2D form_atlas : filter_linear, repeat_disable;
uniform sampler2D legs_atlas : source_color, filter_linear, repeat_disable;
uniform sampler2D legs_form : filter_linear, repeat_disable;
uniform vec2 legs_cell = vec2(150.0, 118.0);
uniform vec2 legs_origin = vec2(75.0, 90.0);
uniform vec2 legs_grid = vec2(24.0, 5.0);
uniform float legs_frame = 0.0;
uniform float legs_flip = 0.0;
uniform vec2 torso_shift = vec2(0.0);   // image pixels right / up: puts the hip of the blow on the hip of the run
uniform float hip_up = 62.0;            // hip above the foot in the shown picture, image pixels
uniform vec2 flutter = vec2(0.0);       // hair and cape wave in the wind of the run: image pixels at the tips, phase
uniform vec2 sway = vec2(0.0);          // hair and cape swing by this at their tips, image pixels right / up
uniform vec2 settle = vec2(0.0);        // head and chest are still this far from their place: image pixels right / up
uniform float breath = 0.0;             // chest and head rise by this, image pixels

const float LIVING_PAD = 26.0;          // the sheet is this much larger than the cell: the legs, and hair that swings out

vec4 living_cell(sampler2D tex, vec2 at, vec2 size, vec2 cell0, vec2 cells) {
	vec2 q = at / size;
	if (q.x <= 0.0 || q.y <= 0.0 || q.x >= 1.0 || q.y >= 1.0) {
		return vec4(0.0);
	}
	vec2 half_px = 0.5 / size;
	return textureLod(tex, cell0 + clamp(q, half_px, 1.0 - half_px) / cells, 0.0);
}

// at: place in the cell (image pixels, down), from_foot: right / up from the foot on the screen, turn: -1 mirrored.
vec4 living(sampler2D pic, vec2 at, vec2 size, vec2 foot, vec2 cell0, vec2 cells, vec2 from_foot, float turn, float running, out vec3 slope) {
	float swing = max(0.0, (living_cell(form_atlas, at, size, cell0, cells).a * 255.0 - 60.0) / 195.0);
	float up = clamp((foot.y - hip_up - at.y) / 46.0, 0.0, 1.0);
	float high = clamp((foot.y - at.y - 25.0) / 95.0, 0.0, 1.1);         // 0 at the boots, 1 at the head
	at.x -= sway.x * turn * swing + settle.x * turn * high;
	at.y += sway.y * swing + breath * up + settle.y * high;
	at.y += flutter.x * swing * sin(flutter.y - 0.07 * distance(at, foot - vec2(0.0, hip_up + 45.0)));
	vec4 c = living_cell(pic, at, size, cell0, cells);
	vec4 f = living_cell(form_atlas, at, size, cell0, cells);
	slope = vec3((f.rg * 255.0 - 128.0) / 127.0, 0.0);
	slope.x *= turn;
	if (running > 0.5) {
		c.a *= smoothstep(0.3, 0.7, f.b);
		c.rgb *= mix(0.25, 1.0, smoothstep(0.55, 0.95, f.b));      // the dark line of the painter along the cut
		vec2 q = vec2(from_foot.x * (1.0 - 2.0 * legs_flip), from_foot.y);
		vec2 l_at = legs_origin + vec2(q.x, -q.y);
		vec2 l0 = vec2(mod(legs_frame, legs_grid.x), floor(legs_frame / legs_grid.x + 0.0001)) / legs_grid;
		vec4 l = living_cell(legs_atlas, l_at, legs_cell, l0, legs_grid);
		vec2 ls = (living_cell(legs_form, l_at, legs_cell, l0, legs_grid).rg * 255.0 - 128.0) / 127.0;
		ls.x *= 1.0 - 2.0 * legs_flip;
		l.a *= 1.0 - c.a;
		float a = c.a + l.a;
		c.rgb = (c.rgb * c.a + l.rgb * l.a) / max(a, 0.001);
		slope.xy = mix(ls, slope.xy, c.a / max(a, 0.001));
		c.a = a;
	}
	slope.z = sqrt(max(0.04, 1.0 - dot(slope.xy, slope.xy)));
	slope = normalize(slope);
	return c;
}
