extends RefCounted
## Tests of the generated maps and their events (K81 package 5, Teil 5; w3_gen and map_events of the GameMaker
## version): the map of each world (3 x 3 zones, the boss block in the top row, the start in the bottom row, every
## event, place, gate and the way down reachable from the start), the same map from the same seed, the places on its
## clearings, the arena (its guardian, the shut door, no horde, one of three runes), the wave circle, the choice of
## three elements, the way down to the next stage, the bot's way through the maze, the cover of the ground. Called from
## run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	for w in ["wald", "tempel", "schrein", "nebelgrat", "glaswueste", "goldstadt"]:
		test_map(w)
	test_glass_desert()
	test_golden_city()
	test_same_seed()
	test_places()
	test_arena()
	test_wave()
	test_portal()
	test_bot()
	test_ground()
	U.size = 4096.0                 # the floor plans of the other tests

func _gen(world: String = "schrein", seed_value: int = 1) -> Sim:
	var s: Sim = T.quiet(seed_value, Campaign.first_in(world))
	s.use_gen()
	return s

## Cells of 64 units she can reach from the start (a foot of 20 against walls and islands).
static func _reach(s: Sim) -> PackedByteArray:
	var C := 64.0
	var n := int(ceilf(U.size / C))
	var seen := PackedByteArray()
	seen.resize(n * n)
	var q: Array[int] = []
	var c0 := int(s.map.start.y / C) * n + int(s.map.start.x / C)
	seen[c0] = 1
	q.append(c0)
	var i := 0
	while i < q.size():
		var c := q[i]
		i += 1
		var cx := c % n
		var cy := c / n
		for d in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
			var nx: int = cx + d[0]
			var ny: int = cy + d[1]
			if nx < 0 or ny < 0 or nx >= n or ny >= n or seen[ny * n + nx] == 1:
				continue
			if s.map.blocked((nx + 0.5) * C, (ny + 0.5) * C, 20.0):
				continue
			seen[ny * n + nx] = 1
			q.append(ny * n + nx)
	return seen

static func _reached(seen: PackedByteArray, x: float, y: float) -> bool:
	var C := 64.0
	var n := int(ceilf(U.size / C))
	var cx := int(x / C)
	var cy := int(y / C)
	for dy in range(-2, 3):                       # the middle of a place may hold its piece: a cell near it will do
		for dx in range(-2, 3):
			var k := clampi(cy + dy, 0, n - 1) * n + clampi(cx + dx, 0, n - 1)
			if seen[k] == 1:
				return true
	return false

func test_map(world: String) -> void:
	var t0 := Time.get_ticks_msec()
	var s := _gen(world)
	var ms := Time.get_ticks_msec() - t0
	var G: Dictionary = s.map.data["gen"]
	T.check("gen %s: a map of 6912 units, built in %d ms" % [world, ms], U.size == MapGen.SIZE and s.map.play.size.x > 6000.0)
	T.check("gen %s: the boss block lies in the top row, the start in the bottom row" % world,
		s.map.hall.end.y <= MapGen.Z + 10.0 and s.map.start.y > MapGen.Z * 2.0 and s.map.hall.get_center().x > G["bc"] * MapGen.Z and s.map.hall.get_center().x < (G["bc"] + 1) * MapGen.Z)
	var arenas := 0
	var waves := 0
	for e in G["events"]:
		arenas += 1 if e["kind"] == "arena" else 0
		waves += 1 if e["kind"] == "wave" else 0
	T.check("gen %s: arenas, wave circles, the way down and clearings for the places (%d, %d, %d places)" % [world, arenas, waves, G["sites"].size()],
		arenas >= 1 and waves >= 1 and (G["portal"] as Array).size() == 2 and G["sites"].size() >= 16)
	T.check("gen %s: walls, frames and clutter of the kit stand" % world, s.map.data["parts"].size() > 600 and s.map.boxes.size() > 12 and s.map.circles.size() > 20)
	var seen := _reach(s)
	var lost: Array = []
	for e in G["events"]:
		if not _reached(seen, e["x"], e["y"]):
			lost.append(e["kind"])
	for p in G["sites"]:
		if not _reached(seen, p[0], p[1]):
			lost.append("place")
	if not _reached(seen, G["portal"][0], G["portal"][1]):
		lost.append("portal")
	var c := Course.new()
	c.prepare(s)
	for g in c.gates:
		if not _reached(seen, g["ox"], g["oy"]):
			lost.append("gate")
	T.check("gen %s: every event, place, gate and the way down can be reached from the start %s" % [world, lost], lost.is_empty() and not c.gates.is_empty())

## The cells of the way of the horde that join the start.
static func _joined(s: Sim) -> PackedByteArray:
	var N: Nav = s.nav
	var seen := PackedByteArray()
	seen.resize(N.block.size())
	var q: Array[int] = [int(s.map.start.y / Nav.CELL) * N.cols + int(s.map.start.x / Nav.CELL)]
	seen[q[0]] = 1
	var i := 0
	while i < q.size():
		var k := q[i]
		i += 1
		for d in [1, -1, N.cols, -N.cols]:
			var j: int = k + d
			if j >= 0 and j < seen.size() and seen[j] == 0 and N.block[j] == 0:
				seen[j] = 1
				q.append(j)
	return seen

## Enemies round her at (hx, hy): how many of them stand by her after 30 s? Returns [by her, all].
func _horde_comes(s: Sim, hx: float, hy: float, seed_value: int) -> Array:
	s.test_invulnerable = true
	s.hero.x = hx
	s.hero.y = hy
	T.run(s, 30)
	var H: Horde = s.horde
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var put := 0
	for t in 3000:
		var a := rng.randf() * TAU
		var r := rng.randf_range(300.0, 700.0)
		if put < 40 and s.map.spawn_ok(hx + cos(a) * r, hy + sin(a) * r):
			H.hp[H.spawn(s, hx + cos(a) * r, hy + sin(a) * r)] = 1.0e9
			put += 1
	for k in 1800:
		s.hero.x = hx
		s.hero.y = hy
		s.progress.choice = []
		s.step({})
	var by := 0
	for n in H.count:
		if U.pdist(H.x[n], H.y[n], hx, hy) < 330.0:
			by += 1
	return [by, H.count]

## The desert of glass: holes with molten glass nobody stands over, the great tree in the middle, a subject for every
## zone, no ground and no narrow slot that is cut off from the start, and the horde finds its way round the breakers.
func test_glass_desert() -> void:
	for sd in [1, 3, 6]:
		var s := _gen("glaswueste", sd)
		var G: Dictionary = s.map.data["gen"]
		var N: Nav = s.nav
		var over := 0
		for p in G["pits"]:
			for k in 12:
				var a := k * TAU / 12.0
				var r: float = float(p[2]) * (0.85 if k % 2 == 0 else 0.4)
				if s.map.spawn_ok(p[0] + cos(a) * r, p[1] + sin(a) * r):
					over += 1
		var names := {}
		for part in s.map.data["parts"]:
			names[part["p"]] = int(names.get(part["p"], 0)) + 1
		T.check("gen glaswueste %d: %d holes nobody stands over, the great tree, breakers, gates of both kinds, trees, ruins and rods" % [sd, G["pits"].size()],
			over == 0 and G["pits"].size() >= 8 and int(names.get("grosser_blitzbaum_stamm", 0)) == 1 and int(names.get("welle_gross", 0)) >= 20
			and int(names.get("welle_1", 0)) + int(names.get("welle_2", 0)) >= 12 and names.has("wellentor") and names.has("wellentor_seite")
			and names.has("blitzbaum_a_krone") and names.has("turm_geschmolzen") and names.has("blitzfaenger") and names.has("glutsee"), str(names.get("welle_gross", 0)))
		var seen := _joined(s)
		var lost := 0
		var b: Array = G["block"]
		for k in seen.size():
			var x := (k % N.cols + 0.5) * Nav.CELL
			var y := (k / N.cols + 0.5) * Nav.CELL
			if N.block[k] == 0 and seen[k] == 0 and s.map.play.has_point(Vector2(x, y)) and not (x > b[0] - 40.0 and x < b[2] + 40.0 and y > b[1] - 40.0 and y < b[3] + 40.0):
				lost += 1
		var rng := RandomNumberGenerator.new()
		rng.seed = sd
		var shut := 0
		for t in 12000:
			var x := rng.randf_range(200.0, U.size - 200.0)
			var y := rng.randf_range(200.0, U.size - 200.0)
			if (x > b[0] and x < b[2] and y > b[1] and y < b[3]) or not s.map.spawn_ok(x, y):
				continue
			var ok := false
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					if seen[clampi(int(y / Nav.CELL) + dy, 0, N.rows - 1) * N.cols + clampi(int(x / Nav.CELL) + dx, 0, N.cols - 1)] == 1:
						ok = true
			if not ok:
				shut += 1
		T.check("gen glaswueste %d: no ground is cut off (%d cells), no slot an enemy could stand in (%d points)" % [sd, lost, shut], lost == 0 and shut == 0)
	var s := _gen("glaswueste", 4)
	var hub: Array = s.map.data["gen"]["paths"][s.map.data["gen"]["paths"].size() - 1]
	var R := _horde_comes(s, hub[2], hub[3], 4)
	T.check("gen glaswueste: the horde finds its way round breakers, holes and spikes (%d of %d by her)" % [R[0], R[1]], R[1] > 20 and R[0] >= R[1] * 0.85)

## The golden city: openings in the ground of every zone and windows one walks over; nobody comes to stand over the
## depth or on ground the horde cannot leave, and the horde round her finds its way past openings, basins and houses.
func test_golden_city() -> void:
	for sd in [1, 4, 6]:
		var s := _gen("goldstadt", sd)
		var G: Dictionary = s.map.data["gen"]
		var N: Nav = s.nav
		var over := 0
		for v in G["voids"]:
			for k in 24:
				var x: float = lerpf(v[0], v[2], (k % 6 + 0.5) / 6.0)
				var y: float = lerpf(v[1], v[3], (k / 6 + 0.5) / 4.0)
				if s.map.play.has_point(Vector2(x, y)) and s.map.spawn_ok(x, y):
					over += 1
		var shut := 0
		for v in G["panes"]:
			var x: float = (v[0] + v[2]) * 0.5
			var y: float = (v[1] + v[3]) * 0.5
			for d in [Vector2.ZERO, Vector2(v[0] - x, 0), Vector2(v[2] - x, 0), Vector2(0, v[1] - y), Vector2(0, v[3] - y)]:
				if s.map.blocked(x + d.x, y + d.y, 20.0):
					shut += 1
		T.check("gen goldstadt %d: %d openings nobody stands over, %d windows one walks across" % [sd, G["voids"].size(), G["panes"].size()],
			over == 0 and shut == 0 and G["voids"].size() >= 30 and G["panes"].size() >= 10)
		var seen := _joined(s)                      # every free cell of the way of the horde joins the start
		var lost := 0
		var b: Array = G["block"]
		for k in seen.size():
			var x := (k % N.cols + 0.5) * Nav.CELL
			var y := (k / N.cols + 0.5) * Nav.CELL
			if N.block[k] == 0 and seen[k] == 0 and s.map.play.has_point(Vector2(x, y)) and not (x > b[0] - 40.0 and x < b[2] + 40.0 and y > b[1] - 40.0 and y < b[3] + 40.0):
				lost += 1
		T.check("gen goldstadt %d: no ground is cut off (%d cells)" % [sd, lost], lost == 0)
	# forty enemies round her in the middle of the map: all but a few stand by her after 30 s
	var s := _gen("goldstadt", 4)
	var hub: Array = s.map.data["gen"]["paths"][s.map.data["gen"]["paths"].size() - 1]
	var R := _horde_comes(s, hub[2], hub[3], 4)
	T.check("gen goldstadt: the horde finds its way round the openings (%d of %d by her)" % [R[0], R[1]], R[1] > 20 and R[0] >= R[1] * 0.85)

func test_same_seed() -> void:
	var a := _gen("wald", 7)
	var A: Array = a.map.data["parts"]
	var b := _gen("wald", 7)
	var B: Array = b.map.data["parts"]
	T.check("gen: the same seed gives the same map", A.size() == B.size() and A[A.size() - 1]["pos"] == B[B.size() - 1]["pos"] and a.map.start == b.map.start)
	var c := _gen("wald", 8)
	T.check("gen: another seed another map", c.map.start != a.map.start or c.map.data["parts"].size() != A.size())
	a.use_gen(2)
	T.check("gen: another stage another map", a.map.data["parts"].size() != A.size() or a.map.start != b.map.start)

func test_places() -> void:
	var s := _gen("tempel")
	s.places.on = true
	s.step({})
	var S: Array = s.map.data["gen"]["sites"]
	var on := true
	for o in s.places.list:
		var hit := false
		for p in S:
			hit = hit or (float(p[0]) == o["x"] and float(p[1]) == o["y"])
		on = on and hit
	var n := 0
	for k in Places.GEN_KINDS:
		n += int(k[1])
	T.check("gen places: one on each clearing, more of each kind (%d)" % s.places.list.size(), s.places.list.size() == mini(n, S.size()) and on)
	var ids: Array = s.places.goals.map(func(g): return g["id"])
	T.check("gen places: two goals, the arenas and wave circles in their pool %s" % [ids], ids.size() == 2)

func _event(s: Sim, kind: String) -> Dictionary:
	for e in s.mev.list:
		if e["kind"] == kind:
			return e
	return {}

func test_arena() -> void:
	var s := _gen("schrein", 3)
	var e := _event(s, "arena")
	var H: Horde = s.horde
	s.test_invulnerable = true
	var foe := H.spawn(s, e["x"] + 40.0, e["y"])
	var foe_id: int = H.ids[foe]
	s.hero.x = e["x"]
	s.hero.y = e["y"] + 60.0
	var n0 := s.map.circles.size()
	s.step({})
	T.check("gen arena: standing in it wakes its guardian, the first miniboss", e["state"] == "fight" and s.bosses.list.size() == 1
		and s.bosses.list[0]["key"] == "sentinel" and s.bosses.list[0].get("arena", false))
	T.check("gen arena: the horde inside the ring leaves, the door shuts with islands", H.index_of(foe_id) < 0 and e["shut"] and s.map.circles.size() > n0)
	T.check("gen arena: no horde comes while it fights", s.mev.population(s).get("share", 1.0) == 0.0 and s.mev.arena_up())
	var i := H.index_of(s.bosses.list[0]["hid"])
	var full: float = Bosses.HP_FACTOR * (s.bosses.list[0]["def"] as BossDef).life(s, s.bosses.list[0]["scaling"])
	T.check("gen arena: its guardian has 60 % of its life", absf(H.max_hp[i] - full * MapEvents.ARENA_HP) < 1.0)
	H.hp[i] = 0.0
	var stones := 0
	for k in 900:
		if not s.progress.choice.is_empty():       # the rune beside her may be taken at once: its choice
			stones += 1 if s.progress.choice_source == "rune" and s.progress.choice[0].get("type", "") == "rune" else 0
			s.progress.choice_age = 1.0
			s.step({"choose": 0})
			continue
		s.step({})
		if s.bosses.list.is_empty() and e["state"] == "done":
			break
	for p in s.pickups.list:
		stones += 1 if p["kind"] == "rune" and p.get("choice", false) else 0
	T.check("gen arena: its fall opens the door and counts for the goal, one of three runes falls",
		e["state"] == "done" and not e["shut"] and s.map.circles.size() == n0 and s.mev.done("arena") == 1 and stones == 1, "%d" % stones)
	var e2 := _event(s, "arena")
	for x in s.mev.list:
		if x["kind"] == "arena" and x["state"] == "idle":
			e2 = x
	if e2["state"] == "idle":
		s.time = MapEvents.UNTIL + 1.0
		s.hero.x = e2["x"]
		s.hero.y = e2["y"] + e2["r"] + 400.0
		s.step({})
		T.check("gen arena: from minute 24 an untouched arena stays shut", e2["state"] == "sealed" and e2["shut"])

func test_wave() -> void:
	var s := _gen("nebelgrat", 2)
	var e := _event(s, "wave")
	var H: Horde = s.horde
	s.test_invulnerable = true
	s.hero.x = e["x"]
	s.hero.y = e["y"]
	s.step({})
	T.check("gen wave: standing in it calls the first wave of ten round it", e["state"] == "run" and H.count == 10)
	s.hero.x = e["x"] + 250.0                    # once called the waves go on; the rune in the middle stays lying
	var elite := false
	for k in 5000:
		for j in H.count:
			if H.flags[j] & Horde.F_ELITE != 0:
				elite = true
			H.hp[j] = 0.0
		s.step({})
		s.progress.choice = []
		if e["state"] == "done":
			break
	var stone := {}
	for p in s.pickups.list:
		if p["kind"] == "rune":
			stone = p
	T.check("gen wave: three waves, the last with a yellow pack; the last kill leaves one of three runes in the middle",
		e["state"] == "done" and e["wave"] == 3 and elite and s.foe_packs.made[FoePacks.YELLOW] == 1 and s.mev.done("wave") == 1 and stone.get("choice", false) and absf(float(stone["y"]) - (e["y"] - 10.0)) < 1.0, str(stone))
	if stone.is_empty():
		return
	s.abilities.give(s, 101, 3)
	s.hero.x = stone["x"]
	s.hero.y = stone["y"]
	for k in 30:                                  # past the short stop of the last kills
		s.step({})
		if not s.progress.choice.is_empty():
			break
	var C: Array = s.progress.choice
	T.check("gen wave: it opens the choice of three different runes", s.progress.choice_source == "rune" and C.size() == 3 and C.all(func(c): return c["type"] == "rune")
		and C[0]["rune"] != C[1]["rune"] and C[1]["rune"] != C[2]["rune"] and C[0]["rune"] != C[2]["rune"])
	s.progress.choice_age = 1.0
	s.step({"choose": 1})
	s.progress.choice_age = 1.0
	s.step({"choose": 0})
	T.check("gen wave: the rune taken sits in her ability", s.abilities.find(101).runes == [C[1]["rune"]] and s.progress.choice.is_empty(), str(s.abilities.find(101).runes))

func test_portal() -> void:
	var s := _gen("wald", 5)
	s.places.on = true
	s.step({})
	var P: Dictionary = s.mev.portal
	s.hero.x = P["x"]
	s.hero.y = P["y"] + 20.0
	s.step({})
	T.check("gen way down: shut until both goals are done", not s.mev.portal_open and s.stage == 1)
	for g in s.places.goals:
		g["done"] = true
	s.pickups.place(s, "heal", s.hero.x + 300.0, s.hero.y, true)
	var hp0 := s.hp_mult
	var start0 := s.map.start
	for k in 120:
		s.step({})
		if s.stage == 2:
			break
	T.check("gen way down: open when they are done; standing in it 1.2 s leads to the next stage", s.mev.portal_open or s.stage == 2)
	T.check("gen way down: a new map of the same world, she at its start, enemies 20 % stronger",
		s.stage == 2 and s.map.start != start0 and U.pdist(s.hero.x, s.hero.y, s.map.start.x, s.map.start.y) < 1.0 and absf(s.hp_mult / hp0 - 1.2) < 0.01)
	var near := true
	for p in s.pickups.list:
		near = near and U.pdist(p["x"], p["y"], s.map.start.x, s.map.start.y) < 400.0
	T.check("gen way down: what lay on the ground comes along to the start; places and goals begin anew",
		near and s.pickups.list.size() >= 1 and not s.places.placed and s.mev.portal.get("found", true) == false)

## The bot walks the maze: from the start through the zones into the boss place (recordings with demo).
func test_bot() -> void:
	var s := _gen("wald", 1)
	s.places.on = true
	s.test_invulnerable = true
	var b := Bot.new()
	var at := -1
	for k in 4200:
		s.step(b.input(s))
		s.take_events()
		if s.map.hall.has_point(Vector2(s.hero.x, s.hero.y)):
			at = k
			break
	T.check("gen bot: she finds her way through the zones into the boss place", at >= 0, "step %d" % at)

## The cover of the ground of a generated map (w3g_ground): paths in their channel, bare ground under the clearing of
## an event, the boss block left to the floor plan's maps.
func test_ground() -> void:
	var s := _gen("wald", 1)
	var G: Dictionary = s.map.data["gen"]
	var img := StageBuilder.gen_ground(G).get_image()
	var k := float(img.get_width()) / MapGen.SIZE
	var e: Dictionary = G["events"][0]
	var p: Array = G["paths"][0]
	var mid := Vector2((float(p[0]) + float(p[2])) * 0.5, (float(p[1]) + float(p[3])) * 0.5) * k
	var pc := int(G["path_ch"])
	var on_path: float = img.get_pixelv(Vector2i(mid))[pc]
	var clear := img.get_pixel(int(float(e["x"]) * k), int(float(e["y"]) * k))
	T.check("gen ground: %d texels, a path in its channel, bare ground under an event" % img.get_width(),
		img.get_width() == StageBuilder.GEN_RES and on_path > 0.8 and clear.r + clear.g + clear.b < 0.01, "path %.2f" % on_path)
