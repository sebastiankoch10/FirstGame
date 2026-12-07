// Necks of the hydra (scripts/hydra_boss): a tube in world units (x east, y south, z down), drawn into the pixel layer of
// the 3D level with its camera. u_hull.w pushes the vertices out along their normal and u_hull.xyz away from the camera:
// the ink pass behind the tube, which shows only round its silhouette (a one-pixel outline like the sprites).
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;

varying vec3 v_n;
varying vec4 v_col;
varying vec2 v_uv;
varying float v_z;

uniform vec4 u_hull;

void main() {
    vec3 p = in_Position + in_Normal * u_hull.w + u_hull.xyz;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(p, 1.0);
    v_n = in_Normal;
    v_col = in_Colour;
    v_uv = in_TextureCoord;
    v_z = in_Position.z;
}
