class_name Music
extends Node
## The music (fg_music_set and fg_audio_tick of the GameMaker version, K74): the title, one piece per world, two boss
## themes in turn and one for the end boss, by Kevin MacLeod under CC BY 4.0 (CREDITS, shown in the title under
## "Musik und Lizenzen"); since 24.12.2026 worlds may have a piece of our own from the local music model (OWN,
## tests/tools/musik/lied.py). One node under the root of the tree that lives across the scenes, so the same piece plays
## on from the title into the run without a restart. The scenes say every frame what plays (want) and what holds the
## game (paused, warn); the volume of the setting is on the bus Musik (Settings).

const DIR := "res://assets/music/"
const WORLDS := ["wald", "tempel", "schrein", "nebelgrat", "goldstadt", "glaswueste"]   # one piece per world (level_music_asset), else the forest
const SLOW := 2.5           # a new piece in the same context (the end boss theme after a boss theme)
const FAST := 0.65          # every other change
const PAUSE_DUCK := 0.45    # in a run that is held by a window or the pause
const DANGER_DUCK := 0.72   # while a boss hazard warns, so the warning cues stand out
const DANGER_RATE := 6.0
const CREDITS := [["Titel", "Crusade"], ["Wald", "Willow and the Light"], ["Tempel", "Temple of the Manes"],
	["Versunkener Tempel", "Shadowlands 1 - Horizon"], ["Burg Nebelgrat", "Lord of the Land"],
	["Goldene Stadt", "Finding the Balance"],
	["Bosskampf", "Clash Defiant"], ["Bosskampf", "Volatile Reaction"], ["Endboss", "Five Armies"]]
const CREDIT_LINE := "Kevin MacLeod (incompetech.com), Licensed under Creative Commons: By Attribution 4.0 License, http://creativecommons.org/licenses/by/4.0/"
const OWN := [["Die Wueste aus Glas", "glaswueste"]]   # where it plays and its key: our own pieces (how each was made: Audio/Music/ki/<key>.json)
const OWN_LINE := "Eigene Stuecke, auf dem eigenen Rechner erzeugt mit dem Musikmodell ACE-Step 1.5 (MIT-Lizenz)."

static var one: Music        # the node of the tree (at)

var context := ""            # menu, level, boss or none
var track := ""              # the key of the piece that plays ("" none)
var fade := 1.0              # 0..1 of the change to the new piece
var fade_time := FAST
var retire_level := 0.0      # the share the old piece had when the change began
var paused := false          # set by the scene: the run is held
var warn := false            # set by the scene: a boss hazard warns
var danger := 1.0
var muted := false           # pictures and tests (option mute): no piece at all
var starts := 0              # pieces begun
var players: Array = []      # two players: the current one and the one fading out
var cur := -1                # index of the current player, -1 none
var old := -1                # index of the one fading out, -1 none

## The node of the tree, made on first use (added at the end of the frame: the scene may be setting up its children).
static func at(tree: SceneTree) -> Music:
	if not is_instance_valid(one):
		one = Music.new()
		one.name = "Music"
		tree.root.add_child.call_deferred(one)
	return one

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Settings.buses()
	_players()

## The game ends: the pieces are let go, else Godot reports their streams as still in use.
func _exit_tree() -> void:
	for p in players:
		(p as AudioStreamPlayer).stop()
		(p as AudioStreamPlayer).stream = null

func _players() -> void:
	if not players.is_empty():
		return
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = Settings.MUSIC_BUS
		p.volume_db = -80.0
		add_child(p)
		players.append(p)

## The piece of a context (fg_music_set): the title in the menu, the world's piece in a level, the end boss theme
## while the boss of minute 30 fights, else the two boss themes in turn (fights counts the boss fights of the run).
static func track_for(ctx: String, world: String, final: bool, fights: int) -> String:
	match ctx:
		"menu":
			return "title"
		"level":
			return world if world in WORLDS else "wald"
		"boss":
			if final:
				return "endboss"
			return "boss_a" if posmod(fights - 1, 2) == 0 else "boss_b"
	return ""

## The context of a run (fg_audio_tick): none once it is over, boss while a boss fights, else level.
static func run_context(sim) -> String:
	return "none" if sim.over or sim.story.telling() else ("boss" if not sim.bosses.list.is_empty() else "level")

## The piece of a run now: its world, the boss themes, the end boss theme while the boss of minute 30 fights.
static func run_track(sim) -> String:
	return track_for(run_context(sim), sim.map.world, sim.bosses.final_up(), sim.bosses.fights)

## A boss hazard in its warning phase (bv2_hazards: age < warning).
static func warning(hazards: Array) -> bool:
	for h in hazards:
		if float(h["age"]) < float(h["warning"]):
			return true
	return false

## The context and its piece: the same piece plays on across contexts; a new piece in the same context fades in over
## 2.5 s, every other change over 0.65 s, while the old one fades out.
func want(ctx: String, key: String) -> void:
	if muted:
		key = ""
	if key == track and (key == "" or _playing(cur)):
		context = ctx
		return
	fade_time = SLOW if context == ctx and track != key and key != "" and track != "" else FAST
	if old >= 0:
		_stop(old)
	old = cur
	retire_level = fade
	context = ctx
	track = key
	fade = 0.0
	cur = -1
	if key != "":
		cur = 0 if old != 0 else 1
		starts += 1
		_start(cur, key)

## The share of the setting's volume each piece has now (fade, the ducks of pause and danger).
func gain() -> float:
	return (PAUSE_DUCK if paused else 1.0) * danger

func gain_current() -> float:
	return gain() * fade if cur >= 0 else 0.0

func gain_old() -> float:
	return gain() * retire_level * (1.0 - fade) if old >= 0 else 0.0

func step(dt: float) -> void:
	fade = minf(1.0, fade + maxf(0.0, dt) / fade_time)
	danger = lerpf(danger, DANGER_DUCK if warn else 1.0, minf(1.0, maxf(0.0, dt) * DANGER_RATE))
	_volume(cur, gain_current())
	_volume(old, gain_old())
	if old >= 0 and (fade >= 1.0 or (is_inside_tree() and not _playing(old))):
		_stop(old)
		old = -1

func _process(dt: float) -> void:
	step(dt)

func _start(i: int, key: String) -> void:
	if not is_inside_tree():
		return
	_players()
	var s := load(DIR + key + ".ogg") as AudioStreamOggVorbis
	if s == null:
		return
	s.loop = true
	var p: AudioStreamPlayer = players[i]
	p.stream = s
	p.volume_db = -80.0
	p.play()

func _stop(i: int) -> void:
	if i >= 0 and i < players.size():
		(players[i] as AudioStreamPlayer).stop()

func _playing(i: int) -> bool:
	if not is_inside_tree():
		return i >= 0           # outside the tree (tests) a begun piece counts as playing
	return i >= 0 and i < players.size() and (players[i] as AudioStreamPlayer).playing

func _volume(i: int, x: float) -> void:
	if i >= 0 and i < players.size():
		(players[i] as AudioStreamPlayer).volume_db = linear_to_db(maxf(x, 0.0001))
