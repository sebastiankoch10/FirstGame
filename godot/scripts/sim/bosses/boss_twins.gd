extends BossDef
## Die Zwillingshexen (bv2_attack_profile "twins", bv2_encounter_attack_begin, bv2_encounter_release,
## bv2_encounter_twins_positions, bv2_encounter_update_links, bv2_encounter_move and dult_timeline_kind "tw" of the
## GameMaker version): a fire witch and an ice witch with one shared life, their formations round the heroine, nine
## attacks of fire and ice and their written fight in four phases (75 / 50 / 25 % of their life). Every attack is made of
## the shared blocks (Hazards, the single shot of Shots); numbers and order come unchanged from GameMaker. The fire
## witch is the fight's own place (b x, y); the ice witch flies at b["ice"]; both are parts of its body, so a blow meets
## the one nearer to the heroine. In the 3D world their beams and shots leave the ground below their hands, as the
## dragon's breath (GameMaker: the hand of the flat picture, hover + 60 above the feet).
## Since 25.12.2026 (user; Boss-Design E6) their fight mixes Path of Exile 2 and Final Fantasy XIV: plain strikes (the
## frost lance, the lash of fire, both together), then a great attack with its name bar, then a pause to strike back.
## What the ice witch freezes stands as a wall of crystals (walls): it stops the heroine, and only fire breaks it. Their
## task is "carry the impact away": a fire falls where she stands, so she takes it to where it does no harm, and in the
## Brennender Froststoss to the ring of ice that holds her. Every blow of a task has the damage of its attack.

const HAND_AHEAD := 22.0                  # bv2_twins_origin: the hand with torch or staff, 22 ahead and 8 deep
const HAND_DEEP := 8.0
const HAND_H := 60.0                      # the hand over the hovering feet
const HOVER := 60.0                       # the fire witch flies 60 above the ground, the ice witch 80
const HOVER_ICE := 80.0
const FAR_DISTANCE := 420.0               # bc_pressure: far_distance, far_exit, far_span, far_follow_twins, far_recovery_cut
const FAR_EXIT := 330.0
const FAR_SPAN := 520.0
const FAR_FOLLOW := 1.0
const FAR_CUT := 0.45
const TURN := 0.24
const EDGE_X := 80.0                      # bv2_encounter_twins_positions: their room edges (x, top, bottom)
const EDGE_TOP := 225.0
const EDGE_BOTTOM := 48.0
const INTRO_TIME := 1.7                   # bv2_encounter_init: the entry of the witches and the behemoth
const SALVO_SPEED: Array[float] = [175.0, 225.0]   # bv2_encounter_release: fire, ice
const SALVO_SPREAD := 14.0
const SALVO_LIFE := 4.5
const CELL := 118.0                       # bc_config().cell
const BEAM := 2600.0                      # bc_config().beam_length: longer than any view
const IMPACT := 0.25                      # bc_board_config: impact_active, strafe_*
const STRAFE_LEAD := 0.75
const STRAFE_STEP := 0.5
const STRAFE_STEP_FAST := 0.42
const STRAFE_DASH := 0.14
const STRAFE_LINGER := 1.5
const STRAFE_SHARE := 0.4
const STRAFE_LENGTH := 1500.0
const ICE_R := 20.0                       # half the thickness of a wall of ice
const ICE_STEP := 26.0                    # one crystal of it every so far
const ICE_LEAP := 60.0                    # a leap of more than this in one step passes a wall (a blink)
const LANCE := [520.0, 46.0, 0.62, 2.8]   # the frost lance: length, width, warning, how long its wall stands
const LASH := [340.0, 46.0, 0.72]         # the lash of fire: reach, span, warning
const PINCER := [86.0, 1.35]              # both: how far beside her the two walls rise, when the fire runs between them
const CARRY_LOCK := 0.55                  # a carried impact stays where she was this long before it falls
const CARRY_STEP := 1.1                   # from one carried impact to the next
const EMBERS := 5.0                       # the ground it leaves burning
const CAGE := [168.0, 0.55, 1.7]          # Brennender Froststoss: radius of the ring of ice, when it rises, how long after the fire the blast comes
## What of theirs burns and so breaks the ice it touches.
const BURNS := ["twins_meteor", "twins_brand", "twins_lash", "twins_fire_spiral", "twins_fire_cross", "twins_fire_flood", "twins_fire_nova", "twins_strafe_fire", "twins_blast", "twins_dual_nova"]
## bv2_attack_profile "twins": warning, active, damage, the formation they fly while it runs.
const PROFILE := {
	"salvo": [0.55, 1.1, 14.0, "eight"], "ring": [1.2, 2.4, 22.0, "circle"], "rain": [1.4, 1.8, 25.0, "cross"],
	"link": [1.3, 2.7, 22.0, "split"], "spirals": [1.5, 2.7, 24.0, "circle"], "cross": [1.4, 2.0, 28.0, "cross"],
	"frost": [1.5, 2.5, 36.0, "dive"], "flood": [1.45, 3.0, 22.0, "split"], "nova": [1.6, 3.1, 40.0, "eight"]}

## The new course (25.12.2026) let the bot lose a little less life than the old one; the user wants them as hard as
## before (click, 25.12.2026). Measured with tests/bench.gd mode=boss hurt, 36 fights each: 15.8 lives before, 15.1 now.
const FORCE := 1.2

static func dmg(b: Dictionary, base: float) -> float:
	return BossDef.dmg(b, base) * FORCE

func _init() -> void:
	id = "twins"
	name = "DIE ZWILLINGSHEXEN"
	base_hp = 13000.0
	radius = 35.0
	height = 135.0
	contact = 0.0
	main = true
	enrage_name = "Ewige Sonnenwende"
	death = 1.5
	intro = INTRO_TIME
	abilities = [["salvo", "Doppelte Geschosssalve"], ["ring", "Rotierender Feuer-Eis-Ring"], ["rain", "Meteoriten und Eissplitterregen"],
		["link", "Verbindungsstrahl"], ["spirals", "Dualer Spiralwirbel"], ["cross", "Kreuzschlag-Strahlen"],
		["frost", "Brennender Froststoss"], ["flood", "Vereinigte Zonenflut"], ["nova", "Duale Nova"]]

	mats = ["fire", "ice"]

## After a plain strike they are quick, after a great attack they pause.
func rest(b: Dictionary) -> float:
	if b["cast_key"] == "strike":
		return 0.4
	return super.rest(b) * (1.0 - FAR_CUT * float(b.get("pressure", 0.0)))

## The written fight: every task first alone, later together with another.
func timeline(_b: Dictionary, phase: int) -> Dictionary:
	match phase:
		2:
			return {"loop": 1, "steps": [
				{"a": "say", "text": "Phase 2 - Kreuzfeuer", "phase": true},
				{"a": "arena", "r": 360.0, "dur": 16.0, "say": "Kessel aus Feuer und Eis"},
				{"a": "attack", "k": "spirals", "cut": 3.0},
				{"a": "attack", "k": "cross"},
				{"a": "rest", "t": 1.5},
				{"a": "strike", "k": "lash"},
				{"a": "strike", "k": "pincer"},
				{"a": "attack", "k": "flood", "cut": 2.0},
				{"a": "attack", "k": "salvo"},
				{"a": "rest", "t": 1.6},
				{"a": "strike", "k": "lance"},
				{"a": "attack", "k": "ring", "cut": 0.6},
				{"a": "attack", "k": "rain", "form": 0},
				{"a": "rest", "t": 1.6},
				{"a": "strike", "k": "pincer"},
				{"a": "attack", "k": "link", "say": "Gebundene Zwillinge"},
				{"a": "rest", "t": 1.6}]}
		3:
			return {"loop": 1, "steps": [
				{"a": "say", "text": "Phase 3 - Vereinigung", "phase": true},
				{"a": "attack", "k": "frost", "say": "Brennender Frost"},
				{"a": "rest", "t": 1.5},
				{"a": "strike", "k": "pincer"},
				{"a": "attack", "k": "rain"},
				{"a": "rest", "t": 1.4},
				{"a": "arena", "r": 340.0, "dur": 18.0, "to": 270.0, "say": "Sonnenwende"},
				{"a": "attack", "k": "spirals", "cut": 2.5},
				{"a": "attack", "k": "cross", "cut": 2.0},
				{"a": "attack", "k": "nova"},
				{"a": "rest", "t": 1.6},
				{"a": "strike", "k": "lance"},
				{"a": "strike", "k": "lash"},
				{"a": "attack", "k": "flood", "cut": 2.0},
				{"a": "attack", "k": "ring"},
				{"a": "rest", "t": 1.6}]}
		4:
			return {"loop": 2, "steps": [
				{"a": "say", "text": "Phase 4 - Ewige Zwillinge", "phase": true},
				{"a": "arena", "r": 400.0, "dur": 150.0, "to": 230.0, "keep": true},
				{"a": "attack", "k": "nova", "cut": 2.0, "say": "Doppelte Nova"},
				{"a": "attack", "k": "cross", "cut": 1.5},
				{"a": "rest", "t": 1.3},
				{"a": "strike", "k": "pincer"},
				{"a": "attack", "k": "frost"},
				{"a": "attack", "k": "spirals", "cut": 2.0},
				{"a": "attack", "k": "flood", "cut": 1.5},
				{"a": "rest", "t": 1.4},
				{"a": "strike", "k": "lance"},
				{"a": "strike", "k": "lash"},
				{"a": "attack", "k": "link"},
				{"a": "attack", "k": "salvo"},
				{"a": "rest", "t": 1.3}]}
	return {"loop": 1, "steps": [
		{"a": "say", "text": "Phase 1 - Zwei Flammen", "phase": true},
		{"a": "strike", "k": "lance"},
		{"a": "strike", "k": "lash"},
		{"a": "attack", "k": "salvo"},
		{"a": "attack", "k": "ring", "say": "Ring der Gegensaetze"},
		{"a": "rest", "t": 1.6},
		{"a": "strike", "k": "lash"},
		{"a": "strike", "k": "pincer"},
		{"a": "attack", "k": "rain"},
		{"a": "rest", "t": 1.8},
		{"a": "strike", "k": "lance"},
		{"a": "attack", "k": "link"},
		{"a": "rest", "t": 1.6}]}

# ---------------------------------------------------------------- their bodies

## Where a witch stands (0 fire, 1 ice).
static func witch(b: Dictionary, w: int) -> Vector2:
	return Vector2(b["x"], b["y"]) if w == 0 else b["ice"]

## bv2_facing_angle: each witch looks toward her in steps of 45 degrees.
static func facing_of(p: Vector2, hero: Hero) -> float:
	return fposmod(U.gm_round(U.pdir(p.x, p.y, hero.x, hero.y) / 45.0) * 45.0, 360.0)

## The ground below a witch's hand (bv2_twins_origin), on the level of the blocks.
static func hand(b: Dictionary, w: int) -> Vector2:
	var p := witch(b, w)
	var a: float = b["dir"] if w == 0 else b["dir_ice"]
	return Vector2(p.x + U.ldx(HAND_AHEAD, a), p.y - Hazards.FEET + U.ldy(HAND_DEEP, a))

## How high a witch's hand is over that ground (hover + HAND_H).
static func hand_height(b: Dictionary, w: int) -> float:
	return (float(b["hover"]) if w == 0 else float(b["hover_ice"])) + HAND_H

func setup(sim, b: Dictionary) -> void:
	var hero: Hero = sim.hero
	var P: Rect2 = sim.map.play
	b["ice"] = Vector2(clampf(float(b["x"]) + 180.0, P.position.x + EDGE_X, P.end.x - EDGE_X), b["y"])   # boss_twin_create
	b["parts"] = [[b["x"], b["y"], radius], [b["ice"].x, b["ice"].y, radius]]
	_fresh(sim, b)
	b["dir"] = facing_of(witch(b, 0), hero)
	b["dir_ice"] = facing_of(witch(b, 1), hero)
	b["facing_ice"] = 1.0

## Their own state at the start of an attempt (bv2_encounter_init).
func _fresh(sim, b: Dictionary) -> void:
	var hero: Hero = sim.hero
	b["center"] = Vector2(hero.x, hero.y - Hazards.FEET)
	b["chase"] = Vector2(hero.x, hero.y)
	b["target"] = Vector2(hero.x, hero.y - Hazards.FEET)
	b["formation"] = "eight"
	b["form_age"] = 0.0
	b["hover"] = HOVER
	b["hover_ice"] = HOVER_ICE
	b["spin_a0"] = 0.0
	b["spin_speed"] = 40.0
	b["strafe"] = []
	b["snap"] = [false, false]
	b["links"] = []
	b["spirals"] = []
	b["far"] = false
	b["pressure"] = 0.0
	b["turn"] = 0.0
	b["turn_ice"] = 0.0
	b["walls"] = []
	b["was"] = Vector2(hero.x, hero.y - Hazards.FEET)

func reset(sim, b: Dictionary) -> void:
	_fresh(sim, b)

## Their own clocks: where they look, the turn of their bodies, the pressure when she keeps away from their middle
## (bv2_encounter_tick, bc_pressure with bc_boss_distance of the twins).
func tick(sim, b: Dictionary) -> void:
	var hero: Hero = sim.hero
	b["form_age"] += U.DT
	b["turn"] = maxf(0.0, float(b["turn"]) - U.DT)
	b["turn_ice"] = maxf(0.0, float(b["turn_ice"]) - U.DT)
	if not b["dying"]:
		b["dir"] = facing_of(witch(b, 0), hero)
		b["dir_ice"] = facing_of(witch(b, 1), hero)
	var mid := (witch(b, 0) + witch(b, 1)) * 0.5
	var dist := U.pdist(mid.x, mid.y, hero.x, hero.y)
	var far: bool = b["far"]
	if far and dist < FAR_EXIT:
		far = false
	elif not far and dist > FAR_DISTANCE:
		far = true
	b["far"] = far
	b["pressure"] = clampf((dist - FAR_EXIT) / FAR_SPAN, 0.25, 1.0) if far else 0.0
	_ice_step(sim, b)

# ---------------------------------------------------------------- the walls of ice

## A wall of crystals along the points p: it runs up from the first to the last within `run` seconds from the clock
## `start` on and stands until `until`. What stands on it when it rises is pushed to its side.
static func raise_ice(b: Dictionary, p: PackedVector2Array, start: float, run: float, until: float) -> Dictionary:
	var gone := PackedByteArray()
	gone.resize(p.size())
	b["ice_n"] = int(b.get("ice_n", 0)) + 1
	var w := {"id": b["ice_n"], "p": p, "start": start, "run": run, "until": until, "gone": gone}
	b["walls"].append(w)
	return w

static func along(a: Vector2, e: Vector2) -> PackedVector2Array:
	var n := maxi(1, int(roundf(a.distance_to(e) / ICE_STEP)))
	var out := PackedVector2Array()
	for i in n + 1:
		out.append(a.lerp(e, float(i) / n))
	return out

static func round_about(c: Vector2, r: float) -> PackedVector2Array:
	var n := int(roundf(TAU * r / ICE_STEP))
	var out := PackedVector2Array()
	for i in n + 1:                                # the first again at the end: the ring is closed
		out.append(c + Vector2(U.ldx(r, 360.0 * i / n), U.ldy(r, 360.0 * i / n)))
	return out

static func stands(b: Dictionary, w: Dictionary, i: int) -> bool:
	var n: int = w["p"].size()
	return i >= 0 and i < n and w["gone"][i] == 0 and float(b["clock"]) < float(w["until"]) \
		and float(b["clock"]) >= float(w["start"]) + float(w["run"]) * i / maxf(1.0, n - 1.0)

## Fire that burns now breaks what it touches; what is left holds the heroine.
func _ice_step(sim, b: Dictionary) -> void:
	var walls: Array = b["walls"]
	var hero: Hero = sim.hero
	var at := Vector2(hero.x, hero.y - Hazards.FEET)
	if b["dying"]:
		walls.clear()
	for k in range(walls.size() - 1, -1, -1):
		if float(b["clock"]) > float(walls[k]["until"]) + 0.5:
			walls.remove_at(k)
	if walls.is_empty():
		b["was"] = at
		return
	for h in sim.hazards.list:
		if int(h["owner"]) == int(b["hid"]) and h["kind"] in BURNS and Hazards.is_active(h):
			_melt(sim, b, h)
	var held := _hold(b, b["was"], at)
	if held != at:
		var q: Vector2 = sim.map.resolve(held.x, held.y + Hazards.FEET, Hero.BODY_R)
		hero.x = q.x
		hero.y = q.y
		at = Vector2(q.x, q.y - Hazards.FEET)
	b["was"] = at

func _melt(sim, b: Dictionary, h: Dictionary) -> void:
	var broke := PackedVector2Array()
	h = h.duplicate()                              # a crystal is thicker than a point
	h["r"] = float(h["r"]) + ICE_R
	h["width"] = float(h["width"]) + ICE_R
	for w in b["walls"]:
		var p: PackedVector2Array = w["p"]
		for i in p.size():
			if stands(b, w, i) and Hazards.contains(h, p[i].x, p[i].y):
				w["gone"][i] = 1
				broke.append(p[i])
	if broke.size() > 0:
		sim.emit({"t": "boss_ice_break", "hid": b["hid"], "points": broke, "x": broke[0].x, "y": broke[0].y})

## Where she is after the walls held her on her way from `was` to `at` (the level of the blocks).
static func _hold(b: Dictionary, was: Vector2, at: Vector2) -> Vector2:
	var leapt := was.distance_to(at) > ICE_LEAP
	for w in b["walls"]:
		var p: PackedVector2Array = w["p"]
		for i in p.size():
			if not stands(b, w, i):
				continue
			var a := p[i]
			var e := p[i + 1] if stands(b, w, i + 1) else a
			var q := a if e == a else Geometry2D.get_closest_point_to_segment(at, a, e)
			var crossed: bool = not leapt and e != a and Geometry2D.segment_intersects_segment(was, at, a, e) != null
			if not crossed and at.distance_to(q) >= ICE_R:
				continue
			var from := a if e == a else Geometry2D.get_closest_point_to_segment(was, a, e)
			var side := at - q if leapt else was - from
			if side.length() < 0.01:
				side = Vector2(-(e - a).y, (e - a).x) if e != a else Vector2.DOWN
			at = q + side.normalized() * (ICE_R + 0.01)
	return at

## Their flight (bv2_encounter_move): between the attacks the middle of their formation follows her, faster when she
## keeps away; the formation of the attack or of the pause, then the beams and fields that ride with them.
func move(sim, b: Dictionary) -> void:
	var hero: Hero = sim.hero
	var st: String = b["state"]
	if st == "recovery" or st == "intro":
		var blend := 1.0 - exp(-(0.7 + FAR_FOLLOW * float(b["pressure"])) * U.DT)
		b["center"] = (b["center"] as Vector2).lerp(Vector2(hero.x, hero.y - Hazards.FEET), blend)
		if st == "recovery":
			var c := int(b["cycle"]) % 3
			b["formation"] = "follow" if c == 0 else ("eight" if c == 1 else "circle")
	_positions(sim, b)
	_ride(b)
	b["parts"] = [[b["x"], b["y"], radius], [b["ice"].x, b["ice"].y, radius]]

## bv2_encounter_twins_positions: where the formation wants each witch; they glide there (a pass of the fly-through is
## exact, the way to the next lane fast).
func _positions(sim, b: Dictionary) -> void:
	var hero: Hero = sim.hero
	var c: Vector2 = b["center"]
	var t := float(b["clock"]) * 0.65
	var f := c + Vector2(-200.0, 0.0)
	var i := c + Vector2(200.0, 0.0)
	var fa: float = b["form_age"]
	var dt := U.DT
	match String(b["formation"]):
		"eight":
			f = c + Vector2(cos(t) * 215.0, sin(t * 2.0) * 105.0)
			i = c + Vector2(-cos(t) * 215.0, sin(t * 2.0) * 105.0 + 22.0)
		"circle":
			f = c + Vector2(cos(t) * 210.0, sin(t) * 145.0)
			i = c + Vector2(-cos(t) * 210.0, -sin(t) * 145.0)
		"cross":
			var k := sin(t * 0.8)
			f = c + Vector2(k * 220.0, k * 115.0)
			i = c + Vector2(-k * 220.0, k * 115.0)
		"dive":
			var p := clampf(float(b["attack_age"]) / maxf(0.1, float(b["warning"])), 0.0, 1.0)
			f = Vector2(c.x - lerpf(215.0, 105.0, p), c.y - 100.0 + 140.0 * p)
			i = Vector2(c.x + lerpf(215.0, 105.0, p), f.y)
			b["hover"] = HOVER + sin(p * PI) * 140.0
			b["hover_ice"] = HOVER_ICE + sin(p * PI) * 140.0
		"split":
			var a := sin(fa * 0.55) * 24.0
			f = c + Vector2(U.ldx(225.0, 180.0 + a), U.ldy(150.0, 180.0 + a))
			i = c + Vector2(U.ldx(225.0, a), U.ldy(150.0, a))
		"spin":
			# both circle the announced place on opposite sides: the beam between them sweeps across it
			var sa: float = float(b["spin_a0"]) + fa * float(b["spin_speed"])
			var s := (b["target"] as Vector2) + Vector2(0.0, Hazards.FEET)
			f = s + Vector2(U.ldx(235.0, sa), U.ldy(160.0, sa))
			i = s + Vector2(U.ldx(235.0, sa + 180.0), U.ldy(160.0, sa + 180.0))
		"strafe":
			# each waits at the start of her next lane (at the edge of the view, so she sees where it comes from), crosses
			# it in STRAFE_DASH exactly when it ignites, then hurries on
			var sage: float = b["attack_age"]
			var snap := [false, false]
			for w in 2:
				var nxt := {}
				for q in b["strafe"]:
					if (0 if q["row"] else 1) == w and sage < float(q["t"]) + STRAFE_DASH:
						nxt = q
						break
				if nxt.is_empty():
					continue
				var m: Vector2 = (nxt["a"] + nxt["b"]) * 0.5
				var su := Vector2(signf(nxt["b"].x - nxt["a"].x), signf(nxt["b"].y - nxt["a"].y))
				var reach := 450.0 if nxt["row"] else 255.0
				var dp := clampf((sage - float(nxt["t"])) / STRAFE_DASH, 0.0, 1.0)
				if sage >= float(nxt["t"]):
					snap[w] = true
				var at := (m - su * reach).lerp(m + su * reach, dp)
				if w == 0:
					f = at
				else:
					i = at
			b["snap"] = snap
		"follow":
			f = Vector2(hero.x - 180.0, hero.y - 65.0)
			i = (b["chase"] as Vector2) + Vector2(180.0, 65.0)
			b["chase"] = (b["chase"] as Vector2).lerp(Vector2(hero.x, hero.y), 1.0 - exp(-1.6 * dt))
	if b["formation"] != "dive":
		b["hover"] = HOVER + sin(float(b["clock"]) * 2.8) * 7.0
		b["hover_ice"] = HOVER_ICE + sin(float(b["clock"]) * 2.8 + PI) * 7.0
	var blend := 1.0 - exp(-3.2 * dt)
	var bf := blend
	var bi := blend
	if b["formation"] == "strafe":
		var hurry := 1.0 - exp(-10.0 * dt)
		bf = 1.0 if b["snap"][0] else hurry
		bi = 1.0 if b["snap"][1] else hurry
	var P: Rect2 = sim.map.play
	var lo := Vector2(P.position.x + EDGE_X, P.position.y + EDGE_TOP)
	var hi := Vector2(P.end.x - EDGE_X, P.end.y - EDGE_BOTTOM)
	var nf := Vector2(b["x"], b["y"]).lerp(f, bf).clamp(lo, hi)
	var ni := (b["ice"] as Vector2).lerp(i, bi).clamp(lo, hi)
	b["x"] = nf.x
	b["y"] = nf.y
	b["ice"] = ni
	var face := -1.0 if hero.x < nf.x else 1.0
	var face_ice := -1.0 if hero.x < ni.x else 1.0
	if face != float(b["facing"]):
		b["turn"] = TURN
	if face_ice != float(b["facing_ice"]):
		b["turn_ice"] = TURN
	b["facing"] = face
	b["facing_ice"] = face_ice

## bv2_encounter_update_links: the beams hang between their hands (or run from a hand far through the announced place),
## the two spiral fields circle the middle of the formation.
func _ride(b: Dictionary) -> void:
	var t: Vector2 = b["target"]
	for rec in b["links"]:
		var h: Dictionary = rec["h"]
		var mode: String = rec["mode"]
		var o := hand(b, 1 if mode == "ice_cross" else 0)
		var e := hand(b, 1)
		if mode == "fire_cross" or mode == "ice_cross":
			var aim := U.pdir(o.x, o.y, t.x + (250.0 if mode == "fire_cross" else -250.0), t.y + 180.0)
			if mode == "fire_cross" and int(b["phase"]) >= 3:
				# from phase 3 the fire beam turns 28 degrees while it burns (over the frozen stripes)
				var since := (float(h["age"]) - float(h["warning"])) / maxf(0.1, float(h["active"]))
				aim += 28.0 * clampf(since, 0.0, 1.0) * (1.0 if int(b["cycle"]) % 2 == 0 else -1.0)
			e = o + Vector2(U.ldx(BEAM, aim), U.ldy(BEAM, aim))
		h["x"] = o.x
		h["y"] = o.y
		h["r"] = o.distance_to(e)
		h["angle"] = U.pdir(o.x, o.y, e.x, e.y)
	var c: Vector2 = b["center"]
	for rec in b["spirals"]:
		var a := float(b["clock"]) * 22.0 + (180.0 if int(rec["side"]) < 0 else 0.0)
		rec["h"]["x"] = c.x + U.ldx(135.0, a)
		rec["h"]["y"] = c.y + U.ldy(65.0, a)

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
	var active: float = p[1]
	var t := Vector2(hero.x, hero.y - Hazards.FEET)        # v2_target: where she stands as they begin
	b["target"] = t
	b["formation"] = p[3]
	b["form_age"] = 0.0
	b["links"] = []
	b["spirals"] = []
	var warning := w                                       # until its name bar has run out
	var c: Vector2 = b["center"]
	var nm := label(key)
	var fh := hand(b, 0)
	var ih := hand(b, 1)
	match key:
		"salvo":
			# from phase 3 the figure-eight flight drags the beam between them across the field
			if complex(b, 3):
				_link(b, Z.line(owner, "twins_link", fh.x, fh.y, ih.x, ih.y, 26.0, w, active + 1.2, d, nm), "link")
		"ring":
			Z.ring(owner, "twins_ring", c.x, c.y, 255.0, 205.0, w, 2.4, d, nm,
				{"gap_a": 90.0, "gap_w": 75.0, "spin": 35.0 + ph * 5.0, "interval": 0.55})
		"rain":
			if complex(b, 2):
				active = _strafe(sim, b, w, d, nm)
			else:
				# the task alone: a fire falls where she stands and burns on, so she carries each one aside; between them
				# ice falls beside her and stays standing
				var many := 4 + (2 if ph >= 3 else 0)
				var last := 0.0
				for i in many:
					last = w + 0.35 + (i / 2) * CARRY_STEP + (0.5 if i % 2 == 1 else 0.0)
					if i % 2 == 0:
						Z.linger(_carried(sim, b, "twins_meteor", 70.0, last, CARRY_STEP, d, nm), "twins_embers", EMBERS, d * STRAFE_SHARE, 0.45)
						continue
					var side := -1.0 if i % 4 == 1 else 1.0
					var q := inside(sim, t.x + side * 135.0, t.y + (i / 2 - 1) * 80.0, 85.0)
					Z.circle(owner, "twins_ice_rain", q.x, q.y, 70.0, last, 0.35, d, nm)
					raise_ice(b, along(q + Vector2(-side * 26.0, -52.0), q + Vector2(side * 26.0, 52.0)), float(b["clock"]) + last, 0.1, float(b["clock"]) + last + EMBERS)
				active = maxf(active, last - w + 0.4)
		"link":
			b["formation"] = "spin"
			b["spin_a0"] = U.pdir(t.x, t.y, b["x"], b["y"])
			b["spin_speed"] = (1.0 if int(b["cycle"]) % 2 == 0 else -1.0) * (46.0 if ph >= 3 else 38.0)
			_link(b, Z.line(owner, "twins_link", fh.x, fh.y, ih.x, ih.y, 32.0, w, 2.7, d, nm), "link")
		"spirals":
			for side in [-1, 1]:
				var h := Z.ring(owner, "twins_fire_spiral" if side < 0 else "twins_ice_spiral", c.x + side * 155.0, c.y, 155.0, 95.0, w, 2.7, d, nm,
					{"gap_a": 180.0 if side < 0 else 0.0, "gap_w": 110.0, "spin": side * 55.0, "interval": 0.55})
				b["spirals"].append({"h": h, "side": side})
		"cross":
			_link(b, Z.line(owner, "twins_fire_cross", fh.x, fh.y, t.x + 250.0, t.y + 180.0, 28.0, w, 2.0, d, nm), "fire_cross")
			_link(b, Z.line(owner, "twins_ice_cross", ih.x, ih.y, t.x - 250.0, t.y + 180.0, 28.0, w, 2.0, d, nm), "ice_cross")
			if ph >= 3:
				# the floor freezes in stripes while the beams cross; parity 1: her own lane freezes (it forces a move)
				stripes(Z, owner, "twins_ice_flood", t, float(int(b["cycle"]) % 2) * 90.0, 105.0, 7, 1100.0, 1, w + 0.3, 1.2, d, nm,
					{"hit_once": true})
		"frost":
			# a ring of ice closes round her and the blast will take all of it; the fire that falls on her breaks the wall
			# where she carries it, and through that gap she gets out
			var fall := maxf(w, CAGE[1] + 1.4)
			warning = fall + CAGE[2]
			raise_ice(b, round_about(t, CAGE[0]), float(b["clock"]) + CAGE[1], 0.35, float(b["clock"]) + warning)
			_carried(sim, b, "twins_brand", 75.0, fall, fall - 0.2, d, nm)
			Z.circle(owner, "twins_blast", t.x, t.y, 155.0, warning, 0.3, d, nm)
			Z.circle(owner, "twins_burning_frost", t.x, t.y, 125.0, warning + 0.3, 2.1, dmg(b, 8.0), nm, {"hit_once": false, "interval": 0.65})
		"flood":
			if ph >= 2:
				# opposite quarters burn, then the other pair freezes: she changes diagonally
				var q := float(int(b["cycle"]) % 2) * 90.0 + 45.0
				quarters(Z, owner, "twins_fire_flood", t, 340.0, q, w, 0.8, d, nm)
				quarters(Z, owner, "twins_ice_flood", t, 340.0, q + 90.0, w + 1.25, 0.8, d, nm)
			else:
				for row in [-1, 0, 1]:
					for side in [-1, 1]:
						var q := inside(sim, c.x + side * 205.0, c.y + row * 225.0, 110.0)
						Z.circle(owner, "twins_fire_flood" if side < 0 else "twins_ice_flood", q.x, q.y, 95.0, w + (row + 1) * 0.18, 2.5, d, nm,
							{"hit_once": false, "interval": 0.8})
		"nova":
			Z.ring(owner, "twins_fire_nova", c.x, c.y, 310.0, 160.0, w, 0.35, d, nm, {"hit_once": true, "gap_a": 270.0, "gap_w": 35.0})
			Z.circle(owner, "twins_ice_nova", c.x, c.y, 150.0, w + 1.0, 0.35, d, nm)
			Z.ring(owner, "twins_dual_nova", c.x, c.y, 280.0, 150.0, w + 2.1, 0.4, d * 1.15, nm, {"hit_once": true})
	b["cast_key"] = key
	sim.bosses.windup(b, key, warning, active)
	sim.emit({"t": "boss_cast", "hid": owner, "key": key, "x": b["x"], "y": b["y"], "warning": warning})

## A fire that falls where she stands: it follows her until CARRY_LOCK before it strikes, then it stays there.
func _carried(sim, b: Dictionary, kind: String, r: float, warning: float, lead: float, d: float, nm: String) -> Dictionary:
	var hero: Hero = sim.hero
	var Z: Hazards = sim.hazards
	var owner: int = b["hid"]
	var free := Z.clock(owner) + warning - CARRY_LOCK
	var at := [Vector2(hero.x, hero.y - Hazards.FEET)]
	var on_her := func() -> Vector2:
		if Z.clock(owner) < free:
			at[0] = Vector2(hero.x, hero.y - Hazards.FEET)
		return at[0]
	return Z.circle(owner, kind, at[0].x, at[0].y, r, warning, 0.35, d, nm, {"follow": on_her, "lead": lead, "carried": CARRY_LOCK})

## Their plain strikes between the great attacks (steps "strike" of the script), without a name bar, with the damage of
## their salvo: lance (ice breaks out of the ground along a line and stands as a wall), lash (a fan of fire from the
## fire witch), pincer (two walls left and right of her, then the fire runs along between them).
func step_extra(sim, b: Dictionary, s: Dictionary) -> bool:
	if s["a"] != "strike" or b["dying"]:
		return false
	var hero: Hero = sim.hero
	var Z: Hazards = sim.hazards
	var owner: int = b["hid"]
	var d := dmg(b, PROFILE["salvo"][2])
	var t := Vector2(hero.x, hero.y - Hazards.FEET)
	var k: String = s["k"]
	var w := warn(b, LASH[2], 0.5) if k == "lash" else warn(b, LANCE[2], 0.5)
	var last := w
	b["target"] = t
	b["formation"] = "circle" if k == "lash" else "split"
	b["form_age"] = 0.0
	b["links"] = []
	b["spirals"] = []
	if k != "lash":
		var ih := hand(b, 1)
		var a := U.pdir(ih.x, ih.y, t.x, t.y)
		for side in ([0.0] if k == "lance" else [-1.0, 1.0]):
			var o := Vector2(U.ldx(PINCER[0] * side, a + 90.0), U.ldy(PINCER[0] * side, a + 90.0))
			var from := t + o - Vector2(U.ldx(LANCE[0] * 0.55, a), U.ldy(LANCE[0] * 0.55, a))
			var to := from + Vector2(U.ldx(LANCE[0], a), U.ldy(LANCE[0], a))
			Z.line(owner, "twins_lance", from.x, from.y, to.x, to.y, LANCE[1], w, 0.2, d, "Frostlanze", {"hit_once": true})
			raise_ice(b, along(from, to), float(b["clock"]) + w, 0.14, float(b["clock"]) + w + LANCE[3])
		if k == "pincer":
			last = PINCER[1]
			var from := t - Vector2(U.ldx(LASH[0] * 0.72, a), U.ldy(LASH[0] * 0.72, a))
			Z.cone(owner, "twins_lash", from.x, from.y, LASH[0] * 1.35, a, LASH[1], last, 0.3, d, "Flammenhieb", {"hit_once": true})
	else:
		var fh := hand(b, 0)
		Z.cone(owner, "twins_lash", fh.x, fh.y, LASH[0], U.pdir(fh.x, fh.y, t.x, t.y), LASH[1], w, 0.3, d, "Flammenhieb", {"hit_once": true})
	sim.bosses.windup(b, "strike", last, 0.3)
	b["cast"] = ""
	sim.emit({"t": "boss_cast", "hid": owner, "key": "strike", "x": b["x"], "y": b["y"], "warning": last})
	return true

func _link(b: Dictionary, h: Dictionary, mode: String) -> void:
	b["links"].append({"h": h, "mode": mode})

## The fly-through (bv2_encounter_attack_begin 3, complex): they fly through rows and columns of the board at high
## speed, the fire witch the rows, the ice witch the columns; where one flew, her lane burns or freezes a while. The
## passes come from outside inward (the rows two cells below and above, the columns two left and right, then the row
## and the column of her cell); the four cells diagonal to hers are never crossed, so a way out always exists. Every
## lane shows STRAFE_LEAD before its pass. Returns the active time: until the last lane has burnt down.
func _strafe(sim, b: Dictionary, w: float, d: float, nm: String) -> float:
	var hero: Hero = sim.hero
	var Z: Hazards = sim.hazards
	var owner: int = b["hid"]
	var ci := floorf(hero.x / CELL)
	var cj := floorf((hero.y - Hazards.FEET) / CELL)
	var step := STRAFE_STEP_FAST if int(b["phase"]) >= 3 else STRAFE_STEP
	var offs := [2, -2, -2, 2, 0, 0]
	var half := STRAFE_LENGTH * 0.5
	var first := maxf(w, STRAFE_LEAD)
	var passes: Array = []
	for n in 6:
		var row := n % 2 == 0
		var fwd := (n / 2) % 2 == 0
		var t_hit := first + n * step
		var s := Vector2.ZERO
		var la := 0.0
		if row:
			s = Vector2(hero.x - half if fwd else hero.x + half, (cj + offs[n] + 0.5) * CELL)
			la = 0.0 if fwd else 180.0
		else:
			s = Vector2((ci + offs[n] + 0.5) * CELL, hero.y - Hazards.FEET - half if fwd else hero.y - Hazards.FEET + half)
			la = 270.0 if fwd else 90.0
		var e := s + Vector2(U.ldx(STRAFE_LENGTH, la), U.ldy(STRAFE_LENGTH, la))
		var lane := Z.line(owner, "twins_strafe_fire" if row else "twins_strafe_ice", s.x, s.y, e.x, e.y, CELL, t_hit, IMPACT, d, nm,
			{"hit_once": true, "lead": STRAFE_LEAD})
		Z.linger(lane, "twins_trail_fire" if row else "twins_trail_ice", STRAFE_LINGER, d * STRAFE_SHARE, 0.45)
		passes.append({"row": row, "t": t_hit, "a": s, "b": e})
	b["strafe"] = passes
	b["formation"] = "strafe"
	return maxf(float(PROFILE["rain"][1]), first + 5.0 * step + STRAFE_LINGER - w)

## The salvo leaves both hands toward her core (bv2_encounter_release 1); every attack has its cue (fg_sfx twins_n).
func release(sim, b: Dictionary) -> void:
	var key: String = b["cast_key"]
	var hero: Hero = sim.hero
	var sc: Dictionary = b["scaling"]
	if key == "salvo":
		var count := 3 + mini(2, int(sc["projectiles"]))
		for w in 2:
			var g := hand(b, w) + Vector2(0.0, Hazards.FEET)    # the ground below her hand; the shot flies at her core's height
			var angle := U.pdir(g.x, g.y, hero.x, hero.y)
			for i in count:
				sim.shots.single(b["hid"], g.x, g.y - Hero.CORE_H, angle + (i - (count - 1) * 0.5) * SALVO_SPREAD,
					SALVO_SPEED[w] * float(sc["projectile_speed"]), dmg(b, PROFILE["salvo"][2]), Shots.FAM_FIRE if w == 0 else Shots.FAM_ICE, SALVO_LIFE)
	sim.emit({"t": "boss_release", "hid": b["hid"], "key": key, "x": b["x"], "y": b["y"]})

func dying(_sim, b: Dictionary) -> void:
	b["walls"].clear()

## Chest and orb fall between them.
func reward_at(_sim, b: Dictionary) -> Vector2:
	var m := (witch(b, 0) + witch(b, 1)) * 0.5
	return Vector2(m.x, m.y + 40.0)
