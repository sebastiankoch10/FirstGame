class_name BossOnslaught
extends RefCounted
## What every main boss brings beside its own script (K83 B2, user 22.12.2026): salvos of impacts that burst like the
## bomb of the pickups, areas in changing patterns (never only a board) and creatures at the edge of the field that
## visibly gather their power and then shoot across it, each along the lane it stands on. All of it is made of the
## shared blocks (Hazards), on the clock of the boss, so it ends with it. Godot only: not with the template numbers.
## Each boss brings it in its own elements (BossDef.mats, user 25.12.2026): the same tasks and numbers, another matter.

const FIRST := 5.0                        # seconds into the fight
const EVERY := [11.0, 9.5, 8.0, 7.0]      # by phase
const DAMAGE := 14.0                      # before the scaling of the encounter; the least share of a boss blow applies
## What follows what, by phase.
const PLAN := [["salvo", "watchers"], ["salvo", "watchers"], ["salvo", "pattern", "watchers"], ["watchers", "salvo", "pattern", "salvo"]]
const PATTERNS := ["rings", "diagonal", "spiral", "lattice", "spokes"]
const EDGE := Vector2(420.0, 195.0)       # half the field the watchers stand round: just inside the picture
const LANE := 74.0                        # width of a watcher's shot
const CHARGE := 1.7                       # they gather this long

static func step(sim, b: Dictionary) -> void:
	if not b.has("ons_at"):
		b["ons_at"] = FIRST
		b["ons_n"] = 0
		b["ons_p"] = int(b["hid"])
	if float(b["fight_t"]) < float(b["ons_at"]):
		return
	var phase := clampi(int(b["phase"]), 1, 4)
	b["ons_at"] = float(b["fight_t"]) + float(EVERY[phase - 1])
	var plan: Array = PLAN[phase - 1]
	var what: String = plan[int(b["ons_n"]) % plan.size()]
	if what == "watchers" and b.has("free"):    # in the Zwischenlevel it stands alone (user 26.12.2026)
		what = "pattern"
	b["ons_n"] = int(b["ons_n"]) + 1
	var rng := RandomNumberGenerator.new()
	rng.seed = int(b["hid"]) * 7919 + int(b["ons_n"]) * 131
	var first: int = sim.hazards.list.size()
	match what:
		"salvo":
			_salvo(sim, b, rng, 4 + phase)
		"watchers":
			_watchers(sim, b, rng, mini(5, phase + 1))
		"pattern":
			var name: String = PATTERNS[int(b["ons_p"]) % PATTERNS.size()]
			b["ons_p"] = int(b["ons_p"]) + 1
			_pattern(sim, b, rng, name)
	var mats: Array[String] = (b["def"] as BossDef).mats
	if not mats.is_empty():
		for i in range(first, sim.hazards.list.size()):
			sim.hazards.list[i]["mat"] = mats[(i - first + int(b["ons_n"])) % mats.size()]
	sim.emit({"t": "boss_onslaught", "hid": b["hid"], "what": what, "x": b["x"], "y": b["y"]})

static func _blast(sim, b: Dictionary, p: Vector2, r: float, warn: float, kind: String = "ons_blast") -> void:
	sim.hazards.circle(b["hid"], kind, p.x, p.y, r, warn, 0.3, BossDef.dmg(b, DAMAGE), "Einschlag", {"lead": warn, "el": 0})

## Impacts one after another: the first on her place, the others round it.
static func _salvo(sim, b: Dictionary, rng: RandomNumberGenerator, count: int) -> void:
	var hero: Hero = sim.hero
	var at := Vector2(hero.x, hero.y - Hazards.FEET)
	_blast(sim, b, at, 62.0, 1.15)
	for i in range(1, count):
		var d := i * 137.5 + rng.randf_range(-25.0, 25.0)
		var r := rng.randf_range(85.0, 230.0)
		_blast(sim, b, at + Vector2(U.ldx(r, d), U.ldy(r, d) * 0.75), rng.randf_range(52.0, 72.0), 1.15 + i * 0.2)

static func _pattern(sim, b: Dictionary, rng: RandomNumberGenerator, name: String) -> void:
	var hero: Hero = sim.hero
	var at := Vector2(hero.x, hero.y - Hazards.FEET)
	var dmg := BossDef.dmg(b, DAMAGE)
	var o := {"hit_once": true, "el": 0}
	match name:
		"rings":
			# three rings round her place, from outside in; step out of the one that is next
			for i in 3:
				var outer := 330.0 - i * 100.0
				var warn := 1.3 + i * 0.75
				sim.hazards.ring(b["hid"], "ons_zone", at.x, at.y, outer, outer - 80.0, warn, 0.3, dmg, "Glutringe",
					o.merged({"lead": minf(warn, 1.2)}))
		"diagonal":
			var angle := 35.0 if rng.randf() < 0.5 else 145.0
			for parity in 2:
				BossDef.stripes(sim.hazards, b["hid"], "ons_zone", at, angle, 115.0, 9, 1000.0, parity, 1.4 + parity * 1.1, 0.35,
					dmg, "Glutbahnen", o.merged({"lead": 1.1}))
		"spiral":
			var turn := rng.randf_range(0.0, 360.0)
			for i in 16:
				var d := turn + i * 47.0
				var r := 30.0 + i * 17.0
				_blast(sim, b, at + Vector2(U.ldx(r, d), U.ldy(r, d) * 0.75), 54.0, 1.1 + i * 0.13, "ons_zone")
		"lattice":
			# a lattice of rounds, every second first, then the others: the gaps swap
			for iy in range(-2, 3):
				for ix in range(-3, 4):
					var p := at + Vector2(ix * 135.0 + (67.0 if iy % 2 != 0 else 0.0), iy * 100.0)
					_blast(sim, b, p, 52.0, 1.5 if posmod(ix + iy, 2) == 0 else 2.6, "ons_zone")
		"spokes":
			# six wedges from the boss, every second one; then the ones between
			var from := Vector2(b["x"], b["y"])
			var turn := rng.randf_range(0.0, 60.0)
			for k in 6:
				var warn := 1.4 if k % 2 == 0 else 2.6
				sim.hazards.cone(b["hid"], "ons_zone", from.x, from.y, 560.0, turn + k * 60.0, 48.0, warn, 0.35, dmg, "Glutfaecher",
					o.merged({"lead": 1.2}))

## Creatures on the edges, each facing straight across: its lane is where it will shoot.
static func _watchers(sim, b: Dictionary, rng: RandomNumberGenerator, count: int) -> void:
	var hero: Hero = sim.hero
	var at := Vector2(hero.x, hero.y - Hazards.FEET)
	var first := rng.randi_range(0, 3)
	var used := {}
	for i in count:
		var side := (first + i) % 4                 # 0 left, 1 top, 2 right, 3 bottom
		var across := side % 2 == 0
		var half := EDGE.y - 40.0 if across else EDGE.x - 80.0
		# the first one stands on her own lane, so there is always a reason to look
		var off := 0.0 if i == 0 else rng.randf_range(-half, half)
		if used.has(side) and absf(off - float(used[side])) < LANE * 1.6:
			off = -float(used[side])
		used[side] = off
		var from: Vector2
		var to: Vector2
		if across:
			var s := -1.0 if side == 0 else 1.0
			from = at + Vector2(s * EDGE.x, off)
			to = at + Vector2(-s * EDGE.x * 1.3, off)
		else:
			var s := -1.0 if side == 1 else 1.0
			from = at + Vector2(off, s * EDGE.y)
			to = at + Vector2(off, -s * EDGE.y * 1.3)
		var warn := CHARGE + i * 0.22
		sim.hazards.line(b["hid"], "ons_lane", from.x, from.y, to.x, to.y, LANE, warn, 0.4, BossDef.dmg(b, DAMAGE), "Randschuss",
			{"hit_once": true, "el": 0, "lead": warn, "watch": true})
