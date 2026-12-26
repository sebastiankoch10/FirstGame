class_name Course
extends RefCounted
## The course of a level (user 26.12.2026; Kampf & Begegnungen 10): three stages of ten minutes, each a map of its own
## with the boss place of the world. At minute 10, 20 and 30 she is pulled into the boss place wherever she stands:
##   open    the map is free. A miniboss that still lives at the minute of the jump has to fall first: until then the
##           clock and the horde stand (held_up, Sim.halt); the guardian of a small arena goes.
##   leave   the game stands, the picture breaks and is drawn into a portal (the picture: Passage)
##   arrive  the boss place: its gates shut, the portal throws her out, the boss appears
##   fight   locked in, no horde, the clock of the run stands (Sim.held)
##   won     the gates open, a portal stands where the boss fell; no enemies, the clock stands: she may fetch what lies
##           on the map and walks into the portal when she likes
##   away    the portal takes her; after minute 10 and 20 the next stage is built behind the picture
##   land    the next stage: the picture comes together again, the clock goes on
##   done    after the boss of minute 30 the level is done
## Replaces the closing level of before (mist from minute 25, one gate open, the miniboss in the boss place) and the way
## down that opened with the two tasks of a stage.

const CALL := 10.0                # the HUD counts down these last seconds
const GRACE := 6.0                # after a miniboss that held the jump up: time to take what it left
const LEAVE := 2.1
const ARRIVE := 3.7
const AWAY := 1.7
const LAND := 1.7
const FAST := 7.0                 # a passage she knows runs this much faster once she rolls
const GATES_AT := 0.3             # of arrive: the gates begin to shut,
const PAN := [1.25, 2.3]          # the camera goes from the gate to her,
const OUT := [2.5, 3.15]          # the portal throws her out
const LAND_OUT := [0.75, 1.35]    # and on the next stage
const PORTAL_WAIT := 0.8          # after the body of the boss is gone
const PORTAL_OPEN := 1.0          # it opens this long and takes nobody yet
const ENTER_R := 46.0
const ENTER_T := 0.22
const ARROW_COL := Color8(210, 180, 255)
const HINT_COL := Color8(238, 224, 255)
## Words of the course per world.
const TEXTS := {
	"schrein": {"goal": "in den Saal", "boss": "Der Waechter des versunkenen Tempels erwacht.", "done": "Der versunkene Tempel ist bezwungen.",
		"title": "VERSUNKENER TEMPEL BEZWUNGEN", "place": "Saal"},
	"tempel": {"goal": "in die Halle des Abstiegs", "boss": "Der Waechter des Abstiegs erwacht.", "done": "Der Tempel ist bezwungen.",
		"title": "TEMPEL BEZWUNGEN", "place": "Halle des Abstiegs"},
	"wald": {"goal": "zur Lichtung am Tempeltor", "boss": "Der Waechter des Tempeltors erwacht.", "done": "Der Wald ist bezwungen.",
		"title": "WALD BEZWUNGEN", "place": "Lichtung am Tempeltor"},
	"nebelgrat": {"goal": "in den Oberen Hof", "boss": "Der Waechter von Nebelgrat erwacht.", "done": "Burg Nebelgrat ist bezwungen.",
		"title": "NEBELGRAT BEZWUNGEN", "place": "Oberer Hof"},
	"glaswueste": {"goal": "in den Glutkrater", "boss": "Der Waechter des Glutkraters erwacht.", "done": "Die Wueste aus Glas ist bezwungen.",
		"title": "WUESTE AUS GLAS BEZWUNGEN", "place": "Glutkrater"},
	"goldstadt": {"goal": "in die Pyramide", "boss": "Der Waechter der goldenen Stadt erwacht.", "done": "Die goldene Stadt ist bezwungen.",
		"title": "GOLDENE STADT BEZWUNGEN", "place": "Pyramide"},
}

var world := "schrein"
var phase := "open"
var t := 0.0                      # seconds in this phase
var clock := 0                    # a real game adds this to the seed of the places, so they lie elsewhere every time
var slot := -1                    # of the boss this jump leads to: 1, 3, 5 (Bosses.SLOTS)
var hid := 0                      # the boss that fights
var boss_key := ""                # who it was: its portal is made of what it was
var may_skip := false             # she has seen a passage before (main.gd): a roll hurries the next
var hurry := false
var built := false
var gates: Array = []             # {side 0 W 1 O 2 N 3 S, x, y, w, shut}
var show_gate := -1               # the one the camera sees shut
var inner := Rect2()              # the boss place inside its walls
var c := Vector2()                # its middle; at the end of the story the middle of the mist (Finale)
var zone_r := 1.0e9               # the mist of the end of the story stands beyond this distance
var gate_in := Vector2()          # the portal she comes out of,
var spot := Vector2()             # where she lands,
var boss_at := Vector2()          # and where the boss appears
var portal := Vector2.INF         # the portal after the victory, INF: none
var portal_t := 0.0               # seconds since it opened
var held_up := false              # a miniboss holds the jump up: clock and horde stand until it leads on,
var grace := 0.0                  # and once it has fallen she has this long to take what it left
var _in_t := 0.0
var _gone_t := 0.0
var _from := Vector2()

## The level has a course: a boss place, the bosses of the schedule and no boss test.
func enabled(sim) -> bool:
	return sim.map.hall.has_area() and sim.bosses.on and sim.bosses.test.is_empty()

func text(key: String) -> String:
	return String(TEXTS.get(world, TEXTS["schrein"]).get(key, ""))

func in_court(x: float, y: float) -> bool:
	return inner.has_point(Vector2(x, y))

## The game stands while the picture changes places (Sim.step).
func passing() -> bool:
	return phase in ["leave", "arrive", "away", "land"]

## The clock of the run stands and nobody comes: from the fight in the boss place until she has gone through the portal,
## and before the jump while a miniboss holds it up (user 26.12.2026: nobody gathers experience meanwhile).
func holding() -> bool:
	return phase == "fight" or phase == "won" or phase == "tale" or (phase == "open" and held_up)

## She is not to be seen: before the portal throws her out, and once it has taken her.
func hidden() -> bool:
	match phase:
		"arrive":
			return t < OUT[0]
		"land":
			return t < LAND_OUT[0]
		"away":
			return t > 0.45
	return false

## The stage a run that starts at this second would be on.
static func stage_at(seconds: float) -> int:
	var n := 1
	for k in [1, 3]:
		n += int(Bosses.SLOTS[k] < seconds)
	return n

## The next main boss of the schedule, -1 after the last.
func next_main(sim) -> int:
	var s: int = sim.bosses.next_slot
	s += int(s % 2 == 0)
	return s if s < Bosses.SLOTS.size() else -1

## Small arenas and circles of waves begin no more from a minute before the jump until the next stage.
func closed(sim, before: float) -> bool:
	if phase != "open":
		return true
	var s := next_main(sim) if enabled(sim) else 5
	return s < 0 or sim.clock() >= Bosses.SLOTS[s] - before

# ---------------------------------------------------------------- the boss place

func prepare(sim) -> void:
	var M: WorldMap = sim.map
	world = M.world
	inner = M.hall
	c = M.hall.get_center()
	gates = []
	for i in M.gates.size():
		gates.append({"side": M.gate_side[i], "x": M.gates[i][0], "y": M.gates[i][1], "w": M.gate_w[i], "shut": false})
	built = true

## The opening of gate q, as thick as its wall.
func gate_rect(q: int) -> Rect2:
	var g: Dictionary = gates[q]
	var half := Vector2(g["w"] * 0.5, 20.0) if g["side"] >= 2 else Vector2(20.0, g["w"] * 0.5)
	return Rect2(Vector2(g["x"], g["y"]) - half, half * 2.0)

func _gates(sim, shut: bool) -> void:
	for i in gates.size():
		if gates[i]["shut"] == shut:
			continue
		gates[i]["shut"] = shut
		var r := gate_rect(i)
		if shut:
			sim.map.add_box(r)
		else:
			sim.map.remove_box(r)
		sim.nav.refresh(r)
		sim.emit({"t": "gate_shut" if shut else "gate_open", "gate": i, "x": gates[i]["x"], "y": gates[i]["y"]})

## The nearest free ground to p inside the place, at least `away` from `off`.
func _free(sim, p: Vector2, r: float, off: Vector2 = Vector2.INF, away: float = 0.0) -> Vector2:
	var room := inner.grow(-r - 20.0)
	for ring in 9:
		for k in (1 if ring == 0 else 12):
			var q := p + Vector2(U.ldx(ring * 45.0, k * 30.0), U.ldy(ring * 45.0, k * 30.0))
			if room.has_point(q) and Form.open(sim, q.x, q.y, r) and (off == Vector2.INF or q.distance_to(off) >= away):
				return q
	return p.clamp(room.position, room.end)

## Where the boss stands, where she lands and where the portal opens beside them: one picture for all three. A boss with
## a place of its own (the pool of the choir) stays there.
func _lay_out(sim, def: BossDef) -> void:
	var home := def.home(sim)
	boss_at = home if home != Vector2.INF else _free(sim, c + Vector2(0, -90), 90.0)
	spot = _free(sim, boss_at + Vector2(0, 275), 30.0, boss_at, 200.0)
	var side := 1.0 if (sim.run_seed + sim.stage) % 2 == 0 else -1.0
	gate_in = _free(sim, spot + Vector2(230 * side, -70), 30.0, spot, 150.0)
	var north: Array = []
	for i in gates.size():
		if gates[i]["side"] == 2:
			north.append(i)
	show_gate = (north[(sim.run_seed + sim.stage) % north.size()] if not north.is_empty() else 0) if not gates.is_empty() else -1

# ---------------------------------------------------------------- the steps

func _to(p: String) -> void:
	phase = p
	t = 0.0

## One step of the game: the free map, the fight, the time after it (Sim.step, after the bosses).
func step(sim) -> void:
	if not enabled(sim):
		return
	if not built:
		prepare(sim)
	t += U.DT
	var stood := holding()
	match phase:
		"open":
			_open_step(sim)
		"fight":
			if sim.bosses.by_hid(hid).is_empty():
				_win(sim)
		"won":
			_won_step(sim)
	if stood:                              # not the step that brought the minute: the clock stands on it, not before it
		sim.held += U.DT

func _open_step(sim) -> void:
	var s := next_main(sim)
	if s < 0:
		if sim.bosses.final_down:          # a run that was left after its last victory
			back_after(sim, 5)
		return
	if not held_up and sim.clock() < Bosses.SLOTS[s]:
		return
	sim.mev.hush(sim)                      # the guardian of a small arena goes, a miniboss does not
	if sim.bosses.next_slot < s or not sim.bosses.list.is_empty():
		if not held_up:
			held_up = true
			sim.halt()
			sim.emit({"t": "time_halt", "x": sim.hero.x, "y": sim.hero.y})
		grace = GRACE
		return
	if held_up and grace > 0.0:
		grace -= U.DT
		return
	slot = s
	_from = Vector2(sim.hero.x, sim.hero.y)
	hurry = false
	_to("leave")
	sim.emit({"t": "jump_leave", "x": sim.hero.x, "y": sim.hero.y})

## The passages (Sim.step runs nothing else): deterministic like every step of the run.
func pass_step(sim, inp: Dictionary) -> void:
	if may_skip and t > 0.3 and (inp.get("dodge", false) or inp.get("jump", false)):     # not the roll she was just in
		hurry = true
	var was := t
	t += U.DT * (FAST if hurry else 1.0)
	match phase:
		"leave":
			if t >= LEAVE:
				_into_hall(sim)
		"arrive":
			if was < GATES_AT and t >= GATES_AT:
				_gates(sim, true)
			if was < PAN[0] and t >= PAN[0]:
				sim.emit({"t": "hall_stir", "x": boss_at.x, "y": boss_at.y})
			_throw_out(sim, was, OUT[0], OUT[1], boss_at)
			if t >= ARRIVE:
				_fight(sim)
		"away":
			var k := smoothstep(0.0, 0.45, t)
			var to := portal - Vector2(0, 4)
			sim.hero.x = lerpf(_from.x, to.x, k)
			sim.hero.y = lerpf(_from.y, to.y, k)
			sim.hero.jump_height = 26.0 * k
			if t >= AWAY:
				_through(sim)
		"land":
			_throw_out(sim, was, LAND_OUT[0], LAND_OUT[1], spot + Vector2(0, -100))
			if t >= LAND:
				hurry = false
				_to("open")

## The portal throws her from gate_in to spot; then she faces `face`.
func _throw_out(sim, was: float, a: float, b: float, face: Vector2) -> void:
	var h: Hero = sim.hero
	if t < a:
		h.x = gate_in.x
		h.y = gate_in.y
		return
	if was >= b:
		return
	if was < a:
		sim.emit({"t": "portal_out", "x": gate_in.x, "y": gate_in.y})
	var p := clampf((t - a) / (b - a), 0.0, 1.0)
	h.x = lerpf(gate_in.x, spot.x, p)
	h.y = lerpf(gate_in.y, spot.y, p)
	h.jump_height = 30.0 * (1.0 - p) + 74.0 * 4.0 * p * (1.0 - p)
	h.jump_time = p * Hero.JUMP_DURATION
	h.jump_direction = U.pdir(gate_in.x, gate_in.y, spot.x, spot.y)
	h.motion = Hero.RISING if p < 0.5 else Hero.FALLING
	sim.arcane.fox.put(h.x + Fox.SIDE, h.y + 4.0, h.jump_height * 0.8 if p < 1.0 else 0.0, h.jump_direction)
	if p >= 1.0:
		h.motion = Hero.GROUNDED
		h.jump_height = 0.0
		h.facing = U.pdir(h.x, h.y, face.x, face.y)
		sim.emit({"t": "portal_landed", "x": h.x, "y": h.y})

## Behind the broken picture: what was on the map goes without a trace, she is in the boss place.
func _into_hall(sim) -> void:
	sim.sweep()
	sim.places.hush()
	sim.hero.rest()
	_lay_out(sim, load(Bosses.DEFS[sim.bosses.main_order[slot / 2]]).new())
	sim.hero.x = gate_in.x
	sim.hero.y = gate_in.y
	_to("arrive")
	sim.emit({"t": "jump_arrive", "x": spot.x, "y": spot.y})

func _fight(sim) -> void:
	hurry = false
	sim.bosses.next_slot = slot + 1
	var b: Dictionary = sim.bosses.hall_boss(sim, slot, boss_at)
	hid = b["hid"]
	boss_key = b["key"]
	_to("fight")
	if slot == 5:
		sim.emit({"t": "hall_text", "key": "boss", "text": text("boss")})

# ---------------------------------------------------------------- after the fight

func _win(sim) -> void:
	_gates(sim, false)
	_to("won")
	portal = Vector2.INF
	portal_t = 0.0
	_in_t = 0.0
	_gone_t = 0.0
	if slot == 5:
		if not sim.story.final_words(sim):    # its last words instead, the first time
			sim.emit({"t": "course_cleared", "text": text("done"), "col": HINT_COL})

## A run that was left after a victory goes on beside the portal of that boss.
func back_after(sim, s: int) -> void:
	if not built:
		prepare(sim)
	slot = s
	var def: BossDef = load(Bosses.DEFS[sim.bosses.main_order[s / 2]]).new()
	_lay_out(sim, def)
	boss_key = def.id
	sim.hero.x = spot.x
	sim.hero.y = spot.y
	_to("won")

func _won_step(sim) -> void:
	var h: Hero = sim.hero
	var her := Vector2(h.x, h.y)
	if portal == Vector2.INF:
		_gone_t += U.DT
		if _gone_t < PORTAL_WAIT:
			return
		portal = _free(sim, boss_at + Vector2(0, -40) if sim.bosses.fell == Vector2.INF else sim.bosses.fell + Vector2(0, -120), 60.0, her, 170.0)
		portal_t = 0.0
		sim.emit({"t": "portal_open", "x": portal.x, "y": portal.y, "key": boss_key, "col": ARROW_COL,
			"text": "Ein Portal oeffnet sich. Hol dir, was noch liegt, dann geh hindurch."})
		return
	portal_t += U.DT
	if portal_t < PORTAL_OPEN or her.distance_to(portal) > ENTER_R:
		_in_t = 0.0
		return
	_in_t += U.DT
	if _in_t < ENTER_T:
		return
	if slot == 5 and sim.story.ask(sim):       # the very end: the mist comes before the portal takes her (Finale)
		_to("tale")
		return
	_from = her
	hurry = false
	h.rest()
	_to("away")
	sim.emit({"t": "jump_away", "x": portal.x, "y": portal.y, "last": slot == 5})

func _through(sim) -> void:
	portal = Vector2.INF
	sim.hero.rest()
	if slot == 5:
		phase = "done"
		sim.level_done(text("title"))
		return
	sim.next_stage()

## The next stage stands (Sim.next_stage): she comes out of the portal at its start.
func arrive_on(sim) -> void:
	prepare(sim)
	held_up = false
	grace = 0.0
	portal = Vector2.INF
	portal_t = 0.0
	spot = Vector2(sim.hero.x, sim.hero.y)
	gate_in = spot
	for d in [Vector2(0, -170), Vector2(170, -60), Vector2(-170, -60), Vector2(0, 150)]:
		if Form.open(sim, spot.x + d.x, spot.y + d.y, 26.0):
			gate_in = spot + d
			break
	sim.hero.x = gate_in.x
	sim.hero.y = gate_in.y
	_to("land")

# ---------------------------------------------------------------- what the picture shows

## What the camera looks at in the boss place before the fight, INF: her. First the gate that shuts, then over the place
## of the boss to the portal and her.
func look() -> Vector2:
	if phase != "arrive":
		return spot if phase == "land" else Vector2.INF
	var mid := spot.lerp(boss_at, 0.4)
	if show_gate < 0:
		return mid
	var g := Vector2(gates[show_gate]["x"], gates[show_gate]["y"]) + Vector2(0, 95)
	return g.lerp(mid, smoothstep(PAN[0], PAN[1], t))

## Line of the HUD: the last seconds before the jump, or what holds it up. {} when nothing stands there.
func hud(sim) -> Dictionary:
	if sim.inter != null and not sim.over:
		return sim.inter.line()
	if sim.over or phase != "open" or not enabled(sim):
		return {}
	var s := next_main(sim)
	if s < 0:
		return {}
	var left: float = Bosses.SLOTS[s] - sim.clock()
	if left > CALL:
		return {}
	if left > 0.0 and not held_up:
		return {"text": "Es zieht dich %s: %d" % [text("goal"), int(ceilf(left))], "col": HINT_COL}
	if holder(sim) != Vector2.INF:
		return {"text": "Die Zeit steht still, bis der Miniboss faellt", "col": HINT_COL}
	return {"text": "Es zieht dich %s: %d" % [text("goal"), int(ceilf(maxf(0.0, grace)))], "col": HINT_COL}

## The point the arrow at the edge of the screen shows: the portal; INF: none.
func goal() -> Vector2:
	return portal if phase == "won" else Vector2.INF

## The miniboss that holds the jump up: nothing else moves on the map, so an arrow leads to it too. INF: none.
func holder(sim) -> Vector2:
	if phase == "open" and held_up:
		for b in sim.bosses.list:
			if not b["dying"]:
				return Vector2(b["x"], b["y"])
	return Vector2.INF

func state_of() -> Array:
	return [phase, snappedf(t, 0.001), slot, hid, portal, snappedf(portal_t, 0.001)]
