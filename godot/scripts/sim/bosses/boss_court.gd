extends BossDef
## The court bosses of the campaign (court_def, court_init, court_begin, court_step, court_motion, court_shots and
## court_destination of boss_court(_attacks) in the GameMaker version): Seidenkoenigin, Glasheilige, Grabastronom,
## Aschebraut and Maskenprozession share this frame. Each names its nine moves (key, name, warning, active, the mechanic
## whose damage it takes, its cue), the titles of its four phases and their orders; the frame writes its fight from
## them, starts every cast, fires its delayed fans, runs its jumps and paths, walks it toward her between the casts and
## in the last phase draws a closing ring round her with every cast. A court boss decides only its casts (cast), every
## one made of the shared blocks (Hazards, the single shot of Shots). Numbers come unchanged from GameMaker; their
## warnings are not shortened by the tier (court_begin takes them as written). Since 25.12.2026 (Boss-Design E6) plain
## strikes and tasks of its own (strikes, tasks) stand between the moves of the orders.

## dragon_encounter_config: the damage of each mechanic, the only damage table of the court
const BASIS := {"beam": 36.0, "arc": 32.0, "sweep": 30.0, "meteor": 38.0, "slam": 42.0, "wind": 14.0, "void": 24.0, "stomp": 64.0,
	"vortex": 32.0, "volley": 20.0}
const REST := 1.4                 # order 0: a rest (1.15 until 25.12.2026)
const STRIKE_REST := 0.4          # after a plain strike
const CUT := 0.3                  # a negative order: the next cast starts over the remaining effects
const RAGE_AFTER := 150.0         # DULT_ENRAGE: seconds of the last phase (with all nine moves) until court_enrage
const WALK_NEAR := 160.0          # court_step: between the casts it walks toward her when she is farther than this
const WALK_SLOW := 85.0
const WALK_FAST := 300.0
const TURNS: Array[float] = [0.0, 43.0, -43.0, 86.0, -86.0]
const SHOT_LIFE := 5.0            # bv2_bullet
const REACH := 44.0               # WorldMap.REACH: the widest body its test of obstacles knows

var moves: Array = []             # [key, name, warning, active, mechanic, [cues]]
var titles: Array = []            # the four phases
var orders: Array = []            # per phase the numbers of the moves; 0 a rest, 10 where it repeats, negative: cut
var strikes: Dictionary = {}      # plain strikes: key -> [name, warning, active, mechanic, [cues]]; "s:key" in the orders
var tasks: Dictionary = {}        # tasks: the same table; "t:key" in the orders. Their name runs over it
var anchored := false             # it marks four anchors round the fight at its first step (the queen's cocoons)
var shot_family := Shots.FAM_PEARL   # the look of its fans
var _phases: Array = []

func rest(b: Dictionary) -> float:
	return STRIKE_REST if b["cast_key"] == "strike" else super.rest(b)

## Builds the abilities and the written fight from the moves and orders (court_def).
func _build() -> void:
	base_hp = 9200.0
	contact = 16.0                # boss_definitions: the court inherits the combat values of the end boss (storm_warden)
	intro = 1.2
	abilities = []
	for m in moves:
		abilities.append([m[0], m[1]])
	_phases = []
	for p in 4:
		var steps: Array = [{"a": "say", "text": "Phase %d - %s" % [p + 1, titles[p]], "phase": true}]
		var restart := 1
		for n in orders[p]:
			if n is String:
				steps.append({"a": "strike" if n.begins_with("s:") else "task", "k": n.substr(2)})
			elif n == 0:
				steps.append({"a": "rest", "t": REST})
			elif n == 10:
				restart = steps.size()                  # what came before plays once
			else:
				var s := {"a": "attack", "k": moves[absi(n) - 1][0]}
				if n < 0:
					s["cut"] = CUT
				steps.append(s)
		_phases.append({"loop": restart, "steps": steps})

func timeline(_b: Dictionary, phase: int) -> Dictionary:
	return _phases[clampi(phase, 1, 4) - 1]

func setup(sim, b: Dictionary) -> void:
	b["court"] = {"anchors": []}
	_fresh(sim, b)

## Its state at the start of an attempt (court_init); the anchors stay where they were set.
func _fresh(_sim, b: Dictionary) -> void:
	var C: Dictionary = b["court"]
	var keep: Array = C.get("anchors", [])
	C.merge({"face": 1.0, "lead": 1, "last_lead": 1, "start": 0.0, "walk": 0.0, "hop": 0.0, "flights": [], "path": [],
		"run": false, "drop": false, "duration": 1.0, "land": Vector2.ZERO, "rage": false, "opening": true, "phase": 1, "cast": 0,
		"dmg": dmg(b, BASIS[moves[0][4]]), "warn": float(moves[0][2]), "cue": moves[0][5], "ox": b["x"], "oy": b["y"], "tx": b["x"],
		"ty": b["y"], "dir": 270.0, "p4": 0.0, "name": moves[0][1]}, true)
	C["anchors"] = keep

func reset(sim, b: Dictionary) -> void:
	_fresh(sim, b)

## The four anchors (court_anchors): round the middle between it and her at its first step, 320 to the sides and 210
## up and down (the GameMaker hall of the temple has none of its own here); 0 top left, 1 top right, 2 bottom right,
## 3 bottom left.
func anchors(sim, b: Dictionary) -> Array:
	var C: Dictionary = b["court"]
	if (C["anchors"] as Array).is_empty():
		var hero: Hero = sim.hero
		var cx := lerpf(b["x"], hero.x, 0.5)
		var cy := lerpf(b["y"], hero.y, 0.5)
		C["anchors"] = [Vector2(cx - 320.0, cy - 210.0), Vector2(cx + 320.0, cy - 210.0), Vector2(cx + 320.0, cy + 210.0), Vector2(cx - 320.0, cy + 210.0)]
	return C["anchors"]

## A free place for its body near (x, y), or where it stands (court_destination).
func destination(sim, b: Dictionary, x: float, y: float) -> Vector2:
	for i in 25:
		var r := ceilf(i / 8.0) * 56.0
		var a := i * 135.0
		var q := Vector2(x + U.ldx(r, a), y + U.ldy(r, a))
		if _free(sim, q.x, q.y):
			return q
	return Vector2(b["x"], b["y"])

func _free(sim, x: float, y: float) -> bool:
	return Form.open(sim, x, y, minf(radius, REACH))

# ---------------------------------------------------------------- a cast

## court_begin: where she stands (10 above her feet, the level of the blocks), its damage and cue, then its own cast.
func begin(sim, b: Dictionary, key: String, _form: int) -> void:
	var n := index_of(key)
	if b["dying"] or n < 0:
		return
	var m: Array = moves[n - 1]
	var C: Dictionary = b["court"]
	C["last_lead"] = C["lead"]
	C["lead"] = 0 if n == 9 else (n - 1) % 3
	_aims(sim, b, C, n, m.slice(1))
	cast(sim, b, C, n)
	if C["rage"] and n != 9:
		# the last phase: a ring closes round her with every cast, its gap behind her as seen from it
		var h := ring(sim, b, id + "_rage", C["tx"], C["ty"], 310.0, 28.0, float(C["warn"]) + 0.5, 2.25, float(C["dir"]) + 180.0, 95.0)
		h["grow_from"] = 310.0
		h["grow_to"] = 65.0
	b["cast_key"] = key
	sim.bosses.windup(b, key, float(m[2]), float(m[3]))
	sim.emit({"t": "boss_cast", "hid": b["hid"], "key": key, "x": b["x"], "y": b["y"], "warning": float(m[2]), "cue": m[5]})

## Where it and she stand as a cast, a strike or a task begins; m: name, warning, active, mechanic, cues. n: 0 for what
## is no move of its nine.
func _aims(sim, b: Dictionary, C: Dictionary, n: int, m: Array) -> void:
	var hero: Hero = sim.hero
	C["cast"] = n
	C["start"] = b["clock"]
	C["run"] = false
	C["drop"] = false
	C["path"] = []
	C["hop"] = 0.0
	C["face"] = -1.0 if hero.x < float(b["x"]) else 1.0
	C["dmg"] = dmg(b, BASIS[m[3]])
	C["warn"] = float(m[1])
	C["cue"] = m[4]
	C["ox"] = b["x"]
	C["oy"] = b["y"]
	C["tx"] = hero.x
	C["ty"] = hero.y - Hazards.FEET
	C["dir"] = U.pdir(b["x"], b["y"], hero.x, hero.y - Hazards.FEET)
	C["name"] = m[0]
	if int(C["phase"]) != int(b["phase"]):
		C["phase"] = b["phase"]
		sim.hazards.drop_owner(b["hid"])
		C["flights"] = []

## A plain strike or a task of the orders.
func step_extra(sim, b: Dictionary, s: Dictionary) -> bool:
	var plain: bool = s["a"] == "strike"
	if b["dying"] or not (plain or s["a"] == "task"):
		return false
	var m: Array = strikes[s["k"]] if plain else tasks[s["k"]]
	var C: Dictionary = b["court"]
	_aims(sim, b, C, 0, m)
	if plain:
		var blow := strike(sim, b, C, s["k"])
		return strike_now(sim, b, blow, float(C["warn"]), float(m[2]))
	return task_now(sim, b, task(sim, b, C, s["k"]), float(m[2]), m[0])

## Its own strike; returns which one it became (one that needs her near turns into another when she is far).
func strike(_sim, _b: Dictionary, _C: Dictionary, key: String) -> String:
	return key

## Its own task; returns the seconds until it is decided.
func task(_sim, _b: Dictionary, C: Dictionary, _key: String) -> float:
	return C["warn"]

## Its own cast n (1..9) of the shared blocks; C holds where it and she stood (ox, oy, tx, ty), its angle to her
## (dir), the warning (warn), the damage and the cue.
func cast(_sim, _b: Dictionary, _C: Dictionary, _n: int) -> void:
	pass

func release(sim, b: Dictionary) -> void:
	sim.emit({"t": "boss_release", "hid": b["hid"], "key": b["cast_key"], "x": b["x"], "y": b["y"]})

# ---------------------------------------------------------------- the blocks of a cast (court_mark and its kin)

## The options of every block of a court cast (court_mark): it hits once, shows itself from the cast's warning on
## before it strikes, and sounds the cast's cue when it fires.
func _opts(b: Dictionary, delay: float, o: Dictionary = {}) -> Dictionary:
	var C: Dictionary = b["court"]
	var d := {"hit_once": true, "lead": minf(float(C["warn"]), delay), "cue": C["cue"]}
	d.merge(o, true)
	return d

func line(sim, b: Dictionary, kind: String, from: Vector2, to: Vector2, width: float, delay: float, life: float, o: Dictionary = {}) -> Dictionary:
	var C: Dictionary = b["court"]
	return sim.hazards.line(b["hid"], kind, from.x, from.y, to.x, to.y, width, delay, life, float(C["dmg"]), C["name"], _opts(b, delay, o))

## A strip of len from p along angle, turning by turn degrees while it burns (court_ray).
func ray(sim, b: Dictionary, kind: String, p: Vector2, angle: float, length: float, width: float, delay: float, life: float, turn: float = 0.0) -> Dictionary:
	var h := line(sim, b, kind, p, p + Vector2(U.ldx(length, angle), U.ldy(length, angle)), width, delay, life)
	if turn != 0.0:
		h["sweep_from"] = angle
		h["sweep_to"] = angle + turn
	return h

func zone(sim, b: Dictionary, kind: String, p: Vector2, r: float, delay: float, life: float) -> Dictionary:
	return sim.hazards.circle(b["hid"], kind, p.x, p.y, r, delay, life, float(b["court"]["dmg"]), b["court"]["name"], _opts(b, delay))

## A ring of the given width with a gap of gap degrees at angle, the gap turning by turn degrees a second (court_ring).
func ring(sim, b: Dictionary, kind: String, x: float, y: float, r: float, width: float, delay: float, life: float, angle: float, gap: float,
		turn: float = 0.0) -> Dictionary:
	return sim.hazards.ring(b["hid"], kind, x, y, r, r - width, delay, life, float(b["court"]["dmg"]), b["court"]["name"],
		_opts(b, delay, {"gap_a": angle, "gap_w": gap, "spin": turn}))

## A fan of count shots delta degrees apart round dir, wait seconds after the warning (court_shots), from where it
## stood at the height of her core or from at.
func shots(b: Dictionary, wait: float, count: int, delta: float, dir: float, speed: float, bend: float = 0.0, at: Vector2 = Vector2.INF) -> void:
	var C: Dictionary = b["court"]
	var from := at if at != Vector2.INF else Vector2(C["ox"], float(C["oy"]) - Hero.CORE_H)
	(C["flights"] as Array).append({"at": float(C["start"]) + float(C["warn"]) + wait, "dmg": C["dmg"], "count": count, "delta": delta,
		"dir": dir, "speed": speed, "bend": bend, "x": from.x, "y": from.y})

# ---------------------------------------------------------------- its steps

## court_step: the change of phase ends what still burns, its own clock of the cast (hop), the delayed fans, the clock
## of the last phase.
func tick(sim, b: Dictionary) -> void:
	var C: Dictionary = b["court"]
	if anchored:
		anchors(sim, b)
	if int(b["phase"]) >= 4 and int(b["unlocked"]) >= 9 and not b["air"]:
		C["p4"] += U.DT
		if not C["rage"] and float(C["p4"]) >= RAGE_AFTER:
			# court_enrage: the outer threads are drawn in; from now on every cast closes a ring round her
			C["rage"] = true
			sim.bosses._say(b, label(moves[8][0]), true)
			sim.emit({"t": "boss_phase", "hid": b["hid"], "phase": b["phase"], "x": b["x"], "y": b["y"]})
	if b["state"] == "transition":
		if int(C["phase"]) != int(b["phase"]):
			C["phase"] = b["phase"]
			sim.hazards.drop_owner(b["hid"])
			C["flights"] = []
			C["run"] = false
			C["hop"] = 0.0
		return
	own_tick(sim, b, C, float(b["clock"]) - float(C["start"]))
	var F: Array = C["flights"]
	for i in range(F.size() - 1, -1, -1):
		var f: Dictionary = F[i]
		if float(b["clock"]) < float(f["at"]):
			continue
		for j in int(f["count"]):
			var a: float = float(f["dir"]) + (j - (int(f["count"]) - 1) * 0.5) * float(f["delta"])
			sim.shots.single(b["hid"], f["x"], f["y"], a, f["speed"], f["dmg"], shot_family, SHOT_LIFE, {}, f["bend"])
		F.remove_at(i)
		sim.emit({"t": "boss_shots", "hid": b["hid"], "x": f["x"], "y": float(f["y"]) + Hero.CORE_H, "fam": shot_family})

## Its own clock of a running cast (t seconds since it began).
func own_tick(_sim, _b: Dictionary, _C: Dictionary, _t: float) -> void:
	pass

## Its jumps and paths (court_motion), and between the casts its walk toward her (court_step).
func move(sim, b: Dictionary) -> void:
	var C: Dictionary = b["court"]
	b["walk"] = false
	if b["dying"] or b["state"] == "transition":
		return
	if C["run"]:
		_motion(sim, b, C, float(b["clock"]) - float(C["start"]))
	var hero: Hero = sim.hero
	if b["state"] == "recovery" and not C["run"]:
		var dist := U.pdist(b["x"], b["y"], hero.x, hero.y)
		var a := U.pdir(b["x"], b["y"], hero.x, hero.y)
		if dist > WALK_NEAR:
			var v := minf(dist - WALK_NEAR, lerpf(WALK_SLOW, WALK_FAST, clampf((dist - 250.0) / 320.0, 0.0, 1.0)) * U.DT)
			for k in TURNS.size():
				var q := Vector2(float(b["x"]) + U.ldx(v, a + TURNS[k]), float(b["y"]) + U.ldy(v, a + TURNS[k]))
				if _free(sim, q.x, q.y):
					b["x"] = q.x
					b["y"] = q.y
					C["walk"] += v * 0.085
					b["walk"] = true
					break
		if absf(hero.x - float(b["x"])) > 40.0:
			C["face"] = signf(hero.x - float(b["x"]))
	b["facing"] = C["face"]

## court_motion: a jump (drop) rises from 38 % of its time and lands where it was aimed at its end, tearing the threads
## it lands on; a path is walked from point to point, as far as nothing blocks it.
func _motion(sim, b: Dictionary, C: Dictionary, t: float) -> void:
	var p := clampf(t / maxf(0.001, float(C["duration"])), 0.0, 1.0)
	if C["drop"]:
		var u := clampf((p - 0.38) / 0.62, 0.0, 1.0)
		C["hop"] = sin(PI * u) * 118.0
		var land: Vector2 = C["land"]
		b["x"] = lerpf(C["ox"], land.x, u)
		b["y"] = lerpf(C["oy"], land.y, u)
		if p >= 1.0:
			sim.hazards.tear(b["hid"], id + "_thread", b["x"], b["y"], b["clock"])
			C["hop"] = 0.0
	else:
		var path: Array = C["path"]
		var n := path.size() - 1
		if n >= 1:
			var j := mini(n - 1, int(floorf(p * n)))
			var f := p * n - j
			var q: Vector2 = (path[j] as Vector2).lerp(path[j + 1], f)
			if _free(sim, q.x, q.y):
				b["x"] = q.x
				b["y"] = q.y
	if p >= 1.0:
		C["run"] = false

## Its painted figure stands 0..1 far through its warning (court_draw_actor: pose 1 until 58 %, then 2).
static func windup_share(b: Dictionary) -> float:
	return clampf(float(b["attack_age"]) / maxf(0.01, float(b["warning"])), 0.0, 1.0) if b["state"] == "windup" else 0.0
