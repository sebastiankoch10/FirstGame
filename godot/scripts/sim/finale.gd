class_name Finale
extends RefCounted
## The two ends of the story (docs/Design/Geschichte & Welt.md 3 "Die zwei Enden"): after the final boss of the last
## level the mist comes for her, for the first time without hurting. The horde steps out of it, one behind another, and
## waits. It knocks. Then the question: "Wie heisst du?"
##   No answer or a wrong one: he asks on, and the level ends as every level does.
##   The name out of the nine sentences: the bell strikes, the only time in the whole game, the horde lies down, two
##   sentences, and from then on the save game carries that name.
## It is asked after every victory in the last level until the name was given. While it runs the fight stands (Sim.step
## runs nothing else): nobody strikes, nothing hurts, her input does not act, no music plays.
## The picture: the mist is that of the closing level (Course.c and zone_r, WorldView._course); the rest is TaleEnd.

const FOG := 6.0                  # seconds the mist takes to her
const FREE := 215.0               # what stays clear of it round her
const KNOCK := 6.8
const ASK := 8.8
const WRONG := 5.2                # his answer to a wrong name, then the end of the level
const BEAST := 3.4                # after the bell: something great rises far away,
const LINES: Array[float] = [5.4, 9.6]      # her sentence, then his,
const BELL := 15.5                # and the end
const LINE_SHOW := 5.6
const SPOKES := 12                # the queues that reach her,
const FIRST := 150.0              # the first of each stands here,
const GAP := 58.0                 # the next one this far behind
const ROW := 6
const AROUND := 118.0
const WALK := 62.0                # world units a second, calmer than in any fight
const LIE_FROM := 0.7             # after the bell the ones next to her lie down first
const LIE_SPEED := 150.0

var phase := ""                   # "fog", "ask", "wrong", "bell", "done"
var t := 0.0                      # seconds since the phase began
var right := false
var lines: Array = []             # [{text, t (since it stands), who 0 the child, 1 the guest}]
var _from := Vector2()
var _from_r := 0.0
var _slots := {}                  # enemy id -> {x, y, wait, lie}
var _said := 0

func running() -> bool:
	return phase != "" and phase != "done"

func _to(p: String) -> void:
	phase = p
	t = 0.0

func begin(sim) -> void:
	_to("fog")
	var h: Hero = sim.hero
	var C: Course = sim.course
	_from = C.c
	var far := C.c.distance_to(Vector2(h.x, h.y))      # the clear ground holds her from the start
	_from_r = clampf(C.zone_r, far + 420.0, far + 1400.0)
	_stand_still(sim)
	_queue(sim)
	sim.emit({"t": "tale_fog", "x": h.x, "y": h.y})

## Everything of the fight goes: shots, areas, the blow or the spell under way.
func _stand_still(sim) -> void:
	sim.shots.clear()
	sim.hazards.clear()
	sim.foes.clear()
	sim.foe_packs.clear(sim)
	sim.wel.clear()
	for f in sim.abilities.active + sim.abilities.passive:
		if f.active:
			f.things.clear()
		f.fields.clear()
	var A: Arcane = sim.arcane
	for list: Array in [A.waves, A.beams, A.fields, A.bolts, A.areas, sim.heavy.waves]:
		list.clear()
	A.pending = 0
	A.on = false
	sim.heavy.on = false
	sim.heavy.rings = null
	var h: Hero = sim.hero
	h.attack_timer = 0
	h.poison_time = 0.0
	h.root_time = 0.0

## The places of the queues, the nearest first; who is there already takes the nearest free one, the others step out of
## the mist behind it.
func _queue(sim) -> void:
	var H: Horde = sim.horde
	var h: Hero = sim.hero
	H.heavies.clear()
	for i in range(H.count - 1, -1, -1):
		if H.flags[i] & (Horde.F_BOSS | Horde.F_MINION | Horde.F_GUARDIAN | Horde.F_REST) != 0 or H.hp[i] <= 0.0 \
				or U.pdist(H.x[i], H.y[i], h.x, h.y) > 1100.0:
			H.drop(i)
	var free: Array = []
	for k in ROW:
		for s in SPOKES:
			var a := s * 360.0 / SPOKES + 15.0
			var d := FIRST + k * GAP
			var p := Vector2(h.x + U.ldx(d, a), h.y + U.ldy(d, a))
			if not sim.map.blocked_wide(p.x, p.y, 14.0):
				free.append({"x": p.x, "y": p.y, "a": a, "k": k})
	for i in H.count:
		var best := -1
		var bd := 1.0e12
		for q in free.size():
			var d := U.pdist(H.x[i], H.y[i], free[q]["x"], free[q]["y"])
			if d < bd:
				bd = d
				best = q
		# more of them than places: the rest stays where it is
		_place(H, i, free.pop_at(best) if best >= 0 else {"x": H.x[i], "y": H.y[i]}, 0.0)
	for q in free:
		var out := 330.0 + float(q["k"]) * 26.0
		var i := H.spawn_kind(sim, q["x"] + U.ldx(out, q["a"]), q["y"] + U.ldy(out, q["a"]),
			[Horde.K_WARRIOR, Horde.K_WARRIOR, Horde.K_SCOUT, Horde.K_GUARD][sim.story.rng.randi() % 4])
		_place(H, i, q, 0.25 * float(q["k"]))

func _place(H: Horde, i: int, q: Dictionary, wait: float) -> void:
	_slots[H.ids[i]] = {"x": q["x"], "y": q["y"], "wait": wait, "lie": -1.0}
	H.hitstop[i] = 0.0
	H.twitch[i] = 0.0
	H.flash[i] = 0.0
	H.hit_stun[i] = 0.0
	H.hurt_timer[i] = 0.0
	H.lift[i] = 0.0
	H.frozen[i] = 0.0
	H.burn_time[i] = 0.0
	H.slow_time[i] = 0.0
	H.shock_time[i] = 0.0
	H.rx_el[i] = -1
	H.attack_time[i] = -1.0
	H.clock[i] = float(H.ids[i] % 17) * 0.13           # they do not breathe in step

## One step (Sim.step runs it instead of the fight). answer: null while she has not answered, "" for silence.
func step(sim, answer = null) -> void:
	t += U.DT
	sim.hero.step(sim, {})
	_stand(sim)
	for L in lines:
		L["t"] += U.DT
	match phase:
		"fog":
			var h: Hero = sim.hero
			var k := smoothstep(0.0, 1.0, clampf(t / FOG, 0.0, 1.0))
			sim.course.c = _from.lerp(Vector2(h.x, h.y), k)
			sim.course.zone_r = lerpf(_from_r, FREE, k)
			if t >= KNOCK and _said == 0:
				_said = 1
				sim.emit({"t": "tale_knock"})
			if t >= ASK:
				_to("ask")
		"ask":
			if answer != null:
				right = String(answer) == String(Story.data()["name"])
				_said = 0
				_to("bell" if right else "wrong")
				if right:
					sim.emit({"t": "tale_bell"})
					for id in _slots:
						var i: int = sim.horde.index_of(id)
						if i >= 0:
							_slots[id]["lie"] = LIE_FROM + U.pdist(sim.horde.x[i], sim.horde.y[i], sim.hero.x, sim.hero.y) / LIE_SPEED + sim.story.rng.randf() * 0.5
				else:
					_line(Story.data()["wrong"], 1)
		"wrong":
			if t >= WRONG:
				_end(sim, sim.course.text("title"))
		"bell":
			_bell(sim)

func _bell(sim) -> void:
	sim.course.zone_r = lerpf(FREE, 1900.0, smoothstep(0.0, 1.0, clampf((t - 1.0) / 6.0, 0.0, 1.0)))
	var H: Horde = sim.horde
	for i in range(H.count - 1, -1, -1):
		var S = _slots.get(H.ids[i])
		if S != null and S["lie"] >= 0.0 and t >= S["lie"]:
			sim.emit({"t": "lie_down", "x": H.x[i], "y": H.y[i], "facing": H.facing[i], "who": H.kind[i], "scale": H.scale[i]})
			H.drop(i)
	if _said == 0 and t >= BEAST:
		_said = 1
		sim.emit({"t": "tale_beast"})
	for k in LINES.size():
		if _said == k + 1 and t >= LINES[k]:
			_said = k + 2
			_line(Story.data()["right"][k], k)
	if t >= BELL:
		sim.story.name = String(Story.data()["name"]).capitalize()
		sim.story.changed = true
		_end(sim, String(Story.data()["name"]))

func _line(text: String, who: int) -> void:
	lines.append({"text": text, "t": 0.0, "who": who})

func _end(sim, title: String) -> void:
	_to("done")
	sim.course.phase = "done"
	sim.level_done(title)

## The horde walks to its places and stands, every face to her.
func _stand(sim) -> void:
	var H: Horde = sim.horde
	var h: Hero = sim.hero
	for i in H.count:
		H.clock[i] += U.DT
		var S = _slots.get(H.ids[i])
		if S == null:
			continue
		var act := Horde.A_IDLE
		if S["wait"] > 0.0:
			S["wait"] -= U.DT
		else:
			var d := U.pdist(H.x[i], H.y[i], S["x"], S["y"])
			if d > 2.0:
				var a := U.pdir(H.x[i], H.y[i], S["x"], S["y"])
				var by := minf(d, WALK * U.DT * (1.0 if d < 260.0 else d / 260.0))
				H.x[i] += U.ldx(by, a)
				H.y[i] += U.ldy(by, a)
				H.facing[i] = a
				act = Horde.A_WALK
				var near := U.pdist(h.x, h.y, H.x[i], H.y[i])
				if near < AROUND:                     # nobody walks through her: round her at arm's length
					var out := U.pdir(h.x, h.y, H.x[i], H.y[i]) + 0.6
					H.x[i] = h.x + U.ldx(minf(AROUND, near + 1.5), out)
					H.y[i] = h.y + U.ldy(minf(AROUND, near + 1.5), out)
		if act == Horde.A_IDLE:
			H.facing[i] = U.pdir(H.x[i], H.y[i], h.x, h.y)
		H.action[i] = act

## How strongly a line is to be seen, 0..1.
static func line_alpha(L: Dictionary) -> float:
	return clampf(L["t"] / 1.0, 0.0, 1.0) * clampf((LINE_SHOW - L["t"]) / 1.2, 0.0, 1.0)
