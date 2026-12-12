// 3D bodies of boss attacks (scripts/boss3d): unit meshes placed by the world matrix in world units (x east, y south,
// z down), drawn into the world surface in full output resolution (w3_present) and as depth into the pixel layer
// (w3_layer_begin). Roil: vertices move along the normal, more towards the top or the end of a body (texture v), so a
// stream boils and a wall of fire licks without a new mesh. u_roil.w > 0: the roil runs along texture u instead (a
// stream rolls forward).
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;

varying vec3 v_w;
varying vec3 v_n;
varying vec4 v_col;
varying vec2 v_uv;
varying vec4 v_clip;
varying vec4 v_hero;

uniform vec4 u_roil;   // x time, y roil (world units), z seed, w speed of the roll along u (0: plain boil)
uniform vec4 u_band;   // x > 0: a ring band (b3d_band), its inner edge (texture v 0) pulled in to this share of the radius;
                       // x < 0: a field of flames (b3d_patch_mesh), every tongue (integer part of texture u) flickers and sways;
                       // y > 0: a rolling wall (b3d_curl) leans out by this share of its radius up its profile (texture v)
uniform vec4 u_hero;   // the hero's core (world) and the radius kept clear round it on screen (world units); w 0: off

void main() {
    vec3 p = in_Position;
    if (u_band.x > 0.0) p.xy *= mix(u_band.x, 1.0, in_TextureCoord.y);
    else if (u_band.x < 0.0) {
        float id = floor(in_TextureCoord.x), h = in_TextureCoord.y, t = u_roil.x, ph = fract(sin(id * 12.9898 + u_roil.z) * 43758.5453);
        p.z *= 0.68 + 0.32 * sin(t * (5.0 + 4.0 * ph) + id * 2.3) * (0.6 + 0.4 * sin(t * 2.1 + id));   // each tongue licks up and sinks
        p.xy += vec2(sin(t * 3.1 + id * 1.7), cos(t * 2.7 + id * 2.9)) * 0.045 * h * h;               // and its tip sways
    }
    if (u_band.y > 0.0) {float v = in_TextureCoord.y; p.xy *= 1.0 + u_band.y * (smoothstep(0.0, 0.85, v) - 0.3 * smoothstep(0.8, 1.0, v));}
    vec4 w = gm_Matrices[MATRIX_WORLD] * vec4(p, 1.0);
    vec3 n = normalize((gm_Matrices[MATRIX_WORLD] * vec4(in_Normal, 0.0)).xyz + vec3(0.0, 0.0, 1e-4));
    if (u_roil.y > 0.0) {
        float t = u_roil.x, s = u_roil.z, r;
        if (u_roil.w > 0.0) {
            // bulges travel along the body: a pulsing stream with rolling thickenings
            r = 0.6 * sin(in_TextureCoord.x * 18.0 - t * u_roil.w + s) + 0.4 * sin(w.x * 0.07 + w.y * 0.05 + t * 6.3 + s * 1.3);
            w.xyz += n * r * u_roil.y;
        } else {
            r = sin(w.x * 0.083 + t * 5.3 + s) * sin(w.y * 0.097 - t * 4.1 + s * 1.7) + 0.55 * sin(w.z * 0.12 + t * 7.1 + s * 0.3);
            w.xyz += n * r * u_roil.y * (0.35 + 0.65 * in_TextureCoord.y);
        }
    }
    v_w = w.xyz;
    v_n = n;
    v_col = in_Colour;
    v_uv = in_TextureCoord;
    gl_Position = gm_Matrices[MATRIX_PROJECTION] * (gm_Matrices[MATRIX_VIEW] * w);
    v_clip = gl_Position;
    // the hero on screen (Kampf & Begegnungen 8, rank 1: the hero stays visible): his core and a point above it
    v_hero = vec4(0.0);
    if (u_hero.w > 0.0) {
        vec4 hc = gm_Matrices[MATRIX_PROJECTION] * (gm_Matrices[MATRIX_VIEW] * vec4(u_hero.xyz, 1.0));
        vec4 he = gm_Matrices[MATRIX_PROJECTION] * (gm_Matrices[MATRIX_VIEW] * vec4(u_hero.xyz - vec3(0.0, 0.0, u_hero.w), 1.0));
        float asp = abs(gm_Matrices[MATRIX_PROJECTION][1][1]) / max(1e-5, abs(gm_Matrices[MATRIX_PROJECTION][0][0]));
        vec2 dv = he.xy / he.w - hc.xy / hc.w;
        v_hero = vec4(hc.xy / hc.w, max(1e-4, length(vec2(dv.x * asp, dv.y))), asp);
    }
}
