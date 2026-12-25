extends RefCounted
## Tests of the shared building blocks of the boss attacks (K81 package 3, scripts/sim/hazards.gd; bv2_hazard,
## bv2_hazards_step, bv2_hazard_hit, bv2_player_status, bv2_status_step and telegraph_contains of the GameMaker
## version). Called from run_tests.gd.

const BOSS := 7                    # an owner with a clock of its own

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_shapes()
	test_clock()
	test_floor_and_events()
	test_tower()
	test_gaze()
	test_tread()
	test_glare()
	test_mark()
	test_push()
	test_root_and_poison()
	test_gap()
	test_grow()
	test_wave_and_core()
	test_cap_and_threat()

## Steps of a run in which the owner BOSS keeps its clock running.
func _boss(s: Sim, n: int) -> void:
	for k in n:
		s.hazards.advance(BOSS, U.DT)
		s.step({})

func test_shapes() -> void:
	var s: Sim = T.quiet()
	var Z := s.hazards
	var c := Z.circle(0, "t", 0, 0, 50, 1, 1, 1, "t")
	T.check("hazard: a circle holds what lies within its radius", Hazards.contains(c, 0, 40) and not Hazards.contains(c, 0, 60))
	var r := Z.ring(0, "t", 0, 0, 100, 60, 1, 1, 1, "t")
	T.check("hazard: a ring holds its band only", Hazards.contains(r, 80, 0) and not Hazards.contains(r, 40, 0) and not Hazards.contains(r, 110, 0))
	var k := Z.cone(0, "t", 0, 0, 100, 0, 60, 1, 1, 1, "t")
	T.check("hazard: a cone holds its angle", Hazards.contains(k, 80, 0) and not Hazards.contains(k, 0, 80)
		and Hazards.contains(k, U.ldx(50, 25), U.ldy(50, 25)) and not Hazards.contains(k, U.ldx(50, 35), U.ldy(50, 35)))
	var l := Z.line(0, "t", 0, 0, 200, 0, 40, 1, 1, 1, "t")
	T.check("hazard: a line runs from its start to its end", Hazards.contains(l, 100, 10) and not Hazards.contains(l, 100, 30)
		and not Hazards.contains(l, -10, 0) and not Hazards.contains(l, 210, 0) and T.near(l["r"], 200.0))
	var x := Z.cross(0, "t", 0, 0, 100, 30, 0, 1, 1, 1, "t")
	T.check("hazard: a cross holds both arms and not the corners", Hazards.contains(x, 80, 0) and Hazards.contains(x, 0, -80)
		and Hazards.contains(x, -80, 0) and not Hazards.contains(x, 80, 80))
	var a := Z.area(0, "t", 0, 0, 100, 40, 90, 1, 1, 1, "t")
	T.check("hazard: an area is a rectangle round its middle", Hazards.contains(a, 0, -90) and Hazards.contains(a, 0, 90)
		and Hazards.contains(a, 15, 0) and not Hazards.contains(a, 90, 0))
	var p := Z.push(0, "t", 0, 0, 0, 50, 1, 0, "t")
	T.check("hazard: a push without radius reaches everywhere", Hazards.contains(p, 900, -700))

func test_clock() -> void:
	var s: Sim = T.quiet()
	var hero := s.hero
	s.hazards.circle(BOSS, "t", hero.x, hero.y - 10.0, 50, 0.5, 0.25, 20, "Test", {"floor": 0.0})
	T.run(s, 90)
	T.check("hazard: it stands while its owner's clock stands", T.near(hero.hp, 104.0) and s.hazards.list.size() == 1 and T.near(s.hazards.list[0]["age"], 0.0))
	_boss(s, 29)
	T.check("hazard: nothing during the warning of the owner's clock", T.near(hero.hp, 104.0))
	_boss(s, 4)
	T.check("hazard: it hits when the owner's warning ends", T.near(hero.hp, 84.0), "hp %f" % hero.hp)
	s.hazards.circle(BOSS, "t", hero.x, hero.y - 10.0, 50, 0.5, 0.25, 20, "Test")
	s.hazards.circle(0, "t", hero.x + 400, hero.y, 50, 5, 1, 20, "Test")
	s.hazards.drop_owner(BOSS)
	T.check("hazard: the end of an owner takes all its hazards and keeps the others", s.hazards.list.size() == 1 and s.hazards.list[0]["owner"] == 0)

func test_floor_and_events() -> void:
	var s: Sim = T.quiet()
	var hero := s.hero
	var h := s.hazards.circle(BOSS, "slam", hero.x, hero.y - 10.0, 50, 0.1, 0.2, 1.0, "Schlag")
	T.check("hazard: a single blow of a boss takes at least a fifth of her life", T.near(h["floor"], Hero.HURT_BOSS))
	T.check("hazard: an area of the run has no least share", T.near(s.hazards.circle(0, "t", 0, 0, 1, 1, 1, 1, "t")["floor"], 0.0))
	var on := 0
	for k in 30:
		s.hazards.advance(BOSS, U.DT)
		s.step({})
		on += T.events(s, "hz_on").size()
		s.take_events()
	T.check("hazard: the blow takes the least share", T.near(hero.hp, 104.0 - 104.0 * Hero.HURT_BOSS, 0.01), "hp %f" % hero.hp)
	T.check("hazard: the picture learns of it once", on == 1, "%d" % on)

func test_tower() -> void:
	var s: Sim = T.quiet()
	var hero := s.hero
	s.hazards.tower(BOSS, "t", hero.x, hero.y - 10.0, 60, 0.5, 30, "Turm")
	var soaked := 0
	for k in 60:
		s.hazards.advance(BOSS, U.DT)
		s.step({})
		soaked += T.events(s, "hz_tower").size()
		s.take_events()
	T.check("hazard: standing in a tower nothing reaches her", T.near(hero.hp, 104.0) and soaked == 1, "hp %f soaked %d" % [hero.hp, soaked])
	s.hazards.tower(BOSS, "t", hero.x + 200, hero.y - 10.0, 60, 0.5, 30, "Turm")
	_boss(s, 60)
	T.check("hazard: an empty tower strikes her wherever she is", hero.hp < 104.0 - 29.0, "hp %f" % hero.hp)

## A tower she may tread out before its time.
func test_tread() -> void:
	var s: Sim = T.quiet()
	var hero := s.hero
	s.hazards.tower(BOSS, "t", hero.x, hero.y - 10.0, 60, 3.0, 30, "Turm", {"tread": 0.12, "tread_from": 0.5})
	var at := -1
	for k in 90:
		s.hazards.advance(BOSS, U.DT)
		s.step({})
		if at < 0 and T.events(s, "hz_tower").size() > 0:
			at = k
		s.take_events()
	T.check("hazard: a tower can be trodden out before its time, not before it stands", at > 30 and at < 45 and T.near(hero.hp, 104.0), "%d" % at)

## A glare reaches everywhere but behind its covers.
func test_glare() -> void:
	var s: Sim = T.quiet()
	var hero := s.hero
	var p := Vector2(hero.x, hero.y - Hazards.FEET)
	var h := s.hazards.glare(BOSS, "t", p.x, p.y - 300.0, [p + Vector2(0, -60)], 100.0, 190.0, 0.4, 25, "Licht")
	T.check("hazard: behind the cover, seen from the glare, there is shadow", not Hazards.contains(h, p.x, p.y) and not Hazards.contains(h, p.x + 40.0, p.y)
		and Hazards.contains(h, p.x + 60.0, p.y) and Hazards.contains(h, p.x, p.y - 100.0) and Hazards.contains(h, p.x, p.y + 150.0))
	_boss(s, 40)
	T.check("hazard: a glare spares her in the shadow", T.near(hero.hp, 104.0))
	s.hazards.glare(BOSS, "t", p.x, p.y - 300.0, [p + Vector2(200, -60)], 100.0, 190.0, 0.4, 25, "Licht")
	_boss(s, 40)
	T.check("hazard: a glare burns her in the open", hero.hp < 104.0 - 24.0, "hp %f" % hero.hp)

func test_gaze() -> void:
	var s: Sim = T.quiet()
	var hero := s.hero
	hero.facing = 90.0
	s.hazards.gaze(BOSS, "t", hero.x, hero.y - 110.0, 0.4, 25, "Blick")
	_boss(s, 40)
	T.check("hazard: a gaze strikes her if she looks toward it", hero.hp < 104.0 - 24.0, "hp %f" % hero.hp)
	s = T.quiet()
	hero = s.hero
	hero.facing = 270.0
	s.hazards.gaze(BOSS, "t", hero.x, hero.y - 110.0, 0.4, 25, "Blick")
	_boss(s, 40)
	T.check("hazard: looking away saves her from a gaze", T.near(hero.hp, 104.0))

func test_mark() -> void:
	var s: Sim = T.quiet()
	var hero := s.hero
	var x0 := hero.x
	var m := s.hazards.mark(BOSS, "t", hero, 40, 1.0, 0.3, 0.2, 30, "Mal")
	_boss(s, 10)
	hero.x = x0 + 30.0
	_boss(s, 2)
	T.check("hazard: a mark follows her while it warns", T.near(m["x"], hero.x) and T.near(m["y"], hero.y - 10.0))
	_boss(s, 40)
	var mx: float = m["x"]
	hero.x = x0 + 160.0
	_boss(s, 40)
	T.check("hazard: a mark stays where she was once it is fixed", T.near(m["x"], mx) and T.near(mx, x0 + 30.0))
	T.check("hazard: out of a fixed mark nothing hits", T.near(hero.hp, 104.0), "hp %f" % hero.hp)

func test_push() -> void:
	var s: Sim = T.quiet()
	var hero := s.hero
	var cx := hero.x - 20.0
	var cy := hero.y - 10.0
	s.hazards.push(BOSS, "t", cx, cy, 80, 45, 0.3, 0, "Stoss")
	var d0 := U.pdist(cx, cy, hero.x, hero.y - 10.0)
	_boss(s, 25)
	var d1 := U.pdist(cx, cy, hero.x, hero.y - 10.0)
	T.check("hazard: a push throws her away from its middle", d1 > d0 + 35.0 and T.near(hero.hp, 104.0), "%f -> %f" % [d0, d1])
	s.hazards.push(BOSS, "t", hero.x + 900.0, hero.y, 0, -30, 0.3, 0, "Sog")
	var x1 := hero.x
	_boss(s, 25)
	T.check("hazard: a pull across the whole field draws her in", hero.x > x1 + 25.0, "%f -> %f" % [x1, hero.x])

func test_root_and_poison() -> void:
	var s: Sim = T.quiet()
	var hero := s.hero
	s.hazards.circle(BOSS, "t", hero.x, hero.y - 10.0, 50, 0.1, 0.2, 10, "Wurzel", {"floor": 0.0, "root": 2.0})
	_boss(s, 10)
	T.check("hazard: roots hold her", hero.root_time > 1.5)
	var x0 := hero.x
	for k in 10:
		s.hazards.advance(BOSS, U.DT)
		s.step({"mx": 1.0, "my": 0.0})
	T.check("hazard: rooted she walks at a quarter of her pace", T.near(hero.x - x0, 10.0 * Hero.MOVE_SPEED * 0.25, 0.6), "%f" % (hero.x - x0))
	s = T.quiet()
	hero = s.hero
	s.hazards.circle(BOSS, "t", hero.x, hero.y - 10.0, 50, 0.1, 0.2, 20, "Gift", {"floor": 0.0, "poison": 3.0})
	_boss(s, 8)
	var hp0 := hero.hp
	T.check("hazard: poison takes a share of the blow per second", T.near(hero.poison_dps, 3.0) and hero.poison_time > 2.5)
	T.run(s, 66)
	T.check("hazard: poison bites twice a second", hero.hp < hp0 - 2.9 and hero.hp > hp0 - 6.1, "%f -> %f" % [hp0, hero.hp])
	T.run(s, 200)
	T.check("hazard: poison wears off", T.near(hero.poison_time, 0.0) and T.near(hero.poison_dps, 0.0))

func test_gap() -> void:
	var s: Sim = T.quiet()
	var hero := s.hero
	# she stands right of the middle, in the gap
	s.hazards.ring(BOSS, "t", hero.x - 80.0, hero.y - 10.0, 100, 60, 0.2, 0.3, 15, "Ring", {"gap_w": 60.0, "gap_a": 0.0})
	_boss(s, 40)
	T.check("hazard: the gap of a ring is safe", T.near(hero.hp, 104.0))
	s.hazards.ring(BOSS, "t", hero.x + 80.0, hero.y - 10.0, 100, 60, 0.2, 0.3, 15, "Ring", {"gap_w": 60.0, "gap_a": 0.0, "floor": 0.0})
	_boss(s, 40)
	T.check("hazard: the rest of the ring hits", T.near(hero.hp, 89.0), "hp %f" % hero.hp)
	var h := s.hazards.ring(BOSS, "t", 0, 0, 100, 60, 0.2, 3.0, 15, "Ring", {"gap_w": 60.0, "gap_a": 0.0, "spin": 90.0})
	_boss(s, 72)
	T.check("hazard: a gap turns with its speed once the ring is active", T.near(Hazards.gap_angle(h), 90.0, 2.0), "%f" % Hazards.gap_angle(h))

func test_grow() -> void:
	var s: Sim = T.quiet()
	var hero := s.hero
	s.hazards.ring(BOSS, "t", hero.x, hero.y - 160.0, 0, 0, 0.1, 1.0, 12, "Welle", {"grow_from": 0.0, "grow_to": 300.0, "band": 40.0, "floor": 0.0})
	_boss(s, 90)
	T.check("hazard: an expanding ring passes her once", s.hits_taken == 1 and T.near(hero.hp, 92.0), "hits %d hp %f" % [s.hits_taken, hero.hp])
	s = T.quiet()
	hero = s.hero
	s.hazards.ring(BOSS, "t", hero.x, hero.y - 160.0, 0, 0, 0.1, 0.2, 12, "Welle", {"grow_from": 0.0, "grow_to": 3000.0, "band": 20.0, "floor": 0.0})
	_boss(s, 30)
	T.check("hazard: a fast ring cannot jump over her (the band it swept counts)", s.hits_taken == 1, "hits %d" % s.hits_taken)

func test_wave_and_core() -> void:
	var s: Sim = T.quiet()
	var hero := s.hero
	var sx := hero.x - 200.0
	s.hazards.line(BOSS, "t", sx, hero.y - 10.0, sx + 20.0, hero.y - 10.0, 100, 0.1, 1.0, 14, "Welle", {"wave": 400.0, "floor": 0.0})
	_boss(s, 20)
	T.check("hazard: a wave has not reached her yet", T.near(hero.hp, 104.0))
	_boss(s, 60)
	T.check("hazard: a wave that travels along its line reaches her", hero.hp < 104.0, "hp %f" % hero.hp)
	s = T.quiet()
	hero = s.hero
	s.hazards.circle(BOSS, "t", hero.x + 60.0, hero.y - 10.0, 30, 0.1, 0.5, 14, "Schlag", {"floor": 0.0, "core_r": 80.0, "core_t": 0.1})
	_boss(s, 40)
	T.check("hazard: the core of an impact hits wider at first", T.near(hero.hp, 90.0), "hp %f" % hero.hp)

func test_cap_and_threat() -> void:
	var s: Sim = T.quiet()
	for k in Hazards.CAP:
		s.hazards.circle(BOSS, "t", 0, 0, 10, 5, 1, 1, "t")
	var last := s.hazards.circle(BOSS, "t", 0, 0, 10, 5, 1, 1, "t")
	T.check("hazard: a full list takes no more", last["done"] and s.hazards.list.size() == Hazards.CAP)
	var hero := s.hero
	var h := s.hazards.circle(0, "t", hero.x, hero.y - 10.0, 50, 0.1, 0.2, 1, "t")
	T.check("hazard: a list too full keeps its place for nothing", h["done"])
	s.hazards.clear()
	h = s.hazards.circle(0, "t", hero.x, hero.y - 10.0, 50, 1.0, 0.2, 1, "t")
	T.check("hazard: far before its blow it is no threat yet", not Hazards.threatens(h, hero.x, hero.y, 0.14))
	T.run(s, 54)
	T.check("hazard: just before its blow it threatens her place", Hazards.threatens(h, hero.x, hero.y, 0.14) and not Hazards.threatens(h, hero.x + 90.0, hero.y, 0.14))
