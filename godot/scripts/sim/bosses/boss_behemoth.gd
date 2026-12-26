extends BossDef
## The Sumpfbehemoth Mireheart (bv2_attack_profile "behemoth", bv2_encounter_attack_begin, bv2_encounter_release,
## bv2_encounter_move, bv2_summon and dult_timeline_kind of the GameMaker version): nine attacks of poison, roots, mud
## and spores, its brood, and its written fight in four phases (70 / 40 / 10 % of its life). Every attack is made of the
## shared blocks (Hazards, the lobbed shot of Shots, the brood of Horde); their numbers come unchanged from GameMaker.
## Since 25.12.2026 (Boss-Design E6c) plain strikes (PAW, VINE) come between its great attacks, a pause follows each
## of them, and it sets a task: mushrooms that have to be trodden out before they burst (TREAD). In the 3D world its breath and spit leave the ground below its mouth, as the dragon's (GameMaker: the
## mouth point of the flat picture, 140 above its feet).

const MOUTH_AHEAD := 70.0                 # bv2_behemoth_mouth: 70 ahead along its facing of eight, 30 deep
const MOUTH_DEEP := 30.0
const MOUTH_H := 140.0                    # height of its mouth over the ground (where breath and spit leave the picture)
const FAR_DISTANCE := 420.0               # bc_pressure: far_distance, far_exit, far_span, far_speed_behemoth, far_recovery_cut
const FAR_EXIT := 330.0
const FAR_SPAN := 520.0
const FAR_SPEED := 170.0
const FAR_CUT := 0.45
const WALK := 32.0                        # bv2_encounter_move: its slow approach while she is further than NEAR
const NEAR := 210.0
const TURN := 0.24
const SPIT_SPEED := 190.0                 # bv2_encounter_release: the spit
const SPIT_SPREAD := 17.0
const SPIT_LIFE := 4.5
const SPIT_SPLASH := 55.0
const SPIT_POISON := 2.0
const BROOD_HP := 40.0                    # bv2_summon and bv2_minion_step
const BROOD_DMG := 7.0
const BROOD_PACE := 0.9
const BROOD_BODY := 12.0
const BROOD_LIFE := 18.0
const BROOD_CAP := 6
const PAW := [320.0, 116.0, 0.80]         # a strike with its front legs: radius, span, warning
const PAW_REACH := 330.0                  # she stands farther away than this: it sends a root instead
const VINE := [680.0, 58.0, 0.85]         # a root through her place and on: length, width, warning
const TREAD := {"r": 58.0, "first": 3.2, "step": 1.7, "hold": 0.12, "rise": 0.7, "away": 210.0}
## bv2_attack_profile "behemoth": warning, active, damage, reach, and whether its picture breathes or spits (spore)
## or swipes with its front legs (bv2_spore_animation).
const PROFILE := {
	"spit": [0.7, 1.0, 18.0, 55.0, true], "acid": [1.1, 1.5, 8.0, 78.0, true], "roots": [1.1, 0.55, 17.0, 65.0, false],
	"mushrooms": [1.45, 3.0, 27.0, 92.0, true], "stomp": [1.4, 1.5, 34.0, 350.0, false], "brood": [1.3, 1.1, 0.0, 0.0, true],
	"breath": [1.35, 1.9, 18.0, 365.0, true], "wave": [1.3, 2.0, 28.0, 650.0, false], "bloom": [1.65, 4.1, 30.0, 305.0, true]}

func _init() -> void:
	id = "behemoth"
	force = 1.25
	name = "SUMPFBEHEMOTH"
	base_hp = 9200.0
	radius = 96.0
	height = 250.0
	contact = 14.0
	main = true
	enrage_name = "Moorgrab"
	mats = ["mire"]
	death = 1.5
	intro = 1.7                           # bv2_encounter_init
	abilities = [["spit", "Giftgespucke"], ["acid", "Saeurepfuetzen"], ["roots", "Packende Wurzeln"], ["mushrooms", "Pilzexplosion"],
		["stomp", "Sumpfstampfer"], ["brood", "Sumpfbrut"], ["breath", "Giftatem"], ["wave", "Sumpfwelle"], ["bloom", "Verfallsbluete"]]

## boss_encounter_phase: the behemoth changes at 70, 40 and 10 % of its life.
func phase_of(share: float) -> int:
	return 4 if share <= 0.10 else (3 if share <= 0.40 else (2 if share <= 0.70 else 1))

func rest(b: Dictionary) -> float:
	if b["cast_key"] == "strike":
		return 0.4
	return super.rest(b) * (1.0 - FAR_CUT * float(b.get("pressure", 0.0)))

## The written fight (dult_timeline_kind "behemoth").
func timeline(_b: Dictionary, phase: int) -> Dictionary:
	match phase:
		2:
			return {"loop": 1, "steps": [
				{"a": "say", "text": "Phase 2 - Verfaulter Grund", "phase": true},
				{"a": "attack", "k": "brood"},
				{"a": "strike", "k": "vine"},
				{"a": "attack", "k": "breath"},
				{"a": "rest", "t": 1.3},
				{"a": "arena", "r": 340.0, "dur": 16.0, "say": "Sporenkessel"},
				{"a": "task", "k": "tread"},
				{"a": "attack", "k": "acid", "cut": 2.0},
				{"a": "attack", "k": "stomp"},
				{"a": "rest", "t": 1.4},
				{"a": "strike", "k": "paw"},
				{"a": "strike", "k": "vine"},
				{"a": "attack", "k": "wave", "cut": 2.0, "say": "Schlammflut"},
				{"a": "attack", "k": "mushrooms", "cut": 2.5},
				{"a": "strike", "k": "paw"},
				{"a": "attack", "k": "breath"},
				{"a": "rest", "t": 1.4}]}
		3:
			return {"loop": 1, "steps": [
				{"a": "say", "text": "Phase 3 - Verfallsbluete", "phase": true},
				{"a": "attack", "k": "bloom", "cut": 3.0},
				{"a": "strike", "k": "paw"},
				{"a": "attack", "k": "roots"},
				{"a": "rest", "t": 1.3},
				{"a": "arena", "r": 330.0, "dur": 18.0, "to": 260.0, "say": "Ertrinkender Kessel"},
				{"a": "attack", "k": "acid", "cut": 2.0},
				{"a": "strike", "k": "vine"},
				{"a": "attack", "k": "wave", "cut": 2.0},
				{"a": "attack", "k": "brood"},
				{"a": "rest", "t": 1.3},
				{"a": "task", "k": "tread"},
				{"a": "strike", "k": "paw"},
				{"a": "strike", "k": "vine"},
				{"a": "attack", "k": "bloom", "cut": 2.5, "say": "Doppelte Bluete"},
				{"a": "attack", "k": "mushrooms"},
				{"a": "rest", "t": 1.4}]}
		4:
			return {"loop": 2, "steps": [
				{"a": "say", "text": "Phase 4 - Moorgrab", "phase": true},
				{"a": "arena", "r": 400.0, "dur": 150.0, "to": 230.0, "keep": true},
				{"a": "attack", "k": "bloom", "cut": 2.0, "say": "Letzte Bluete"},
				{"a": "strike", "k": "paw"},
				{"a": "attack", "k": "wave", "cut": 1.5},
				{"a": "attack", "k": "breath"},
				{"a": "rest", "t": 1.2},
				{"a": "task", "k": "tread"},
				{"a": "strike", "k": "vine"},
				{"a": "attack", "k": "stomp"},
				{"a": "attack", "k": "acid", "cut": 1.5},
				{"a": "strike", "k": "paw"},
				{"a": "attack", "k": "spit"},
				{"a": "rest", "t": 1.2}]}
	return {"loop": 1, "steps": [
		{"a": "say", "text": "Phase 1 - Brodelnder Sumpf", "phase": true},
		{"a": "strike", "k": "paw"},
		{"a": "attack", "k": "spit"},
		{"a": "attack", "k": "roots", "cut": 1.5, "say": "Wurzelgriff"},
		{"a": "rest", "t": 1.3},
		{"a": "strike", "k": "vine"},
		{"a": "task", "k": "tread"},
		{"a": "arena", "r": 360.0, "dur": 16.0, "say": "Moorkessel"},
		{"a": "attack", "k": "mushrooms", "cut": 3.0},
		{"a": "strike", "k": "paw"},
		{"a": "attack", "k": "stomp"},
		{"a": "rest", "t": 1.4},
		{"a": "strike", "k": "vine"},
		{"a": "strike", "k": "paw"},
		{"a": "attack", "k": "acid", "cut": 2.0, "say": "Saeureregen"},
		{"a": "attack", "k": "wave"},
		{"a": "rest", "t": 1.4}]}

## Its strikes and its task (Boss-Design E6c). A strike hurts like its spit, a mushroom like those of its attack.
func step_extra(sim, b: Dictionary, s: Dictionary) -> bool:
	if b["dying"] or not s["a"] in ["strike", "task"]:
		return false
	var hero: Hero = sim.hero
	b["dir"] = facing_of(b, hero)
	b["target"] = Vector2(hero.x, hero.y - Hazards.FEET)
	if s["a"] == "task":
		return _tread(sim, b)
	b["spore"] = false
	var o := Vector2(b["x"], float(b["y"]) - Hazards.FEET)
	var t: Vector2 = b["target"]
	var a := U.pdir(o.x, o.y, t.x, t.y)
	var d := dmg(b, PROFILE["spit"][2])
	if s["k"] == "paw" and o.distance_to(t) < PAW_REACH:
		var w := warn(b, PAW[2], 0.55)
		sim.hazards.cone(b["hid"], "swamp_paw", o.x, o.y, PAW[0], a, PAW[1], w, 0.25, d, "Prankenhieb", {"hit_once": true})
		return strike_now(sim, b, "paw", w, 0.3)
	var w := warn(b, VINE[2], 0.55)
	var from := o + Vector2(U.ldx(90.0, a), U.ldy(90.0, a))
	if from.distance_to(t) > VINE[0] * 0.6:                      # it always runs through her place and on
		from = t - Vector2(U.ldx(VINE[0] * 0.6, a), U.ldy(VINE[0] * 0.6, a))
	sim.hazards.line(b["hid"], "swamp_vine", from.x, from.y, from.x + U.ldx(VINE[0], a), from.y + U.ldy(VINE[0], a), VINE[1], w, 0.3, d, "Rankenhieb", {"hit_once": true})
	return strike_now(sim, b, "vine", w, 0.3)

static func _swells(sim, b: Dictionary) -> bool:
	for h in sim.hazards.list:
		if int(h["owner"]) == int(b["hid"]) and h["kind"] == "swamp_tread" and float(h["age"]) < float(h["warning"]):
			return true
	return false

## Pilze austreten: swollen mushrooms grow round her, each with its own time; the tautest bursts first. One she has
## trodden out is gone, one that bursts throws its poison over the whole field.
func _tread(sim, b: Dictionary) -> bool:
	var rng := chance(sim, b)
	var many := 3 if int(b["phase"]) >= 3 else 2
	var t: Vector2 = b["target"]
	var c := t
	var far: float = TREAD["away"]
	if b["cage"] != null:                                        # inside the cauldron, round its middle
		c = Vector2(b["cage"]["x"], float(b["cage"]["y"]) - Hazards.FEET)
		far = minf(far, Bosses.cage_radius(b) * 0.62)
	var a0 := rng.randf() * 360.0
	var order: Array = range(many)
	for i in many:                                               # which place has the shortest time
		var k := rng.randi_range(i, many - 1)
		var x: int = order[i]
		order[i] = order[k]
		order[k] = x
	var d := dmg(b, PROFILE["mushrooms"][2])
	var last := 0.0
	for i in many:
		var a := a0 + i * 360.0 / many
		var q := inside(sim, c.x + U.ldx(far, a), c.y + U.ldy(far, a), 90.0)
		q = sim.map.resolve(q.x, q.y, 30.0)
		var w: float = float(TREAD["first"]) + float(order[i]) * float(TREAD["step"])
		last = maxf(last, w)
		sim.hazards.tower(b["hid"], "swamp_tread", q.x, q.y, TREAD["r"], w, d, "Berstender Pilz",
			{"tread": TREAD["hold"], "tread_from": TREAD["rise"], "poison": 2.0})
	b["spore"] = true
	return task_now(sim, b, last, 0.5, "Pilze austreten")

# ---------------------------------------------------------------- its body

## The ground below its mouth (bv2_behemoth_mouth): ahead along its facing of eight, on the level of the blocks.
static func mouth(b: Dictionary) -> Vector2:
	var a: float = b["dir"]
	return Vector2(float(b["x"]) + U.ldx(MOUTH_AHEAD, a), float(b["y"]) - Hazards.FEET + U.ldy(MOUTH_DEEP, a))

## bv2_facing_angle: it looks toward her in steps of 45 degrees.
static func facing_of(b: Dictionary, hero: Hero) -> float:
	return fposmod(U.gm_round(U.pdir(b["x"], b["y"], hero.x, hero.y) / 45.0) * 45.0, 360.0)

func setup(sim, b: Dictionary) -> void:
	b["dir"] = facing_of(b, sim.hero)
	b["turn"] = 0.0
	b["far"] = false
	b["pressure"] = 0.0
	b["target"] = Vector2(sim.hero.x, sim.hero.y - Hazards.FEET)
	b["spore"] = false

func reset(sim, b: Dictionary) -> void:
	sim.horde.drop_brood(b["hid"])
	b["far"] = false
	b["pressure"] = 0.0
	b["turn"] = 0.0

## Its own clocks: where it looks, the turn of its body, its pressure when she keeps away (bc_pressure).
func tick(sim, b: Dictionary) -> void:
	var hero: Hero = sim.hero
	b["dir"] = facing_of(b, hero)
	if b["cast_key"] == "task" and b["state"] == "windup" and float(b["attack_age"]) > float(TREAD["rise"]) and not _swells(sim, b):
		b["warning"] = minf(b["warning"], b["attack_age"])          # all trodden out: it goes on at once
	b["turn"] = maxf(0.0, float(b["turn"]) - U.DT)
	var dist := U.pdist(b["x"], b["y"], hero.x, hero.y)
	var far: bool = b["far"]
	if far and dist < FAR_EXIT:
		far = false
	elif not far and dist > FAR_DISTANCE:
		far = true
	b["far"] = far
	b["pressure"] = clampf((dist - FAR_EXIT) / FAR_SPAN, 0.25, 1.0) if far else 0.0

## Its slow approach between the attacks (bv2_encounter_move): to a place beside her and below her, only while she is
## further than NEAR; it hurries when she keeps away.
func move(sim, b: Dictionary) -> void:
	var st: String = b["state"]
	b["walk"] = false
	if st != "recovery" and st != "intro":
		return
	var hero: Hero = sim.hero
	var gx := hero.x + (220.0 if hero.x < float(b["x"]) else -220.0)
	var gy := hero.y + 190.0
	var dir := U.pdir(b["x"], b["y"], gx, gy)
	var dist := U.pdist(b["x"], b["y"], hero.x, hero.y)
	var amount := minf((WALK + FAR_SPEED * float(b["pressure"])) * U.DT, U.pdist(b["x"], b["y"], gx, gy)) if dist > NEAR else 0.0
	var P: Rect2 = sim.map.play
	var nx := clampf(float(b["x"]) + U.ldx(amount, dir), P.position.x + 150.0, P.end.x - 150.0)
	var ny := clampf(float(b["y"]) + U.ldy(amount, dir), P.position.y + 350.0, P.end.y - 30.0)
	var q: Vector2 = sim.map.resolve(nx, ny, 40.0)
	b["walk"] = q.distance_to(Vector2(b["x"], b["y"])) > U.DT or float(b["turn"]) > 0.0
	b["x"] = q.x
	b["y"] = q.y
	var face := -1.0 if hero.x < float(b["x"]) else 1.0
	if face != float(b["facing"]):
		b["turn"] = TURN
	b["facing"] = face

# ---------------------------------------------------------------- the attacks

func begin(sim, b: Dictionary, key: String, _form: int) -> void:
	if b["dying"] or index_of(key) < 0:
		return
	var hero: Hero = sim.hero
	var owner: int = b["hid"]
	var Z: Hazards = sim.hazards
	var ph: int = b["phase"]
	var p: Array = PROFILE[key]
	var w := warn(b, p[0], 0.5)
	var d := dmg(b, p[2])
	var t := Vector2(hero.x, hero.y - Hazards.FEET)        # v2_target: where she stands as it begins
	b["target"] = t
	b["spore"] = p[4]
	b["dir"] = facing_of(b, hero)
	var bx: float = b["x"]
	var by: float = float(b["y"]) - Hazards.FEET
	var nm := label(key)
	match key:
		"acid":
			if complex(b, 2):
				# acid stripes with alternating gaps: the safe lanes turn dangerous and back, 0.7 s apart
				var sa := float(int(b["cycle"]) % 4) * 45.0
				for half in 2:
					stripes(Z, owner, "swamp_acid", t, sa, 105.0, 7, 1050.0, half, w + half * 2.3, 1.6, d, nm,
						{"hit_once": false, "interval": 0.65, "poison": 1.2})
			else:
				for i in 3:
					var q := inside(sim, t.x + U.ldx(0.0 if i == 0 else 180.0, 35.0 + i * 145.0), t.y + U.ldy(0.0 if i == 0 else 180.0, 35.0 + i * 145.0), 100.0)
					Z.circle(owner, "swamp_acid", q.x, q.y, 78.0, w + i * 0.12, 4.5, d, nm, {"hit_once": false, "interval": 0.65, "poison": 1.2})
		"roots":
			if complex(b, 2):
				# roots break out one after another from the behemoth through her place and on (two lines from phase 3)
				var base := U.pdir(bx, by, t.x, t.y)
				var lines: Array = [-18.0, 18.0] if ph >= 3 else [0.0]
				var P: Rect2 = sim.map.play
				for l in lines:
					var a: float = base + l
					var sx := bx + U.ldx(150.0, a)
					var sy := by + U.ldy(150.0, a)
					for i in 10:
						var q := Vector2(sx + U.ldx(95.0 * i, a), sy + U.ldy(95.0 * i, a))
						if not P.grow(-62.0).has_point(q):
							break
						Z.circle(owner, "swamp_roots", q.x, q.y, 62.0, w + i * 0.1, 0.55, d, nm, {"root": 0.55})
			else:
				for i in [-1, 0, 1]:
					var q := inside(sim, t.x + i * 155.0, t.y + absf(i) * 75.0, 80.0)
					Z.circle(owner, "swamp_roots", q.x, q.y, 65.0, w + absf(i) * 0.15, 0.55, d, nm, {"root": 0.55})
		"mushrooms":
			# three mushrooms grow round her and burst one after another, then their spores linger
			for i in 3:
				var a := i * 120.0 + 30.0
				var q := inside(sim, t.x + U.ldx(170.0, a), t.y + U.ldy(170.0, a), 105.0)
				Z.circle(owner, "swamp_mushroom", q.x, q.y, 92.0, w + i * 0.22, 0.25, d, nm)
				Z.circle(owner, "swamp_spores", q.x, q.y, 82.0, w + i * 0.22 + 0.25, 2.1, dmg(b, 6.0), nm,
					{"hit_once": false, "interval": 0.7, "poison": 2.0})
		"stomp":
			# a shockwave runs out from its body; from phase 2 a second one follows, each with a gap to pass through
			var toward := U.pdir(bx, by, t.x, t.y)
			var o := {"grow_from": 80.0, "grow_to": 350.0, "push": 55.0, "interval": 0.7}
			if ph >= 2:
				o["gap_w"] = 62.0
				o["gap_a"] = toward
			Z.ring(owner, "swamp_stomp", bx, by, 80.0, 44.0, w, 1.5, d, nm, o)
			if ph >= 2:
				var o2 := o.duplicate()
				o2["gap_a"] = toward + (120.0 if int(b["cycle"]) % 2 == 0 else -120.0)
				Z.ring(owner, "swamp_stomp", bx, by, 80.0, 44.0, w + 0.95, 1.5, d, nm, o2)
		"brood":
			if ph >= 3 or b.has("free"):                       # alone in the Zwischenlevel only the poison is left of it
				# while the brood hunts, poison closes in round the behemoth (the safe ground shrinks from 640 to 320)
				Z.ring(owner, "swamp_closing", bx, by, 640.0 + 900.0, 640.0, w, 4.2, dmg(b, PROFILE["acid"][2]), "Giftring",
					{"grow_from": 640.0 + 900.0, "grow_to": 320.0 + 900.0, "hit_once": false, "interval": 0.6})
		"breath":
			# a fan of poison from its mouth that stays on it; from phase 2 it sweeps 64 degrees
			var m := mouth(b)
			var a := U.pdir(m.x, m.y, t.x, t.y)
			var off := m - Vector2(b["x"], b["y"])
			var h := Z.cone(owner, "swamp_breath", m.x, m.y, 365.0, a, 80.0, w, 1.9, d, nm,
				{"poison": 2.4, "interval": 0.55, "follow": func() -> Vector2: return Vector2(b["x"], b["y"]) + off})
			if ph >= 2:
				var sd := 1.0 if int(b["cycle"]) % 2 == 0 else -1.0
				Hazards.sweep(h, a - sd * 32.0, a + sd * 32.0)
		"wave":
			# a wall of mud rolls 1500 along its lane: jump it or leave the lane
			var a := U.pdir(bx, by, t.x, t.y)
			Z.line(owner, "swamp_wave", bx, by, bx + U.ldx(75.0, a), by + U.ldy(75.0, a), 190.0, w, 3.6, d, nm,
				{"wave": 1500.0, "push": 100.0, "hit_once": true})
		"bloom":
			# the outer petals first, then the middle, last a belt of spores with one gap: the safe ground moves
			for i in 5:
				var a := 18.0 + i * 72.0
				var q := inside(sim, t.x + U.ldx(225.0, a), t.y + U.ldy(225.0, a), 100.0)
				Z.circle(owner, "swamp_bloom", q.x, q.y, 82.0, w, 0.45, d, nm, {"poison": 1.5})
			Z.circle(owner, "swamp_bloom_core", t.x, t.y, 135.0, w + 1.2, 0.4, d * 1.2, nm)
			Z.ring(owner, "swamp_bloom_spores", t.x, t.y, 305.0, 80.0, w + 2.4, 0.65, d, nm,
				{"hit_once": true, "gap_a": 270.0, "gap_w": 65.0, "poison": 2.0})
	b["cast_key"] = key
	sim.bosses.windup(b, key, w, p[1])
	sim.emit({"t": "boss_cast", "hid": owner, "key": key, "x": b["x"], "y": b["y"], "warning": w})

## The spit flies to where she stood and bursts there; the brood rises beside it (bv2_encounter_release).
func release(sim, b: Dictionary) -> void:
	var key: String = b["cast_key"]
	var hero: Hero = sim.hero
	var sc: Dictionary = b["scaling"]
	if key == "spit":
		var g := mouth(b) + Vector2(0.0, Hazards.FEET)        # the ground below its mouth; the spit flies at her core's height
		var t: Vector2 = b["target"]
		var reach := g.distance_to(t + Vector2(0.0, Hazards.FEET))
		var angle := U.pdir(g.x, g.y, hero.x, hero.y)
		var count := 1 + mini(2, int(sc["projectiles"]))
		var burst := {"reach": reach, "r": SPIT_SPLASH, "active": 0.18, "kind": "swamp_spit", "name": label(key), "o": {"poison": SPIT_POISON}}
		for i in count:
			sim.shots.single(b["hid"], g.x, g.y - Hero.CORE_H, angle + (i - (count - 1) * 0.5) * SPIT_SPREAD,
				SPIT_SPEED * float(sc["projectile_speed"]), dmg(b, PROFILE["spit"][2]), Shots.FAM_POISON, SPIT_LIFE, burst)
	elif key == "brood" and not b.has("free"):
		var P: Rect2 = sim.map.play
		for i in 3 + (1 if int(b["phase"]) >= 3 else 0):
			var q := Vector2(clampf(float(b["x"]) + (i - 1) * 80.0, P.position.x + 40.0, P.end.x - 40.0),
				clampf(float(b["y"]) + 60.0 + (i % 2) * 45.0, P.position.y + 40.0, P.end.y - 40.0))
			if sim.horde.summon(b["hid"], q.x, q.y, BROOD_HP * float(sc["hp"]), BROOD_DMG * float(sc["damage"]), BROOD_PACE, BROOD_BODY,
					BROOD_LIFE, BROOD_CAP) >= 0:
				sim.emit({"t": "brood_rise", "x": q.x, "y": q.y})
	sim.emit({"t": "boss_release", "hid": b["hid"], "key": key, "x": b["x"], "y": b["y"]})
