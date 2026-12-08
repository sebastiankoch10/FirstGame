// Necks of the hydra: the toon light of the sprites (tests/tools/bosses/build_hydra.py). The lit luminance under the two
// suns picks one of five bands, every band has its designed colour (hydra_parts_data: ramps after the shared palette),
// so neck, heads and body have the same colours and steps. Scales on the back as plates in rows, the belly in rings,
// the seams one step darker. What lies below the water surface is cut off; over the dry floor of the arena that is the
// floor (the flood stands only round it).
varying vec3 v_n;
varying vec4 v_col;
varying vec2 v_uv;
varying vec3 v_p;

uniform vec4 u_sun0;          // to the light (game axes) and strength x luminance
uniform vec4 u_sun1;
uniform vec4 u_edges;         // lower edges of bands 1-4
uniform float u_amb;
uniform vec4 u_water;         // x z of the water surface (down = positive), y z of the dry floor of the arena
uniform vec4 u_arena;         // middle of the arena's diameter (x, y), its radius, w 1 while the flood stands
uniform vec4 u_ink;           // rgb, a = 1 in the ink pass
uniform vec4 u_flash;         // rgb, a = 1 while the hit tint is on
uniform vec3 u_scale[5];
uniform vec3 u_scale_seam[5];
uniform vec3 u_belly[5];
uniform vec3 u_belly_seam[5];

vec3 pick(vec3 c0, vec3 c1, vec3 c2, vec3 c3, vec3 c4, float b) {
    return b < 0.5 ? c0 : (b < 1.5 ? c1 : (b < 2.5 ? c2 : (b < 3.5 ? c3 : c4)));
}

void main() {
    float wz = (u_arena.w > 0.5 && v_p.y >= u_arena.y && length(v_p.xy - u_arena.xy) <= u_arena.z) ? u_water.y : u_water.x;
    if (v_p.z > wz) discard;
    if (u_ink.a > 0.5) {
        gl_FragColor = vec4(u_ink.rgb, 1.0);
        return;
    }
    vec3 n = normalize(v_n);
    float l = u_sun0.w * max(0.0, dot(n, u_sun0.xyz)) + u_sun1.w * max(0.0, dot(n, u_sun1.xyz)) + u_amb;
    float u = v_uv.x * 64.0;            // along the neck in world units (texture coordinates stay small)
    float v = v_uv.y;                   // plates round the neck
    bool belly = v_col.r > 0.93;        // a narrow pale stripe on the side that faces forward and down
    float seam;
    if (belly) {
        float fu = fract(u / 7.0);
        seam = step(fu, 0.15);
        l *= 0.9 + 0.2 * fu;
    } else {
        float row = floor(u / 9.0);
        float fu = fract(u / 9.0);
        float fv = fract(v + 0.5 * mod(row, 2.0));
        seam = max(step(fu, 0.12), step(fv, 0.08));
        l *= 0.78 + 0.34 * fu;          // every plate is convex: darker where it leaves the one before
    }
    float b = step(u_edges.x, l) + step(u_edges.y, l) + step(u_edges.z, l) + step(u_edges.w, l);
    vec3 col;
    if (belly) {
        col = seam > 0.5 ? pick(u_belly_seam[0], u_belly_seam[1], u_belly_seam[2], u_belly_seam[3], u_belly_seam[4], b)
                         : pick(u_belly[0], u_belly[1], u_belly[2], u_belly[3], u_belly[4], b);
    } else {
        col = seam > 0.5 ? pick(u_scale_seam[0], u_scale_seam[1], u_scale_seam[2], u_scale_seam[3], u_scale_seam[4], b)
                         : pick(u_scale[0], u_scale[1], u_scale[2], u_scale[3], u_scale[4], b);
    }
    gl_FragColor = vec4(col * mix(vec3(1.0), u_flash.rgb, u_flash.a), 1.0); // the hit tint of the sprites (a multiply)
}
