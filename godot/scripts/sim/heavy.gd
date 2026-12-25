class_name Heavy
extends RefCounted
## The Samurai's heavy hits: table, shapes, sequence, charges, counter and sword circles as in GameMaker
## (scripts/samurai_heavy, combo_charges, weapon_seq_break). One automatic attack is ONE heavy hit: a wind-up whose
## last pose is held, a very short blow and a follow-through.
## Three combos: combo 1 (hits 1-3) repeats and its finisher gives a charge; with two charges comes combo 2 (hits 4-6,
## three cuts all around her); with three charges the finale (hits 7-9: two quick blows, two seconds of charging, a cut
## all around her, then three sword circles). What she has comes from the class tree of the talents (weapon_hits_unlocked):
## hit 1 alone, hits 2 and 3 with "Schwertfolge", combo 2 and the charges with "Klingentanz", the finale with "Finale".

const WEAPON_DAMAGE := 40.0       # weapon_balance: Samurai 40 / 60
const WEAPON_COOLDOWN := 60.0
const POWER_SCALE := 1.5
const HEAVY_H := 14.0             # blade height over the floor (world units)
const COUNTER_MULT := 1.5
const COUNTER_WINDOW := 2.0
const RING_MULT := 1.5
const RING_R := 400.0
const RING_EVERY := 30
const RING_COUNT := 3
const RING_DUR := 36

## frames: length of the eight poses in steps (1-3 wind-up, the third held; 4-5 blow; 6-8 follow-through; the two-cut
## hit 8: 1-2 wind-up, 3-4 and 5-6 the cuts). sheet: the pose sheet it shows. strokes: arc or thrust, sweep from/to in
## half angles (span 180 from 1 to -1 is once all around), pose of the start, radius share of an inner cut.
## cd: share of the weapon's cooldown before the next hit may start. stop: hit-stop steps, stagger: seconds.
const TABLE := [
	{"sheet": 1, "frames": [6, 6, 14, 3, 3, 8, 10, 10], "hold": 2, "strokes": [{"stab": false, "from": 1.0, "to": -1.0, "pose": 3}], "ground": false, "stop": 4, "stagger": 0.3, "cd": 1.0},
	{"sheet": 2, "frames": [6, 6, 14, 3, 3, 8, 10, 10], "hold": 2, "strokes": [{"stab": true, "from": 0.0, "to": 0.0, "pose": 3}], "ground": false, "stop": 4, "stagger": 0.3, "cd": 1.0},
	{"sheet": 3, "frames": [6, 7, 14, 3, 4, 8, 9, 9], "hold": 2, "strokes": [{"stab": false, "from": -1.0, "to": 1.0, "pose": 3}], "ground": true, "stop": 6, "stagger": 0.45, "cd": 1.0},
	{"sheet": 4, "frames": [1, 1, 1, 3, 1, 1, 1, 1], "hold": 2, "strokes": [{"stab": false, "from": 1.0, "to": -1.0, "pose": 3}], "ground": false, "stop": 1, "stagger": 0.25, "cd": 0.0},
	{"sheet": 8, "frames": [1, 1, 1, 3, 1, 1, 1, 1], "hold": 2, "strokes": [{"stab": false, "from": -1.0, "to": 1.0, "pose": 3}], "ground": false, "stop": 1, "stagger": 0.25, "cd": 0.0},
	{"sheet": 6, "frames": [1, 1, 1, 3, 1, 1, 1, 1], "hold": 2, "strokes": [{"stab": false, "from": 1.0, "to": -1.0, "pose": 3}], "ground": true, "stop": 2, "stagger": 0.35, "cd": 0.5},
	{"sheet": 7, "frames": [2, 2, 4, 2, 2, 3, 3, 3], "hold": 2, "strokes": [{"stab": true, "from": 0.0, "to": 0.0, "pose": 3}], "ground": false, "stop": 3, "stagger": 0.3, "cd": 0.0},
	{"sheet": 8, "frames": [2, 4, 2, 2, 2, 2, 3, 4], "hold": 1, "strokes": [{"stab": false, "from": 1.0, "to": -1.0, "pose": 2}, {"stab": false, "from": -1.0, "to": 1.0, "pose": 4, "inner": 0.86}], "ground": false, "stop": 3, "stagger": 0.3, "cd": 0.0},
	{"sheet": 9, "frames": [6, 6, 120, 3, 4, 10, 12, 12], "hold": 2, "strokes": [{"stab": false, "from": -1.0, "to": 1.0, "pose": 3}], "ground": true, "stop": 8, "stagger": 0.6, "cd": 0.0, "charge": true},
]
## Reach, half angle and damage factor per hit (heavy_shape).
const SHAPE := [[136.0, 46.0, 1.0], [172.0, 15.0, 1.0], [142.0, 84.0, 1.0], [120.0, 180.0, 0.6], [120.0, 180.0, 0.6], [120.0, 180.0, 0.6],
	[172.0, 15.0, 1.0], [142.0, 84.0, 1.0], [170.0, 180.0, 4.0]]

var on := false
var k := 0
var seq := 0
var seq_broken_at := -10.0        # when damage last set the running combo back (HUD)
var charge := 0                   # 0..3 charges of the combos
var charge_flash := 0.0
var finishes := 0                 # finishers landed so far (spell_event_combo: the Klingenwirbel flings its blades)
var clock := 0.0
var length := 0.0
var dir := 0.0
var stop := 0
var counter := false
var counter_until := -10.0
var radius := 0.0
var starts: Array = [0, 0, 0, 0, 0, 0, 0, 0, 0]
var frames: Array = []
var strokes: Array = []
var finished := false
var base := 0.0
var glint_t := 0.0
var enabled := true               # tests: she starts no hit
var rings = null                  # the finale's sword circles still to come: {t, left, r, dmg}
var waves: Array = []             # circles running out: {x, y, age, dur, r0, r1, dmg, hits, id}
var wave_id := 0
var talents: Talents              # her talents (Sim): what is open, the ranks of the stages
var hit_el := -1                  # the element of the running hit (weapon_element): the version of its stage, -1 steel
var el_haste := 0.0               # the pace of that element (Glutkern slower, Sturmkern faster)
var packs: Packs                  # prototype of the test room: one ability per hit in packages (null: the game as it is)

static func ease_out(p: float) -> float:
	var q := 1.0 - clampf(p, 0.0, 1.0)
	return 1.0 - q * q

## Hits of her sequence the talents open (weapon_hits_unlocked).
func unlocked() -> int:
	return talents.hits() if talents != null else 1

## Combo 2 and its charges are open (combo_has_charge: weapon_flow).
func has_charge() -> bool:
	return talents != null and talents.stat("weapon_flow") > 0.0

## Rank 2 of "Ladung": the sword circles +50 %; rank 2 of "Finale": the cut all around her +50 %.
func ring_more() -> float:
	return 1.5 if talents != null and talents.rank("form2") >= 2 else 1.0

func finale_more() -> float:
	return 1.5 if talents != null and talents.rank("form3") >= 2 else 1.0

## Hit that follows in the sequence (heavy_seq_peek).
func seq_peek() -> int:
	var n := unlocked()
	if seq % 3 != 0:
		return seq + 1 if seq + 1 <= n else 1
	if seq == 3 and n >= 6 and charge >= 2:
		return 4
	if seq == 6 and n >= 9:
		return 7 if charge >= 3 else (4 if charge >= 2 else 1)
	return 1

func _seq_next() -> int:
	var p := seq
	var nk := seq_peek()
	if nk == 7 or (p == 6 and nk == 1):
		charge = 0             # the finale spends the charges; without it leaving combo 2 does
	seq = nk
	return nk

## Damage on the hero sets only the running combo back to its first hit; the finale is protected (weapon_seq_break).
func seq_break(now: float) -> void:
	if packs != null:
		packs.broken()
		return
	if seq <= 0 or seq % 3 == 0 or seq >= 7:
		return
	seq_broken_at = now
	seq = seq - ((seq - 1) % 3) - 1

func pose_frame() -> int:
	for i in range(7, -1, -1):
		if clock >= starts[i]:
			return i
	return 0

func blow_end() -> float:
	var e := 0.0
	for s in strokes:
		e = maxf(e, s["t1"])
	return e

func step(sim) -> void:
	var hero: Hero = sim.hero
	if hero.klass != "samurai":
		return                 # the Arkanistin's staff is Arcane: it counts down the cooldown itself
	charge_flash = maxf(0.0, charge_flash - U.DT)
	hero.weapon_cooldown = maxf(0.0, hero.weapon_cooldown - 1.0)
	_circles(sim)
	if on:
		_blow(sim)
	if packs != null:
		packs.tick(sim, self)
	var ready: bool = counter_until > sim.time
	if on and not (ready and clock >= blow_end()):
		return
	if not enabled or hero.motion != Hero.GROUNDED or hero.dodge_timer > 0.0 or (hero.weapon_cooldown > 0.0 and not ready):
		return
	if packs != null:
		packs.start(sim, self, ready)
		return
	var sh: Array = SHAPE[seq_peek() - 1]
	var t: int = sim.horde.nearest(hero.x, hero.y, sh[0] + 8.0)      # a far thrust starts from farther away
	if t >= 0:
		_start(sim, t, ready)

func _start(sim, target: int, as_counter: bool) -> void:
	var hero: Hero = sim.hero
	var H: Horde = sim.horde
	k = _seq_next() if packs == null else int(packs.now["k"])
	hit_el = sim.hit_element(k)
	el_haste = WeaponElements.haste(hit_el)
	var T: Dictionary = TABLE[k - 1]
	var sh: Array = SHAPE[k - 1]
	on = true
	clock = 0.0
	glint_t = 0.0
	stop = 0
	counter = as_counter
	finished = false
	dir = U.pdir(hero.x, hero.y, H.x[target], H.y[target])
	var reach: float = 1.0 + sim.talents.stat("sword_reach_pct")
	radius = sh[0] * hero.spell_area * reach   # her area and the reach of the talents widen the blow (heavy_shape)
	# pose starts; a counter halves the wind-up (all poses up to the held one)
	frames = []
	var poses: Array = T["frames"] if packs == null else packs.frames(T)
	var acc := 0
	for i in 8:
		var f: int = poses[i]
		if as_counter and i <= int(T["hold"]):
			f = maxi(2, int(ceilf(f * 0.5)))
		frames.append(f)
		starts[i] = acc
		acc += f
	starts[8] = acc
	length = acc
	base = float(U.gm_round(WEAPON_DAMAGE + hero.power * POWER_SCALE)) * sim.weapon_factor(true) * WeaponElements.dmg_factor(hit_el)   # hit_pct, sword_dmg_pct, element
	var mult: float = (sh[2] if packs == null else packs.factor(k)) * (finale_more() if k == 9 else 1.0)
	var dmg := maxf(1.0, float(U.gm_round(base * mult * (COUNTER_MULT if as_counter else 1.0))))
	var cuts: int = T["strokes"].size()
	strokes = []
	var n := 0
	for S in T["strokes"]:
		var p: int = S["pose"]
		strokes.append({"stab": S["stab"], "from": S["from"], "to": S["to"], "t0": float(starts[p]),
			"t1": float(starts[p] + frames[p] + (frames[p + 1] if p < 7 else 0)), "r": radius * float(S.get("inner", 1.0)), "span": sh[1],
			"dmg": maxf(1.0, float(U.gm_round(dmg / cuts))), "hits": {}, "contact": false, "started": false, "done": false,
			"x": hero.x, "y": hero.y, "dir": dir, "finisher": (k % 3 == 0 or as_counter) and n == 0})
		n += 1
	# cooldown share of the hit: combo 1 the weapon's, the cuts of combo 2 and the finale follow at once
	var cd: float = T["cd"] if packs == null else 0.0        # in packages the time lies in the wind-up
	hero.weapon_cooldown = 0.0 if cd <= 0.0 else maxf(float(U.gm_round(24.0 * cd)), ceilf(WEAPON_COOLDOWN * cd / (1.0 + hero.haste + el_haste)))
	if as_counter:
		counter_until = -10.0
	hero.attack_sheet = T["sheet"]
	hero.attack_direction = dir
	hero.attack_timer = maxi(1, int(ceilf(length / (1.0 + hero.haste + el_haste))))
	sim.emit({"t": "heavy_start", "k": k, "counter": as_counter, "x": hero.x, "y": hero.y, "dir": dir})

func _blow(sim) -> void:
	var hero: Hero = sim.hero
	var H: Horde = sim.horde
	if stop > 0:           # hit-stop: the blow and its picture stand still, the hero keeps moving
		stop -= 1
		return
	var dt := 1.0 + hero.haste + el_haste
	var c0 := clock
	clock += dt
	var first: Dictionary = strokes[0]
	# wind-up: she turns slowly toward the nearest target (the blow itself is committed)
	if clock < first["t0"]:
		var t := H.nearest(hero.x, hero.y, radius + 24.0 if packs == null else packs.look(radius))
		if t >= 0:
			var want := U.pdir(hero.x, hero.y, H.x[t], H.y[t])
			dir += clampf(U.adiff(want, dir), -4.0 * dt, 4.0 * dt)
	var T: Dictionary = TABLE[k - 1]
	var hold: int = T["hold"]
	# the blade flashes at the end of the held pose
	var gl: float = starts[hold + 1] - 8.0
	if c0 < gl and clock >= gl:
		sim.emit({"t": "heavy_glint", "x": hero.x, "y": hero.y, "dir": dir, "k": k})
	# the finale's charging: the blade flashes faster and faster and its light grows
	if T.has("charge") and clock >= starts[hold] and clock < gl:
		var q := clampf((clock - starts[hold]) / maxf(1.0, frames[hold]), 0.0, 1.0)
		if clock >= glint_t:
			glint_t = clock + lerpf(16.0, 5.0, q)
			sim.emit({"t": "heavy_charge", "x": hero.x, "y": hero.y, "dir": dir, "q": q})
	for s in strokes:
		if not s["started"] and clock >= s["t0"]:
			s["started"] = true
			s["x"] = hero.x
			s["y"] = hero.y
			s["dir"] = dir
			if is_same(s, first) and packs != null:
				packs.release(sim, dir)
			elif is_same(s, first):
				sim.abilities.weapon_hit(sim, dir)     # K85: the hit releases the abilities that are ready
			if T.has("charge"):      # the sword circles start with the cut all around her
				# they carry the element of the stage "Ladung", else the finale's (heavy_rings_begin)
				var rel: int = sim.charge_element(false)
				rings = {"t": 15, "left": RING_COUNT, "r": RING_R * hero.spell_area * (1.0 + sim.talents.stat("sword_reach_pct")),
					"dmg": maxf(1.0, float(U.gm_round(base * RING_MULT * ring_more()))), "el": rel if rel >= 0 else hit_el}
			sim.emit({"t": "heavy_swing", "x": hero.x, "y": hero.y, "dir": dir, "span": s["span"], "r": s["r"], "from": s["from"],
				"to": s["to"], "stab": s["stab"], "dur": maxf(1.0, roundf((s["t1"] - s["t0"]) / dt)), "k": k, "el": hit_el})
		if s["started"] and not s["done"]:
			_sweep(sim, s, clampf((clock - s["t0"]) / maxf(1.0, s["t1"] - s["t0"]), 0.0, 1.0))
			if clock >= s["t1"] + 2.0 * dt:
				s["done"] = true
	hero.attack_direction = dir
	hero.attack_timer = maxi(1, int(ceilf((length - clock) / dt)))
	if clock >= length:
		on = false
		hero.attack_timer = 0

## Strikes every enemy the head of the cut has passed by progress p (from the place and direction where it started).
func _sweep(sim, s: Dictionary, p: float) -> void:
	var H: Horde = sim.horde
	var e1 := ease_out(p)
	var cx: float = s["x"]
	var cy: float = s["y"] - 10.0
	var from: float = s["from"]
	var cur := lerpf(from, s["to"], e1)
	var lo := minf(from, cur)
	var hi := maxf(from, cur)
	var r: float = s["r"]
	var span: float = s["span"]
	var sdir: float = s["dir"]
	var stab: bool = s["stab"]
	# the blade cuts hostile shots in the swept part of its arc, a thrust along its reach
	if stab:
		sim.shots.cut_sector(sim, cx, cy, r * e1, sdir - span, sdir + span)
	else:
		sim.shots.cut_sector(sim, cx, cy, r, sdir + lo * span, sdir + hi * span)
	var hits: Dictionary = s["hits"]
	var reach := r + H.max_r + 2.0
	for i in H.count:
		if H.hp[i] <= 0.0:
			continue
		var ex := H.x[i]
		var ey := H.y[i] - 10.0
		if absf(ex - cx) > reach or absf(ey - cy) > reach or hits.has(H.ids[i]):
			continue
		var d := maxf(0.0, U.pdist(cx, cy, ex, ey) - H.body_r[i])
		var rel: float = U.adiff(U.pdir(cx, cy, ex, ey), sdir) / maxf(1.0, span)
		if stab:
			if d > r * e1 or absf(rel) > 1.0:
				continue
		elif d > r or rel < lo - 0.02 or rel > hi + 0.02:
			continue
		hits[H.ids[i]] = true
		_strike(sim, s, i)

func _strike(sim, s: Dictionary, e: int) -> void:
	var H: Horde = sim.horde
	var first: bool = not s["contact"]
	s["contact"] = true
	var T: Dictionary = TABLE[k - 1]
	var hit_stop: int = int(T["stop"]) + (2 if counter else 0)
	# cut direction at the enemy: the thrust's direction, the tangent of an arc in its sense of sweep
	var cd: float = s["dir"] if s["stab"] else U.pdir(s["x"], s["y"] - 10.0, H.x[e], H.y[e] - 10.0) + (90.0 if s["to"] > s["from"] else -90.0)
	var dealt := H.damage(sim, e, s["dmg"] * sim.finish_factor(k), 0, cd, true)   # hits 3, 6, 9: equipment and Klingenecho
	# stagger in place: the enemy stops and shakes; elites never stagger
	if not H.is_elite(e):
		H.hit_stun[e] = maxf(H.hit_stun[e], 0.8 if counter else float(T["stagger"]))
	H.hitstop[e] = hit_stop / 60.0
	H.hitstop_x[e] = H.x[e]
	H.hitstop_y[e] = H.y[e]
	sim.emit({"t": "heavy_hit", "x": H.x[e], "y": H.y[e], "dir": cd, "first": first, "finisher": s["finisher"], "k": k, "ground": T["ground"], "el": hit_el})
	sim.weapon_landed(e, dealt, k, hit_el)   # its element, and the finishers set a state off (weapon_element_hit, rx_weapon_hit)
	if first:
		stop = hit_stop
		if packs != null:
			packs.landed(sim)
		if s["finisher"] and not finished:
			finished = true
			finishes += 1
			_finish(sim)
			sim.on_finish()

## A charge from elsewhere (combo_charge_add without the third): never past two.
func add_charge(sim, n: int) -> void:
	if packs != null or not has_charge():
		return
	var was := charge
	charge = mini(charge + n, maxi(charge, 2))
	if charge > was:
		charge_flash = 0.35
		sim.emit({"t": "charge", "n": charge})

## The finisher of a combo lands (combo_on_finish): a charge; combo 1 fills up to two, the third comes from combo 2.
func _finish(sim) -> void:
	if packs != null or not has_charge() or seq >= 7:
		return
	var was := charge
	charge = mini(charge + 1, 3 if seq == 6 else maxi(charge, 2))
	if charge > was:
		charge_flash = 0.35
		sim.emit({"t": "charge", "n": charge})

## Sword circles of the finale: from a quarter second after the cut all around her, every half second a circle runs
## out from where she stands and strikes every enemy once when its front passes.
func _circles(sim) -> void:
	var hero: Hero = sim.hero
	var H: Horde = sim.horde
	if stop <= 0:              # the hit-stop holds them like the blow
		for w in waves:
			w["age"] += 1
		if rings != null:
			rings["t"] -= 1
			if rings["t"] <= 0:
				rings["t"] = RING_EVERY
				rings["left"] -= 1
				wave_id += 1
				waves.append({"x": hero.x, "y": hero.y, "age": 0, "dur": RING_DUR, "r0": 24.0, "r1": rings["r"], "dmg": rings["dmg"], "hits": {}, "id": wave_id, "el": rings["el"]})
				sim.emit({"t": "sword_circle", "x": hero.x, "y": hero.y, "r": rings["r"], "dur": RING_DUR, "id": wave_id, "el": rings["el"]})
				if rings["left"] <= 0:
					rings = null
	var wi := waves.size() - 1
	while wi >= 0:
		var w: Dictionary = waves[wi]
		if w["age"] >= w["dur"]:
			waves.remove_at(wi)
		else:
			var rr := lerpf(w["r0"], w["r1"], ease_out(float(w["age"]) / float(w["dur"])))
			var wx: float = w["x"]
			var wy: float = w["y"] - 10.0
			var hits: Dictionary = w["hits"]
			for i in H.count:
				if H.hp[i] <= 0.0 or absf(H.x[i] - wx) > rr + H.max_r + 1.0 or absf(H.y[i] - 10.0 - wy) > rr + H.max_r + 1.0 or hits.has(H.ids[i]):
					continue
				if maxf(0.0, U.pdist(wx, wy, H.x[i], H.y[i] - 10.0) - H.body_r[i]) > rr:
					continue
				hits[H.ids[i]] = true
				var dealt := H.damage(sim, i, w["dmg"] * sim.gear.finish_factor(9), 0, U.pdir(wx, wy, H.x[i], H.y[i] - 10.0), true)   # the circles of the finale
				if not H.is_elite(i):
					H.hit_stun[i] = maxf(H.hit_stun[i], 0.25)
				sim.emit({"t": "circle_hit", "x": H.x[i], "y": H.y[i], "el": w["el"]})
				sim.weapon_landed(i, dealt, 9, int(w["el"]))   # a combo hit 9 with the element of the circles
		wi -= 1
