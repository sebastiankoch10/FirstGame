// The shared body of the figure shaders: figure.gdshader (pixel figures), figure_painted.gdshader (painted figures,
// which define PAINTED before they include this file) and figure_painted_edge.gdshader (PAINTED and EDGE: their soft rim).
// figure_cut.gdshader (PAINTED and CUT: the heads of the Chor) cuts the picture at a water line: INSTANCE_CUSTOM.w is
// then the line in art pixels below the foot instead of a lift; figure_glow.gdshader (CUT and GLOW) draws the white of
// a picture in the colour COLOR.rgb, as strong as its cover and INSTANCE_CUSTOM.z.
#ifdef PAINTED
uniform sampler2D atlas : source_color, filter_linear, repeat_disable;
#else
uniform sampler2D atlas : source_color, filter_nearest, repeat_disable;
#endif
uniform vec2 cell = vec2(160.0, 160.0);
uniform vec2 origin = vec2(80.0, 145.0);
uniform vec2 grid = vec2(25.0, 10.0);
uniform float px_scale = 2.0;      // screen pixels per art pixel at 1080 lines
uniform float texels = 1.0;        // image pixels per art pixel: 1 for a pixel figure, 2 for a painted one drawn at half size
uniform float pull = 0.5;          // metres toward the camera: feet and blade tips stay above the floor
uniform float self_light = 0.3;    // share of the own colours that never goes dark
uniform float light_gain = 1.0;
uniform float light_cap = 1.25;   // lamps and effect lights add up to no more than this: a pale figure never burns out white
uniform float light_hue = 1.0;     // how much of the hue of a light falls on the figure: the heroine takes less, so a red hit leaves her her colours
uniform float wade_px = 6.0;
uniform vec4 water_tint : source_color = vec4(0.05, 0.13, 0.2, 0.6);
uniform vec4 rim_color : source_color = vec4(1.0, 0.66, 0.2, 1.0);   // outline of an elite

varying vec2 v_uv;
varying vec2 v_px;
varying float v_flash;
varying float v_dissolve;
varying vec3 v_tint;
varying float v_wade;
varying float v_row;
varying float v_rim;
varying vec2 v_cell0;
varying float v_cut;

void vertex() {
	// INSTANCE_CUSTOM: frame + dissolve * 0.9, mirrored (+2: wading, +4: outline of an elite), white flash, lift in art
	// pixels. COLOR: tint, a = tilt (radians). The scale of the instance transform is the drawn size of the figure.
	float fr = floor(INSTANCE_CUSTOM.x + 0.0001);
	v_dissolve = (INSTANCE_CUSTOM.x - fr) / 0.9;
	float bits = floor(INSTANCE_CUSTOM.y + 0.5);
	float flip = mod(bits, 2.0);
	v_wade = mod(floor(bits / 2.0), 2.0);
	v_rim = step(3.5, bits);
	float size = length(MODEL_MATRIX[0].xyz);
	v_flash = INSTANCE_CUSTOM.z;
	v_tint = COLOR.rgb;
	vec2 q = UV;
	float col = mod(fr, grid.x);
	float row = floor(fr / grid.x + 0.0001);
	v_uv = (vec2(col, row) + q) / grid;
	v_cell0 = vec2(col, row) / grid;
	v_px = floor(q * cell / texels) + fr * 7.0;
	v_row = q.y * cell.y;
	vec2 off = vec2(q.x * cell.x - origin.x, origin.y - q.y * cell.y);      // art pixels right / up from the foot
	off.x *= 1.0 - 2.0 * flip;         // a mirrored figure turns around its foot, wherever the foot is in the cell
	float tilt = COLOR.a;
	off = vec2(off.x * cos(tilt) + off.y * sin(tilt), -off.x * sin(tilt) + off.y * cos(tilt));
	off *= size;
#ifdef CUT
	v_cut = origin.y + INSTANCE_CUSTOM.w * texels;   // image row of the water line
#else
	off.y += INSTANCE_CUSTOM.w;
#endif
	vec3 foot = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	foot *= 1.0 - pull / max(pull + 0.01, length(foot));
	float px_world = -foot.z * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);
	VERTEX = foot + vec3(off * px_scale * (VIEWPORT_SIZE.y / 1080.0) * px_world, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
}

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec4 c = texture(atlas, v_uv);
	if (hash21(floor(v_px)) < v_dissolve) {
		discard;
	}
#ifdef CUT
	if (v_row > v_cut) {
		discard;
	}
#endif
#ifdef GLOW
	if (c.a < 0.02) {
		discard;
	}
	ALBEDO = v_tint;
	ALPHA = c.a * clamp(v_flash, 0.0, 1.0);
#else
	bool body = c.a >= 0.5;
#ifdef EDGE
	// the soft edge of a painted figure, drawn after everything solid: only the thin rim the solid pass cut away
	if (body || c.a < 0.03 || v_rim > 0.5) {
		discard;
	}
	body = true;
	ALPHA = c.a * 2.0;
#endif
	if (!body) {
		// the outline of an elite: an empty pixel next to a painted one of the same cell
		if (v_rim < 0.5) {
			discard;
		}
		vec2 px = texels / (grid * cell);
		vec2 lo = v_cell0 + 0.5 / (grid * cell);
		vec2 hi = v_cell0 + 1.0 / grid - 0.5 / (grid * cell);
		float near = texture(atlas, clamp(v_uv + vec2(px.x, 0.0), lo, hi)).a + texture(atlas, clamp(v_uv - vec2(px.x, 0.0), lo, hi)).a
			+ texture(atlas, clamp(v_uv + vec2(0.0, px.y), lo, hi)).a + texture(atlas, clamp(v_uv - vec2(0.0, px.y), lo, hi)).a;
#ifdef PAINTED
		// a painted edge is round: the corners of the line are filled too
		near += texture(atlas, clamp(v_uv + px * 0.7, lo, hi)).a + texture(atlas, clamp(v_uv - px * 0.7, lo, hi)).a
			+ texture(atlas, clamp(v_uv + vec2(px.x, -px.y) * 0.7, lo, hi)).a + texture(atlas, clamp(v_uv + vec2(-px.x, px.y) * 0.7, lo, hi)).a;
#endif
		if (near < 0.5) {
			discard;
		}
		ALBEDO = vec3(0.0);
		EMISSION = rim_color.rgb * 1.6;
		ROUGHNESS = 1.0;
	} else {
	vec3 base = c.rgb * v_tint;
	// ankle-deep in the water of the court: what stands below the water line takes the colour of the water
	base = mix(base, water_tint.rgb, v_wade * step(origin.y - wade_px * texels, v_row) * water_tint.a);
	// a hit shows as a white figure of fixed brightness: lights around it must not blow it up. The dark pixels of the
	// figure stay a step darker, so its form reads and a struck crowd does not melt into one white patch
	float fl = clamp(v_flash, 0.0, 1.0);
	float form = mix(0.5, 1.0, smoothstep(0.04, 0.5, dot(c.rgb, vec3(0.3, 0.59, 0.11))));
	ALBEDO = base * (1.0 - fl * 0.9);
	EMISSION = base * self_light * (1.0 - fl) + vec3(0.98, 0.95, 0.9) * fl * 0.95 * form;
	ROUGHNESS = 1.0;
	}
#endif
}

#ifndef GLOW
void light() {
	vec3 lit = mix(vec3(dot(LIGHT_COLOR, vec3(0.3, 0.59, 0.11))), LIGHT_COLOR, light_hue);
	DIFFUSE_LIGHT = min(DIFFUSE_LIGHT + ATTENUATION * lit / PI * light_gain, vec3(light_cap));
}
#endif
