extends RefCounted
## Tests of the life in the Samurai's figure (scripts/view/living_hero.gd, tests/tools/godot/build_living.py): every
## running and striking picture has a hip in reach, the atlases of form and legs fit the figure, and the legs under a
## blow follow her way. Called from run_tests.gd.

var T                              # the runner (run_tests.gd)
const FIG := "res://assets/figures/"

func run_all(runner) -> void:
	T = runner
	test_hips()
	test_atlases()
	test_legs()
	test_step()

func _json(file: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(FIG + file + ".json"))

func test_hips() -> void:
	var hips: Dictionary = _json("samurai_living")["hips"]
	var missing: Array = []
	var far: Array = []
	var n := 0
	for page in WorldView.SAMURAI:
		var anims: Dictionary = _json(page)["anims"]
		for key: String in anims:
			if not key.begins_with("run") and not key.begins_with("hit"):
				continue
			var row: Array = hips.get(key, [])
			if row.size() != int(anims[key][1]):
				missing.append(key)
			for h in row:
				n += 1
				if absf(h[0]) > 40.0 or h[1] < 35.0 or h[1] > 85.0:
					far.append([key, h])
	T.check("living: every running and striking picture has its hip (%d)" % n, missing.is_empty() and n == 360, str(missing))
	T.check("living: every hip lies over the feet", far.is_empty(), str(far))

func test_atlases() -> void:
	for page in WorldView.SAMURAI:
		var d := _json(page)
		var form: Texture2D = load(FIG + page + "_form.png")
		var want := Vector2i(int(d["cell"][0]) * int(d["cols"]) / 2, int(d["cell"][1]) * int(d["rows"]) / 2)
		T.check("living: the form atlas of %s has its cells at half size" % page, absi(form.get_width() - want.x) <= 1 and absi(form.get_height() - want.y) <= 1,
			"%s for %s" % [form.get_size(), want])
	var L: Dictionary = _json("samurai_living")["legs"]
	var legs: Texture2D = load(FIG + "samurai_legs.png")
	T.check("living: %d pictures of legs, a stride per direction" % (int(L["cols"]) * int(L["rows"])), Vector2i(legs.get_size()) == Vector2i(int(L["cell"][0]) * int(L["cols"]), int(L["cell"][1]) * int(L["rows"])), str(legs.get_size()))

func test_legs() -> void:
	T.check("living: she strikes ahead, the legs run ahead", LivingHero.legs_for(180.0, 180.0) == [4, false], str(LivingHero.legs_for(180.0, 180.0)))
	T.check("living: she strikes across her way, the legs keep the way", LivingHero.legs_for(90.0, 180.0) == [4, false], str(LivingHero.legs_for(90.0, 180.0)))
	T.check("living: she strikes behind her, the legs run backwards under the blow", LivingHero.legs_for(0.0, 180.0) == [0, true], str(LivingHero.legs_for(0.0, 180.0)))
	T.check("living: over the seam of the circle too", LivingHero.legs_for(350.0, 20.0) == [0, false], str(LivingHero.legs_for(350.0, 20.0)))
	var hips: Dictionary = _json("samurai_living")["hips"]
	var a := LivingHero.hip_of(hips, "hit1", 4, 2)
	var b := LivingHero.hip_of(hips, "hit1", 0, 2)
	# she glides (user 25.12.2026: she hopped): the hip rises and sinks by a few pixels at most, softly from picture to picture
	var hop := 0.0
	var jerk := 0.0
	for d in WorldView.DRAWN5.slice(2, 7):
		var row: Array = hips["legs_" + d]
		for k in row.size():
			hop = maxf(hop, absf(float(row[k][1]) - float(row[0][1])))
			jerk = maxf(jerk, absf(float(row[k][1]) - float(row[(k + 1) % row.size()][1])))
	T.check("living: she runs without hopping", hop <= 5.0 and jerk <= 1.2, "%s %s" % [hop, jerk])
	T.check("living: a mirrored picture has its hip on the other side", is_equal_approx(a.x, -b.x) and is_equal_approx(a.y, b.y), "%s %s" % [a, b])

## The moments of a run: the legs of the run lie only under a blow in walking, and a pause stops all of it.
func test_step() -> void:
	var root := Node3D.new()
	var figure := FigurePages.new()
	var pale := FigurePages.new()
	figure.setup(WorldView.SAMURAI, 10, LivingHero.FIGURE, 0.5)
	pale.setup(WorldView.SAMURAI, 1, LivingHero.GHOST, 0.5)
	root.add_child(figure)
	root.add_child(pale)
	var life := LivingHero.new()
	life.setup(WorldView.SAMURAI, figure, pale, root)
	var hero: Hero = T.quiet().hero
	hero.attack_direction = 180.0
	var seen := {}
	var act := func(what: String, action: String, moving: bool, way: float, dt: float, n: int) -> void:
		for i in n:
			hero.moving = moving
			hero.x -= way
			hero.travel += way
			life.step(dt, hero, action, 4, 2, Vector3(0.5, 0.7, 0.2))
		seen[what] = life.on_legs
	act.call("stand", "hit1", false, 0.0, 1.0 / 60.0, 10)
	act.call("walk", "hit1", true, 3.4, 1.0 / 60.0, 10)
	act.call("between two steps", "hit1", true, 0.0, 1.0 / 144.0, 2)
	act.call("wall", "hit1", true, 0.0, 1.0 / 60.0, 10)
	act.call("run", "run", true, 3.4, 1.0 / 60.0, 3)
	T.check("living: the running legs lie under the run and under a blow in walking", seen == {"stand": false, "walk": true, "between two steps": true, "wall": false, "run": true}, str(seen))
	T.check("living: she leans into a start", life.tilt < 0.0, str(life.tilt))
	var before := [life._t, life._breath_p, life._sway, life.tilt]
	act.call("pause", "run", true, 0.0, 0.0, 5)
	T.check("living: a pause stops breath, sway and lean", before == [life._t, life._breath_p, life._sway, life.tilt], str(before))
	# she stops: the picture changes at once, her head stays where it was and glides into its place
	var head := life._head + life._settle
	act.call("stop", "idle", false, 0.0, 1.0 / 60.0, 1)
	var jump := head.distance_to(life._head + life._settle)
	var way := head.distance_to(life._head)
	act.call("rest", "idle", false, 0.0, 1.0 / 60.0, 12)
	T.check("living: she comes to rest without a jump", jump < 0.5 and way > 3.0 and life._settle.length() < 1.0, "%s %s %s" % [jump, way, life._settle])
	root.free()
