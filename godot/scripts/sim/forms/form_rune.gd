class_name FormRune
extends Form
## What the runes of one ability leave in the world (RuneWork): small shots that fly on from an enemy it hit (Splitter),
## one that leaps on from enemy to enemy (Sprung), the burst of who died of it (Zuender) and spots of its element on its
## way that go on hurting whoever stands in them (Spur). It carries the id, the element and the rank of its ability, so
## its damage counts for it and sets off the same reactions; it has no runes of its own, so nothing sets off itself.
## Abilities.leavings hands it to the step, the damage meter and the picture.

const SHARDS := 3
const SHARD_FAN := 42.0           # degrees between them
const SHARD_SPEED := 6.0
const SHARD_RANGE := 132.0
const SHARD_R := 9.0
const SHARDS_MAX := 30
const LEAP_R := 170.0             # so far a leap finds the next enemy
const LEAP_SPEED := 9.0
const LEAPS_MAX := 16
const TRACK_R := 38.0
const TRACKS_MAX := 14
const BEAT := 30                  # steps between two strikes of the track

var beat := 0
var shards_n := 0
var tracks_n := 0
var leaps_n := 0

func of(f: Form) -> void:
	setup(f.id)
	key = "rune"
	part_of = true
	rank = f.rank

## Enemy `from` bursts at (x, y): three small shots go on in the direction of the blow; they pass the one they came from.
func burst(x: float, y: float, dir: float, damage: float, from: int) -> void:
	for k in SHARDS:
		if shards_n >= SHARDS_MAX:
			return
		shards_n += 1
		add_thing({"look": "shot", "x": x, "y": y, "dir": dir + (k - 1) * SHARD_FAN, "left": SHARD_RANGE, "dmg": damage, "from": from, "h": 16.0, "s": 0.5, "lit": 0.0,
			"dur": 2.0})

## From enemy `from` at (x, y) it leaps on to the next one, `more` times in all; never twice to the same.
func leap(sim, x: float, y: float, damage: float, from: int, more: int, seen: Array = []) -> void:
	seen.append(from)
	var e := next_free(sim.horde, x, y, LEAP_R, seen)
	if e < 0 or leaps_n >= LEAPS_MAX:
		return
	leaps_n += 1
	var at: Vector2 = Vector2(sim.horde.x[e], sim.horde.y[e])
	sim.emit(tag("rune_leap", {"x": x, "y": y, "tx": at.x, "ty": at.y}))
	add_thing({"look": "shot", "leap": more, "x": x, "y": y, "dir": 0.0, "to": sim.horde.ids[e], "seen": seen, "dmg": damage, "h": 18.0, "s": 0.7, "lit": 0.4,
		"dur": 1.2})

## Who died here bursts and strikes everyone round it.
func blast(sim, x: float, y: float, r: float, damage: float) -> void:
	var n := area(sim, x, y, r, damage)
	sim.emit(tag("rune_blast", {"x": x, "y": y, "radius": r, "hit": n, "dry": sim.map.is_dry(x, y)}))

## A spot of the track; the oldest goes when too many lie.
func lay(x: float, y: float, r: float, damage: float, seconds: float) -> void:
	if tracks_n >= TRACKS_MAX:
		for i in things.size():
			if things[i]["look"] == "field":
				things.remove_at(i)
				tracks_n -= 1
				break
	tracks_n += 1
	add_thing({"look": "field", "x": x, "y": y, "r": r, "dmg": damage, "dur": seconds * dur_k, "k": 0.0, "low": true, "lit": 1.0 if tracks_n % 3 == 1 else 0.0})

func step(sim) -> void:
	if things.is_empty():
		return
	beat += 1
	for i in range(things.size() - 1, -1, -1):
		var t: Dictionary = things[i]
		t["age"] += U.DT
		if t.has("leap"):
			if _hop(sim, t):
				things.erase(t)
				leaps_n -= 1
			continue
		if t["look"] == "shot":
			if _fly(sim, t):
				things.remove_at(i)
				shards_n -= 1
			continue
		t["k"] = clampf(minf(float(t["age"]) / 0.15, (float(t["dur"]) - float(t["age"])) / 0.4), 0.0, 1.0)
		if t["age"] >= t["dur"]:
			things.remove_at(i)
			tracks_n -= 1
	if tracks_n > 0 and beat % BEAT == 0:
		_burn(sim)

## One step of a small shot; true when it is gone. It looks for a body every other step.
func _fly(sim, t: Dictionary) -> bool:
	t["x"] += U.ldx(SHARD_SPEED, t["dir"])
	t["y"] += U.ldy(SHARD_SPEED, t["dir"])
	t["left"] -= SHARD_SPEED
	if t["left"] <= 0.0 or t["age"] >= t["dur"]:
		return true
	if (beat + int(t["id"])) % 2 == 0:
		return false
	if sim.map.blocked(t["x"], t["y"], 4.0):
		return true
	for e in around(sim.horde, t["x"], t["y"], SHARD_R):
		if sim.horde.ids[e] != t["from"]:
			hit(sim, e, t["dmg"], t["dir"])
			return true
	return false

## One step of a leap toward its enemy; true when it arrived (and the next one is on its way) or lost it.
func _hop(sim, t: Dictionary) -> bool:
	var H: Horde = sim.horde
	var e := alive(H, t["to"])
	if e < 0 or t["age"] >= t["dur"]:
		return true
	var d := U.pdist(t["x"], t["y"], H.x[e], H.y[e])
	t["dir"] = U.pdir(t["x"], t["y"], H.x[e], H.y[e])
	if d > LEAP_SPEED:
		t["x"] += U.ldx(LEAP_SPEED, t["dir"])
		t["y"] += U.ldy(LEAP_SPEED, t["dir"])
		return false
	var at := Vector2(H.x[e], H.y[e])
	hit(sim, e, t["dmg"], t["dir"])
	sim.emit(tag("ab_pierce", {"x": at.x, "y": at.y, "dir": t["dir"]}))
	if t["leap"] > 1:
		leap(sim, at.x, at.y, t["dmg"], t["to"], t["leap"] - 1, t["seen"])
	return true

## The track strikes: everyone standing in it once, however many spots overlap.
func _burn(sim) -> void:
	var struck := {}
	for t in things:
		if t["look"] != "field":
			continue
		for e in around(sim.horde, t["x"], t["y"], t["r"]):
			if not struck.has(e):
				struck[e] = t["dmg"]
	for e in struck:
		hit(sim, e, struck[e], 270.0)
