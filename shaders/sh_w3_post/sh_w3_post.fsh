// Output of the 3D world: depth of field (the sharp picture gives way to a blurred copy away from the distance of the
// hero; the distance sits in the alpha of the world picture) and a soft darkening toward the corners. Only the world
// passes here: figures, effects and warnings of the pixel layer stay sharp and bright (Leitbild G5).
varying vec2 v_vTexcoord;

uniform sampler2D u_soft;
uniform vec4 u_dof;    // focus (0..1 as in alpha), sharp band, ramp, strength
uniform vec2 u_vig;    // strength, start radius

void main() {
    vec4 c = texture2D(gm_BaseTexture, v_vTexcoord);
    vec3 s = texture2D(u_soft, v_vTexcoord).rgb;
    float k = clamp((abs(c.a - u_dof.x) - u_dof.y) / max(0.0001, u_dof.z), 0.0, 1.0) * u_dof.w;
    vec3 o = mix(c.rgb, s, k);
    vec2 q = (v_vTexcoord - 0.5) * vec2(1.0, 0.82);
    o *= 1.0 - u_vig.x * smoothstep(u_vig.y, 0.78, length(q));
    gl_FragColor = vec4(o, 1.0);
}
