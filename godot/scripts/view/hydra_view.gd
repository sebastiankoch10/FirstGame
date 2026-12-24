class_name HydraView
extends Node3D
## The Chor in the picture (K81 package 3 part 4; painted new 24.12.2026 after the user's choice A with seven faces of
## their own, tests/tools/bildki/chor.py): its pool and the flood round the arena, the robe of seven priests up to its
## chest in the water, a strip of painted skin bent along each neck, the heads painted in views and mouths, cut at the
## waterline, their eyes in the colour of their element, and every attack as a body in the world (Boss-Design B2/B3:
## nothing lies on the floor as a mark; its warning is a pale, small body, its hit the strong one). The bodies of the
## attacks are made of the shared matter of BossView.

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
## The camera looks this far south of the boss point while it lives; when she is far south it follows her a little.
const CAM_DY := 62.0
const CAM_DY_FAR := 140.0
const WATER_COL := Color(0.173, 0.345, 0.408)
const FOAM := Color(0.73, 0.855, 0.886)
const SPRAY := Color(0.667, 0.816, 0.847)
const BUBBLE := Color(0.627, 0.804, 0.839)
const PALE := Color(0.588, 0.769, 0.808)
const WET := Color(0.42, 0.7, 0.8)          # the shimmer of water welling up through the floor (additive)
const STRIKE_EDGE := 0.4                     # how long the edge of a burst glows after it strikes
const ICE := Color(0.588, 0.808, 0.91)
const STONE := Color(0.44, 0.41, 0.38)
const DARK := Color(0.133, 0.078, 0.204)
const MIST := Color(0.275, 0.188, 0.408)
const NO_CUT := 9999.0

var bv: BossView
var sim: Sim
var heads: FigureBatch
var glows: FigureBatch
var robes: Array = []             # the whole robe behind the necks, and before them the same without the mouths of its collars
var necks := MeshInstance3D.new()
var wall := MeshInstance3D.new()
var pool := MeshInstance3D.new()
var flood := MeshInstance3D.new()
var neck_mat := ShaderMaterial.new()
var neck_edge := ShaderMaterial.new()
var pool_mat := ShaderMaterial.new()
var flood_mat := ShaderMaterial.new()
var wall_mat := ShaderMaterial.new()
var look := {}
var cam_k := 0.0
var cam_at := Vector2.ZERO
var _seen := false
var _wall_seen := false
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
	for m in [pool_mat, flood_mat, wall_mat]:
		m.shader = WATER
		m.set_shader_parameter("noise_tex", noise)
	pool_mat.set_shader_parameter("mode", 0)
	flood_mat.set_shader_parameter("mode", 1)
	wall_mat.set_shader_parameter("mode", 2)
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
	wall.mesh = ArrayMesh.new()
	for n in [pool, flood, necks, wall]:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 80, 400))
	for n in [pool, flood, robes[0], necks, robes[1], heads, glows, wall]:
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
	_wall_seen = false
	heads.begin()
	glows.begin()

func end() -> void:
	heads.end()
	glows.end()
	if not _seen:
		for n in [pool, flood, necks, robes[0], robes[1]]:
			n.visible = false
	wall.visible = _wall_seen
	for i in range(_stroke_n, strokes.size()):
		strokes[i].visible = false

## The camera eases to the point south of its pool while it lives, so body, necks and the half circle stay in one
## picture; after its death it eases back to the heroine (hydra_focus).
func focus(p: Vector3, dt: float) -> Vector3:
	cam_k = clampf(cam_k + (dt if _seen else -dt) / 1.2, 0.0, 1.0)
	if cam_k <= 0.0:
		return p
	var e := cam_k * cam_k * (3.0 - 2.0 * cam_k)
	return p.lerp(U.to3(cam_at.x, cam_at.y, sim.map.hall_h), e)

# ---------------------------------------------------------------- the figure

func draw(b: Dictionary) -> void:
	var H: Dictionary = b["hyd"]
	var A: Dictionary = H["arena"]
	var dying: bool = b["dying"]
	_seen = true
	if cam_k <= 0.0 and not sim.bosses.test.is_empty():
		cam_k = 1.0                                # the test mode looks at the pool at once
	if not dying:
		cam_at = Vector2(H["bx"], float(H["by"]) + lerpf(CAM_DY, CAM_DY_FAR, smoothstep(230.0, 360.0, sim.hero.y - float(H["by"]))))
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

## The floor under a burst (shared glow of the ground, boss_bed, as with the dragon): while it warns a wet shimmer that
## swells over its whole area, while it strikes the bright rim of its edge, so where it ends reads without a mark laid
## before it (Boss-Design B2/B3). k: share of the warning, or what is left of the edge.
func _wet(B: Dictionary, k: float, strike: bool, fl: float) -> void:
	var el: int = int(B["el"])
	var c: Color = WET if el < 0 else (bv.ramp(el)[1] as Color)
	var p := U.to3(B["x"], B["y"], fl + 1.0)
	var rx: float = float(B["rx"]) + 4.0
	var ry: float = float(B["ry"]) + 4.0
	if strike:
		# a head's own burst stands on it already: its edge in the deeper colour of its element, dimmer
		var e: Color = Color(c, 0.8 * k) if el < 0 else Color(bv.ramp(el)[2] as Color, 0.3 * k)
		bv.bed.flat(p, rx * 2.24 / U.UNITS_PER_M, ry * 2.24 / U.UNITS_PER_M, 0.0, e, 2.0 if B["sq"] else 1.0)
	else:
		if el >= 0:
			return                               # a head's aim, the light in its mouth and its lights on the rim warn already
		bv.bed.flat(p, rx * 2.3 / U.UNITS_PER_M, ry * 2.3 / U.UNITS_PER_M, 0.0, Color(c, 0.12 + 0.3 * k))

## A soft light (energy), size in world units.
func _light(x: float, y: float, h: float, size: float, col: Color, fl: float) -> void:
	bv.orbs.up(_at(x, y, h - size * 0.5, fl), size / U.UNITS_PER_M, size / U.UNITS_PER_M, col)

func _bodies(b: Dictionary, H: Dictionary, fl: float) -> void:
	var t: float = H["clock"]
	var A: Dictionary = H["arena"]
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
			"bubbles":                                 # the warning of a burst: bubbles rise out of the floor, more and more
				var a: float = t - float(B["t0"])
				if a < 0.0:
					continue
				if t > float(B["ti"]):
					var s := (t - float(B["ti"])) / STRIKE_EDGE
					if s < 1.0:
						_wet(B, 1.0 - s, true, fl)
					continue
				var pr := clampf(a / maxf(0.1, float(B["ti"]) - float(B["t0"])), 0.0, 1.0)
				_wet(B, pr, false, fl)
				var m := int(roundf(float(B["n"]) * (0.3 + 0.7 * pr)))
				var rk: int = int(B["rim"])
				var el: int = int(B["el"])
				for j in m:
					var per := 0.45 + 0.3 * absf(_hash(j, seed))
					var ph := (a + absf(_hash(j, seed + 1.0)) * per) / per
					var f := ph - floorf(ph)
					var sd := seed + j * 7.0 + floorf(ph) * 131.0
					var bx: float
					var by: float
					if rk > 0 and j % rk == 0:               # every rim-th rises on the edge: its border reads without a mark
						if B["sq"]:
							var e := _hash(sd, 5.0)
							var s2 := -1.0 if absf(_hash(sd, 6.0)) < 0.5 else 1.0
							if absf(_hash(sd, 7.0)) < 0.5:
								bx = float(B["x"]) + e * float(B["rx"])
								by = float(B["y"]) + s2 * float(B["ry"])
							else:
								bx = float(B["x"]) + s2 * float(B["rx"])
								by = float(B["y"]) + e * float(B["ry"])
						else:
							var ang := (_hash(sd, 5.0) * 0.5 + 0.5) * 360.0
							var r0 := 0.9 + 0.1 * absf(_hash(sd, 6.0))
							bx = float(B["x"]) + U.ldx(float(B["rx"]) * r0, ang)
							by = float(B["y"]) + U.ldy(float(B["ry"]) * r0, ang)
					else:
						bx = float(B["x"]) + _hash(sd, 3.0) * float(B["rx"])
						by = float(B["y"]) + _hash(sd, 4.0) * float(B["ry"])
						if not B["sq"] and pow((bx - float(B["x"])) / float(B["rx"]), 2.0) + pow((by - float(B["y"])) / float(B["ry"]), 2.0) > 1.0:
							continue
					var rr := lerpf(1.5, 4.5 + 2.0 * pr, f) * float(B["sz"]) * (1.35 if el < 0 and rk > 0 and j % rk == 0 else 1.0)
					if el >= 0:
						var R := bv.ramp(el)
						_light(bx, by, f * 26.0, rr * 1.2, Color((R[1] as Color) * 1.2, 0.6 * (1.0 - f)), fl)
					else:
						_ball(W, bx, by, f * 22.0, rr, Color(BUBBLE, 0.8 * (1.0 - f * f)), fl)
			"column":                                  # a geyser or the burst of a cell: jets shoot up, boil, collapse
				var a: float = t - float(B["ti"])
				if a < 0.0:
					continue
				var J: Array = B["jets"]
				for j in J.size():
					var P: Array = J[j]
					var aj: float = a - float(P[4])
					if aj < 0.0:
						continue
					var rise := 1.0 - pow(1.0 - clampf(aj / 0.12, 0.0, 1.0), 3.0)
					var fall := clampf((aj - float(B["hold"])) / 0.45, 0.0, 1.0)
					var h: float = float(P[3]) * rise * (1.0 - fall * fall)
					if h < 3.0:
						continue
					var jr: float = P[2]
					var w := 1.0 + 0.3 * fall
					var jx: float = float(B["x"]) + float(P[0])
					var jy: float = float(B["y"]) + float(P[1])
					var big := jr >= 30.0
					W.up(_at(jx, jy, 0.0, fl), jr * 2.0 * w / U.UNITS_PER_M, h / U.UNITS_PER_M, Color(WATER_COL.lightened(0.2), 0.8 - fall * 0.45), 0.0, seed + j * 13.0, 0.3)
					for sec in 2:                            # two more bodies of water overlap up its height: one closed stream
						W.up(_at(jx, jy, h * (0.3 + 0.3 * sec), fl), jr * (1.5 - 0.3 * sec) * w / U.UNITS_PER_M, h * 0.45 / U.UNITS_PER_M, Color(WATER_COL.lightened(0.3), 0.75 - fall * 0.45), 0.0, seed + 31.0 + sec, 0.3)
					if j == 0:
						W.up(_at(jx, jy, 0.0, fl), jr * 0.9 / U.UNITS_PER_M, h * 1.06 / U.UNITS_PER_M, Color(PALE, 0.45 * (1.0 - fall)), 0.0, seed + 5.0, 0.3)
					for q in (9 if big else 4):              # foam racing up along it and opening at the top
						var hs := absf(_hash(q, j + seed))
						var ph := fposmod(aj * 2.3 + hs, 1.0)
						var ang := q * 137.5 + 360.0 * hs
						var rd := jr * (0.15 + 0.6 * ph) * (0.5 + 0.5 * absf(_hash(q + 3, j)))
						var rr := jr * (0.3 + 0.28 * ph)
						_ball(W, jx + U.ldx(rd, ang), jy + U.ldy(rd, ang) * 0.8, h * (0.06 + 0.96 * ph), rr, Color(FOAM, 0.6 * (1.0 - ph * ph) * (1.0 - fall)), fl, 1.7 - 0.7 * ph)
					if h > 20.0:                             # spray breaking off the top
						for q in (6 if big else 3):
							var ph := fposmod(aj * 1.7 + absf(_hash(q, j + seed)), 1.0)
							var ang := q * (60.0 if big else 120.0) + _hash(j, q) * 40.0
							var rd := jr * (0.8 + ph)
							var dz := h * (1.0 + 0.1 * absf(_hash(q, j))) - ph * ph * h * 0.4
							var rr := (2.2 + 2.0 * absf(_hash(q + 7, j))) * (1.0 - ph * 0.6)
							_ball(W, jx + U.ldx(rd, ang), jy + U.ldy(rd, ang) * 0.8, dz, rr, Color(SPRAY, 0.75 * (1.0 - fall)), fl)
			"wall":                                    # the ring wave: a low swell at the edge, then it rolls in and breaks
				if t < float(B["t0"]):
					continue
				var r: float
				var h: float
				var al := 1.0
				if t < float(B["ti"]):
					var pr := (t - float(B["t0"])) / maxf(0.1, float(B["ti"]) - float(B["t0"]))
					r = B["r0"]
					h = 6.0 + 18.0 * pr
					al = 0.75
				elif t < float(B["ti"]) + float(B["dur"]):
					r = lerpf(B["r0"], B["r1"], (t - float(B["ti"])) / float(B["dur"]))
					h = 46.0
				else:
					var p := clampf((t - float(B["ti"]) - float(B["dur"])) / 0.35, 0.0, 1.0)
					if p >= 1.0:
						continue
					r = float(B["r1"]) - 12.0 * p
					h = 46.0 * (1.0 - p)
					al = 1.0 - p * 0.5
				_wall(A, r, h, fl, al)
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
			"beam":                                    # the breath: a core and a sheath from the mouth across the arena
				var a: float = t - float(B["ti"])
				if a < 0.0 or t > float(B["te"]):
					continue
				var k: Dictionary = H["necks"][int(B["neck"])]
				if not k["alive"]:
					continue
				var kin := clampf(a / 0.06, 0.0, 1.0) * clampf((float(B["te"]) - t) / 0.15, 0.0, 1.0)
				var R := bv.ramp(int(B["el"]))
				var m0 := Vector3(k["mx"], k["my"], k["mh"])
				var m1 := Vector3(B["x1"], B["y1"], 24.0)
				# the sheath as wide as the line it strikes (70), dim, so she stays readable inside it; a thin core
				_stroke(m0, m1, 58.0 * kin, 1.5, Color((R[1] as Color) * 1.3, 0.9 * kin), seed, fl, 14.0, 0.0)
				_stroke(m0, m1, 9.0 * kin, 0.0, Color((R[0] as Color) * 1.1, 0.6 * kin), seed + 11.0, fl)
			"burst":                                   # a head strikes the floor: its element bursts there
				var a: float = t - float(B["ti"])
				if a < 0.0:
					continue
				match String(B["elk"]):
					"ice":
						_spikes(B, a, seed, fl)
					"lightning":
						_bolt(B, a, seed, fl)
					_:
						_dark(B, a, seed, fl)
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
			"mist":                                    # the dark breath fills a quarter of the arena: thin first, then thick
				if t < float(B["t0"]):
					continue
				var warm := t < float(B["ti"])
				var out := clampf((float(B["te"]) - t) / 0.4, 0.0, 1.0)
				var pr := clampf((t - float(B["t0"])) / maxf(0.1, float(B["ti"]) - float(B["t0"])), 0.0, 1.0) if warm else 1.0
				var S: float = float(A["r"]) + 40.0
				var layers := 3 if warm else 5
				for j in layers:
					var z := 4.0 + j * (6.0 if warm else 13.0)
					var al := (0.32 + 0.16 * pr if warm else 0.55) * out * 0.55
					for ring in 4:
						var rd := S * (0.22 + 0.24 * ring)
						var n := 2 + ring
						for q in n:
							var ang: float = float(B["ang"]) - 18.0 + 36.0 * (q + 0.5 + 0.3 * _hash(q + j, ring + seed)) / n
							var x: float = float(A["cx"]) + U.ldx(rd, ang)
							var y: float = float(A["cy"]) + U.ldy(rd, ang)
							var size := S * (0.16 + 0.05 * ring) * (0.85 + 0.3 * absf(_hash(q, j + ring)))
							_ball(W, x, y, z + size * 0.4, size, Color(MIST, al * (0.35 + 1.3 * absf(_hash(q + 11, ring + j)))), fl, 0.55, 0.6, seed + j * 7.0 + q)      # thick and thin patches

func _spikes(B: Dictionary, a: float, seed: float, fl: float) -> void:
	var gr := clampf(a / 0.09, 0.0, 1.0)
	var sink := clampf((a - 0.55) / 0.3, 0.0, 1.0)
	if sink >= 1.0:
		return
	var R := bv.ramp(1)
	for j in 9:
		var ang := j * 40.0 + 20.0 * _hash(j, seed)
		var d := 0.0 if j == 0 else 26.0 + 34.0 * absf(_hash(j, seed + 1.0))
		var hh := (72.0 if j == 0 else 30.0 + 26.0 * absf(_hash(j, seed + 2.0))) * gr * (1.0 - sink * 0.92)
		var rr := (16.0 if j == 0 else 9.0 + 4.0 * absf(_hash(j, seed + 3.0))) * (1.0 - sink * 0.45)
		if hh < 1.0:
			continue
		var lean := 0.0 if j == 0 else deg_to_rad(18.0 + 14.0 * absf(_hash(j, seed + 4.0))) * (1.0 if U.ldx(1.0, ang) >= 0.0 else -1.0)
		bv.crystals.up(_at(float(B["x"]) + U.ldx(d, ang), float(B["y"]) + U.ldy(d, ang), 0.0, fl), rr * 2.0 / U.UNITS_PER_M, hh / U.UNITS_PER_M,
			Color(ICE.lerp(R[0], 0.3) * 1.2, 1.0), lean, 0.0, 0.0)
	_light(B["x"], B["y"], 6.0, 70.0 * (1.0 - sink), Color((R[1] as Color) * 1.2, 0.35 * (1.0 - a / 0.85)), fl)

func _bolt(B: Dictionary, a: float, seed: float, fl: float) -> void:
	if a > 0.42:
		return
	var k := 1.0 - a / 0.42
	var R := bv.ramp(2)
	var sd := seed + floorf(a / 0.05) * 31.0
	var x: float = B["x"]
	var y: float = B["y"]
	_stroke(Vector3(x, y, 380.0), Vector3(x, y, 0.0), 5.2, 26.0, Color((R[1] as Color) * 1.2, k), sd, fl)          # from high above
	_stroke(Vector3(x, y, 380.0), Vector3(x, y, 0.0), 16.0, 26.0, Color((R[1] as Color) * 0.8, k * 0.3), sd, fl)
	var gr := 10.0 + 22.0 * k
	_light(x, y, 3.0, gr * 2.2, Color((R[1] as Color) * 1.4, k * k * 0.5), fl)
	for j in 6:                                    # the discharge runs over the floor to the edge of the struck area
		var ang := j * 60.0 + 25.0 * _hash(j, sd)
		var rr := 74.0 + 4.0 * absf(_hash(j, sd + 7.0))
		_stroke(Vector3(x, y, 2.0), Vector3(x + U.ldx(rr, ang), y + U.ldy(rr, ang), 3.0), 3.2, 12.0, Color((R[1] as Color) * 1.1, k * 0.8), sd + j * 5.0, fl)

func _dark(B: Dictionary, a: float, seed: float, fl: float) -> void:
	var e := clampf(a / 0.16, 0.0, 1.0)
	var fall := clampf((a - 0.45) / 0.4, 0.0, 1.0)
	if fall >= 1.0:
		return
	var r := lerpf(14.0, 78.0, 1.0 - pow(1.0 - e, 3.0)) * (1.0 - fall * 0.8)
	var R := bv.ramp(6)
	if r > 2.0:                                    # a low, boiling swell of black matter
		bv.water.up(_at(B["x"], B["y"], -r * 0.15, fl), r * 2.0 / U.UNITS_PER_M, r * 0.62 * (1.0 - fall * 0.6) / U.UNITS_PER_M, Color(DARK, 0.92), 0.0, seed, 0.6)
		_light(B["x"], B["y"], 8.0, r * 1.4, Color((R[1] as Color) * 1.3, 0.3 * (1.0 - fall)), fl)
	for j in 11:                                   # thorns lash out of it and fall back
		var ang := j * 32.7 + seed + 20.0 * _hash(j, seed + 2.0)
		var out := 0.35 + 0.6 * absf(_hash(j, seed + 4.0))
		var hh := (38.0 + 64.0 * absf(_hash(j, seed))) * e * (1.0 - fall)
		var rr := (3.5 + 4.0 * absf(_hash(j, seed + 6.0))) * (1.0 - fall * 0.5)
		if hh < 2.0:
			continue
		var lean := (0.35 + 0.5 * out) * (1.0 if U.ldx(1.0, ang) >= 0.0 else -1.0)
		bv.crystals.up(_at(float(B["x"]) + U.ldx(r * out, ang), float(B["y"]) + U.ldy(r * out, ang), 0.0, fl), rr * 2.0 / U.UNITS_PER_M, hh / U.UNITS_PER_M,
			DARK.lerp(R[1], 0.35), lean, 0.0, 0.0)

## The ring wave as a body (hydra_fx_wall_build): half a ring south of the diameter, the steep face towards the middle.
const WALL_PROFILE := [[-28.0, 0.0], [-24.0, 0.55], [-14.0, 0.95], [-2.0, 1.0], [10.0, 0.6], [24.0, 0.2], [32.0, 0.0]]

func _wall(A: Dictionary, r: float, h: float, fl: float, al: float) -> void:
	var am: ArrayMesh = wall.mesh
	am.clear_surfaces()
	var S := 36
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var T := PackedVector2Array()
	var I := PackedInt32Array()
	var n := WALL_PROFILE.size()
	for k in n:
		var pa: Array = WALL_PROFILE[maxi(0, k - 1)]
		var pb: Array = WALL_PROFILE[mini(n - 1, k + 1)]
		var nr: float = (float(pb[1]) - float(pa[1])) * h
		var nh: float = -(float(pb[0]) - float(pa[0]))
		var l := maxf(0.001, sqrt(nr * nr + nh * nh))
		nr /= l
		nh /= l
		for j in S + 1:
			var p := PI * j / S
			var rr := maxf(0.0, r + float(WALL_PROFILE[k][0]))
			V.append(U.to3(float(A["cx"]) + cos(p) * rr, float(A["cy"]) + sin(p) * rr, fl + 1.0 + float(WALL_PROFILE[k][1]) * h))
			N.append(Vector3(-cos(p) * nr, nh, -sin(p) * nr).normalized())
			T.append(Vector2(j / float(S), WALL_PROFILE[k][1]))
	for k in n - 1:
		for j in S:
			var o := k * (S + 1) + j
			I.append_array([o, o + 1, o + S + 1, o + 1, o + S + 2, o + S + 1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = T
	arr[Mesh.ARRAY_INDEX] = I
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	am.surface_set_material(0, wall_mat)
	wall_mat.set_shader_parameter("deep", WATER_COL)
	wall_mat.set_shader_parameter("strength", al)
	wall_mat.set_shader_parameter("now", sim.time)
	_wall_seen = true
	# foam along its crest, and while it rolls spray thrown off the top
	for j in 26:
		var p := PI * (j + 0.5 + 0.4 * _hash(j, 3.0)) / 26.0
		var rr := maxf(0.0, r - 4.0)
		var fx: float = float(A["cx"]) + cos(p) * rr
		var fy: float = float(A["cy"]) + sin(p) * rr
		var sz := (9.0 + 6.0 * absf(_hash(j, 5.0))) * clampf(h / 30.0, 0.3, 1.0)
		_ball(bv.water, fx, fy, h + 1.0, sz, Color(FOAM, 0.6 * al), fl, 0.7, 0.4, j)
		if h > 40.0:
			var ph := fposmod(sim.time * 1.8 + absf(_hash(j, 9.0)), 1.0)
			_ball(bv.water, fx - cos(p) * 10.0 * ph, fy - sin(p) * 10.0 * ph, h + 6.0 + 26.0 * ph - 30.0 * ph * ph, 3.0 * (1.0 - ph * 0.5), Color(SPRAY, 0.7 * (1.0 - ph)), fl)
