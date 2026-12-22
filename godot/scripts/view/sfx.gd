class_name Sfx
extends Node
## Plays the recorded sounds taken over from the GameMaker version (tests/tools/godot/import_assets.py).
## A cue holds several takes; the same cue does not start twice within 70 ms.

const THROTTLE := 0.07
var slots := {}
var players: Array = []
var last := {}
var next := 0
var muted := false
var calls := 0                  # cues asked for that have a sound (also when muted): measuring the five rules
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	var f := FileAccess.open("res://assets/sfx/slots.json", FileAccess.READ)
	if f == null:
		return
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	for k in d:
		var list: Array = []
		for file_name in d[k]:
			var s = load("res://assets/sfx/" + file_name)
			if s != null:
				list.append(s)
		slots[k] = list
	Settings.buses()
	for i in 16:
		var p := AudioStreamPlayer.new()
		p.bus = Settings.EFFECTS_BUS     # the volume of the effects (Settings)
		add_child(p)
		players.append(p)

func play(cue: String, volume: float = 1.0) -> void:
	var known: bool = slots.has(cue) and not (slots[cue] as Array).is_empty()
	if known:
		calls += 1
	if muted or not known:
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now - last.get(cue, -10.0) < THROTTLE:
		return
	last[cue] = now
	var p: AudioStreamPlayer = players[next]
	next = (next + 1) % players.size()
	p.stream = slots[cue][rng.randi() % slots[cue].size()]
	p.volume_db = linear_to_db(clampf(volume, 0.01, 1.0)) - 6.0
	p.pitch_scale = rng.randf_range(0.95, 1.05)
	p.play()
