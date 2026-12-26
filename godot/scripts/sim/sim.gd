class_name Sim
extends RefCounted
## The game logic of a run: no nodes, no pictures, no clock of its own. One call of step() is one of the 60 steps of
## a second. With the same seed and the same input it runs the same way every time (tests, recordings, measurement).
## A run lasts 30 minutes in one level of the campaign (Campaign: its world, factors and bosses); it
## ends with the hero's third death, in a level with a boss place when its final boss has fallen (Course), else with the
## clock.

const RUN_SECONDS := 1800.0
const LIVES := 3
const HP_PER_MINUTE := 0.07
const DMG_PER_MINUTE := 0.06
const REVIVE_GUARD := 3.0
const REVIVE_CLEAR := 300.0

var level := {}                   # the campaign level of the run (Campaign.level)
var level_index := Campaign.DEFAULT
var level_hp := 1.0               # its multipliers of life and damage (level_definitions hp_mult, damage_mult)
var level_dmg := 1.0
## The upper end of the campaign's factors is eased (measured 23.12.2026 with whole runs: up to level 6 the horde
## presses like on level 1 once she brings talents and equipment, on level 9 it did not): above the knee only a part of
## the growth counts. Rule tests (AbilityData.bare) keep the numbers of the template.
const HP_KNEE := 4.0              # of life: 4.2 -> 4.1, 5.5 -> 4.7, 7.2 -> 5.4, 9.5 -> 6.2
const HP_SLOPE := 0.5             # the exponent above the knee
const ELITE_KNEE := 3.0           # elites once more on top, they stood twice as long there: 4.1 -> 3.5, 6.2 -> 4.3
const DMG_KNEE := 1.8             # of damage: 1.95 -> 1.88, 2.2 -> 2.0, 2.5 -> 2.15, 2.85 -> 2.33
const DMG_SLOPE := 0.5            # the part of the growth above the knee
const EL_PCT: Array[String] = ["el0_pct", "el1_pct", "el2_pct", "el3_pct", "el4_pct", "el5_pct", "el6_pct"]   # her equipment: more damage of an element

static func eased_life(value: float, knee: float) -> float:
	return value if AbilityData.bare or value <= knee else knee * pow(value / knee, HP_SLOPE)

static func eased_damage(value: float) -> float:
	return value if AbilityData.bare or value <= DMG_KNEE else DMG_KNEE + (value - DMG_KNEE) * DMG_SLOPE
var level_xp := 1.0               # experience factor of the account in this level (campaign_config xp)
var map: WorldMap
var nav: Nav
var hero := Hero.new()
var horde := Horde.new()
var heavy := Heavy.new()
var arcane := Arcane.new()        # the Arkanistin's spells (her class)
var blows := Blows.new()          # the hits of her weapon: what each hit throws
var runes := Runes.new()          # the runes in her abilities: places, sockets, level-ups
var abilities := Abilities.new()
var shots := Shots.new()
var hazards := Hazards.new()
var foes := FoeAttacks.new()       # what guardians and the creatures of the forest throw and break open
var foe_packs := FoePacks.new()    # the blue and yellow packs of the horde
var bosses := Bosses.new()
var course := Course.new()        # the course of the level: three stages, the jump into the boss place, the portal
var places := Places.new()        # the places of the run (chests, ruins, guards, altars, springs, shrines, camps) and its goals
var mev := MapEvents.new()        # arenas, wave circles and the way down of a generated map
var gen_on := false               # the level is a generated map (MapGen): in a game and its pictures (main.gd), not in tests
var stage := 1                    # its stage; the way down counts it up
var base_map: WorldMap            # the floor plan of the world the maps are generated from
var ahead := {}                   # the map of the next stage, made beforehand (draw_map)
var population := Population.new()
var progress := Progress.new()
var pickups := Pickups.new()
var reactions := Reactions.new()
var gear := Gear.new()            # her equipment (finds of bosses, worn values)
var account := Account.new()      # the account level: experience of all runs, a talent point per level
var talents := Talents.new()      # the talent net and the class tree (points from the account)
var bank := ElementBank.new()     # the element account: particles per element, versions of the stages
var wel := WeaponElements.new()   # what the element of her weapon does on its hits
var story := Story.new()          # the sentences of the story (off unless a real game or a picture switches it on)
var inter: Interlude = null       # the Zwischenlevel she is in, the last part of a run (null in a level)
var room: TestRoom = null         # the test room of the test mode (TestRoom): the dummy, the strength of one minute
var rng := RandomNumberGenerator.new()
var run_seed := 1
var events: Array = []
var tick := 0
var time := 0.0                   # seconds of the run (stands in a freeze, a choice and the life window)
var freeze_t := 0.0
var lives := LIVES
var life_lost := false            # the window "Leben verloren" is open
var over := false
var won := false
var done_title := ""              # the title of a level done (Course: "WALD BEZWUNGEN"); empty after a run of the clock
var held := 0.0                   # seconds the clock of the run has stood (Course: the boss place and the time after it)
var hp_mult := 1.0
var dmg_mult := 1.0
# run statistics
var kills := 0
var elite_kills := 0
var damage_dealt := 0.0
var weapon_dealt := 0.0          # run statistics of the world map (run_totals): the part of her weapon, its hits, her heals
var weapon_hits := 0
var healed := 0.0
var stats := RunStats.new()       # what every source did in this run (run_spell_stats): the damage meter reads it
var markers := MapMarkers.new()   # her marks on the map (map_markers)
var hits_taken := 0
var perfect_dodges := 0
var shots_cut := 0
var last_hurt := ""
var hit_by := 0                   # id of the enemy that strikes the hero in this very moment (fm_hit_by); 0 otherwise
var test_no_death := false        # tests and recordings of a whole run: a lost life costs nothing
var test_invulnerable := false    # the boss test (F1, boss_test_tick): nothing hurts her
var cheat_god := false            # test helpers of the pause (dev_cheats, Optionen): nothing hurts her,
var cheat_oneshot := false        # every hit kills; for the run only, never saved
var test_deaths := 0
var prof = null                   # measurements: set to {} and every part of a step adds its microseconds

func _init(level_number: int = Campaign.DEFAULT, seed_value: int = 1) -> void:
	level = Campaign.level(level_number)
	level_index = level["index"]
	level_hp = eased_life(level["hp"], HP_KNEE)
	level_dmg = eased_damage(level["dmg"])
	level_xp = level["xp"]
	hp_mult = level_hp
	dmg_mult = level_dmg
	map = WorldMap.load_stage(level["stage_path"])
	nav = Nav.new(map)
	rng.seed = seed_value
	run_seed = seed_value
	hero.x = map.start.x
	hero.y = map.start.y
	hero.facing = 90.0
	population.setup(self)
	pickups.setup(seed_value)
	abilities.setup(seed_value)
	abilities.rx = reactions
	abilities.runes = runes
	bank.setup(seed_value)
	gear.setup(seed_value)
	gear.level_index = level_index
	bosses.main_order.assign(level["bosses"])

## The seed of a run: that of the saved run it goes on with, the one an option asks for (seed=N: tests, films, the test
## mode), else a new one for every run, so that the cards of the level-ups, the finds, the orbs and the horde differ from
## run to run (user 26.12.2026). It is saved with the run.
static func seed_for(resume: Dictionary, opt: Dictionary) -> int:
	if resume.has("seed"):
		return int(resume["seed"])
	if opt.has("seed"):
		return int(opt["seed"])
	var r := RandomNumberGenerator.new()
	r.randomize()
	return r.randi_range(1, 2147483645)

func emit(e: Dictionary) -> void:
	events.append(e)

func take_events() -> Array:
	var out := events
	events = []
	return out

## Everything stands for a moment (the freeze of a hard hit).
func freeze(seconds: float) -> void:
	freeze_t = maxf(freeze_t, seconds)

## The clock of the run: the minute the enemies, the bosses and the HUD go by. It stands in the boss place until she has
## gone through the portal; `time` goes on, cooldowns and everything that lasts "until" are told by it.
func clock() -> float:
	return time - held

func set_multipliers() -> void:
	var minute := clock() / 60.0 if inter == null else RUN_SECONDS / 60.0     # a Zwischenlevel stays as strong as minute 30
	hp_mult = level_hp * (1.0 + minute * HP_PER_MINUTE) * stage_factor()
	dmg_mult = level_dmg * (1.0 + minute * DMG_PER_MINUTE) * stage_factor()

## Life and damage of enemies on deeper stages of a generated map: +20 % per stage (kept by the user 26.12.2026, now that
## every run goes through all three stages).
func stage_factor() -> float:
	return 1.0 + 0.2 * (stage - 1) if gen_on else 1.0

## The map of a stage and the ways on it, from the numbers alone, so it can be made beside the game while the portal
## stands open (main.gd puts it into ahead); what comes out is the same.
static func draw_map(base: WorldMap, seed_value: int, stage_n: int) -> Dictionary:
	var m := WorldMap.from_data(MapGen.build(base, seed_value, stage_n))
	return {"seed": seed_value, "stage": stage_n, "map": m, "nav": Nav.new(m)}

## The level becomes a generated map of the stage (w3g_world): the floor plan of the world gives its boss block; she
## stands at its start. Before the first step (main.gd) and through the portal (next_stage).
func use_gen(stage_n: int = 1) -> void:
	if base_map == null:
		base_map = map
	gen_on = true
	stage = stage_n
	var sd := places.seed_of(self)
	var made := ahead if ahead.get("seed") == sd and ahead.get("stage") == stage else draw_map(base_map, sd, stage)
	ahead = {}
	map = made["map"]
	nav = made["nav"]
	hero.x = map.start.x
	hero.y = map.start.y
	mev.setup(self)

## Through the portal to the next stage (Course): a new map of the same world. What still lies on the old one is lost,
## the enemies go without drops; the places, the explored land, the marks, the tasks and the events begin anew.
func next_stage() -> void:
	sweep()
	progress.clear_particles()
	pickups.list.clear()
	gear.drops.clear()
	if gen_on:
		use_gen(stage + 1)
	else:                              # the floor plan (nogen): the same place once more
		stage += 1
		hero.x = map.start.x
		hero.y = map.start.y
	places.placed = false
	markers.list.clear()
	set_multipliers()
	emit({"t": "stage_next", "stage": stage, "text": "Etage %d: die Gegner werden staerker" % stage, "col": Course.ARROW_COL})
	course.arrive_on(self)

## Everything of the fight goes: shots, areas, the blow or the spell under way (the end of the story, the passages).
func stand_still() -> void:
	shots.clear()
	hazards.clear()
	foes.clear()
	foe_packs.clear(self)
	wel.clear()
	for f in abilities.active + abilities.passive:
		if f.active:
			f.things.clear()
	for list: Array in [arcane.waves, arcane.beams, arcane.fields, arcane.bolts, arcane.areas, heavy.waves]:
		list.clear()
	arcane.pending = 0
	arcane.on = false
	heavy.on = false
	heavy.rings = null
	hero.attack_timer = 0
	hero.poison_time = 0.0
	hero.root_time = 0.0

## Nobody is left on the map, and nobody leaves anything (the jump into the boss place, the next stage).
func sweep() -> void:
	for i in range(horde.count - 1, -1, -1):
		horde.drop(i)
	horde.still.clear()
	stand_still()

## The clock of the run stands on the free map (Course.held_up): the horde stands with it, only the miniboss and its
## brood go on. What the horde had thrown or laid is gone, and so are the guards that rest: nobody is left to be felled.
func halt() -> void:
	hazards.drop_owner(0)
	foes.clear()
	places.hush()
	horde.halt()
	shots.keep(horde.ids.slice(0, horde.count))
	foe_packs.clear(self)

func paused() -> bool:
	return over or life_lost or not progress.choice.is_empty()

## inp: mx, my (direction), amount (0..1), dodge, jump (pressed this step), confirm (the life window), choose (card
## number of an open choice, -1 for none), reroll (new cards for the open level-up).
func step(inp: Dictionary) -> void:
	tick += 1
	if over:
		return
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
	if story.telling():               # the question at the very end: nothing else runs (Finale)
		story.finale.step(self, inp.get("answer"))
		return
	if course.passing():
		course.pass_step(self, inp)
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
		course.step(self)
		blows.clock(self)
		heavy.step(self)
		arcane.step(self)
		wel.step(self)
		abilities.step(self)
		runes.step(self)
		reactions.step(self)
		horde.step(self)
		foes.step(self)
		foe_packs.step(self)
		shots.step(self)
		hazards.step(self)
		population.step(self)
		progress.step(self)
		pickups.step(self)
		places.step(self)
		mev.step(self)
		gear.step(self)
	if inter != null and not over:
		inter.step(self)
	story.step(self)
	if room != null:
		room.step(self)
	if not over and room == null and inter == null and clock() >= RUN_SECONDS and not bosses.final_pending() and not course.enabled(self):
		over = true
		won = true
		account.end_run(time)
		emit({"t": "run_won"})

## The final boss fell and she went through its portal: the level is done.
func level_done(title: String) -> void:
	if over:
		return
	over = true
	won = true
	done_title = title
	account.clear_level(level_index)    # the next level of the campaign opens
	if Campaign.has_inter(level_index):
		account.set_inter(level_index, "open")    # and the Zwischenlevel, for the build that won
	account.end_run(time)
	emit({"t": "run_won", "title": title})

## The same step with a clock on every part (measurements only).
func _step_measured(inp: Dictionary) -> void:
	var parts := [["hero", func(): horde.look(hero.x, hero.y); hero.step(self, inp)], ["nav", func(): nav.step(hero.x, hero.y)], ["bosses", func(): bosses.step(self); course.step(self)],
		["heavy", func(): blows.clock(self); heavy.step(self); arcane.step(self); wel.step(self)], ["abilities", func(): abilities.step(self); runes.step(self); reactions.step(self)], ["horde", func(): horde.step(self); foes.step(self); foe_packs.step(self)],
		["shots", func(): shots.step(self)], ["hazards", func(): hazards.step(self)], ["population", func(): population.step(self)],
		["progress", func(): progress.step(self); pickups.step(self); places.step(self); mev.step(self); gear.step(self)]]
	for p in parts:
		var t0 := Time.get_ticks_usec()
		(p[1] as Callable).call()
		prof[p[0]] = int(prof.get(p[0], 0)) + Time.get_ticks_usec() - t0

## Her class for the run: "samurai" (heavy hits) or "mage" (the Arkanistin's spells and her fox).
func set_class(name: String) -> void:
	hero.set_class(name)
	account.use(name)
	heavy.enabled = name == "samurai"
	arcane.enabled = name == "mage"
	gear.klass = name
	talents.set_class(name)
	talents.rebuild(self)

## What her equipment and the talents give on top of her class (apply_passives, talent_equipment_apply): the area of
## abilities and weapon and the factor on cooldowns from both, the values of the talents on her. The other values act
## where they happen (Talents.stat, Gear.stat).
func refresh_stats() -> void:
	var T := talents
	hero.spell_area = 1.0 + T.stat("area_pct") + gear.stat("area_pct")
	hero.spell_cdr = maxf(0.6, 1.0 - T.stat("cdr_pct") - gear.stat("cdr_pct"))
	hero.t_hp = T.stat("max_hp")
	hero.t_hp_more = T.stat("hp_more")
	hero.t_power = T.stat("power")
	hero.t_haste = T.stat("haste")
	hero.move_mult = (1.0 + T.stat("move_pct")) * (1.0 + T.stat("move_more"))
	hero.pickup_r = Hero.PICKUP_R + T.stat("pickup")
	hero.armor = T.stat("armor")
	hero.dr = minf(0.6, T.stat("dr"))
	hero.more_dr = T.stat("more_dr")
	hero.no_defense = T.stat("no_defense") > 0.0
	hero.after_hit_dr = T.stat("after_hit_dr")
	hero.dodge_cd = T.stat("roll_fixed") if T.stat("roll_fixed") > 0.0 else maxf(0.6, Hero.DODGE_COOLDOWN - T.stat("dodge_cd"))
	hero.dodge_mult = 1.0 + T.stat("dodge_pct")
	hero.jump_mult = 1.0 + T.stat("jump_pct")
	hero.land_mult = maxf(0.0, 1.0 - T.stat("land_pct"))
	hero.heal_mult = maxf(0.0, 1.0 - T.stat("heal_less"))
	hero.regen = T.stat("regen")
	hero.crit = T.stat("crit")
	hero.crit_dmg = 1.6 + T.stat("critdmg_pct")
	hero.execute = T.stat("execute_pct")
	hero.dmg_more = 1.0 + T.stat("dmg_more")
	hero.rush_pct = T.stat("rush_pct")
	hero.despair = T.stat("despair") > 0.0
	hero.cd_speed = T.stat("cd_speed")
	hero.last_stand = T.stat("last_stand") > 0.0
	hero.roll_strike = T.stat("roll_strike")
	hero.kill_heal = T.stat("kill_heal")
	hero.recompute()

## The factor of the talents on a hit of her weapon (weapon_damage_mult, sword_dmg_pct / mage_dmg_pct, keystones);
## once with the bonus of a roll before (Schattenschritt), which it spends.
func weapon_factor(spend_roll: bool = false) -> float:
	var T := talents
	var own := T.stat("sword_dmg_pct") if hero.klass == "samurai" else T.stat("mage_dmg_pct")
	var f := (1.0 + T.stat("hit_pct")) * (1.0 + own) * (1.0 + T.stat("weapon_more"))
	if spend_roll and hero.roll_strike > 0.0 and time < hero.roll_strike_until:
		hero.roll_strike_until = -10.0
		f *= 1.0 + hero.roll_strike
	return f

## The bonus of every third hit: equipment and talents (equipment_hit_bonus, Klingenecho).
func finish_factor(third: bool) -> float:
	return gear.finish_factor(true) + talents.stat("finish_pct") if third else 1.0

## The factor on a hit of an ability (apply_attack_damage): its element (Feuer, Eis, Blitz of the talents, every
## element of the equipment), spell damage, Machtfluss from 80 % life, all added; then the keystones.
func ability_factor(el: int) -> float:
	var T := talents
	var f := 1.0 + T.stat("spell_pct")
	if el >= 0 and el <= 2:
		f += T.stat("elem_pct")
	if el >= 0:
		f += gear.stat(EL_PCT[el])
	var flow := T.stat("flow_pct")
	if flow > 0.0 and hero.hp >= hero.max_hp * 0.8:
		f += flow
	return f * (1.0 + T.stat("ability_more"))

## The element of the hits of row r (weapon_element): the version the class tree plays there; -1 plain steel.
func hit_element(r: int) -> int:
	return bank.active_of(talents.group_id(Blows.GROUPS[clampi(r, 0, Blows.COUNT - 1)]))

## The element of the sword circles and of the discharges (combo_element); -1 without a version.
func charge_element(flawless: bool) -> int:
	return bank.active_of(talents.group_id("form3" if flawless else "form2"))

## The cards of a level-up or a chest (spell_offers).
func offers(level: int, source: String) -> Array:
	return runes.offers(self, level, source)

## Her weapon strikes at all. Without it (tests, measuring) the abilities cast on their own clocks.
func weapon_enabled() -> bool:
	return hero.hp > 0.0 and (heavy.enabled if hero.klass == "samurai" else arcane.enabled)

## A hit of her weapon landed (apply_attack_damage for spell id 0): what its element does (weapon_element_hit).
func weapon_landed(i: int, dealt: float, el: int) -> void:
	if dealt > 0.0:
		wel.on_hit(self, i, dealt, el)

## A third hit went off (spell_event_combo): Kriegeratem heals 0.75 for every enemy near her, at most 6.
func on_finish() -> void:
	if talents.stat("war_breath") <= 0.0:
		return
	var n := mini(6, horde.in_radius(hero.x, hero.y - 10.0, 120.0).size())
	if n > 0:
		hero.heal(self, n * 0.75)

## Her life ran out (run_lives): with a life left the run stops at the window, with none it is over.
func hero_fell() -> void:
	if inter != null and inter.beaten:
		inter.settle(self)
		return
	if test_no_death:
		test_deaths += 1
		hero.hp = hero.max_hp
		hero.guard_time = REVIVE_GUARD
		return
	if lives > 1:
		lives -= 1
		hero.hp = 1.0
		life_lost = true
		story.life_lost()
		emit({"t": "life_lost", "x": hero.x, "y": hero.y, "lives": lives})
	else:
		lives = 0
		over = true
		won = false
		if inter != null:
			inter.fell(self)
		else:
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
	foes.clear()
	foe_packs.put_out()
	bosses.restart(self)
	hero.root_time = 0.0
	hero.poison_time = 0.0
	emit({"t": "revive", "x": hero.x, "y": hero.y, "lives": lives})

## A number that changes with every difference in the state: two runs with the same seed must agree.
func state_hash() -> int:
	var h := hash([tick, kills, snappedf(hero.x, 0.001), snappedf(hero.y, 0.001), snappedf(hero.hp, 0.001), horde.count, shots.n,
		progress.level, snappedf(progress.xp, 0.001), lives, hazards.list.size(), pickups.list.size(), pickups.rng_state, abilities.state(), reactions.state(), blows.state(), runes.state(), bosses.state_of(), course.state_of(), places.state_of()])
	for i in horde.count:
		h = hash([h, snappedf(horde.x[i], 0.001), snappedf(horde.y[i], 0.001), snappedf(horde.hp[i], 0.001)])
	return h
