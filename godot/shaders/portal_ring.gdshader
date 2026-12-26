// The ring of a portal (PortalView): strands of the matter of the beaten boss that wind round each other and grow up
// from the ground on both sides until they meet at the top. UV.x runs along the strand (0 at the foot), UV.y round it.
shader_type spatial;
render_mode blend_mix, cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float now = 0.0;
uniform float grow = 1.0;
uniform float fat = 0.09;          // thickness of a strand (metres)
uniform float rough = 0.5;         // how knotted it is
uniform float melt = 0.0;          // 1: it flows (fire, water), 0: it stands
uniform float shine = 0.3;
uniform vec3 body : source_color = vec3(0.2, 0.2, 0.1);
uniform vec3 tip : source_color = vec3(0.6, 0.8, 0.3);
uniform vec3 hot = vec3(0.5, 1.0, 0.1);
uniform float glows = 0.25;
varying float v_h;
varying float v_up;

void vertex() {
	float s = UV.x;
	float up = 1.0 - abs(s * 2.0 - 1.0);                      // 0 at the feet, 1 at the crown
	float reach = grow * 1.12;
	float tipk = smoothstep(reach, reach - 0.16, up);          // it thins out towards the end that still grows
	float n = textureLod(noise_tex, vec2(s * 5.0 - now * 0.30 * melt, UV.y * 1.0 + UV2.x * 0.37), 0.0).r;
	float knot = textureLod(noise_tex, vec2(s * 1.7 + UV2.x * 0.31, UV2.x * 0.5 + now * 0.05 * melt), 0.0).r;
	float k = fat * tipk * (0.55 + rough * 1.1 * n + 0.5 * knot);
	VERTEX += NORMAL * k;
	v_h = n;
	v_up = up;
	if (up > reach) {
		VERTEX = vec3(0.0, -5.0, 0.0);
	}
}

void fragment() {
	float n = texture(noise_tex, vec2(UV.x * 14.0 - now * 0.7 * melt, UV.y * 2.0 + UV2.x)).r;
	float n2 = texture(noise_tex, vec2(UV.x * 4.0 - now * 0.35 * melt + 0.3, UV.y + UV2.x * 0.7)).r;
	float vein = smoothstep(0.56, 0.72, n) * smoothstep(0.35, 0.65, n2);
	float ridge = smoothstep(0.35, 0.75, v_h);
	ALBEDO = mix(body * 0.6, mix(body, tip, 0.55), ridge * ridge * 0.8 + 0.2 * n * n);
	ROUGHNESS = mix(0.85, 0.18, shine);
	SPECULAR = 0.3 + 0.5 * shine;
	NORMAL = normalize(NORMAL + (n - 0.5) * 0.7 * TANGENT + (n2 - 0.5) * 0.5 * BINORMAL);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	EMISSION = hot * (vein * vein * (1.0 + 1.6 * melt) + fres * 0.10 + melt * ridge * ridge * 0.25) * glows + tip * fres * 0.05;
}
