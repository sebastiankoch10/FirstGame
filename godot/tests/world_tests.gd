extends RefCounted
## Tests of the campaign and of the four worlds (K81 package 5, Teil 1; campaign_config, level_definitions, the floor
## plans and water maps of the GameMaker version): every level has its factors, main elements, bosses and world;
## every world loads with its boss place, gates, start and water. Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

const WORLDS := ["wald", "tempel", "schrein", "nebelgrat"]

func run_all(runner) -> void:
	T = runner
	test_campaign()
	test_level_values()
	test_worlds()
	test_surfaces()
	test_water()
	test_walk()
	test_bot_ways()

func test_campaign() -> void:
	T.check("campaign: nine levels in three acts", Campaign.count() == 9 and Campaign.level(8)["label"] == "Akt 3 - Level 3"
		and Campaign.level(3)["label"] == "Akt 2 - Level 1")
	var worlds: Array = []
	for i in 4:
		worlds.append(Campaign.level(i)["world"])
	T.check("campaign: act 1 is Wald, Tempel, Versunkener Tempel, act 2 opens with the Burg Nebelgrat", worlds == WORLDS
		and Campaign.level(4)["world"] == "glaswueste" and Campaign.level(5)["world"] == "goldstadt" and Campaign.level(2)["name"] == "Akt 1 - Level 3: Versunkener Tempel", str(worlds))
	var ends := {}
	var twice := false
	var known := true
	for i in Campaign.count():
		var b: Array = Campaign.level(i)["bosses"]
		ends[b[2]] = int(ends.get(b[2], 0)) + 1
		twice = twice or b[0] == b[1] or b[1] == b[2] or b[0] == b[2]
		for k in b:
			known = known and Bosses.DEFS.has(k)
	T.check("campaign: each of the nine bosses is the end boss of exactly one level, no level has one twice", ends.size() == 9 and not twice and known, str(ends))
	var hydra_ok := true
	for i in Campaign.count():
		hydra_ok = hydra_ok and (Campaign.level(i)["bosses"].has("hydra") == (i == 2))
	T.check("campaign: the hydra lives only in the Versunkener Tempel", hydra_ok)
	T.check("campaign: the factors of the template (level 1, 3, 9)", T.near(Campaign.level(0)["hp"], 1.0) and T.near(Campaign.level(2)["hp"], 1.8)
		and T.near(Campaign.level(2)["dmg"], 1.3) and T.near(Campaign.level(8)["xp"], 4.7) and T.near(Campaign.level(8)["hp"], 9.5))
	T.check("campaign: the main elements as numbers of the element account", Campaign.level(0)["main"] == [0, 2, 3]
		and Campaign.level(2)["main"] == [1, 6] and Campaign.level(1)["main"] == [5, 2], str(Campaign.level(0)["main"]))
	T.check("campaign: world= starts the first level of that world", Campaign.first_in("nebelgrat") == 3 and Campaign.first_in("wald") == 0
		and Campaign.first_in("x") == Campaign.DEFAULT and Campaign.clamp_index(20) == 8)

func test_level_values() -> void:
	var s := Sim.new(0, 1)
	T.check("level: the forest runs with its factors and bosses", T.near(s.level_hp, 1.0) and T.near(s.level_dmg, 1.0) and T.near(s.level_xp, 1.0)
		and s.bosses.main_order == ["behemoth", "twins", "dragon"] and s.gear.level_index == 0 and s.map.world == "wald", str(s.bosses.main_order))
	s.time = 600.0
	s.set_multipliers()
	T.check("level: life and damage grow by the minute from its factors", T.near(s.hp_mult, 1.0 * (1.0 + 10.0 * Sim.HP_PER_MINUTE))
		and T.near(s.dmg_mult, 1.0 * (1.0 + 10.0 * Sim.DMG_PER_MINUTE)))
	var s2 := Sim.new(1, 1)
	T.check("level: a boss without an identity scatters the main elements of its level", ElementBank.boss_elements("silk", s2.bank.level_main) == [5, 2]
		and ElementBank.boss_elements("dragon", s2.bank.level_main) == [0])
	var sc := Bosses.scaling(600.0, s2.level_hp, s2.level_dmg)
	T.check("level: the bosses of the temple have its factors", T.near(sc["hp"], 1.9 * 1.35) and T.near(sc["damage"], 1.6 * 1.15))
	T.check("level: an elite has the life factor of its level", T.near(Horde.elite_life(120.0, 1.35), 20.0 * 650.0 * 1.35, 0.01))
	var s3 := Sim.new(3, 1)
	T.check("level: the castle has the dragon in minute 10 and the Glasheilige at the end", s3.bosses.main_order == ["dragon", "silk", "glass"] and T.near(s3.level_hp, 2.4))

func test_worlds() -> void:
	for w in WORLDS:
		var s: Sim = T.quiet(1, Campaign.first_in(w))
		var m := s.map
		var start := Vector2(s.hero.x, s.hero.y)
		T.check("world %s: it loads with its boss place, boss point and gates" % w, m.world == w and m.hall.has_area() and m.hall.has_point(m.boss)
			and m.hall.has_point(m.miniboss) and m.gates.size() >= 4 and m.circles.size() + m.boxes.size() > 40, "%d gates" % m.gates.size())
		T.check("world %s: the start is free ground of the play area" % w, m.play.has_point(start) and not m.blocked(start.x, start.y, Hero.BODY_R)
			and not m.hall.has_point(start), str(start))
		var parts: Array = m.data["parts"]
		T.check("world %s: its parts and lights are there" % w, parts.size() > 300 and (m.data["lights"] as Array).size() > 20, "%d parts" % parts.size())
	var wald: Dictionary = T.quiet(1, 0).map.data
	T.check("world wald: the ground has the forest's five materials, the outer gate of the temple stands behind the clearing",
		int(wald["ground"]["layers"]) == 4 and (wald["parts"] as Array).any(func(p): return p["p"] == "tor_aussen"))
	var burg: Dictionary = T.quiet(1, 3).map.data
	T.check("world nebelgrat: by day, its rooms, the abyss is open ground", burg["light"] == "ridge" and (burg["rooms"] as Array).size() == 4
		and (burg["holes"] as Array).size() == 2 and not burg.has("wet"))
	var tempel: Dictionary = T.quiet(1, 1).map.data
	T.check("world tempel: its descent has water at its foot, below the floor", (tempel["deep"] as Array).size() == 5 and float(tempel["deep"][4]) < -3.0
		and (tempel["holes"] as Array).size() == 1)

func _wet(s: Sim, mx: float, my: float) -> bool:
	var p := U.m_to_u(mx, my)
	return not s.map.is_dry(p.x, p.y)

## Every surface of a piece is drawn by a call of its own in every pass, so a piece names each of its materials once
## (_one_surface_each in tests/tools/godot/import_assets.py). The worlds imported since then; the golden city follows
## with its next import, the glass desert keeps its pieces of glass apart.
const SORTED_WORLDS := ["wald", "tempel", "schrein", "nebelgrat"]

func test_surfaces() -> void:
	for w in SORTED_WORLDS:
		var dir := "res://assets/world/%s/parts/" % w
		var many: Array = []
		var pieces := 0
		for f in DirAccess.get_files_at(dir):
			if not f.ends_with(".obj"):
				continue
			pieces += 1
			var seen := {}
			for part in FileAccess.get_file_as_string(dir + f).split("\nusemtl ").slice(1):
				var mat := part.get_slice("\n", 0).strip_edges()
				if seen.has(mat):
					many.append(f)
					break
				seen[mat] = true
		T.check("world %s: every piece of its kit has one surface per material" % w, pieces > 0 and many.is_empty(), "%d of %d: %s" % [many.size(), pieces, many])

func test_water() -> void:
	var sh: Sim = T.quiet(1, 2)
	T.check("water: in the Versunkener Tempel everything outside the hall stands in water", _wet(sh, 0.0, -24.0) and _wet(sh, 30.0, 30.0)
		and not _wet(sh, 0.0, 0.0))
	var p := U.m_to_u(0.0, 0.0)
	var q := U.m_to_u(0.0, -24.0)
	T.check("water: the surface lies on the hall's floor, else on the water", T.near(sh.map.surface_h(p.x, p.y), 0.3 * U.UNITS_PER_M)
		and T.near(sh.map.surface_h(q.x, q.y), 0.2 * U.UNITS_PER_M))
	var wd: Sim = T.quiet(1, 0)
	T.check("water: the forest's brook is wet, its lantern path and the clearing are dry", _wet(wd, 29.5, 2.0) and _wet(wd, 30.5, -18.0)
		and not _wet(wd, 0.0, -20.0) and not _wet(wd, 0.0, 19.0))
	var b := U.m_to_u(29.5, 2.0)
	T.check("water: on the brook things lie on its water (0.12 m)", T.near(wd.map.surface_h(b.x, b.y), 0.12 * U.UNITS_PER_M))
	var tp: Sim = T.quiet(1, 1)
	T.check("water: the temple's basin is wet, its courts dry", _wet(tp, 29.0, -8.5) and not _wet(tp, 0.0, -7.5) and not _wet(tp, 0.0, 20.0))
	var bg: Sim = T.quiet(1, 3)
	var dry := true
	for i in 40:
		var r := U.m_to_u(-38.0 + i * 1.9, -38.0 + i * 1.9)
		dry = dry and bg.map.is_dry(r.x, r.y)
	var mid := U.m_to_u(0.0, -10.0)
	T.check("water: the castle is dry everywhere", dry and T.near(bg.map.surface_h(mid.x, mid.y), 0.0))

## In each world she walks north from her start for four seconds: she moves, stays in the play area and never stands in a wall.
func test_walk() -> void:
	for w in WORLDS:
		var s: Sim = T.quiet(1, Campaign.first_in(w))
		var y0 := s.hero.y
		var inside := true
		for i in 240:
			s.step({"mx": 0.0, "my": -1.0, "amount": 1.0})
			inside = inside and s.map.play.has_point(Vector2(s.hero.x, s.hero.y)) and not s.map.blocked(s.hero.x, s.hero.y, Hero.BODY_R - 2.0)
		T.check("walk %s: she walks north from her start, free of walls" % w, s.hero.y < y0 - 300.0 and inside, "%f -> %f" % [y0, s.hero.y])

## The bot's ways: in the Versunkener Tempel exactly those of packages 1 to 4, elsewhere through the gate nearest to the start.
func test_bot_ways() -> void:
	var b := Bot.new()
	b._ways(T.quiet(1, 2))
	T.check("bot: in the Versunkener Tempel her ways are unchanged", b.ENTRY == [[0.0, -17.0], [0.0, -12.0]] and b.loop_m == Bot.LOOP, str(b.ENTRY))
	var b2 := Bot.new()
	b2._ways(T.quiet(1, 0))
	T.check("bot: in the forest she enters the clearing through its south gate", T.near(b2.ENTRY[0][1], 2.0) and T.near(b2.ENTRY[1][1], 7.0)
		and T.near(b2.ENTRY[0][0], 0.0), str(b2.ENTRY))
