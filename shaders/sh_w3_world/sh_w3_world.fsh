// Moonlight from the north-west above, cool sky from above, dark water from below, warm fire at the bowls of the
// gates (up to eight, xyz and reach), mist with distance. Up is -z in the game; u_sun points from the light to the scene.
varying vec4 v_col;
varying vec3 v_n;
varying vec3 v_w;
varying vec2 v_uv;

uniform vec3 u_cam;
uniform vec3 u_sun;
uniform vec3 u_sun_col;
uniform vec3 u_amb_top;
uniform vec3 u_amb_bot;
uniform vec3 u_fog_col;
uniform vec2 u_fog;
uniform vec4 u_fire[8];
uniform vec3 u_fire_col;

void main() {
    vec3 n = normalize(v_n);
    vec3 base = v_col.rgb * texture2D(gm_BaseTexture, v_uv).rgb;
    float d = max(0.0, dot(n, -normalize(u_sun)));
    float up = clamp(0.5 - 0.5 * n.z, 0.0, 1.0);
    vec3 light = mix(u_amb_bot, u_amb_top, up) + u_sun_col * d;
    for (int i = 0; i < 8; i++) {
        vec3 l = u_fire[i].xyz - v_w;
        float dist = length(l);
        float a = clamp(1.0 - dist / max(1.0, u_fire[i].w), 0.0, 1.0);
        light += u_fire_col * a * a * (0.35 + 0.65 * max(0.0, dot(n, l / max(1.0, dist))));
    }
    vec3 c = base * light;
    float f = clamp((length(v_w - u_cam) - u_fog.x) / max(1.0, u_fog.y - u_fog.x), 0.0, 1.0);
    gl_FragColor = vec4(mix(c, u_fog_col, f * f), 1.0);
}
