class_name Sim
extends RefCounted
## The game logic of a run: no nodes, no pictures, no clock of its own. One call of step() is one of the 60 steps of
## a second. With the same seed and the same input it runs the same way every time (tests, recordings, measurement).
## A run lasts 30 minutes in the Versunkener Tempel; it ends with the clock or with the hero's third death.

const RUN_SECONDS := 1800.0
const LIVES := 3
const LEVEL_INDEX := 2            # campaign level index of the Versunkener Tempel (Akt 1 - Level 3, campaign_config)
const LEVEL_HP := 1.80            # its multipliers (level_definitions)
const LEVEL_DMG := 1.30
const LEVEL_XP := 1.6             # experience factor of the account in this level (campaign_config xp)
const HP_PER_MINUTE := 0.07
const DMG_PER_MINUTE := 0.06
const REVIVE_GUARD := 3.0
const REVIVE_CLEAR := 300.0

var map: WorldMap
var nav: Nav
var hero := Hero.new()
var horde := Horde.new()
var heavy := Heavy.new()
var arcane := Arcane.new()        # the Arkanistin's spells (her class)
var abilities := Abilities.new()
var shots := Shots.new()
var hazards := Hazards.new()
var bosses := Bosses.new()
var population := Population.new()
var progress := Progress.new()
var pickups := Pickups.new()
var elements := Elements.new()
var reactions := Reactions.new()
var gear := Gear.new()            # her equipment (finds of bosses, worn values)
var account := Account.new()      # the account level: experience of all runs, a talent point per level
var rng := RandomNumberGenerator.new()
var events: Array = []
var tick := 0
var time := 0.0                   # seconds of the run (stands in a freeze, a choice and the life window)
var freeze_t := 0.0
var lives := LIVES
var life_lost := false            # the window "Leben verloren" is open
var over := false
var won := false
var hp_mult := LEVEL_HP
var dmg_mult := LEVEL_DMG
# run statistics
var kills := 0
var elite_kills := 0
var damage_dealt := 0.0
var hits_taken := 0
var perfect_dodges := 0
var shots_cut := 0
var last_hurt := ""
var hit_by := 0                   # id of the enemy that strikes the hero in this very moment (fm_hit_by); 0 otherwise
var test_no_death := false        # tests and recordings of a whole run: a lost life costs nothing
var test_invulnerable := false    # the boss test (F1, boss_test_tick): nothing hurts her
var test_deaths := 0
var prof = null                   # measurements: set to {} and every part of a step adds its microseconds

func _init(stage_path: String, seed_value: int = 1) -> void:
	map = WorldMap.load_stage(stage_path)
	nav = Nav.new(map)
	rng.seed = seed_value
	hero.x = map.start.x
	hero.y = map.start.y
	hero.facing = 90.0
	population.setup(self)
	pickups.setup(seed_value)
	abilities.setup(seed_value)
	abilities.rx = reactions
	elements.setup(seed_value)
	gear.setup(seed_value)
	gear.level_index = LEVEL_INDEX

func emit(e: Dictionary) -> void:
	events.append(e)

func take_events() -> Array:
	var out := events
	events = []
	return out

## Everything stands for a moment (the freeze of a hard hit).
func freeze(seconds: float) -> void:
	freeze_t = maxf(freeze_t, seconds)

func set_multipliers() -> void:
	var minute := time / 60.0
	hp_mult = LEVEL_HP * (1.0 + minute * HP_PER_MINUTE)
	dmg_mult = LEVEL_DMG * (1.0 + minute * DMG_PER_MINUTE)

func paused() -> bool:
	return over or life_lost or not progress.choice.is_empty()

## inp: mx, my (direction), amount (0..1), dodge, jump (pressed this step), confirm (the life window), choose (card
## number of an open choice, -1 for none), reroll (new cards for the open level-up), link ([place, element]: the drag
## menu linked an element to an ability).
func step(inp: Dictionary) -> void:
	tick += 1
	if over:
		return
	var lk = inp.get("link")
	if lk is Array and (lk as Array).size() == 2 and progress.choice.is_empty() and not life_lost:
		elements.link(self, int(lk[0]), int(lk[1]))
	if not progress.choice.is_empty():
		progress.choice_age += U.DT
		var k: int = inp.get("choose", -1)
		if inp.get("reroll", false) and progress.choice_age >= 0.35:
			progress.reroll(self)
		elif k >= 0 and progress.choice_age >= 0.35:
			progress.choose(self, k)
		return
	if life_lost:
		if inp.get("confirm", false):
			_revive()
		return
	if freeze_t > 0.0:
		freeze_t -= U.DT
		return
	time += U.DT
	if prof != null:
		_step_measured(inp)
	else:
		horde.look(hero.x, hero.y)
		hero.step(self, inp)
		nav.step(hero.x, hero.y)
		bosses.step(self)
		heavy.step(self)
		arcane.step(self)
		abilities.step(self)
		reactions.step(self)
		horde.step(self)
		shots.step(self)
		hazards.step(self)
		population.step(self)
		progress.step(self)
		pickups.step(self)
		elements.step(self)
		gear.step(self)
	if not over and time >= RUN_SECONDS and not bosses.final_pending():
		over = true
		won = true
		account.end_run(time)
		emit({"t": "run_won"})

## The same step with a clock on every part (measurements only).
func _step_measured(inp: Dictionary) -> void:
	var parts := [["hero", func(): horde.look(hero.x, hero.y); hero.step(self, inp)], ["nav", func(): nav.step(hero.x, hero.y)], ["bosses", func(): bosses.step(self)],
		["heavy", func(): heavy.step(self); arcane.step(self)], ["abilities", func(): abilities.step(self); reactions.step(self)], ["horde", func(): horde.step(self)],
		["shots", func(): shots.step(self)], ["hazards", func(): hazards.step(self)], ["population", func(): population.step(self)],
		["progress", func(): progress.step(self); pickups.step(self); elements.step(self); gear.step(self)]]
	for p in parts:
		var t0 := Time.get_ticks_usec()
		(p[1] as Callable).call()
		prof[p[0]] = int(prof.get(p[0], 0)) + Time.get_ticks_usec() - t0

## Her class for the run: "samurai" (heavy hits) or "mage" (the Arkanistin's spells and her fox).
func set_class(name: String) -> void:
	hero.set_class(name)
	heavy.enabled = name == "samurai"
	arcane.enabled = name == "mage"
	gear.klass = name

## What her equipment (later also the talents) gives on top of her class (apply_passives, talent_equipment_apply):
## the area of abilities and weapon and the factor on cooldowns. The other values act where they happen.
func refresh_stats() -> void:
	hero.spell_area = 1.0 + gear.stat("area_pct")
	hero.spell_cdr = maxf(0.6, 1.0 - gear.stat("cdr_pct"))

## Her life ran out (run_lives): with a life left the run stops at the window, with none it is over.
func hero_fell() -> void:
	if test_no_death:
		test_deaths += 1
		hero.hp = hero.max_hp
		hero.guard_time = REVIVE_GUARD
		return
	if lives > 1:
		lives -= 1
		hero.hp = 1.0
		life_lost = true
		emit({"t": "life_lost", "x": hero.x, "y": hero.y, "lives": lives})
	else:
		lives = 0
		over = true
		won = false
		account.end_run(time)
		emit({"t": "game_over", "x": hero.x, "y": hero.y})

## On with the next life: full life, a moment without damage, the ground around her cleared.
func _revive() -> void:
	life_lost = false
	hero.hp = hero.max_hp
	hero.hp_trail = hero.hp
	hero.guard_time = REVIVE_GUARD
	hero.hurt_blink = 0.0
	var i := horde.count - 1
	while i >= 0:
		if not horde.is_elite(i) and horde.flags[i] & Horde.F_BOSS == 0 and U.pdist(horde.x[i], horde.y[i], hero.x, hero.y) < REVIVE_CLEAR:
			emit({"t": "enemy_swept", "x": horde.x[i], "y": horde.y[i]})
			horde.drop(i)
		i -= 1
	shots.clear()
	hazards.clear()
	bosses.restart(self)
	hero.root_time = 0.0
	hero.poison_time = 0.0
	emit({"t": "revive", "x": hero.x, "y": hero.y, "lives": lives})

## A number that changes with every difference in the state: two runs with the same seed must agree.
func state_hash() -> int:
	var h := hash([tick, kills, snappedf(hero.x, 0.001), snappedf(hero.y, 0.001), snappedf(hero.hp, 0.001), horde.count, shots.n,
		progress.level, snappedf(progress.xp, 0.001), lives, hazards.list.size(), pickups.list.size(), pickups.rng_state, abilities.state(), elements.state(), reactions.state(), bosses.state_of()])
	for i in horde.count:
		h = hash([h, snappedf(horde.x[i], 0.001), snappedf(horde.y[i], 0.001), snappedf(horde.hp[i], 0.001)])
	return h
