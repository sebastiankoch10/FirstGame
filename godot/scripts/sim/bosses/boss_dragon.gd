extends BossDef
## Aschenfluegel, the dragon (dragon_encounter, dragon_boss and dult_timeline of the GameMaker version): nine fire,
## void and wind attacks, a bite and a tail sweep when she stays at its jaws, and its written fight in four phases.
## Every attack is made of the shared blocks (Hazards); numbers and order come unchanged from GameMaker.
## In the 3D world its breath leaves the ground below its mouth (GameMaker: the mouth point of the flat picture). It
## looks in eight directions (b["dir"], user 23.12.2026), so bite, tail and breath start where its head and tail are.
## Since 25.12.2026 (user; Boss-Design E6) its fight mixes Path of Exile 2 and Final Fantasy XIV: plain strikes (a gust
## of fire, a rift that burns through her place), then a great attack, then a pause. Its task is a sequence to remember:
## the ground near it or everything further off glows for a moment, one after the other, then it burns in that order.

const S := 300.0 / 430.0                  # visual height 300 of the reference height 430 of its poses
## Its mouth in the breath pose for its eight views (U.dir8): the ground below it from its feet, its height over that
## ground (world units of the picture, as in BossView._gather). Read from the painted pictures; dragon_tests.gd compares.
const MOUTHS := [[Vector2(200.0, 0.0), 226.0], [Vector2(124.0, -80.0), 237.0], [Vector2(0.0, -110.0), 205.0],
	[Vector2(-124.0, -80.0), 237.0], [Vector2(-200.0, 0.0), 226.0], [Vector2(-155.0, 70.0), 295.0],
	[Vector2(0.0, 110.0), 81.0], [Vector2(155.0, 70.0), 295.0]]
const FIRE := ["dragon_beam", "dragon_arc", "dragon_cone", "dragon_gust"]    # what leaves its jaws
const BEAM_LEN := 2600.0                  # bc_config().beam_length
const CELL := 118.0                       # bc_config().cell
const BOARD_ACTIVE := 0.25                # bc_board_config: impact_active, burn_time, burn_share, second_delay
const BURN_TIME := 0.8
const BURN_SHARE := 0.3
const SECOND_DELAY := 1.6
const FAR_DISTANCE := 420.0               # bc_pressure: far_distance, far_exit, far_span, far_speed_dragon, far_recovery_cut
const FAR_EXIT := 330.0
const FAR_SPAN := 520.0
const FAR_SPEED := 230.0
const FAR_CUT := 0.45
const MELEE_RANGE := 230.0                # dragon_melee_config
const MELEE_CLOSE := 0.6
const MELEE_COOLDOWN := 8.0
const MELEE := {"bite": {"warning": 0.6, "active": 0.22, "radius": 205.0, "span": 70.0},
	"tail": {"warning": 0.75, "active": 0.3, "radius": 250.0, "span": 150.0}}
const WAVES := {"void": [16, 0.5], "volley": [10, 0.6], "wind": [8, 0.7]}     # dragon_wave_plan (void 20 from phase 3)
const BULLET_LIFE := 4.0
const GUST := [335.0, 62.0, 0.72]         # the gust of fire: reach, span, warning
const RIFT := [640.0, 60.0, 0.78, 2.4]    # the burning rift: length, width, warning, how long it burns on
const RIFT_SHARE := 0.3
## Gemerkte Glut: how near is near, how far the far one reaches, how long each is shown, the pause before the first
## blow, from blow to blow, how long the ground glows again before each.
const RECALL := {"near": 215.0, "far": 760.0, "show": 0.62, "wait": 0.55, "step": 1.15, "lead": 0.28}

func _init() -> void:
	id = "dragon"
	force = 1.55
	name = "Aschenflügel"
	base_hp = 9200.0
	radius = 108.0
	height = 300.0
	contact = 16.0
	main = true
	enrage_name = "Weltenbrand"
	mats = ["fire"]
	settle = 0.8
	transition = 1.2
	death = 1.4
	abilities = [["beam", "Feuerstrahl"], ["arc", "Feuerbogen"], ["stomp", "Magmaeruption"], ["meteor", "Meteoritenregen"],
		["slam", "Bodeneinschlag"], ["wind", "Fluegelsturm"], ["void", "Void-Orbs"], ["vortex", "Feuerwirbel"], ["volley", "Void-Salven"]]

## dragon_encounter_config: warning, active time, damage, reach, span (fast from phase 3).
static func config(key: String, phase: int) -> Dictionary:
	var fast := 0.88 if phase >= 3 else 1.0
	match key:
		"beam":
			return {"warning": 1.2 * fast, "active": 1.0, "damage": 36.0, "radius": 1200.0, "span": 0.0, "width": 48.0}
		"arc":
			return {"warning": 1.3 * fast, "active": 0.7, "damage": 32.0, "radius": 360.0, "span": 150.0, "width": 48.0}
		"meteor":
			return {"warning": 1.5, "active": 1.8, "damage": 38.0, "radius": 75.0, "span": 360.0, "width": 0.0}
		"slam":
			return {"warning": 1.3, "active": 1.1, "damage": 42.0, "radius": 320.0, "span": 360.0, "width": 40.0}
		"wind":
			return {"warning": 0.9, "active": 1.7, "damage": 14.0, "radius": 720.0, "span": 100.0, "width": 48.0}
		"void":
			return {"warning": 0.8, "active": 1.6, "damage": 24.0, "radius": 900.0, "span": 60.0, "width": 48.0}
		"stomp":
			return {"warning": 1.05, "active": 0.55, "damage": 64.0, "radius": 125.0 + (10.0 if phase >= 3 else 0.0), "span": 360.0, "width": 0.0}
		"vortex":
			return {"warning": 1.45, "active": 1.6, "damage": 32.0, "radius": 310.0, "span": 360.0, "width": 250.0}
		"volley":
			return {"warning": 0.65, "active": 1.7, "damage": 20.0, "radius": 900.0, "span": 70.0, "width": 48.0}
	return config("beam", phase)

## After a plain strike it is quick, after a great attack it pauses.
func rest(b: Dictionary) -> float:
	if b["cast_key"] == "strike":
		return 0.4
	return (0.85 if b["phase"] >= 3 else 1.0) * (1.0 - FAR_CUT * float(b.get("pressure", 0.0)))

## The written fight: strikes, a great attack, a pause; four phases, combinations cut short, cauldrons, the flight at
## half life. The task comes alone first, from phase 3 on while the tornados still roam.
func timeline(_b: Dictionary, phase: int) -> Dictionary:
	match phase:
		2:
			return {"loop": 1, "steps": [
				{"a": "say", "text": "Phase 2 - Aschenring", "phase": true},
				{"a": "attack", "k": "vortex", "form": 1, "cut": 3.0, "say": "Labyrinth der Flammen"},
				{"a": "attack", "k": "void"},
				{"a": "rest", "t": 1.5},
				{"a": "strike", "k": "gust"},
				{"a": "strike", "k": "rift"},
				{"a": "attack", "k": "stomp", "form": 1, "cut": 1.2, "say": "Brennendes Brett"},
				{"a": "attack", "k": "beam", "form": 0},
				{"a": "rest", "t": 1.5},
				{"a": "strike", "k": "rift"},
				{"a": "task", "k": "recall"},
				{"a": "rest", "t": 1.4},
				{"a": "arena", "r": 330.0, "dur": 16.0, "say": "Sturmkessel"},
				{"a": "attack", "k": "vortex", "form": 0, "cut": 2.5},
				{"a": "attack", "k": "wind"},
				{"a": "strike", "k": "gust"},
				{"a": "rest", "t": 1.6}]}
		3:
			return {"loop": 10, "steps": [
				{"a": "lift", "say": "Himmelsbrand"},
				{"a": "arena", "r": 430.0, "dur": 24.0, "to": 300.0},
				{"a": "attack", "k": "meteor", "form": 1, "cut": 3.0},
				{"a": "attack", "k": "vortex", "form": 0, "cut": 3.0},
				{"a": "attack", "k": "vortex", "form": 1, "cut": 4.0},
				{"a": "attack", "k": "meteor", "form": 1},
				{"a": "land"},
				{"a": "attack", "k": "slam", "say": "Landung"},
				{"a": "rest", "t": 1.5},
				{"a": "say", "text": "Phase 3 - Sturmfluegel", "phase": true},
				{"a": "strike", "k": "rift"},
				{"a": "strike", "k": "gust"},
				{"a": "attack", "k": "meteor", "form": 0, "cut": 2.0, "say": "Geteilter Himmel"},
				{"a": "attack", "k": "arc", "form": 1},
				{"a": "rest", "t": 1.4},
				{"a": "arena", "r": 340.0, "dur": 16.0, "say": "Void-Kessel"},
				{"a": "attack", "k": "stomp", "form": 0, "cut": 2.0},
				{"a": "attack", "k": "volley"},
				{"a": "strike", "k": "rift"},
				{"a": "attack", "k": "beam", "form": 1},
				{"a": "rest", "t": 1.4},
				{"a": "attack", "k": "vortex", "form": 0, "cut": 2.0, "say": "Doppelsturm"},
				{"a": "task", "k": "recall"},
				{"a": "rest", "t": 1.3},
				{"a": "strike", "k": "gust"},
				{"a": "attack", "k": "slam", "cut": 3.0},
				{"a": "attack", "k": "wind"},
				{"a": "rest", "t": 1.5}]}
		4:
			return {"loop": 2, "steps": [
				{"a": "say", "text": "Phase 4 - Weltenbrand", "phase": true},
				{"a": "arena", "r": 400.0, "dur": 150.0, "to": 230.0, "keep": true},
				{"a": "attack", "k": "vortex", "form": 1, "cut": 3.0, "say": "Letzter Ring"},
				{"a": "attack", "k": "arc", "form": 1},
				{"a": "rest", "t": 1.3},
				{"a": "strike", "k": "gust"},
				{"a": "attack", "k": "stomp", "form": 1, "cut": 1.2, "say": "Gluehendes Brett"},
				{"a": "attack", "k": "beam", "form": 1},
				{"a": "strike", "k": "rift"},
				{"a": "task", "k": "recall"},
				{"a": "rest", "t": 1.3},
				{"a": "attack", "k": "vortex", "form": 0, "cut": 2.0, "say": "Feuersturm"},
				{"a": "attack", "k": "void"},
				{"a": "strike", "k": "gust"},
				{"a": "attack", "k": "meteor", "form": 1, "cut": 2.0, "say": "Sternenbrand"},
				{"a": "attack", "k": "slam"},
				{"a": "rest", "t": 1.3}]}
	return {"loop": 1, "steps": [
		{"a": "say", "text": "Phase 1 - Glutherz", "phase": true},
		{"a": "strike", "k": "rift"},
		{"a": "strike", "k": "gust"},
		{"a": "attack", "k": "beam"},
		{"a": "rest", "t": 1.5},
		{"a": "task", "k": "recall"},
		{"a": "rest", "t": 1.6},
		{"a": "strike", "k": "gust"},
		{"a": "attack", "k": "stomp", "form": 0},
		{"a": "arena", "r": 360.0, "dur": 17.0, "say": "Glutkessel"},
		{"a": "attack", "k": "vortex", "form": 0, "cut": 3.0},
		{"a": "attack", "k": "arc", "form": 0},
		{"a": "rest", "t": 1.5},
		{"a": "strike", "k": "rift"},
		{"a": "attack", "k": "meteor", "form": 0, "cut": 2.5, "say": "Sternenfall"},
		{"a": "attack", "k": "slam"},
		{"a": "rest", "t": 1.6}]}

# ---------------------------------------------------------------- where it breathes from

## The ground below its mouth in the breath pose, where it looks to.
static func mouth(b: Dictionary) -> Vector2:
	return Vector2(b["x"], b["y"]) + (MOUTHS[U.dir8(b["dir"])][0] as Vector2)

static func mouth_height(b: Dictionary) -> float:
	return MOUTHS[U.dir8(b["dir"])][1]

## Its breath that burns or is about to (its attacks run on in their own schedule while it already walks): as long as
## there is one it keeps its view, because the fire starts at its mouth and would jump with a turn.
static func breath(sim, b: Dictionary) -> Dictionary:
	var out := {}
	for h in sim.hazards.list:
		if int(h["owner"]) != int(b["hid"]) or not String(h["kind"]) in FIRE or float(h["age"]) >= float(h["warning"]) + float(h["active"]):
			continue
		# the burning one before the next one, and of several at once the one it looks at
		if out.is_empty() or _wait(h) < _wait(out) - 0.01 or (_wait(h) < _wait(out) + 0.01
				and absf(U.adiff(h["angle"], b["dir"])) < absf(U.adiff(out["angle"], b["dir"]))):
			out = h
	return out

static func _wait(h: Dictionary) -> float:
	return maxf(0.0, float(h["warning"]) - float(h["age"]))

## It looks toward an angle in steps of 45 degrees and keeps its view until the angle clearly leaves it.
static func look(b: Dictionary, angle: float) -> void:
	if absf(U.adiff(angle, b["dir"])) > 30.0:
		b["dir"] = U.dir8(angle) * 45.0
	if absf(U.ldx(1.0, b["dir"])) > 0.1:
		b["facing"] = signf(U.ldx(1.0, b["dir"]))

## From its mouth toward her. Beside or behind its jaws the line would run back through its own body: then it breathes
## the way it looks at her.
static func _toward(b: Dictionary, m: Vector2, hero: Hero) -> float:
	var a := U.pdir(m.x, m.y, hero.x, hero.y - Hazards.FEET)
	return a if absf(U.adiff(a, b["dir"])) < 75.0 else U.pdir(b["x"], b["y"], hero.x, hero.y)

func setup(_sim, b: Dictionary) -> void:
	b["dir"] = 270.0
	b["fire"] = false                       # its breath burns: open jaws, the head follows the fire (picture)
	b["fire_a"] = 270.0

static func _hash(a: float, s: float) -> float:
	var v := sin(a * 12.9898 + s * 78.233) * 43758.5453
	return (v - floorf(v)) * 2.0 - 1.0

# ---------------------------------------------------------------- the attacks

func begin(sim, b: Dictionary, key: String, _form: int) -> void:
	if b["dying"] or index_of(key) < 0:
		return
	var hero: Hero = sim.hero
	var owner: int = b["hid"]
	var Z: Hazards = sim.hazards
	var ph: int = b["phase"]
	var c := config(key, ph)
	c["warning"] = warn(b, c["warning"], 0.85 if key == "stomp" else 0.55)
	c["damage"] = dmg(b, c["damage"])
	var w: float = c["warning"]
	var d: float = c["damage"]
	look(b, U.pdir(b["x"], b["y"], hero.x, hero.y))
	var m := mouth(b)
	var angle := _toward(b, m, hero)
	b["aim"] = angle
	b["waves"] = 0
	b["combo"] = {}
	var extra := 0.0
	var body := Vector2(b["x"], float(b["y"]) - 10.0)
	var follow := func() -> Vector2: return mouth(b)
	match key:
		"beam":
			# three passes of a long beam back and forth over the fan, each its own sweep on the dragon's clock
			var span := 84.0 if ph >= 2 else 64.0
			var dir := 1.0 if int(b["cycle"]) % 2 == 0 else -1.0
			var from := angle - dir * span * 0.5
			var to := angle + dir * span * 0.5
			c["active"] = float(c["active"]) + 0.7
			for p in 3:
				var pf := from if p % 2 == 0 else to
				var pt := to if p % 2 == 0 else from
				var sw := Z.line(owner, "dragon_beam", m.x, m.y, m.x + U.ldx(BEAM_LEN, pf), m.y + U.ldy(BEAM_LEN, pf), 48.0,
					w + p * (float(c["active"]) + 0.5), c["active"], d, label(key), {"el": 0, "follow": follow, "interval": 0.4, "floor": Hero.HURT_BOSS})
				Hazards.sweep(sw, pf, pt)
			extra = 2.0 * (float(c["active"]) + 0.5)
			b["aim"] = from
			if complex(b, 3):
				for k in 4:
					var a := k * 90.0 + 45.0
					var q := inside(sim, hero.x + U.ldx(150.0, a), hero.y - 10.0 + U.ldy(110.0, a), 60.0)
					Z.circle(owner, "dragon_meteor", q.x, q.y, 75.0, w + float(c["active"]) * 0.6, 0.35, d, label("meteor"), {"el": 0})
		"arc":
			Z.cone(owner, "dragon_arc", m.x, m.y, c["radius"], angle, c["span"], w, c["active"], d, label(key), {"el": 0, "interval": 0.35})
			if complex(b, 3):
				# the split breath: three giant cones stream, then the two between them
				var t1: float = w + float(c["active"]) + 1.3
				var t2: float = t1 + 2.0 + 1.2
				for k in [-1, 0, 1]:
					Z.cone(owner, "dragon_cone", m.x, m.y, 900.0, angle + k * 70.0, 34.0, t1, 2.0, d, "Geteilter Atem", {"el": 0})
				for k in [-1, 1]:
					Z.cone(owner, "dragon_cone", m.x, m.y, 900.0, angle + k * 35.0, 34.0, t2, 2.0, d, "Geteilter Atem", {"el": 0})
				extra = t2 + 2.0 - w - float(c["active"])
		"meteor":
			# a rain over about eight seconds that keeps falling round the place she stood
			var count := (6 if ph >= 3 else 4) + 12
			for i in count:
				var a := 30.0 + i * 137.5
				var dist := 0.0 if i == 0 else ((180.0 + 40.0 * (i % 2)) if i < 6 else 160.0 + 260.0 * fposmod(i * 0.618, 1.0))
				var q := inside(sim, hero.x + U.ldx(dist, a), hero.y - 10.0 + U.ldy(dist, a), float(c["radius"]) + 20.0)
				var delay := i * 0.22 if i < 6 else 1.3 + (i - 6) * 0.55
				Z.circle(owner, "dragon_meteor", q.x, q.y, c["radius"], w + delay, 0.55, d, label(key), {"el": 0})
			extra = 1.3 + (count - 7) * 0.55
			if ph >= 2:
				# explosions march from the dragon through her place
				var a2 := U.pdir(b["x"], float(b["y"]) - 10.0, hero.x, hero.y - 10.0)
				var P: Rect2 = sim.map.play
				for i in 12:
					var xx: float = float(b["x"]) + U.ldx(140.0, a2) + U.ldx(92.0 * i, a2)
					var yy: float = float(b["y"]) - 10.0 + U.ldy(140.0, a2) + U.ldy(92.0 * i, a2)
					if not P.grow(-72.0).has_point(Vector2(xx, yy)):
						break
					Z.circle(owner, "dragon_meteor", xx, yy, 72.0, w + i * 0.13, 0.35, d, label(key), {"el": 0})
				if ph >= 3:
					# out, then in: a ring round her place, then its middle
					var cx := hero.x
					var cy := hero.y - 10.0
					Z.ring(owner, "dragon_meteor_ring", cx, cy, 300.0, 125.0, w + 1.2, 0.35, d, label(key), {"el": 0, "hit_once": true, "floor": Hero.HURT_BOSS})
					Z.circle(owner, "dragon_meteor_ring", cx, cy, 149.0, w + 1.2 + 1.15, 0.35, d, label(key), {"el": 0})
		"stomp":
			var board := complex(b, 2)
			if board:
				# meteors strike one colour of the board, its cells burn; the other colour follows when the fire is out
				var pp := Hazards.parity_at(hero.x, hero.y, CELL)
				for half in 2:
					var hit := Z.board(owner, "dragon_meteor_cell", sim.map.play, CELL, pp if half == 0 else 1 - pp,
						w + 0.6 + half * SECOND_DELAY, BOARD_ACTIVE, d, "Brennendes Brett", {"el": 0})
					Z.linger(hit, "dragon_burn_cell", BURN_TIME, d * BURN_SHARE)
			else:
				# three rounds of eruptions round her, 1.4 s apart
				var made: Array = []
				for rd in 3:
					for i in 3:
						var a := 30.0 + i * 137.5 + rd * 61.0
						var dist := 0.0 if i == 0 else 350.0
						var q := inside(sim, hero.x + U.ldx(dist, a), hero.y - 10.0 + U.ldy(dist, a), float(c["radius"]) + 20.0)
						var ok := true
						for o in made:
							if o[0] == rd and q.distance_to(o[1]) < float(c["radius"]) * 2.0 + 24.0:
								ok = false
						if not ok:
							continue
						made.append([rd, q])
						Z.circle(owner, "dragon_magma", q.x, q.y, c["radius"], w + rd * 1.4, 0.55, d, label(key), {"el": 0})
			extra = 2.8
		"slam":
			# the ground wave runs out from its body three times, 1.5 s apart; its first moment hits near the body
			for rep in 3:
				Z.ring(owner, "dragon_slam", body.x, body.y, 45.0, 5.0, w + rep * 1.5, c["active"], d, label(key),
					{"el": 4, "grow_from": 0.0, "grow_to": 320.0, "grow_min": 45.0, "core_r": 80.0, "core_t": 0.12, "interval": 0.35})
			extra = 3.0
		"vortex":
			if not complex(b, 2):
				# three fire tornados roam the field between the dragon and her for eight seconds
				var dirp := U.pdir(b["x"], b["y"], hero.x, hero.y)
				var cxm := lerpf(b["x"], hero.x, 0.6)
				var cym := lerpf(b["y"], hero.y - 10.0, 0.6)
				for i in 3:
					var hh := _hash(i, int(b["cycle"]) + 29) * 0.5 + 0.5
					var sa := dirp + (i - 1) * 58.0
					var st := inside(sim, float(b["x"]) + U.ldx(170.0, sa), float(b["y"]) - 10.0 + U.ldy(140.0, sa), 80.0)
					var path := {"sx": st.x, "sy": st.y, "cx": cxm, "cy": cym, "ax": 150.0 + 70.0 * hh, "ay": 90.0 + 50.0 * hh,
						"wx": 0.42 + 0.16 * i, "wy": 0.55 + 0.12 * hh, "px": i * 2.1 + hh, "py": i * 1.3 + hh * 2.0}
					var tw := Z.circle(owner, "dragon_twister", st.x, st.y, 40.0, w + i * 0.25, 8.0 - i * 0.25, d, "Feuertornado",
						{"el": 0, "hit_once": false, "interval": 0.5, "floor": 0.0})
					tw["follow"] = _twister_path.bind(sim, tw, path)
				extra = 8.0 - float(c["active"])
			else:
				# six rings close in from outside, one wide band and two narrow ones, each with its own opening
				var bands := [110.0, 46.0, 46.0, 110.0, 46.0, 46.0]
				var ga := U.pdir(b["x"], b["y"], hero.x, hero.y) + 180.0
				for ri in 6:
					var band: float = bands[ri]
					Z.ring(owner, "dragon_fire_ring", body.x, body.y, 900.0 + band, 900.0, w + ri * 1.5, 4.2, d * 0.8, "Feuerring",
						{"el": 0, "grow_from": 900.0 + band, "grow_to": 150.0 + band, "band": band, "hit_once": true, "interval": 99.0,
						"gap_w": 70.0, "gap_a": ga + ri * 137.0, "floor": Hero.HURT_BOSS})
				extra = 5.0 * 1.5 + 4.2 - float(c["active"])
				# the ring that runs out from its body
				Z.ring(owner, "dragon_vortex", body.x, body.y, 100.0, 60.0, w, c["active"], d, label(key),
					{"el": 0, "grow_from": 100.0, "grow_to": 310.0, "interval": 0.35})
			if ph == 4:
				b["combo"] = {"x": m.x, "y": m.y, "angle": angle, "fired": false}
		"void", "volley", "wind":
			var wp: Array = _wave_plan(b, key)
			extra = int(wp[0]) * float(wp[1]) + 0.3 - float(c["active"])
	b["cfg"] = c
	b["cast_key"] = key
	sim.bosses.windup(b, key, w, float(c["active"]) + maxf(0.0, extra))
	sim.emit({"t": "boss_cast", "hid": owner, "key": key, "x": b["x"], "y": b["y"], "warning": w})

## The roaming path of a tornado (dragon_twisters_move): it stands where it forms, then moves into a wandering figure.
static func _twister_path(sim, h: Dictionary, p: Dictionary) -> Vector2:
	var ta := maxf(0.0, float(h["age"]) - float(h["warning"]))
	var k := clampf(ta / 2.0, 0.0, 1.0)
	k = k * k * (3.0 - 2.0 * k)
	var rx: float = float(p["cx"]) + float(p["ax"]) * sin(float(p["wx"]) * ta + float(p["px"]))
	var ry: float = float(p["cy"]) + float(p["ay"]) * sin(float(p["wy"]) * ta + float(p["py"]))
	return inside(sim, lerpf(p["sx"], rx, k), lerpf(p["sy"], ry, k), 60.0)

## The steps of its own: a plain strike (gust: a fan of fire from its jaws, rift: the ground tears open through her
## place and burns on) or the task to remember.
func step_extra(sim, b: Dictionary, s: Dictionary) -> bool:
	if b["dying"] or not s["a"] in ["strike", "task"]:
		return false
	var hero: Hero = sim.hero
	var Z: Hazards = sim.hazards
	var owner: int = b["hid"]
	look(b, U.pdir(b["x"], b["y"], hero.x, hero.y))
	b["combo"] = {}
	b["waves"] = 0
	if s["a"] == "task":
		return _recall(sim, b, 4 if int(b["phase"]) >= 3 else 3)
	var d := dmg(b, config("volley", b["phase"])["damage"])
	var t := Vector2(hero.x, hero.y - Hazards.FEET)
	if s["k"] == "gust":
		var w := warn(b, GUST[2], 0.5)
		var m := mouth(b)
		b["aim"] = _toward(b, m, hero)
		b["cfg"] = {"warning": w, "active": 0.35, "damage": d}
		Z.cone(owner, "dragon_gust", m.x, m.y, GUST[0], b["aim"], GUST[1], w, 0.35, d, "Feuerstoss", {"el": 0, "hit_once": true})
		return strike_now(sim, b, "gust", w, 0.35)
	var w := warn(b, RIFT[2], 0.55)
	var o := Vector2(b["x"], float(b["y"]) - Hazards.FEET)
	var a := U.pdir(o.x, o.y, t.x, t.y)
	b["aim"] = a
	b["cfg"] = {"warning": w, "active": 0.3, "damage": d}
	var from := o + Vector2(U.ldx(95.0, a), U.ldy(95.0, a))
	if from.distance_to(t) > RIFT[0] * 0.6:                      # it always runs through her place and on
		from = t - Vector2(U.ldx(RIFT[0] * 0.6, a), U.ldy(RIFT[0] * 0.6, a))
	var h := Z.line(owner, "dragon_rift", from.x, from.y, from.x + U.ldx(RIFT[0], a), from.y + U.ldy(RIFT[0], a), RIFT[1], w, 0.3, d, "Glutriss",
		{"el": 0, "hit_once": true})
	Z.linger(h, "dragon_rift_burn", RIFT[3], d * RIFT_SHARE, 0.45)
	return strike_now(sim, b, "rift", w, 0.3)

## Gemerkte Glut: near it or far from it, `many` times, never three of a kind in a row. First each is only shown, then
## they burn in the same order. In a cauldron near and far are the middle and the rim of the cauldron.
func _recall(sim, b: Dictionary, many: int) -> bool:
	var rng := chance(sim, b)
	var c := Vector2(b["x"], float(b["y"]) - Hazards.FEET)
	var near: float = RECALL["near"]
	if b["cage"] != null:
		c = Vector2(b["cage"]["x"], float(b["cage"]["y"]) - Hazards.FEET)
		near = minf(near, Bosses.cage_radius(b) * 0.55)
	var d := dmg(b, config("slam", b["phase"])["damage"])
	var show_t: float = RECALL["show"]
	var first: float = 0.35 + many * show_t + float(RECALL["wait"])
	var order: Array[bool] = []
	for i in many:
		var inner := rng.randf() < 0.5
		if i >= 2 and order[i - 1] == inner and order[i - 2] == inner:
			inner = not inner
		if i == many - 1 and order.count(inner) == i:            # at least one change
			inner = not inner
		order.append(inner)
		show(b, 0.35 + i * show_t, show_t * 0.86, {"shape": "circle" if inner else "ring", "x": c.x, "y": c.y, "r": near if inner else RECALL["far"],
			"inner": 0.0 if inner else near, "mat": "fire"})
		var at := first + i * float(RECALL["step"])
		var o := {"el": 0, "hit_once": true, "lead": RECALL["lead"], "plan": true}
		if inner:
			sim.hazards.circle(b["hid"], "dragon_recall", c.x, c.y, near, at, 0.3, d, "Gemerkte Glut", o)
		else:
			sim.hazards.ring(b["hid"], "dragon_recall", c.x, c.y, RECALL["far"], near, at, 0.3, d, "Gemerkte Glut", o)
	b["order"] = order
	b["cfg"] = {"warning": first, "active": many * float(RECALL["step"]), "damage": d}
	return task_now(sim, b, first, (many - 1) * float(RECALL["step"]) + 0.4, "Gemerkte Glut")

static func _wave_plan(b: Dictionary, key: String) -> Array:
	if key == "void":
		return [20 if b["phase"] >= 3 else 16, 0.5]
	return WAVES[key]

## A bite at its jaws or a sweep of its tail (dragon_melee_try), between two steps of the script.
func interject(sim, b: Dictionary) -> bool:
	if float(b.get("melee_cd", 0.0)) > 0.0 or float(b.get("close_t", 0.0)) < MELEE_CLOSE:
		return false
	var hero: Hero = sim.hero
	var n: int = b.get("melee_n", 0)
	var behind := n % 2 == 1
	var kind := "tail" if behind else "bite"
	var k: Dictionary = MELEE[kind]
	b["melee_n"] = n + 1
	look(b, U.pdir(b["x"], b["y"], hero.x, hero.y))
	var reach := (-95.0 if behind else 85.0) * S
	var ox: float = float(b["x"]) + U.ldx(reach, b["dir"])
	var oy: float = float(b["y"]) - (70.0 if behind else 40.0) * S + U.ldy(reach, b["dir"])
	var d := dmg(b, config("arc", b["phase"])["damage"])
	var a := U.pdir(ox, oy, hero.x, hero.y - Hero.CORE_H)
	sim.hazards.cone(b["hid"], "dragon_" + kind, ox, oy, k["radius"], a, k["span"], k["warning"], k["active"], d,
		"Schweifhieb" if behind else "Biss", {"interval": 0.35})
	b["melee_cd"] = MELEE_COOLDOWN
	b["close_t"] = 0.0
	b["cfg"] = {"warning": k["warning"], "active": k["active"], "damage": d}
	b["aim"] = a
	sim.bosses.windup(b, kind, k["warning"], k["active"], "Schweifhieb" if behind else "Biss")
	sim.emit({"t": "boss_cast", "hid": b["hid"], "key": kind, "x": b["x"], "y": b["y"], "warning": k["warning"]})
	return true

func release(sim, b: Dictionary) -> void:
	sim.emit({"t": "boss_release", "hid": b["hid"], "key": b["cast_key"], "x": b["x"], "y": b["y"]})

## Its own clocks (dragon_encounter_tick): the timer of bite and tail, how long she stands at its jaws, its pressure.
func tick(sim, b: Dictionary) -> void:
	var hero: Hero = sim.hero
	b["melee_cd"] = maxf(0.0, float(b.get("melee_cd", 0.0)) - U.DT)
	var dist := U.pdist(b["x"], b["y"], hero.x, hero.y)
	b["close_t"] = float(b.get("close_t", 0.0)) + U.DT if dist < MELEE_RANGE else 0.0
	# bc_pressure: it hurries when she keeps away (with a band between going far and coming back)
	var far: bool = b.get("far", false)
	if far and dist < FAR_EXIT:
		far = false
	elif not far and dist > FAR_DISTANCE:
		far = true
	b["far"] = far
	b["pressure"] = clampf((dist - FAR_EXIT) / FAR_SPAN, 0.25, 1.0) if far else 0.0

## The logic of the running attack (dragon_encounter_move): bullet waves, the combo, the head that follows the burning
## pass; between attacks it walks to a place beside her.
func move(sim, b: Dictionary) -> void:
	var hero: Hero = sim.hero
	var st: String = b["state"]
	var key: String = b["cast_key"]
	var fire := breath(sim, b)
	# between two passes the jaws stay open
	b["fire"] = not fire.is_empty() and (Hazards.is_active(fire) or (st != "windup" and float(fire["warning"]) - float(fire["age"]) < 0.6))
	if b["fire"]:
		b["fire_a"] = fire["angle"]
	if st == "active":
		var age: float = b["state_age"]
		var combo: Dictionary = b.get("combo", {})
		if not combo.is_empty() and not combo["fired"]:
			combo["fired"] = true
			_bullets(sim, b, combo["x"], combo["y"], combo["angle"], 3, 24.0, 190.0, dmg(b, 18.0), false, Shots.FAM_DARK)
		if key in ["void", "volley", "wind"]:
			var wp: Array = _wave_plan(b, key)
			var c: Dictionary = b["cfg"]
			var m := mouth(b)
			var nw: int = b["waves"]
			if age >= nw * float(wp[1]) and nw < int(wp[0]):
				var fam := Shots.FAM_WIND if key == "wind" else Shots.FAM_DARK
				if key == "void" and nw % 3 == 2:
					# a turning ring of twelve orbs, 30 degrees apart
					_bullets(sim, b, m.x, m.y, float(b["aim"]) + nw * 13.0, 12, 30.0, 150.0, c["damage"], false, fam)
				else:
					var count: int = (3 if nw % 2 == 0 else 5) if key == "volley" else 3
					count += int(b["scaling"]["projectiles"])
					if key == "void":
						b["aim"] = U.pdir(m.x, m.y, hero.x, hero.y)      # aimed fans follow her
						look(b, U.pdir(b["x"], b["y"], hero.x, hero.y))
					_bullets(sim, b, m.x, m.y, b["aim"], count, 18.0 if key == "void" else 13.0, 170.0 if key == "wind" else 220.0,
						c["damage"], key == "volley" and nw % 2 == 0, fam)
				b["waves"] = nw + 1
	elif st == "intro":
		look(b, U.pdir(b["x"], b["y"], hero.x, hero.y))
	elif st == "recovery":
		var tx := hero.x + (245.0 if hero.x < b["x"] else -245.0)
		var ty := hero.y + 200.0
		var dir := U.pdir(b["x"], b["y"], tx, ty)
		var v := 65.0 + FAR_SPEED * float(b.get("pressure", 0.0))
		var P: Rect2 = sim.map.play
		var nx := clampf(float(b["x"]) + U.ldx(v, dir) * U.DT, P.position.x + 140.0, P.end.x - 140.0)
		var ny := clampf(float(b["y"]) + U.ldy(v, dir) * U.DT, P.position.y + 140.0, P.end.y - 24.0)
		var q: Vector2 = sim.map.resolve(nx, ny, 40.0)
		b["walk"] = q.distance_to(Vector2(b["x"], b["y"])) > 0.05
		b["x"] = q.x
		b["y"] = q.y
		if fire.is_empty():
			look(b, dir if b["walk"] else U.pdir(b["x"], b["y"], hero.x, hero.y))      # it goes where it looks
	if st != "recovery":
		b["walk"] = false

## A fan of bullets (dragon_encounter_bullets): with an even count the fan is shifted by half a spacing, alternating
## from wave to wave, so one bullet always flies at the aim; parallel bullets fly side by side, 46 apart.
func _bullets(sim, b: Dictionary, x: float, y: float, angle: float, count: int, spacing: float, speed: float, damage: float,
		parallel: bool, fam: int) -> void:
	speed *= float(b["scaling"]["projectile_speed"])
	var nw: int = b.get("waves", 0)
	var shift := ((0.5 if nw % 2 == 0 else -0.5) * spacing) if (not parallel and count % 2 == 0) else 0.0
	for i in count:
		var dir := angle + (0.0 if parallel else (i - (count - 1) * 0.5) * spacing + shift)
		var off := (i - (count - 1) * 0.5) * 46.0 if parallel else 0.0
		sim.shots.single(b["hid"], x + U.ldx(off, angle + 90.0), y + U.ldy(off, angle + 90.0) - Hero.CORE_H, dir, speed, damage, fam, BULLET_LIFE)
	sim.emit({"t": "boss_shots", "hid": b["hid"], "x": x, "y": y, "fam": fam})
