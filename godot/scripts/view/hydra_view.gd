class_name HydraView
extends Node3D
## The Chor in the picture (K81 package 3 part 4; painted new 24.12.2026 after the user's choice A with seven faces of
## their own, tests/tools/bildki/chor.py): its pool and the flood round the arena, the robe of seven priests up to its
## chest in the water, a strip of painted skin bent along each neck, the heads painted in views and mouths, cut at the
## waterline, their eyes in the colour of their element, the light that gathers in their mouths and the drops they throw
## up. What their attacks do to the hall is PictureHydra's (fx/bosses/picture_hydra.gd).

const NECK := preload("res://shaders/chor_neck.gdshader")
const NECK_EDGE := preload("res://shaders/chor_neck_edge.gdshader")
const ROBE := preload("res://shaders/chor_robe.gdshader")
const ROBE_EDGE := preload("res://shaders/chor_robe_edge.gdshader")
const WATER := preload("res://shaders/hydra_water.gdshader")
const CUT := preload("res://shaders/figure_cut.gdshader")
const GLOW := preload("res://shaders/figure_glow.gdshader")
const STROKE := preload("res://shaders/fx_bolt.gdshader")   # the shared stroke between two points (lightning, beams)
const HYDRA := preload("res://scripts/sim/bosses/boss_hydra.gd")
const ACTOR := "res://assets/figures/chor"
## The priests on the five fighting necks, then the two behind.
const WHO := ["greis", "muscheln", "narbe", "dicker", "strenger", "junger", "schliesser"]
const SEGS := 30
const NECK_W := [30.0, 21.0]      # half a neck's width at its collar and at its head, in pixels at 1080 lines
const ROOT_IN := 40.0             # a neck begins this far below the middle of its collar's opening (world units)
const HEAD_PULL := 1.2            # metres toward the camera: a head lies before its own neck
const REAR_BACK := 0.3            # metres behind the foot of the robe: behind it and every other neck, still before the water
const ROBE_DY := 44.0             # the robe stands this far south of the boss point
const SINK := 190.0               # world units it goes down when it dives
const HEM := Vector2(186.0, 22.0) # half axes of its hem in the water
const BREATH := 0.03
## The light in their eyes: the colour of the element, full enough to be told apart on the white of the painted eye.
const EYES := {1: Color(0.08, 0.58, 1.0), 2: Color(1.0, 0.66, 0.04), 6: Color(0.68, 0.12, 1.0)}
const SPRAY := Color(0.667, 0.816, 0.847)
const PALE := Color(0.588, 0.769, 0.808)
const STONE := Color(0.44, 0.41, 0.38)
const NO_CUT := 9999.0

var bv: BossView
var sim: Sim
var heads: FigureBatch
var glows: FigureBatch
var robes: Array = []             # the whole robe behind the necks, and before them the same without the mouths of its collars
var necks := MeshInstance3D.new()
var pool := MeshInstance3D.new()
var flood := MeshInstance3D.new()
var neck_mat := ShaderMaterial.new()
var neck_edge := ShaderMaterial.new()
var pool_mat := ShaderMaterial.new()
var flood_mat := ShaderMaterial.new()
var look := {}
var _seen := false
var strokes: Array = []          # MeshInstance3D: breaths, aims and bolts, used anew every frame
var _stroke_n := 0

func setup(view: BossView, s: Sim) -> void:
	bv = view
	sim = s
	look = JSON.parse_string(FileAccess.get_file_as_string(ACTOR + ".json"))
	heads = FigureBatch.new()
	heads.setup("chor_head", 7, CUT, float(look["art"]))
	_param(heads, "pull", HEAD_PULL)
	((heads.multimesh.mesh as QuadMesh).material.next_pass as ShaderMaterial).set_shader_parameter("pull", HEAD_PULL)
	glows = FigureBatch.new()
	glows.setup("chor_glow", 7, GLOW, float(look["art"]))
	_param(glows, "pull", HEAD_PULL + 0.04)                   # just in front of its own head
	for layer in ["robe", "robe_front"]:
		robes.append(_robe(layer))
	var noise: Texture2D = load("res://assets/fx/noise.png")
	for m in [pool_mat, flood_mat]:
		m.shader = WATER
		m.set_shader_parameter("noise_tex", noise)
	pool_mat.set_shader_parameter("mode", 0)
	flood_mat.set_shader_parameter("mode", 1)
	pool_mat.render_priority = -3
	flood_mat.render_priority = -3
	neck_mat.shader = NECK
	neck_edge.shader = NECK_EDGE
	neck_edge.render_priority = -2
	neck_mat.next_pass = neck_edge
	for m in [neck_mat, neck_edge]:
		m.set_shader_parameter("strip", load(ACTOR + "_neck.png"))
	var hall: Rect2 = sim.map.hall
	var pm := PlaneMesh.new()
	pm.size = Vector2(HYDRA.POOL.x * 2.0, HYDRA.POOL.y * 2.0) / U.UNITS_PER_M
	pm.material = pool_mat
	pool.mesh = pm
	var fm := PlaneMesh.new()
	fm.size = hall.size / U.UNITS_PER_M
	fm.material = flood_mat
	flood.mesh = fm
	necks.mesh = ArrayMesh.new()
	for n in [pool, flood, necks]:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 80, 400))
	for n in [pool, flood, robes[0], necks, robes[1], heads, glows]:
		add_child(n)
	var strip := _strip_mesh()
	for i in 28:
		var n := MeshInstance3D.new()
		n.mesh = strip
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.visible = false
		add_child(n)
		strokes.append(n)

## One layer of the robe: a quad of its own, placed by the shader (chor_robe.gdshaderinc).
func _robe(layer: String) -> MeshInstance3D:
	var R: Dictionary = look["robe"]
	var mat := ShaderMaterial.new()
	mat.shader = ROBE
	var edge := ShaderMaterial.new()
	edge.shader = ROBE_EDGE
	edge.render_priority = -2
	mat.next_pass = edge
	for m in [mat, edge]:
		m.set_shader_parameter("robe", load("%s_%s.png" % [ACTOR, layer]))
		m.set_shader_parameter("size", Vector2(R["size"][0], R["size"][1]))
		m.set_shader_parameter("origin", Vector2(R["origin"][0], R["origin"][1]))
		m.set_shader_parameter("collars", float(R["collars"]))
		m.set_shader_parameter("pull", -0.2 if layer == "robe" else 0.25)
	var q := QuadMesh.new()
	q.material = mat
	var n := MeshInstance3D.new()
	n.mesh = q
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3(-20, -8, -20), Vector3(40, 30, 40))
	n.layers = 2
	return n

func _tell_robe(key: String, v) -> void:
	for n in robes:
		var m := ((n as MeshInstance3D).mesh as QuadMesh).material as ShaderMaterial
		m.set_shader_parameter(key, v)
		(m.next_pass as ShaderMaterial).set_shader_parameter(key, v)

## The strip of the shared stroke (as Fx builds it for lightning): 16 pieces along x 0..1, z 0..1 across.
static func _strip_mesh() -> ArrayMesh:
	var strip := ArrayMesh.new()
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	for i in 17:
		var u := i / 16.0
		verts.append_array([Vector3(u, 0, 0), Vector3(u, 0, 1)])
		uvs.append_array([Vector2(u, 0), Vector2(u, 1)])
	for i in 16:
		idx.append_array([i * 2, i * 2 + 1, i * 2 + 2, i * 2 + 2, i * 2 + 1, i * 2 + 3])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = idx
	strip.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mat := ShaderMaterial.new()
	mat.shader = STROKE
	strip.surface_set_material(0, mat)
	strip.custom_aabb = AABB(Vector3(-30, -4, -30), Vector3(60, 12, 60))
	return strip

## One stroke between two points of the picture (x, y on the ground, z over the floor): width and jag in world units,
## col.a its strength, rate how often a jagged one is thrown anew.
func _stroke(a: Vector3, z: Vector3, width: float, jag: float, col: Color, seed: float, fl: float, rate: float = 20.0, hot: float = 1.0) -> void:
	if _stroke_n >= strokes.size():
		return
	var n: MeshInstance3D = strokes[_stroke_n]
	_stroke_n += 1
	var pa := _at(a.x, a.y, a.z, fl)
	var pz := _at(z.x, z.y, z.z, fl)
	n.position = (pa + pz) * 0.5
	n.set_instance_shader_parameter("from_p", pa)
	n.set_instance_shader_parameter("to_p", pz)
	n.set_instance_shader_parameter("shape", Vector4(width / U.UNITS_PER_M, jag / U.UNITS_PER_M, seed, rate))
	n.set_instance_shader_parameter("tint", col)
	n.set_instance_shader_parameter("hot", hot)
	n.visible = true

func _param(f: FigureBatch, key: String, v) -> void:
	((f.multimesh.mesh as QuadMesh).material as ShaderMaterial).set_shader_parameter(key, v)

static func _col(a: Array) -> Color:
	return Color(a[0], a[1], a[2])

func begin() -> void:
	_seen = false
	_stroke_n = 0
	heads.begin()
	glows.begin()

func end() -> void:
	heads.end()
	glows.end()
	if not _seen:
		for n in [pool, flood, necks, robes[0], robes[1]]:
			n.visible = false
	for i in range(_stroke_n, strokes.size()):
		strokes[i].visible = false

# ---------------------------------------------------------------- the figure

func draw(b: Dictionary) -> void:
	var H: Dictionary = b["hyd"]
	var A: Dictionary = H["arena"]
	var dying: bool = b["dying"]
	_seen = true
	var fl := sim.map.hall_h
	var hi := sim.horde.index_of(b["hid"])
	var flash := sim.horde.flash[hi] * sim.horde.flash[hi] * 0.1 if hi >= 0 else 0.0     # as for every boss: struck all the time it would stay white
	var water := fl + maxf(1.0, 14.0 * float(A["rise"]) + float(A["surge"]))
	# its pool shows while the flood is down, the flood rises round the arena
	pool.visible = float(A["rise"]) < 0.98
	pool.position = U.to3(H["bx"], H["by"], fl + 1.0)
	pool_mat.set_shader_parameter("pool_c", Vector2(pool.position.x, pool.position.z))
	pool_mat.set_shader_parameter("pool_r", HYDRA.POOL / U.UNITS_PER_M)
	var ar := Vector4((float(A["cx"]) - U.WORLD_HALF) / U.UNITS_PER_M, (float(A["cy"]) - U.WORLD_HALF) / U.UNITS_PER_M, maxf(0.0, A["r"]) / U.UNITS_PER_M,
		1.0 if float(A["rise"]) > 0.02 else 0.0)
	pool_mat.set_shader_parameter("arena", ar)
	pool_mat.set_shader_parameter("strength", 1.0 - float(A["rise"]))
	pool_mat.set_shader_parameter("now", H["clock"])
	var foot := U.to3(H["bx"], float(H["by"]) + ROBE_DY)
	for m in [pool_mat, flood_mat]:
		m.set_shader_parameter("hem", Vector4(foot.x, foot.z, HEM.x / U.UNITS_PER_M, HEM.y / U.UNITS_PER_M))
		m.set_shader_parameter("hem_k", 1.0 - float(H["sunk"]))
	flood.visible = float(A["rise"]) > 0.02
	var hall: Rect2 = sim.map.hall
	flood.position = U.to3(hall.get_center().x, hall.get_center().y, water)
	flood_mat.set_shader_parameter("arena", ar)
	flood_mat.set_shader_parameter("strength", clampf(float(A["rise"]) * 3.0, 0.0, 1.0))
	flood_mat.set_shader_parameter("now", H["clock"])
	_robe_step(H, fl, water, flash)
	var all: Array = (H["necks"] as Array) + (H["rear"] as Array)
	_necks(H, all, fl, water, flash)
	for i in all.size():
		_head(b, H, all[i], i, fl, water, flash)
	_bodies(b, H, fl)

func _robe_step(H: Dictionary, fl: float, water: float, flash: float) -> void:
	var cam := get_viewport().get_camera_3d()
	var foot := U.to3(H["bx"], float(H["by"]) + ROBE_DY, fl)
	var line := 0.0
	var px := 1.23
	if cam != null:
		var k := 1080.0 / get_viewport().get_visible_rect().size.y
		var at := cam.unproject_position(foot).y
		line = (at - cam.unproject_position(U.to3(H["bx"], float(H["by"]) + ROBE_DY + HEM.y * 0.5, water)).y) * k
		px = (at - cam.unproject_position(foot + Vector3(0.0, 1.0, 0.0)).y) * k / U.UNITS_PER_M
	for n in robes:
		(n as Node3D).position = foot
		(n as Node3D).visible = float(H["sunk"]) < 0.99
	_tell_robe("water", line)
	_tell_robe("drop", SINK * px * float(H["sunk"]))
	_tell_robe("breath", BREATH * _breath(H))
	_tell_robe("now", H["clock"])
	_tell_robe("flash", flash)

static func _breath(H: Dictionary) -> float:
	return sin(float(H["clock"]) * 1.25)

## The picture of a head: its view (five from three painted ones, the others mirrored), its mouth and [cell, mirrored].
## Awake heads that do nothing sing in phrases, one after the other; a blow or a breath makes them scream.
func _picture(H: Dictionary, k: Dictionary, i: int) -> Array:
	var a := U.adiff(float(k["fr"]) * 360.0 / HYDRA.STEPS, 270.0)          # 0 looks out of the picture, + to the right
	var v := "vorn" if absf(a) < 24.0 else ("halb" if absf(a) < 64.0 else "seite")
	var m := "zu"
	var t: float = H["clock"]
	if float(k["doze"]) > 0.5:
		v = "vorn"
		m = "schlaf"
	elif k["open"]:
		m = "schreit"
	elif (k.get("act", {}) as Dictionary).is_empty() and sin(t * 1.15 + i * 2.1) + 0.5 * sin(t * 2.7 + i) > 0.15:
		m = "singt"
	var A: Dictionary = heads.anims
	for key in ["%s_%s_%s" % [WHO[i], v, m], "%s_halb_%s" % [WHO[i], m], "%s_%s_zu" % [WHO[i], v], "%s_halb_zu" % WHO[i], "%s_vorn_zu" % WHO[i]]:
		if A.has(key) and (v != "vorn" or not key.contains("_halb_")):
			return [int(A[key][0]), a > 0.0 and v != "vorn"]
	return [0, false]

func _head(b: Dictionary, H: Dictionary, k: Dictionary, i: int, fl: float, water: float, flash: float) -> void:
	var A: Dictionary = H["arena"]
	var cam := get_viewport().get_camera_3d()
	var rear := i >= HYDRA.ROOTS.size()
	var hp := U.to3(k["hx"], k["hy"], fl + float(k["hh"]))
	var cut := NO_CUT
	var over_dry: bool = float(k["hy"]) >= float(A["cy"]) and (float(A["rise"]) <= 0.02 or U.pdist(A["cx"], A["cy"], k["hx"], k["hy"]) <= float(A["r"]))
	var size := HYDRA.REAR_SIZE if rear else 1.0 + 0.3 * smoothstep(130.0, 330.0, float(k["hy"]) - float(H["by"])) * smoothstep(240.0, 90.0, float(k["hh"]))
	var px_art := 2.0 * get_viewport().get_visible_rect().size.y / 1080.0 * size
	if over_dry:
		if float(k["hh"]) < 8.0:
			return
	elif cam != null and not rear:
		cut = (cam.unproject_position(U.to3(k["hx"], k["hy"], water)).y - cam.unproject_position(hp).y) / px_art
	elif cam != null:                              # behind the robe the water line is that of its hem
		cut = (cam.unproject_position(U.to3(k["hx"], float(H["by"]) + ROBE_DY, water)).y - cam.unproject_position(hp).y) / px_art
	if float(heads.meta["origin"][1]) + cut / float(look["art"]) <= 0.0:
		return
	if rear and cam != null:
		var eye := cam.global_position
		var F := -cam.global_transform.basis.z
		var d := (hp - eye).dot(F)
		var at := (U.to3(H["bx"], float(H["by"]) + ROBE_DY, fl) - eye).dot(F) + REAR_BACK * 0.5 + HEAD_PULL      # before its own neck
		hp = eye + (hp - eye) * maxf(1.0, at / d)
	var P := _picture(H, k, i)
	var tilt := _tilt(k)
	var shade := 0.74 if rear else 1.0 - 0.16 * float(k["doze"])
	heads.add(hp, P[0], P[1], flash, cut, Color(shade, shade, shade, tilt), 0.0, false, size)
	if float(k["doze"]) > 0.5 or b["dying"] and float(H["sunk"]) > 0.7:
		return
	var hot: bool = k["open"]
	var g := Color(1.0, 0.86, 0.6) * 0.4          # the two behind only watch: dimmer than any head that fights
	if not rear:
		var R := bv.ramp(int(k["el"]))
		g = EYES.get(int(k["el"]), R[2]) * (1.7 if hot else 1.0)
	elif hot:
		g *= 4.5
	glows.add(hp, P[0], P[1], 1.0, cut, Color(g.r, g.g, g.b, tilt), 0.0, false, size)

## A head leans the way its neck carries it.
func _tilt(k: Dictionary) -> float:
	var lean: Vector2 = k.get("lean", Vector2(0.0, 1.0))
	return clampf(lean.x * clampf(lean.y * 4.0, -1.0, 1.0) * 0.38, -0.3, 0.3) * (1.0 - 0.6 * float(k["doze"]))

## The necks as one mesh (HYDRA.curve): a strip that faces the camera, its width in pixels like every painted figure. Its
## foot lies behind the front of its collar (robes[1]); a tight bend narrows its inner side.
func _necks(H: Dictionary, all: Array, fl: float, water: float, flash: float) -> void:
	var am: ArrayMesh = necks.mesh
	am.clear_surfaces()
	var cam := get_viewport().get_camera_3d()
	necks.visible = cam != null
	if cam == null:
		return
	var V := PackedVector3Array()
	var T := PackedVector2Array()
	var T2 := PackedVector2Array()
	var I := PackedInt32Array()
	var eye := cam.global_position
	var X := cam.global_transform.basis.x
	var Y := cam.global_transform.basis.y
	var F := -cam.global_transform.basis.z
	var foot := U.to3(H["bx"], float(H["by"]) + ROBE_DY, fl)
	var foc := 540.0 / tan(deg_to_rad(cam.fov) * 0.5)      # pixels at 1080 lines per share of the depth
	var tall: float = look["neck"][1]
	var wide: float = look["neck"][0]
	for i in all.size():
		var k: Dictionary = all[i]
		var rear := i >= HYDRA.ROOTS.size()
		var size := HYDRA.REAR_SIZE if rear else 1.0
		var Q := HYDRA.curve(k)
		Q[0] = (Q[0] as Vector3) + Vector3(0.0, 0.0, BREATH * _breath(H) * float(k["rz"]) - ROOT_IN)
		# it ends on the axis of its head, which leans the way the neck comes in; seen from the side the skull lies before it
		var e2 := U.to3(Q[2].x, Q[2].y, fl + Q[2].z) - eye
		var e3 := U.to3(Q[3].x, Q[3].y, fl + Q[3].z) - eye
		k["lean"] = (Vector2(e3.dot(X), e3.dot(Y)) / e3.dot(F) - Vector2(e2.dot(X), e2.dot(Y)) / e2.dot(F)).normalized()
		var face := sin(deg_to_rad(U.adiff(float(k["fr"]) * 360.0 / HYDRA.STEPS, 270.0)))
		var axis := Vector3((sin(_tilt(k)) * HYDRA.NECK_IN * HYDRA.SCREEN.z / HYDRA.SCREEN.x + face * 5.0 * (1.0 - float(k["doze"]))) * size, 0.0, 0.0)
		Q[2] = (Q[2] as Vector3) + axis
		Q[3] = (Q[3] as Vector3) + axis
		var P: Array = []
		var S := PackedVector2Array()
		var D := PackedFloat32Array()
		for n in SEGS + 1:
			var q := HYDRA.bez(Q, n / float(SEGS))
			var p := U.to3(q.x, q.y, fl + q.z)
			P.append([p, q.z])
			var d := (p - eye).dot(F)
			D.append(d)
			S.append(Vector2((p - eye).dot(X), (p - eye).dot(Y)) / d * foc)
		var len := PackedFloat32Array([0.0])
		for n in SEGS:
			len.append(len[n] + S[n].distance_to(S[n + 1]))
		var all_len := len[SEGS]
		var hang := smoothstep(0.6, 0.95, -(k["lean"] as Vector2).y)      # comes in from above
		var short := (26.0 * hang + 18.0 * smoothstep(0.3, 0.8, (k["lean"] as Vector2).y)) * size      # what its head does not hide
		var behind := (U.to3(k["hx"], k["hy"], fl + float(k["hh"])) - eye).dot(F) - HEAD_PULL + 0.1
		var low := smoothstep(0.0, 0.5, float(k["doze"])) if i > 2 else 0.0      # the outer two sleep behind every neck that is awake
		var base := V.size()
		for n in SEGS + 1:
			var a := S[maxi(0, n - 1)]
			var c := S[mini(SEGS, n + 1)]
			var t := (c - a).normalized()
			var side := Vector2(t.y, -t.x)
			var share := n / float(SEGS)
			var hw := lerpf(NECK_W[0], NECK_W[1], pow(share, 0.7)) * size
			var wl := hw
			var wr := hw
			if n > 0 and n < SEGS:
				var turn := (S[n] - S[n - 1]).angle_to(S[n + 1] - S[n])
				var r := (S[n].distance_to(S[n - 1]) + S[n].distance_to(S[n + 1])) * 0.5 / maxf(0.0001, absf(turn))
				if turn > 0.0:                         # bends to its left (up is + here): the inner side is the left one
					wl = minf(hw, maxf(4.0, r * 0.92))
				else:
					wr = minf(hw, maxf(4.0, r * 0.92))
			# inside its collar it lies between the two layers of the robe, then it comes forward to its own place
			var away := ((foot - eye).dot(F) - D[n]) * maxf(1.0 - smoothstep(55.0, 130.0, len[n]), low)
			var left := all_len - len[n]                # up to its end
			if left < short:
				continue
			var back := maxf(0.0, (foot - eye).dot(F) + REAR_BACK - D[n] if rear else away)
			# all of it that its head covers lies behind that head
			back = maxf(back, (behind - D[n]) * smoothstep(1.0, 0.65, left / (70.0 + 110.0 * hang) / size))
			var shade := lerpf(0.5, 1.0, smoothstep(0.0, 60.0, len[n])) * (0.72 if rear else 1.0 - 0.16 * float(k["doze"]))
			var v := (all_len - len[n]) / (tall * 2.0 * NECK_W[0] / wide) + i * 0.37
			for q in 2:
				var o := side * (wr if q == 1 else -wl)
				var p: Vector3 = (P[n][0] as Vector3) + (X * o.x + Y * o.y) * (D[n] / foc)
				V.append(eye + (p - eye) * (1.0 + back / D[n]))
				T.append(Vector2(float(q), v))
				# its lower edge meets the water first: one lying flat goes in along its length, not with a straight cut
				T2.append(Vector2(float(P[n][1]) / U.UNITS_PER_M + Y.y * o.y * (D[n] / foc), shade))
			if n > 0:
				var o := base + n * 2 - 2
				I.append_array([o, o + 1, o + 2, o + 1, o + 3, o + 2])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_TEX_UV] = T
	arr[Mesh.ARRAY_TEX_UV2] = T2
	arr[Mesh.ARRAY_INDEX] = I
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	am.surface_set_material(0, neck_mat)
	for m in [neck_mat, neck_edge]:
		m.set_shader_parameter("water_h", (water - fl) / U.UNITS_PER_M)
		m.set_shader_parameter("flash", flash)

# ---------------------------------------------------------------- the bodies of the attacks (hydra_fx_bodies)

func _hash(a: float, s: float) -> float:
	var v := sin(a * 12.9898 + s * 78.233) * 43758.5453
	return (v - floorf(v)) * 2.0 - 1.0

## A point of the picture: x, y on the ground, h world units over the floor of the hall.
func _at(x: float, y: float, h: float, fl: float) -> Vector3:
	return U.to3(x, y, fl + h)

## A ball of matter centred at height h: an upright puff of the shared dust (water, foam, mist).
func _ball(L, x: float, y: float, h: float, r: float, col: Color, fl: float, tall: float = 1.0, lick: float = 0.0, seed: float = 0.0) -> void:
	L.up(_at(x, y, h - r * tall, fl), r * 2.0 / U.UNITS_PER_M, r * 2.0 * tall / U.UNITS_PER_M, col, 0.0, seed, lick)

## A soft light (energy), size in world units.
func _light(x: float, y: float, h: float, size: float, col: Color, fl: float) -> void:
	bv.orbs.up(_at(x, y, h - size * 0.5, fl), size / U.UNITS_PER_M, size / U.UNITS_PER_M, col)

func _bodies(b: Dictionary, H: Dictionary, fl: float) -> void:
	var t: float = H["clock"]
	var W = bv.water
	for B in H["fx"]:
		var seed := float(int(float(B.get("x", 0.0)) * 7.0 + float(B.get("y", 0.0)) * 13.0 + float(B["t0"]) * 61.0) % 997)
		match String(B["k"]):
			"splash":                                  # drops thrown up, falling back
				var a: float = t - float(B["ti"])
				if a < 0.0:
					continue
				var el: int = int(B["el"])
				for j in int(B["n"]):
					var ang := (_hash(j, seed) * 0.5 + 0.5) * 360.0
					var sp: float = float(B["v"]) * (0.45 + 0.55 * absf(_hash(j, seed + 3.0)))
					var up: float = float(B["v"]) * (0.9 + 0.8 * absf(_hash(j, seed + 5.0)))
					var hz := up * a - 450.0 * a * a
					var rr: float = float(B["r"]) * (0.45 + 0.55 * absf(_hash(j, seed + 9.0))) * (1.0 - a / 1.1)
					if hz < 0.0 or rr < 0.6:
						continue
					var x: float = float(B["x"]) + U.ldx(sp, ang) * a
					var y: float = float(B["y"]) + U.ldy(sp, ang) * a * 0.8
					if el >= 0:
						var R := bv.ramp(el)
						_light(x, y, hz, rr * 2.4, Color((R[0] as Color) * 1.6, 0.9), fl)
					else:
						_ball(W, x, y, hz, rr, Color(SPRAY, 0.85), fl)
			"thread":                                  # the pale aim of a head: a thin breath from the mouth
				if t < float(B["t0"]) or t > float(B["te"]):
					continue
				var k: Dictionary = H["necks"][int(B["neck"])]
				if not k["alive"]:
					continue
				var pr := clampf((t - float(B["t0"])) / maxf(0.1, float(B["ti"]) - float(B["t0"])), 0.0, 1.0)
				var R := bv.ramp(int(B["el"]))
				_stroke(Vector3(k["mx"], k["my"], k["mh"]), Vector3(B["x"], B["y"], B["h"]), 2.8 + 2.4 * pr, 0.0, Color((R[1] as Color) * 0.8, 0.12 + 0.26 * pr), seed, fl)
			"orb":                                     # energy gathers in an open mouth
				if t < float(B["t0"]):
					continue
				var k: Dictionary = H["necks"][int(B["neck"])]
				if not k["alive"]:
					continue
				var pr := clampf((t - float(B["t0"])) / maxf(0.1, float(B["ti"]) - float(B["t0"])), 0.0, 1.0)
				var out := clampf((float(B["te"]) - t) / 0.15, 0.0, 1.0)
				var rr := (5.0 + 11.0 * pr) * (1.0 + 0.12 * sin(t * 40.0 + seed)) * out
				var R := bv.ramp(int(B["el"]))
				_light(k["mx"], k["my"], k["mh"], rr * 2.0, Color((R[1] as Color) * 1.25, 0.75 * out), fl)
				_light(k["mx"], k["my"], k["mh"], rr * 0.8, Color((R[0] as Color) * 1.4, 0.85 * out), fl)
			"shards":                                  # stone chips of the bite, thrown and tumbling
				var a: float = t - float(B["ti"])
				if a < 0.0:
					continue
				for j in 10:
					var ang: float = float(B["dir"]) + 180.0 + _hash(j, seed) * 110.0
					var sp := 90.0 + 140.0 * absf(_hash(j, seed + 2.0))
					var up := 140.0 + 160.0 * absf(_hash(j, seed + 4.0))
					var hz := up * a - 520.0 * a * a
					if hz < 0.0:
						continue
					var rr := 3.0 + 3.0 * absf(_hash(j, seed + 6.0))
					bv.crystals.up(_at(float(B["x"]) + U.ldx(sp * a, ang), float(B["y"]) + U.ldy(sp * a, ang) * 0.8, hz, fl), rr * 1.4 / U.UNITS_PER_M,
						rr * 2.2 / U.UNITS_PER_M, STONE, a * 9.0 + j, 0.0, 0.0)
