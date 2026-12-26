extends RefCounted
## The Zwischenlevel (Interlude, Unleashed, MapClearing; user 26.12.2026): one place, one unleashed boss, the attacks of
## the place that are the same for every boss, its end, and the way in and out of it.

var T

func run_all(t) -> void:
	T = t
	test_place()
	test_sleep()
	test_beat()
	test_star()
	test_wheel()
	test_shrinks()
	test_rises()
	test_settles()
	test_lives()
	test_saved()
	test_every_boss()
	test_alone()
	test_journey()

## She stands in the Zwischenlevel behind level 1, nothing of hers strikes by itself.
func place(boss: String = "") -> Sim:
	var s := Sim.new(0, 5)
	s.set_class("samurai")
	s.abilities.enabled = false
	s.heavy.enabled = false
	s.account.clear_level(0)
	s.account.set_inter(0, "open")
	Interlude.enter(s, 0)
	if boss != "":
		s.inter.row["boss"] = boss
	s.inter.begin(s)
	s.take_events()
	return s

func strike(s: Sim, share: float) -> void:
	var i := s.horde.index_of(s.inter.boss["hid"])
	s.horde.hp[i] = s.horde.max_hp[i] * share

func awake(share: float = 0.99) -> Sim:
	var s := place()
	strike(s, share)
	T.run(s, 1)
	return s

## The boss does nothing of its own: only the attacks of the place are left to look at.
func still(s: Sim) -> Dictionary:
	var b: Dictionary = s.inter.boss
	s.bosses.state(b, "recovery", 1000.0)
	b["ons_at"] = 1.0e9
	b["free"]["stun"] = 1.0e9                    # nor does it walk or touch her
	s.hazards.clear()
	return b

func test_place() -> void:
	var s := place()
	var M := s.map
	var small: bool = U.size == MapClearing.SIZE and U.size < MapGen.SIZE * 0.5
	var out := 0
	for k in 72:
		var p := MapClearing.MID
		for n in 200:                              # she runs straight out in every direction
			p = M.resolve(p.x + U.ldx(6.0, k * 5.0), p.y + U.ldy(6.0, k * 5.0), Hero.BODY_R)
		if p.distance_to(MapClearing.MID) > MapClearing.WALL:
			out += 1
	T.check("interlude: the map is one small round place that no way leads out of", small and out == 0, "%d ways out" % out)
	T.check("interlude: she stands dry in the south, nothing of a level is there",
		M.is_dry(s.hero.x, s.hero.y) and s.mev.list.is_empty() and not s.places.on and not s.population.on and not s.course.enabled(s))
	T.check("interlude: the shore of the lake is the edge of the dry place",
		M.is_dry(MapClearing.MID.x + 620.0, MapClearing.MID.y) and not M.is_dry(MapClearing.MID.x + 665.0, MapClearing.MID.y))

func test_sleep() -> void:
	var s := place()
	var b: Dictionary = s.inter.boss
	var i := s.horde.index_of(b["hid"])
	T.run_time(s, 6.0)
	T.check("interlude: the boss sleeps until she strikes it, no matter how long she waits",
		not Unleashed.is_awake(b) and s.hazards.list.is_empty() and s.hero.hp == s.hero.max_hp and Vector2(b["x"], b["y"]) == MapClearing.MID and not s.bosses.fighting())
	var plain := Sim.new(0, 5)
	plain.time = 1800.0
	plain.set_multipliers()
	var p := plain.bosses.spawn(plain, load(Bosses.DEFS["behemoth"]).new(), 5, plain.map.boss)
	var life: float = plain.horde.max_hp[plain.horde.index_of(p["hid"])]
	T.check("interlude: half again the life and a quarter more damage than the same boss in minute 30",
		T.near(s.horde.max_hp[i], life * 1.5, 1.0) and T.near(b["scaling"]["damage"], float(p["scaling"]["damage"]) * 1.25, 0.001), "%.0f of %.0f" % [s.horde.max_hp[i], life])
	var far := s.horde.nearest(s.hero.x, s.hero.y, 900.0)
	s.hero.y = b["y"] + 200.0
	T.run(s, 1)
	T.check("interlude: only from close by do her strikes and spells turn to the sleeper", far == -1 and s.horde.nearest(s.hero.x, s.hero.y, 900.0) == i)
	s.take_events()
	strike(s, 0.999)
	T.run(s, 2)
	T.check("interlude: the first strike wakes it, now it says its name", Unleashed.is_awake(b) and T.events(s, "boss_spawn").size() == 1 and s.bosses.fighting())
	T.check("interlude: no level-up and no choice there", s.progress.next_level_time > 1.0e11 and s.progress.choice.is_empty())

func test_beat() -> void:
	var s := awake()
	var b := still(s)
	s.hero.x = b["x"]
	s.hero.y = b["y"] + 60.0
	Unleashed.begin(s, b, "beat")
	var n := s.hazards.list.size()
	var hurt: Array = []
	for k in 6:
		var out: bool = k % 2 == 0                 # she steps out for one beat and in for the next
		s.hero.y = float(b["y"]) + (330.0 if out else 120.0)
		s.hero.hp = s.hero.max_hp
		var until: float = b["free"]["beats"][k] + 0.3
		while b["clock"] < until:
			s.step({})
		hurt.append(s.hero.hp < s.hero.max_hp)
	T.check("interlude: Herzschlag, six beats, by turns the ground near it and the ground beyond; in step nothing strikes her", n == 6 and not hurt.has(true), "%d %s" % [n, hurt])
	s = awake()
	b = still(s)
	s.hero.x = b["x"]
	s.hero.y = b["y"] + 60.0
	Unleashed.begin(s, b, "beat")
	T.run_time(s, 2.0)
	T.check("interlude: the first beat strikes where she stands, never all her life at once",
		s.hero.hp < s.hero.max_hp and s.hero.hp >= s.hero.max_hp * (1.0 - Hero.BOSS_MOST) - 0.01, "%.1f of %.1f" % [s.hero.hp, s.hero.max_hp])

func test_star() -> void:
	var s := awake()
	var b := still(s)
	Unleashed.begin(s, b, "star")
	T.run(s, 1)
	var S: Array = b["free"]["stones"]
	s.hero.x = S[0].x
	s.hero.y = S[0].y
	s.take_events()
	var fell := false
	for k in 240:
		if s.hazards.list.any(func(z): return z["kind"] == "realm_star" and z["age"] > z["warning"] - 0.4):
			s.hero.x = S[0].x + 220.0              # out of it once it no longer follows her
		s.step({})
		fell = fell or not T.events(s, "realm_break").is_empty()
		s.take_events()
		if fell:
			break
	T.check("interlude: a star she lures onto a Siegelstein breaks it: the boss lies helpless, the other stars are off",
		fell and S.size() == 3 and float(b["free"]["stun"]) > 4.5 and b["free"]["act"] == "" and b["state"] == "recovery")
	var at := Vector2(b["x"], b["y"])
	T.run_time(s, 4.0)
	T.check("interlude: helpless it neither walks nor strikes", at == Vector2(b["x"], b["y"]) and b["state"] == "recovery")

func test_wheel() -> void:
	var s := awake()
	var b := still(s)
	b["x"] = MapClearing.MID.x + 420.0             # out of her way
	s.hero.x = MapClearing.MID.x
	s.hero.y = MapClearing.MID.y + 260.0
	Unleashed.begin(s, b, "wheel")
	var len_s: float = b["free"]["len"]
	T.check("interlude: Weltenrad, three beams from the middle, each turns once and once back", s.hazards.list.size() == 6, str(s.hazards.list.size()))
	s.hero.hp = s.hero.max_hp
	T.run_time(s, len_s)
	T.check("interlude: who stands still under the Weltenrad is struck", s.hero.hp < s.hero.max_hp)
	s = awake()
	b = still(s)
	b["x"] = MapClearing.MID.x + 420.0
	s.hero.x = MapClearing.MID.x
	s.hero.y = MapClearing.MID.y + 200.0
	Unleashed.begin(s, b, "wheel")
	s.hero.hp = s.hero.max_hp
	var most := 0.0                               # the way she has to go in one step to stay in the middle of her gap
	while b["free"]["act"] == "wheel":
		for z in s.hazards.list:
			if z["kind"] == "realm_wheel" and float(z["age"]) < float(z["warning"]) + float(z["active"]):
				var to := MapClearing.MID + Vector2(U.ldx(200.0, float(z["angle"]) + 60.0), U.ldy(200.0, float(z["angle"]) + 60.0))
				most = maxf(most, to.distance_to(Vector2(s.hero.x, s.hero.y)) if float(z["age"]) > 0.1 else 0.0)
				s.hero.x = to.x
				s.hero.y = to.y
				break
		s.step({})
	T.check("interlude: in the gap between the beams nothing strikes her, and she can keep up with it", s.hero.hp == s.hero.max_hp and most * 60.0 < 150.0, "%.1f of %.1f, %.0f a second" % [s.hero.hp, s.hero.max_hp, most * 60.0])

func test_shrinks() -> void:
	var s := awake()
	var b := still(s)
	var F: Dictionary = b["free"]
	var before: float = F["r"]
	strike(s, 0.49)
	b["free"]["wait"] = 1.0e9
	s.hero.x = MapClearing.MID.x
	s.hero.y = MapClearing.MID.y + 560.0
	s.hero.hp = s.hero.max_hp
	T.run_time(s, 9.0)
	T.check("interlude: at half its life the place shrinks, the lake rises to its new edge", before == MapClearing.FULL and T.near(F["r"], Unleashed.DRY[0], 0.1)
		and T.near(s.map.water_h, MapClearing.level(Unleashed.DRY[0]), 0.01) and not s.map.is_dry(s.hero.x, s.hero.y))
	T.check("interlude: outside she wades and loses life a little at a time", s.hero.drag < 0.5 and s.hero.hp < s.hero.max_hp and s.hero.hp > s.hero.max_hp * 0.4, "%.0f of %.0f" % [s.hero.hp, s.hero.max_hp])
	s.hero.y = MapClearing.MID.y + 200.0
	s.hero.hp = s.hero.max_hp
	T.run_time(s, 2.0)
	T.check("interlude: on the dry place nothing of it is left", s.hero.drag == 1.0 and s.hero.hp == s.hero.max_hp, "%.1f of %.1f, pace %.2f" % [s.hero.hp, s.hero.max_hp, s.hero.drag])

func test_rises() -> void:
	var s := awake()
	s.test_invulnerable = true
	var b := still(s)
	var i := s.horde.index_of(b["hid"])
	s.take_events()
	strike(s, 0.0)
	T.run(s, 1)
	var up: bool = not b["dying"] and T.near(s.horde.hp[i], s.horde.max_hp[i] * 0.2, 1.0) and T.events(s, "realm_rise").size() == 1
	T.check("interlude: it gets up once more with a fifth of its life, and nothing hurts it so long", up and s.bosses.shielded(s, b["hid"]) and b["state"] == "transition")
	T.run_time(s, 9.0)
	T.check("interlude: then the place shrinks to its last ring", T.near(b["free"]["r"], Unleashed.DRY[1], 0.1) and not s.bosses.shielded(s, b["hid"]))
	var runs0 := s.account.runs
	strike(s, 0.0)
	T.run(s, 1)
	var kills := s.kills
	T.check("interlude: beaten the second time it does not die: it leaves its loot", b["dying"] and T.events(s, "boss_death").is_empty() and s.gear.drops.size() == 1)
	var from := Vector2(b["x"], b["y"])
	T.run_time(s, 3.0)
	T.check("interlude: it turns away and goes", Vector2(b["x"], b["y"]).distance_to(from) > 60.0 and s.kills == kills and s.bosses.list.has(b))
	s.hero.hp = s.hero.max_hp
	s.hero.x = MapClearing.MID.x
	s.hero.y = MapClearing.MID.y + 200.0
	var drops := 0
	var guard := 60 * 40
	while not s.over and guard > 0:
		s.step({})
		drops = maxi(drops, s.gear.drops.filter(func(d): return d["item"]["rarity"] == 3).size())
		guard -= 1
	var legend: bool = s.gear.worn.values().any(func(it): return it != null and it["rarity"] == 3) or s.gear.bag.any(func(it): return it["rarity"] == 3)
	T.check("interlude: its reward is one legendary piece for certain, nothing to choose", drops <= 1 and legend and s.progress.choice.is_empty())
	T.check("interlude: the place is won, the run has counted once at the end of its level", s.over and s.won and s.done_title == "LICHTUNG BEZWUNGEN" and s.account.inter_of(0) == "won"
		and s.account.runs == runs0)

## Once it is on its way nothing takes the victory back, and nobody fights for its piece twice (main.gd _suspend).
func test_settles() -> void:
	for fallen in [false, true]:
		var s := awake()
		s.inter.settle(s)
		var early := s.over
		strike(s, 0.0)
		T.run(s, 1)
		T.run_time(s, Unleashed.RISE_TIME + 1.0)
		strike(s, 0.0)
		T.run(s, 2)
		var known := s.account.inter_of(0) == "won"
		s.lives = 1
		if fallen:
			s.hero.hp = 0.0
			s.hero_fell()
		else:
			s.inter.settle(s)
		var legend: bool = s.gear.worn.values().any(func(it): return it != null and it["rarity"] == 3) or s.gear.bag.any(func(it): return it["rarity"] == 3)
		T.check("interlude: while it goes the victory counts at once (%s)" % ("she falls" if fallen else "she leaves the game"),
			not early and known and s.over and s.won and legend and s.account.inter_of(0) == "won" and s.hero.hp > 0.0, "%s %s %s %s" % [early, known, s.over, legend])

func test_lives() -> void:
	var s := awake()
	var b: Dictionary = s.inter.boss
	s.lives = 2
	strike(s, 0.3)
	T.run_time(s, 3.0)
	s.hero.hp = 1.0
	s.hero_fell()
	s.step({"confirm": true})
	T.run(s, 1)
	var i := s.horde.index_of(b["hid"])
	T.check("interlude: a lost life brings her back to the beginning: she at the way in, it asleep with all its life, the place whole",
		s.lives == 1 and not Unleashed.is_awake(b) and s.horde.hp[i] == s.horde.max_hp[i] and b["free"]["r"] == MapClearing.FULL and U.pdist(s.hero.x, s.hero.y, s.map.start.x, s.map.start.y) < 5.0)
	s.hero_fell()
	T.check("interlude: without a life the place is lost, the next level is open anyway", s.over and not s.won and s.account.inter_of(0) == "lost" and s.account.unlocked(1, false))

func test_saved() -> void:
	var s := Sim.new(0, 9)
	s.set_class("mage")
	s.population.on = false
	s.bosses.on = false
	s.time = 1905.0
	s.bosses.test_equip(s, 30.0)
	s.lives = 2
	s.bosses.final_down = true                   # as after a real victory: the saved run knows it
	s.level_done("WALD BEZWUNGEN")
	T.check("interlude: the level that is won opens it for her alone", s.account.inter_of(0, "mage") == "open" and s.account.inter_of(0, "samurai") == "" and s.account.cleared_of("samurai") == 0)
	var S: Dictionary = JSON.parse_string(JSON.stringify(RunSave.before_inter(s)))
	T.check("interlude: the title names the place", RunSave.info(S).ends_with(Campaign.INTERS[0]["name"]), RunSave.info(S))
	var r := Sim.new(int(S["lvl"]), int(S["seed"]))
	r.set_class("mage")
	Interlude.enter(r, 0)
	RunSave.restore(r, S)
	r.inter.begin(r)
	var same: bool = r.progress.level == s.progress.level and r.abilities.active.size() == s.abilities.active.size() and r.lives == 2
	for k in mini(r.abilities.active.size(), s.abilities.active.size()):
		same = same and r.abilities.active[k].id == s.abilities.active[k].id and r.abilities.active[k].runes == s.abilities.active[k].runes and r.abilities.active[k].rank == s.abilities.active[k].rank
	T.check("interlude: her whole build and the lives she has left come along, full of life", same and r.hero.hp == r.hero.max_hp and Blows.earned(r) == Blows.earned(s))
	r.lives = 1
	T.run_time(r, 4.0)
	T.check("interlude: the end boss of the level she won counts for nothing there, the fight is still to come",
		not r.bosses.final_down and not r.inter.beaten and r.inter.clear_timer < 0.0 and not r.over and not Unleashed.is_awake(r.inter.boss) and r.account.inter_of(0) != "won")
	var again := RunSave.capture(r)
	T.check("interlude: who leaves comes back to its beginning, only the lives count on", bool(again["inter"]) and int(again["lives"]) == 1 and float(again["seconds"]) == float(S["seconds"]) and float(again["hp"]) == 1.0)

## Every main boss can be unleashed: it fights on, the place strikes, it stays on the dry ground.
func test_every_boss() -> void:
	var bad: Array = []
	AbilityData.bare = false                     # with the common onslaught of the real game
	for key: String in Bosses.DEFS:
		if not (load(Bosses.DEFS[key]).new() as BossDef).main:
			continue
		var s := place(key)
		s.test_invulnerable = true
		strike(s, 0.45)
		s.inter.boss["free"]["wait"] = 1.0
		var acts := {}
		var own := 0
		var far := 0.0
		for k in 60 * 45:
			if acts.size() > 1 and own > 60:
				break
			s.hero.x = MapClearing.MID.x + U.ldx(240.0, k * 0.6)
			s.hero.y = MapClearing.MID.y + U.ldy(240.0, k * 0.6)
			s.inter.boss["free"]["wait"] = minf(s.inter.boss["free"]["wait"], 2.0)
			s.step({})
			if s.inter.boss["free"]["act"] != "":
				acts[s.inter.boss["free"]["act"]] = true
			if s.inter.boss["state"] in ["windup", "active", "attack"]:
				own += 1
			if not s.inter.boss["air"]:
				far = maxf(far, Vector2(s.inter.boss["x"], s.inter.boss["y"]).distance_to(MapClearing.MID) - float(s.inter.boss["free"]["r"]))
			s.events.clear()
		if acts.size() < 2 or own < 60 or far > 0.0:
			bad.append("%s %s own %d far %.0f" % [key, acts.keys(), own, far])
	AbilityData.bare = true
	T.check("interlude: every main boss can stand there; its own attacks and those of the place come by turns", bad.is_empty(), str(bad))

## Only the boss: what calls helpers in a level calls none here, its poison closes in all the same.
func test_alone() -> void:
	var s := awake()
	var b: Dictionary = s.inter.boss
	b["free"]["wait"] = 1.0e9
	b["ons_at"] = 1.0e9
	s.test_invulnerable = true
	s.bosses.test["ability"] = "brood"
	b["timer"] = 0.0
	var most := 0
	var ring := false
	for k in 60 * 8:
		s.step({})
		most = maxi(most, s.horde.count)
		ring = ring or s.hazards.list.any(func(z: Dictionary) -> bool: return z["kind"] == "swamp_closing")
	T.check("interlude: the clock of the run stands at 30:00", int(s.clock()) == int(Sim.RUN_SECONDS), "%f" % s.clock())
	T.check("interlude: the boss stands alone, it calls no helpers", most == 1 and ring, "%d in the place, ring %s" % [most, ring])
	AbilityData.bare = false                     # with the common onslaught of the real game
	var what := {}
	b["ons_n"] = 0
	b["ons_p"] = 0
	s.take_events()
	for k in 4:
		b["ons_at"] = 0.0
		T.run(s, 30)
		for e in T.events(s, "boss_onslaught"):
			what[e["what"]] = true
	AbilityData.bare = true
	T.check("interlude: nor do watchers stand round the place, patterns come in their stead", what.has("pattern") and not what.has("watchers"), str(what.keys()))

func test_journey() -> void:
	var a := Account.new()
	a.load_from({"cleared": 2})
	T.check("interlude: an account from before keeps its levels for every heroine", a.cleared_of("samurai") == 2 and a.cleared_of("mage") == 2)
	a.use("samurai")
	a.clear_level(2)
	a.went(2)
	a.use("mage")
	a.set_inter(0, "lost")
	a.went(0, true)
	var b := Account.new()
	b.load_from(JSON.parse_string(JSON.stringify(a.snapshot())))
	T.check("interlude: from then on each goes her own way, and it is kept", b.cleared_of("samurai") == 3 and b.cleared_of("mage") == 2 and b.inter_of(0, "mage") == "lost" and b.inter_of(0, "samurai") == "")
	var J := Campaign.journey(b, "mage")
	T.check("interlude: the way on the map, a row per level and Zwischenlevel, with who stands where",
		J.size() == Campaign.count() + Campaign.INTERS.size() and J[0]["state"] == "done" and J[1]["kind"] == "inter" and J[1]["state"] == "lost" and J[1]["here"] == ["mage"]
		and J[3]["state"] == "open" and J[3]["here"] == ["samurai"] and J[4]["state"] == "locked", str(J.slice(0, 5)))
	T.check("interlude: a build that waits before it is named", Campaign.journey(b, "mage", {"inter": true, "lvl": 0, "cls": "mage"})[1]["state"] == "ready"
		and Campaign.journey(b, "samurai", {"inter": true, "lvl": 0, "cls": "mage"})[1]["state"] == "open")
