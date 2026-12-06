// Light of the 3D world (scripts/world3d w3_present): position, normal, tint and texture coordinate per vertex.
// The alpha of the vertex colour is the bend weight of plants and banners (255 = fixed): they sway slowly in the world,
// the root stays where it is. Decals come a hair toward the eye, because they lie in the plane of the slabs.
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;

varying vec4 v_col;
varying vec3 v_n;
varying vec3 v_w;
varying vec2 v_uv;
varying vec3 v_s;      // clip x, y, w (x right, y up), for the clear spot around the hero in the crowns; divided per pixel

uniform vec4 u_sway;   // time, reach of the sway in units, depth bias (decals; 0 for solid parts), unused

void main() {
    mat4 m = gm_Matrices[MATRIX_WORLD];
    vec4 w = m * vec4(in_Position, 1.0);
    float bend = 1.0 - in_Colour.a;
    w.xy += bend * u_sway.y * vec2(sin(u_sway.x * 1.3 + w.x * 0.045 + w.y * 0.03), cos(u_sway.x * 1.05 + w.y * 0.05 - w.x * 0.02));
    v_w = w.xyz;
    // a piece may be scaled differently per axis: its normal is divided by the squared length of each axis
    vec3 s2 = vec3(dot(m[0].xyz, m[0].xyz), dot(m[1].xyz, m[1].xyz), dot(m[2].xyz, m[2].xyz));
    v_n = normalize((m * vec4(in_Normal / max(s2, vec3(0.000001)), 0.0)).xyz);
    v_col = vec4(in_Colour.rgb, 1.0);
    v_uv = in_TextureCoord;
    gl_Position = gm_Matrices[MATRIX_PROJECTION] * (gm_Matrices[MATRIX_VIEW] * w);
    gl_Position.z -= u_sway.z * gl_Position.w;
    v_s = gl_Position.xyw;
}
