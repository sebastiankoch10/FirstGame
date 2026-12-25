extends RefCounted
## Tests of the camera with a vista (world rule WR4, user 24.12.2026): the pull of the rig, the wider picture of the
## game, when Vista asks for it (a vista of the map while it is calm round her, never with a boss) and the vistas the maps
## hand over. Nothing here touches the fight: the pull is a matter of the picture.

var T

func run_all(runner) -> void:
	T = runner
	test_rig()
	test_view()
	test_boss()
	test_vista()

func test_rig() -> void:
	var rig := CameraRig.new()
	var flat := rig.wide()
	rig.pull_want = 1.0
	for i in 240:
		rig.ease_pull(1.0 / 60.0)
	var far := rig.wide()
	rig.pull_want = 0.0
	for i in 60:
		rig.ease_pull(1.0 / 60.0)
	var half := rig.wide()
	for i in 480:
		rig.ease_pull(1.0 / 60.0)
	var back := rig.wide()
	T.check("vista: the camera stands back by a third at a full pull and comes back more slowly than it went",
		flat == 1.0 and absf(far - (1.0 + CameraRig.PULL_MAX)) < 0.005 and half > 1.05 and absf(back - 1.0) < 0.005,
		"%s %s %s %s" % [flat, far, half, back])
	rig.free()

func test_view() -> void:
	var old := U.view_rect(1000.0, 1000.0)
	U.view_k = 1.3
	var wide := U.view_rect(1000.0, 1000.0)
	var inset := U.view_rect(1000.0, 1000.0, 20.0)
	U.view_k = 1.0
	T.check("vista: the picture of the game is as wide as before without a pull (960 x 540 units round her and the margin of the look north)",
		is_equal_approx(old.size.x, 2.0 * U.VIEW_X) and is_equal_approx(old.size.y, U.VIEW_TOP + U.VIEW_BOTTOM) and U.view_rect(1000.0, 1000.0) == old)
	T.check("vista: with a pull it grows round her, so what stays out of the picture stays out of the wider one",
		wide.encloses(old) and is_equal_approx(wide.size.x, old.size.x * 1.3) and is_equal_approx(wide.size.y, old.size.y * 1.3)
		and is_equal_approx(wide.position.x - inset.position.x, -20.0), "%s %s" % [old, wide])

## User 25.12.2026: with a boss the camera stays on the heroine at its usual distance, wherever the boss stands, even at
## a landmark that would pull it in a calm moment.
func test_boss() -> void:
	var ok := true
	var info := ""
	for id in ["dragon", "hydra", "sentinel"]:
		var s: Sim = T.quiet(1, Campaign.first_in("goldstadt"))
		s.use_gen()
		var p: Array = s.map.data["gen"]["vistas"][0]
		s.hero.x = p[0] + 150.0
		s.hero.y = p[1] + 150.0
		var v := Vista.new()
		var calm := v.step(s, 0.3)
		s.bosses.spawn(s, load(Bosses.DEFS[id]).new(), 0, Vector2(s.hero.x + 120.0, s.hero.y - 300.0))
		for i in 300:
			v.step(s, 1.0 / 60.0)
		var pull := v.step(s, 1.0 / 60.0)
		var off := v.target(s).distance_to(U.to3(s.hero.x, s.hero.y, s.map.floor_h(s.hero.x, s.hero.y))) * U.UNITS_PER_M
		ok = ok and calm > 0.0 and pull == 0.0 and off < 1.0
		info += "%s calm %s pull %s off %s; " % [id, calm, pull, off]
	T.check("vista: with a boss the camera stays on the heroine at its usual distance, never aimed at the boss", ok, info)

func test_vista() -> void:
	var ok := true
	var info := ""
	for w in ["goldstadt", "glaswueste"]:
		var s: Sim = T.quiet(1, Campaign.first_in(w))
		s.use_gen()
		var vs: Array = s.map.data["gen"].get("vistas", [])
		var inside := not vs.is_empty()
		for q in vs:
			inside = inside and q[0] > 0.0 and q[0] < U.size and q[1] > 0.0 and q[1] < U.size and q[2] > 200.0
		ok = ok and inside
		info += "%s %d " % [w, vs.size()]
		if not inside:
			continue
		# near the landmark and calm: the share of a vista; far from it: none; in a fight: none
		var p: Array = vs[0]
		s.hero.x = p[0] + 150.0
		s.hero.y = p[1] + 150.0
		var v := Vista.new()
		var near := v.step(s, 0.3)
		var lean := 0.0
		for i in 120:
			v.step(s, 1.0 / 60.0)
		lean = v.lean.length()
		s.hero.x = p[0] + float(p[2]) + 400.0
		var far := Vista.new().step(s, 0.3)
		s.hero.x = p[0] + 150.0
		for i in Vista.CALM_MANY:
			s.horde.spawn_base(s, s.hero.x + 60.0 + i * 8.0, s.hero.y + 40.0)
		var fight := Vista.new().step(s, 0.3)
		var fits := near > 0.5 * Vista.VISTA_PULL and near <= Vista.VISTA_PULL and far == 0.0 and fight == 0.0 and lean > 10.0 and lean <= Vista.LEAN
		ok = ok and fits
		info += "near %s far %s fight %s lean %s; " % [near, far, fight, lean]
	T.check("vista: at the landmark of the golden city and of the desert of glass the camera stands back and leans towards it while it is calm, never in a fight", ok, info)
