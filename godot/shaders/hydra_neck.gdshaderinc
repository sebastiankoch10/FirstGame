// Necks of the hydra (hydra_tube and sh_hydra_neck of the GameMaker version): a tube along a cubic curve from the water
// to the head, built by scripts/view/hydra_view.gd in world coordinates. The light of its Blender model (two suns, five
// bands; assets/figures/hydra.json) picks the designed colour of each band, so neck, heads and body have the same
// colours and steps; plates in rows on the back, rings on the belly, the seams a step darker. The light of the scene
// falls on it as on the figures (figure.gdshaderinc). Nothing is drawn below the water; over the dry floor of the arena
// the floor cuts it. hydra_neck_ink.gdshader (INK) is its outline: the tube pushed out and back, only round its edge.
uniform float water_y = 0.0;      // height of the water surface (metres)
uniform float floor_y = 0.0;      // height of the dry floor of the arena
uniform vec4 arena = vec4(0.0);   // middle of the arena's diameter (x, z in metres), its radius, w 1 while the flood stands
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
#ifdef INK
uniform vec3 ink : source_color = vec3(0.04, 0.05, 0.09);
uniform float hull = 0.015;       // metres along the normals
uniform float back = 0.04;        // metres away from the camera
#else
uniform vec4 sun0 = vec4(0.0);    // to the light (x east, y up, z south) and strength x luminance
uniform vec4 sun1 = vec4(0.0);
uniform vec4 edges = vec4(0.1, 0.3, 0.55, 0.85);
uniform float amb = 0.036;
uniform float flash = 0.0;
uniform float self_light = 0.3;
uniform vec3 scale[5];
uniform vec3 scale_seam[5];
uniform vec3 belly[5];
uniform vec3 belly_seam[5];
#endif
varying vec3 v_p;
varying vec3 v_n;

void vertex() {
	v_p = VERTEX;                      // the mesh lies in world coordinates
	v_n = NORMAL;
#ifdef INK
	VERTEX += NORMAL * hull + normalize(VERTEX - CAMERA_POSITION_WORLD) * back;
#endif
}

#ifndef INK
vec3 pick(vec3 c[5], float b) {
	return b < 0.5 ? c[0] : (b < 1.5 ? c[1] : (b < 2.5 ? c[2] : (b < 3.5 ? c[3] : c[4])));
}
#endif

void fragment() {
	bool dry = arena.w > 0.5 && v_p.z >= arena.y && length(v_p.xz - arena.xy) <= arena.z;
	if (v_p.y < (dry ? floor_y : water_y)) {
		discard;
	}
#ifdef INK
	ALBEDO = ink;
	ALPHA = 1.0;
#else
	vec3 n = normalize(v_n);
	float l = sun0.w * max(0.0, dot(n, sun0.xyz)) + sun1.w * max(0.0, dot(n, sun1.xyz)) + amb;
	float u = UV.x * 64.0;             // along the neck in world units
	float v = UV.y;                    // plates round the neck
	bool bel = COLOR.r > 0.93;         // a narrow pale stripe on the side that faces forward and down
	float seam;
	if (bel) {
		float fu = fract(u / 7.0);
		seam = step(fu, 0.15);
		l *= 0.9 + 0.2 * fu;
	} else {
		// plates in staggered rows of uneven length, like the cracked scales of head and body
		vec2 w = (texture(noise_tex, vec2(u * 0.031, v * 0.11)).rg - 0.5) * vec2(3.0, 0.22);
		float uu = u + w.x;
		float row = floor(uu / 9.0);
		float vv = v + w.y + fract(sin(row * 12.9898) * 43758.5453);
		float cell = floor(vv);
		float len = 7.0 + 5.0 * fract(sin(cell * 78.233 + row * 3.1) * 43758.5453);
		float fu = fract((uu + cell * 3.7) / len);
		float fv = fract(vv);
		seam = max(step(fu, 0.1), step(fv, 0.07));
		l *= 0.78 + 0.34 * fu;         // every plate is convex: darker where it leaves the one before
	}
	float b = step(edges.x, l) + step(edges.y, l) + step(edges.z, l) + step(edges.w, l);
	vec3 col = bel ? (seam > 0.5 ? pick(belly_seam, b) : pick(belly, b)) : (seam > 0.5 ? pick(scale_seam, b) : pick(scale, b));
	float fl = clamp(flash, 0.0, 1.0);
	ALBEDO = col * (1.0 - fl * 0.9);
	EMISSION = col * self_light * (1.0 - fl) + vec3(0.98, 0.95, 0.9) * fl * 0.95;
	ROUGHNESS = 1.0;
#endif
}

#ifndef INK
void light() {
	DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI;
}
#endif
