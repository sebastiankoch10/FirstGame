// Shared part of boss_flame (light that adds) and boss_dust (dust and smoke that cover): see boss_flame.gdshader.
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float pull = 0.62;
uniform float grade = 1.0;         // 1: the colour runs from foot to tip (fire), 0: one colour (dust)
varying vec4 v_col;
varying float v_seed;
varying float v_lick;

void vertex() {
	vec3 foot = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	foot *= 1.0 - pull / max(pull + 0.01, length(foot));
	float up = VERTEX.y + 0.5;                        // 0 at the foot, 1 at the tip
	float s = INSTANCE_CUSTOM.y;
	float lick = INSTANCE_CUSTOM.z;
	float sway = sin(TIME * (4.5 + 3.0 * fract(s * 7.31)) + s * 40.0) * 0.22 * lick * up * up;
	float stretch = 1.0 + lick * 0.24 * sin(TIME * (8.0 + 5.0 * fract(s * 3.7)) + s * 17.0);
	vec2 o = vec2(VERTEX.x * length(MODEL_MATRIX[0].xyz), up * length(MODEL_MATRIX[1].xyz) * stretch);
	float lean = INSTANCE_CUSTOM.x + sway;
	o = vec2(o.x * cos(lean) + o.y * sin(lean), -o.x * sin(lean) + o.y * cos(lean));
	VERTEX = foot + vec3(o, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
	v_col = COLOR;
	v_seed = s;
	v_lick = lick;
}

void fragment() {
	vec4 t = texture(tex, UV);
	// the tip burns away in moving noise, the foot stays whole and hotter
	float n = texture(noise_tex, vec2(UV.x * 0.45 + v_seed, UV.y * 0.6 + TIME * (0.9 + 0.8 * v_lick) + v_seed * 3.0)).g;
	float erode = n + UV.y * 0.55 - 0.3 * v_lick;
	float a = t.a * mix(1.0, smoothstep(0.18, 0.5, erode), v_lick);
	// fire runs from a hot foot to a darker, redder tip; dust keeps its colour (grade 0)
	vec3 g = mix(vec3(1.0), mix(vec3(0.95, 0.42, 0.22), vec3(1.12, 1.0, 0.86), UV.y), grade);
	ALBEDO = v_col.rgb * mix(vec3(1.0), t.rgb, 0.4) * g * mix(1.0, 0.5, grade);      // fire must not burn out to white
	ALPHA = a * v_col.a;
}
