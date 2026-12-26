extends RefCounted
## The Erzrivale, the knight without a face (RivalFigure, user 26.12.2026: choice A): every view has all its pieces, every
## motion begins and ends where it should, and a blow lands where he looks in all eight views.

const REST := RivalFigure.REST
const F := RivalFigure.F
var T

func run_all(t) -> void:
	T = t
	test_pieces()
	test_motions()
	test_clock()
	test_light()
	test_ways()
	test_sword()

func test_pieces() -> void:
	var m := RivalFigure.meta()
	var lack := []
	for v: String in ["down", "down_left", "left", "up_left", "up"]:
		var view: Dictionary = m["views"][v]
		for name: String in view["order"]:
			if not name in ["sword", "fist"] and not view["pieces"].has(name):
				lack.append(v + "/" + name)
		for name: String in view["pieces"]:
			if not name in view["order"]:
				lack.append(v + "/" + name + " (never drawn)")
		for name: String in ["cape", "trunk", "head", "arm_a", "fore_a", "arm_b", "fore_b", "thigh_a", "shin_a", "boot_a", "thigh_b", "shin_b", "boot_b"]:
			if not view["pieces"].has(name):
				lack.append(v + "/" + name)
		for name: String in ["sword", "fist"]:
			if not name in view["order"]:
				lack.append(v + "/" + name)
	T.check("rival: every view has all its pieces", lack.is_empty(), str(lack))
	T.check("rival: the light shines in the three views that see his face",
		["down", "down_left", "left"].all(func(v): return m["views"][v]["joints"].has("eye")) and not m["views"]["up"]["joints"].has("eye"))

func same(a: PackedFloat32Array, b: PackedFloat32Array) -> bool:
	for k in a.size():
		if absf(a[k] - b[k]) > 0.001:
			return false
	return true

func test_motions() -> void:
	var rest := RivalFigure.pose_at("idle", 0.0)
	var wrong := []
	for name: String in RivalFigure.MOVES:
		var m: Dictionary = RivalFigure.MOVES[name]
		var end := RivalFigure.pose_at(name, m["len"] + 5.0)
		if m.get("keep", false) == same(end, rest) and name != "idle":
			wrong.append(name)
		if absf(m["keys"][-1][0] - m["len"]) > 0.001 and name != "idle":
			wrong.append(name + " length")
		for i in range(1, m["keys"].size()):
			if m["keys"][i][0] <= m["keys"][i - 1][0]:
				wrong.append(name + " order")
	T.check("rival: a motion ends in the calm stand, or keeps its last pose", wrong.is_empty(), str(wrong))
	T.check("rival: he wakes out of his sleep and rises out of his kneeling",
		same(RivalFigure.pose_at("wake", 0.0), RivalFigure.pose_at("sleep", 9.0)) and same(RivalFigure.pose_at("rise", 0.0), RivalFigure.pose_at("kneel", 9.0)))

func test_clock() -> void:
	var ok := true
	for name: String in ["cleave", "sweep", "plunge", "call"]:
		var hit: float = RivalFigure.MOVES[name]["hit"]
		ok = ok and RivalFigure.second(name, 0.0, 0.0) == 0.0 and absf(RivalFigure.second(name, 0.5, 0.0) - hit * 0.5) < 0.001 \
			and absf(RivalFigure.second(name, 1.0, 0.0) - hit) < 0.001 and absf(RivalFigure.second(name, 1.0, 0.3) - hit - 0.3) < 0.001
	T.check("rival: a blow lands at the end of its warning, however long that is", ok)

func test_light() -> void:
	var dark: float = RivalFigure.pose_at("sleep", 9.0)[F.EYE]
	T.check("rival: no light while he sleeps, it flares before every blow", dark < 0.01
		and ["cleave", "sweep", "plunge", "call"].all(func(n): return RivalFigure.pose_at(n, RivalFigure.MOVES[n]["hit"])[F.EYE] > 1.5))

## The figure in a pose, without the blend out of the pose before.
func shown(f: RivalFigure, name: String, dir: float, t: float) -> void:
	f.show_pose(Vector3.ZERO, Vector2.ZERO, dir, name, t, 0.0)
	f.into = 1.0
	f.show_pose(Vector3.ZERO, Vector2.ZERO, dir, name, t, 0.0)

func test_ways() -> void:
	var f := RivalFigure.new()
	var cleave := []
	var sweep := []
	for d in 8:
		var a := deg_to_rad(d * 45.0)
		var ahead := Vector2(cos(a), sin(a) * RivalFigure.FLAT)
		shown(f, "cleave", d * 45.0, RivalFigure.MOVES["cleave"]["hit"])
		if f.tip().dot(ahead) < 40.0:
			cleave.append(d)
		var side := Vector2(cos(a - PI / 2), sin(a - PI / 2) * RivalFigure.FLAT)
		shown(f, "sweep", d * 45.0, 0.62)
		var began := (f.tip() - Vector2(0, 400)).dot(side)
		shown(f, "sweep", d * 45.0, 1.0)
		if began * (f.tip() - Vector2(0, 400)).dot(side) > 0.0:
			sweep.append(d)
	T.check("rival: the overhead blow lands before him in all eight views", cleave.is_empty(), str(cleave))
	T.check("rival: the sweep goes from one side to the other in all eight views", sweep.is_empty(), str(sweep))
	shown(f, "idle", 180.0, 0.0)
	var left := f.eye()
	shown(f, "idle", 0.0, 0.0)
	T.check("rival: to the right he is the mirrored picture of to the left", absf(f.eye().x + left.x) < 1.5 and absf(f.eye().y - left.y) < 1.5, str([left, f.eye()]))
	f.free()

func test_sword() -> void:
	var f := RivalFigure.new()
	var blade: float = RivalFigure.meta()["blade"]
	var wrong := []
	for name: String in RivalFigure.MOVES:
		for d: int in [2, 3, 4, 5, 6]:          # the five painted views, the others are their mirrored pictures
			for k in 24:
				shown(f, name, d * 45.0, RivalFigure.MOVES[name]["len"] * k / 23.0)
				if not is_finite(f.tip().x) or f.tip().length() > 1400.0 or f.tip().y < -blade:
					wrong.append([name, d, k])
	T.check("rival: the sword stays with him in every motion and view", wrong.is_empty(), str(wrong.slice(0, 5)))
	f.free()
