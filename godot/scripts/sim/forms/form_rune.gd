class_name FormRune
extends Form
## What the runes Splitter and Spur of one ability leave in the world (Runes): small shots that fly on from an enemy it
## hit, and spots of its element on its way that go on hurting whoever stands in them. It carries the id, the element and
## the rank of its ability, so its damage counts for it and sets off the same reactions; it has no runes of its own, so
## nothing bursts twice. Abilities.twins hands it to the step, the damage meter and the picture.

const SHARDS := 3
const SHARD_FAN := 42.0           # degrees between them
const SHARD_SPEED := 6.0
const SHARD_RANGE := 132.0
const SHARD_R := 9.0
const SHARDS_MAX := 30
const TRACK_R := 38.0
const TRACKS_MAX := 14
const BEAT := 30                  # steps between two strikes of the track

var beat := 0
var shards_n := 0
var tracks_n := 0

func of(f: Form) -> void:
	setup(f.id)
	key = "rune"
	mixed_in = true
	bare = true
	rank = f.rank

## Enemy `from` bursts at (x, y): three small shots go on in the direction of the blow; they pass the one they came from.
func burst(x: float, y: float, dir: float, damage: float, from: int) -> void:
	for k in SHARDS:
		if shards_n >= SHARDS_MAX:
			return
		shards_n += 1
		add_thing({"look": "shot", "x": x, "y": y, "dir": dir + (k - 1) * SHARD_FAN, "left": SHARD_RANGE, "dmg": damage, "from": from, "h": 16.0, "s": 0.5, "lit": 0.0,
			"dur": 2.0})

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
