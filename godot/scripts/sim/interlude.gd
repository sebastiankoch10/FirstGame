class_name Interlude
extends RefCounted
## A Zwischenlevel (user 26.12.2026, Leitbild 2 and Boss-Design E7): between two levels a single place in the world of
## the level before, with nothing in it but an unleashed boss (Unleashed). She comes with the build that won the level, full of life
## and with the lives she has left. No clock, no horde, no place, no choice, no level-up: it stands there and begins when she strikes it. It is
## the last part of her run: whether she wins or falls, the build ends here and the next level is open anyway; a
## victory brings one legendary piece. The rows stand in Campaign.INTERS; Sim.inter holds the running one.

const CLEAR := 7.0                # seconds from its going to the end screen
const CALM := 0.22                # how fast the light of the place follows what happens (shares of a second)

var row := {}                     # Campaign.inter
var boss := {}                    # the unleashed boss (Bosses.list)
var seconds := 0.0                # of this part: they count on the account
var clear_timer := -1.0
var beaten := false               # it turned to go: from here on she has won, whatever comes (settle)
var msg := ""                     # what it tells her in the HUD,
var msg_t := 0.0                  # and for how long still
var saved := {}                   # the run as it came in: quitting brings her back to this (RunSave)
var mood := 0.0                   # where the light of the place stands (WorldChange, keys "moor"): 0 it sleeps, 0.3 the fight, 0.55 the
                                  # place shrinks, 0.8 it stood up again, 1 it is beaten: morning

## Before the first step (main.gd, tests): the place instead of the map of the level, nothing of a level in it.
static func enter(sim, index: int) -> Interlude:
	var I := Interlude.new()
	I.row = Campaign.inter(index)
	sim.inter = I
	if sim.base_map == null:
		sim.base_map = sim.map
	sim.gen_on = true
	sim.stage = 1
	sim.map = WorldMap.from_data(MapClearing.build(I.row["world"], sim.base_map, sim.run_seed))
	sim.nav = Nav.new(sim.map)
	sim.hero.x = sim.map.start.x
	sim.hero.y = sim.map.start.y
	sim.mev.setup(sim)
	sim.mev.on = false
	sim.places.on = false
	sim.population.on = false
	sim.bosses.on = false
	return I

## Once she is here with her build: the boss stands in the middle. Its strength is that of minute 30 (set_multipliers).
func begin(sim) -> void:
	sim.time = maxf(sim.time, Sim.RUN_SECONDS)
	sim.held = sim.time - Sim.RUN_SECONDS - 0.5   # the clock of the run stands at 30:00, as in every boss place (Course)
	sim.set_multipliers()
	sim.progress.next_level_time = 1.0e12
	sim.bosses.final_down = false      # her saved run still knows the end boss of the level she won
	sim.hero.hp = sim.hero.max_hp
	sim.hero.hp_trail = sim.hero.hp
	if saved.is_empty():
		saved = RunSave.before_inter(sim)
	boss = Unleashed.make(sim, row["boss"], row["boss_name"], row["attacks"])
	_say(row["waits"], 6.0)

func _say(text: String, time: float) -> void:
	msg = text
	msg_t = time

## Its line in the HUD (Course.hud), {} when it says nothing.
func line() -> Dictionary:
	return {"text": msg, "col": Course.HINT_COL} if msg_t > 0.0 else {}

func step(sim) -> void:
	seconds += U.DT
	sim.held += U.DT
	msg_t = maxf(0.0, msg_t - U.DT)
	if boss.is_empty():
		return
	var F: Dictionary = boss["free"]
	if F["awake"] and msg == row["waits"]:       # it wakes: the line has had its time
		msg_t = minf(msg_t, 0.4)
	sim.map.water_h = MapClearing.level(F["r"])
	mood = move_toward(mood, _mood_of(sim, F), CALM * U.DT)
	if boss["dying"] and not beaten:
		beaten = true
		sim.account.set_inter(sim.level_index, "won")
	if clear_timer < 0.0 and sim.bosses.final_down:
		clear_timer = CLEAR
		_say(row["done"], CLEAR)
		sim.emit({"t": "course_cleared", "text": row["done"]})
	if clear_timer >= 0.0:
		clear_timer -= U.DT
		if clear_timer <= 0.0:
			_won(sim)

func _mood_of(sim, F: Dictionary) -> float:
	if sim.bosses.final_down or boss["dying"]:
		return 1.0
	if F["risen"]:
		return 0.8
	return 0.55 if F["sunk"] else (0.3 if F["awake"] else 0.0)

## It is on its way and she leaves the game, or something still strikes her down: the victory counts at once, so nobody can
## take its piece and fight for it a second time.
func settle(sim) -> void:
	if beaten and not sim.over:
		sim.hero.hp = maxf(1.0, sim.hero.hp)
		_won(sim)

func _won(sim) -> void:
	for d in sim.gear.drops.duplicate():      # its piece is hers even when she did not walk over it
		if d["item"]["rarity"] == 3 and sim.gear.receive(sim, d["item"]):
			sim.gear.drops.erase(d)
	sim.over = true
	sim.won = true
	sim.done_title = row["title"]
	sim.account.set_inter(sim.level_index, "won")
	sim.account.end_run(seconds, 0)
	sim.emit({"t": "run_won", "title": row["title"]})

## Her last life is gone here: only the reward is lost.
func fell(sim) -> void:
	sim.account.set_inter(sim.level_index, "lost")
	sim.account.end_run(seconds, 0)

## What "Spiel fortsetzen" brings back: the beginning of the fight, with the lives she has now.
func snapshot(sim) -> Dictionary:
	var S := saved.duplicate(true)
	S["lives"] = sim.lives
	S["last_stand"] = sim.hero.last_stand_used
	S["stamp"] = Saves.stamp()
	return S
