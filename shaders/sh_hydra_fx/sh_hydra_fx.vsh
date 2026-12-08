// 3D bodies of the hydra's attacks (scripts/hydra_fx): unit meshes placed by the world matrix in world units (x east,
// y south, z down), drawn into the world surface in full output resolution (w3_present) and as depth into the pixel
// layer (w3_layer_begin). Water and energy roil: their vertices move along the normal, more towards the top of a body
// (texture v), so a column boils and a wall of water rolls without a new mesh.
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;

varying vec3 v_w;
varying vec3 v_n;
varying vec4 v_col;
varying vec2 v_uv;

uniform vec4 u_roil;   // x time, y roil (world units), z seed (its own name: a uniform declared in both stages reaches only
                       // the vertex stage under Direct3D, so the mode lives in u_mode of the fragment stage alone)

void main() {
    vec4 w = gm_Matrices[MATRIX_WORLD] * vec4(in_Position, 1.0);
    vec3 n = normalize((gm_Matrices[MATRIX_WORLD] * vec4(in_Normal, 0.0)).xyz + vec3(0.0, 0.0, 1e-4));
    if (u_roil.y > 0.0) {
        float t = u_roil.x, s = u_roil.z;
        float r = sin(w.x * 0.083 + t * 5.3 + s) * sin(w.y * 0.097 - t * 4.1 + s * 1.7) + 0.55 * sin(w.z * 0.12 + t * 7.1 + s * 0.3);
        w.xyz += n * r * u_roil.y * (0.35 + 0.65 * in_TextureCoord.y);
    }
    v_w = w.xyz;
    v_n = n;
    v_col = in_Colour;
    v_uv = in_TextureCoord;
    gl_Position = gm_Matrices[MATRIX_PROJECTION] * (gm_Matrices[MATRIX_VIEW] * w);
}
