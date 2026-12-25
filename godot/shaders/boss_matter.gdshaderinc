// Shared part of the upright tongues of a boss attack: boss_flame (fire that burns), boss_dust (dust, smoke, foam) and
// boss_crystal (one still picture). See boss_flame.gdshader for what an instance carries.
uniform float pull = 0.62;
uniform float play = 1.0;          // how far the tongue itself moves; less where its picture already does
varying vec4 v_col;
varying float v_seed;
varying float v_lick;

void vertex() {
	vec3 foot = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	foot *= 1.0 - pull / max(pull + 0.01, length(foot));
	float up = VERTEX.y + 0.5;                        // 0 at the foot, 1 at the tip
	float s = INSTANCE_CUSTOM.y;
	float lick = INSTANCE_CUSTOM.z * play;
	float sway = sin(TIME * (4.5 + 3.0 * fract(s * 7.31)) + s * 40.0) * 0.22 * lick * up * up;
	float stretch = 1.0 + lick * 0.24 * sin(TIME * (8.0 + 5.0 * fract(s * 3.7)) + s * 17.0);
	vec2 o = vec2(VERTEX.x * length(MODEL_MATRIX[0].xyz), up * length(MODEL_MATRIX[1].xyz) * stretch);
	float lean = INSTANCE_CUSTOM.x + sway;
	o = vec2(o.x * cos(lean) + o.y * sin(lean), -o.x * sin(lean) + o.y * cos(lean));
	VERTEX = foot + vec3(o, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
	v_col = COLOR;
	v_seed = s;
	v_lick = INSTANCE_CUSTOM.z;
}

// Each its own: half of them mirrored.
vec2 own_uv(vec2 uv) {
	return vec2(fract(v_seed * 13.7) < 0.5 ? uv.x : 1.0 - uv.x, uv.y);
}
