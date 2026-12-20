// Element clouds (scripts/elements element_clouds_draw, K78): every cloud submits the first points of one frozen
// template; this shader turns them in their slow, opposite circles and lets them run to the hero, as the script did
// point by point before (4.7 ms a frame with 1500 points, profile 19.12.2026).
attribute vec3 in_Position; // x, y: corner of the quad (0 or 1), z: index of the point in its cloud

varying vec2 v_vTexcoord;

uniform vec4 u_cloud;  // x, y, radius, pulse of the cloud
uniform vec4 u_seed;   // seed, number of points, pull to the hero (0..1), time in seconds
uniform vec2 u_hero;   // where pulled points run to
uniform vec4 u_uv[4];  // u0, v0, u1, v1 of: element small, element large, white small, white large
uniform vec4 u_geo[4]; // x0, y0, width, height of those quads in world units

void main() {
    float k = in_Position.z, t = u_seed.w;
    float h1 = u_seed.x + k * .618;
    float turn = (mod(k, 2.) * 2. - 1.) * (24. + 26. * fract(h1 * 7.3));
    float rr = u_cloud.z * (.2 + .8 * fract(h1 * 3.7)) * (1. + .12 * sin(t * 2.1 + k) + .5 * u_cloud.w);
    float a = radians(h1 * 360. + t * turn);
    vec2 q = u_cloud.xy + vec2(rr * cos(a), -rr * .7 * sin(a));
    float lead = clamp(u_seed.z * 1.7 - k / u_seed.y, 0., 1.);
    q = mix(q, u_hero, lead * lead * .9);
    float white = 1. - step(.5, mod(k, 4.)), large = 1. - step(.5, mod(k, 3.)); // every fourth point white like experience, every third large
    vec4 g = mix(mix(u_geo[0], u_geo[1], large), mix(u_geo[2], u_geo[3], large), white);
    vec4 uv = mix(mix(u_uv[0], u_uv[1], large), mix(u_uv[2], u_uv[3], large), white);
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(q + g.xy + in_Position.xy * g.zw, 0., 1.);
    v_vTexcoord = mix(uv.xy, uv.zw, in_Position.xy);
}
