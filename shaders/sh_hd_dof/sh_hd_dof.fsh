// HD-2D probe (scripts/render_hd2d): depth of field at full resolution. The top and bottom of the picture blend into a
// blurred copy (miniature look); enemies and bosses stay sharp through the keep mask of render_fx (half world size,
// mapped through the world rectangle u_rect of the output).
varying vec2 v_vTexcoord;
varying vec4 v_vColour;
uniform sampler2D u_soft;   // blurred picture, a quarter of the output size
uniform sampler2D u_keep;   // keep-sharp mask (red), half the world size
uniform vec4 u_dof;         // focus y (uv), sharp half band (uv), ramp (uv), strength
uniform vec4 u_rect;        // world rectangle in the output: x, y, w, h (uv)
void main() {
    vec2 uv = v_vTexcoord;
    vec3 sharp = texture2D(gm_BaseTexture, uv).rgb;
    vec3 soft = texture2D(u_soft, uv).rgb;
    float d = abs(uv.y - u_dof.x) - u_dof.y;
    float m = smoothstep(0.0, u_dof.z, d) * u_dof.w;
    vec2 kuv = clamp((uv - u_rect.xy) / u_rect.zw, 0.0, 1.0);
    m *= 1.0 - texture2D(u_keep, kuv).r;
    gl_FragColor = vec4(mix(sharp, soft, m), 1.0);
}
