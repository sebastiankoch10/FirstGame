// The robe of the Chor (user 24.12.2026): one painted picture that stands in the water up to its chest. The collars stay
// where the necks leave them; the cloth below them moves with the water. drop lowers the picture into the water (dive,
// death), water is the line where it is cut, both in pixels at 1080 lines from the foot of the robe.
uniform sampler2D robe : source_color, filter_linear_mipmap, repeat_disable;
uniform vec2 size = vec2(740.0, 260.0);     // drawn size and foot of the picture, in pixels at 1080 lines
uniform vec2 origin = vec2(370.0, 120.0);
uniform float collars = 0.35;               // share of the picture above which nothing moves
uniform float drop = 0.0;
uniform float water = 0.0;
uniform float breath = 0.0;
uniform float pull = 0.0;                   // metres toward the camera
uniform float now = 0.0;
uniform float flash = 0.0;
uniform float self_light = 0.3;
uniform float light_cap = 1.25;
uniform vec4 foam : source_color = vec4(0.73, 0.855, 0.886, 1.0);
varying vec2 v_at;

void vertex() {
	vec2 off = vec2(UV.x * size.x - origin.x, (origin.y - UV.y * size.y) * (1.0 + breath) - drop);
	v_at = off;
	vec3 foot = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	foot *= 1.0 - pull / length(foot);
	float px = -foot.z * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * 1080.0);
	VERTEX = foot + vec3(off * px, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	// round like the foam at its hem (HEM in hydra_view.gd): at the sides the water stands higher in the picture
	float side = min(1.0, v_at.x * v_at.x / (372.0 * 372.0));
	float line = water + 38.0 * (1.0 - sqrt(1.0 - side)) + 1.6 * sin(v_at.x * 0.045 + now * 2.1) + 1.1 * sin(v_at.x * 0.11 - now * 1.4);
	if (v_at.y < line) {
		discard;
	}
	float loose = smoothstep(collars, 1.0, UV.y);
	vec2 uv = UV + vec2(sin(UV.y * 17.0 - now * 1.7 + UV.x * 5.0) * 0.0045, sin(UV.x * 13.0 + now * 1.3) * 0.006) * loose;
	vec4 c = texture(robe, uv);
#ifdef EDGE
	if (c.a >= 0.5 || c.a < 0.03) {
		discard;
	}
	ALPHA = c.a * 2.0;
#else
	if (c.a < 0.5) {
		discard;
	}
#endif
	float wet = v_at.y - line;
	vec3 base = c.rgb * mix(0.55, 1.0, smoothstep(0.0, 34.0, wet));
	base = mix(base, foam.rgb * 0.8, smoothstep(4.0, 1.0, wet) * 0.75);
	ALBEDO = base * (1.0 - flash * 0.9);
	EMISSION = base * self_light * (1.0 - flash) + vec3(0.98, 0.95, 0.9) * flash * 0.6;
	ROUGHNESS = 1.0;
}

void light() {
	DIFFUSE_LIGHT = min(DIFFUSE_LIGHT + ATTENUATION * LIGHT_COLOR / PI, vec3(light_cap));
}
