// Pixel figures in the 3D world: a sheet parallel to the picture with its foot on the ground point, every art pixel
// the same size on screen wherever the figure stands (as in the GameMaker version, w3_up). Unfiltered, hard edges.
// Light of the world and of effects falls on the whole figure whatever side it comes from.
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, specular_disabled;

uniform sampler2D atlas : source_color, filter_nearest, repeat_disable;
uniform vec2 cell = vec2(160.0, 160.0);
uniform vec2 origin = vec2(80.0, 145.0);
uniform vec2 grid = vec2(25.0, 10.0);
uniform float px_scale = 2.0;      // screen pixels per art pixel at 1080 lines
uniform float pull = 0.5;          // metres toward the camera: feet and blade tips stay above the floor
uniform float self_light = 0.3;    // share of the own colours that never goes dark
uniform float light_gain = 1.0;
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
	v_uv = (vec2(col, row) + vec2(mix(q.x, 1.0 - q.x, flip), q.y)) / grid;
	v_cell0 = vec2(col, row) / grid;
	v_px = floor(vec2(q.x, q.y) * cell) + fr * 7.0;
	v_row = q.y * cell.y;
	vec2 off = vec2(q.x * cell.x - origin.x, origin.y - q.y * cell.y);      // art pixels right / up from the foot
	float tilt = COLOR.a;
	off = vec2(off.x * cos(tilt) + off.y * sin(tilt), -off.x * sin(tilt) + off.y * cos(tilt));
	off *= size;
	off.y += INSTANCE_CUSTOM.w;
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
	if (c.a < 0.5) {
		// the outline of an elite: an empty pixel next to a painted one of the same cell
		if (v_rim < 0.5) {
			discard;
		}
		vec2 px = 1.0 / (grid * cell);
		vec2 lo = v_cell0 + px * 0.5;
		vec2 hi = v_cell0 + 1.0 / grid - px * 0.5;
		float near = texture(atlas, clamp(v_uv + vec2(px.x, 0.0), lo, hi)).a + texture(atlas, clamp(v_uv - vec2(px.x, 0.0), lo, hi)).a
			+ texture(atlas, clamp(v_uv + vec2(0.0, px.y), lo, hi)).a + texture(atlas, clamp(v_uv - vec2(0.0, px.y), lo, hi)).a;
		if (near < 0.5) {
			discard;
		}
		ALBEDO = vec3(0.0);
		EMISSION = rim_color.rgb * 1.6;
		ROUGHNESS = 1.0;
	} else {
	vec3 base = c.rgb * v_tint;
	// ankle-deep in the water of the court: what stands below the water line takes the colour of the water
	base = mix(base, water_tint.rgb, v_wade * step(origin.y - wade_px, v_row) * water_tint.a);
	// a hit shows as a white figure of fixed brightness: lights around it must not blow it up. The dark pixels of the
	// figure stay a step darker, so its form reads and a struck crowd does not melt into one white patch
	float fl = clamp(v_flash, 0.0, 1.0);
	float form = mix(0.5, 1.0, smoothstep(0.04, 0.5, dot(c.rgb, vec3(0.3, 0.59, 0.11))));
	ALBEDO = base * (1.0 - fl * 0.9);
	EMISSION = base * self_light * (1.0 - fl) + vec3(0.98, 0.95, 0.9) * fl * 0.95 * form;
	ROUGHNESS = 1.0;
	}
}

void light() {
	DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * light_gain;
}
