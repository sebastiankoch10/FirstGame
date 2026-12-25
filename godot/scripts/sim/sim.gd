class_name Sim
extends RefCounted
## The game logic of a run: no nodes, no pictures, no clock of its own. One call of step() is one of the 60 steps of
## a second. With the same seed and the same input it runs the same way every time (tests, recordings, measurement).
## A run lasts 30 minutes in one level of the campaign (Campaign: its world, factors, main elements and bosses); it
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
var abilities := Abilities.new()
var shots := Shots.new()
var hazards := Hazards.new()
var bosses := Bosses.new()
var course := Course.new()        # the course of the level: mist, one gate open, the boss place, the end of the level
var places := Places.new()        # the places of the run (chests, ruins, guards, altars, springs, shrines, camps) and its goals
var mev := MapEvents.new()        # arenas, wave circles and the way down of a generated map
var gen_on := false               # the level is a generated map (MapGen): in a game and its pictures (main.gd), not in tests
var stage := 1                    # its stage; the way down counts it up
var base_map: WorldMap            # the floor plan of the world the maps are generated from
var population := Population.new()
var progress := Progress.new()
var pickups := Pickups.new()
var elements := Elements.new()
var reactions := Reactions.new()
var gear := Gear.new()            # her equipment (finds of bosses, worn values)
var account := Account.new()      # the account level: experience of all runs, a talent point per level
var talents := Talents.new()      # the talent net and the class tree (points from the account)
var bank := ElementBank.new()     # the element account: particles per element, versions of the stages
var wel := WeaponElements.new()   # what the element of her weapon does on its hits
var story := Story.new()          # the sentences of the story (off unless a real game or a picture switches it on)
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
	elements.setup(seed_value)
	bank.setup(seed_value)
	gear.setup(seed_value)
	gear.level_index = level_index
	bosses.main_order.assign(level["bosses"])
	bank.level_main = level["main"]
	heavy.talents = talents
	arcane.talents = talents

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
	hp_mult = level_hp * (1.0 + minute * HP_PER_MINUTE) * stage_factor()
	dmg_mult = level_dmg * (1.0 + minute * DMG_PER_MINUTE) * stage_factor()

## Life and damage of enemies on deeper stages of a generated map (w3g_stage_factor: +20 % per stage, first value of
## K73, not measured).
func stage_factor() -> float:
	return 1.0 + 0.2 * (stage - 1) if gen_on else 1.0

## The level becomes a generated map of the stage (w3g_world): the floor plan of the world gives its boss block; she
## stands at its start. Before the first step (main.gd) and on the way down (next_stage).
func use_gen(stage_n: int = 1) -> void:
	if base_map == null:
		base_map = map
	gen_on = true
	stage = stage_n
	map = WorldMap.from_data(MapGen.build(base_map, places.seed_of(self), stage))
	nav = Nav.new(map)
	hero.x = map.start.x
	hero.y = map.start.y
	mev.setup(self)

## To the next stage (mev_stage_next): a new map of the same world. The enemies and shots of the old one go without
## drops, so do the particles; chests, potions, bombs, magnets, element orbs and items that lie there come along to the
## new start. The places, the explored land, the marks, the goals and the events begin anew.
func next_stage() -> void:
	for i in range(horde.count - 1, -1, -1):
		horde.drop(i)
	shots.clear()
	hazards.clear()
	progress.clear_particles()
	use_gen(stage + 1)
	var sx := map.start.x
	var sy := map.start.y
	for i in pickups.list.size():
		pickups.list[i]["x"] = sx - 120.0 + (i % 4) * 80.0
		pickups.list[i]["y"] = sy - 150.0 - (i / 4) * 60.0
	for i in gear.drops.size():
		gear.drops[i]["x"] = sx + 140.0 + (i % 3) * 50.0
		gear.drops[i]["y"] = sy - 120.0 - (i / 3) * 50.0
	var c := Course.new()                          # dwp_reset: the level closes on this stage
	c.clock = course.clock
	course = c
	places.placed = false
	markers.list.clear()
	set_multipliers()
	emit({"t": "stage_next", "stage": stage, "text": "Etage %d: die Gegner werden staerker" % stage, "col": MapEvents.PORTAL_COL})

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
	if lk is Array and (lk as Array).size() >= 2 and progress.choice.is_empty() and not life_lost:
		elements.link(self, int(lk[0]), int(lk[1]), int(lk[2]) if (lk as Array).size() > 2 else -1)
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
		heavy.step(self)
		arcane.step(self)
		wel.step(self)
		abilities.step(self)
		reactions.step(self)
		horde.step(self)
		shots.step(self)
		hazards.step(self)
		population.step(self)
		progress.step(self)
		pickups.step(self)
		places.step(self)
		mev.step(self)
		elements.step(self)
		gear.step(self)
	story.step(self)
	if room != null:
		room.step(self)
	if not over and room == null and time >= RUN_SECONDS and not bosses.final_pending() and not course.enabled(self):
		over = true
		won = true
		account.end_run(time)
		emit({"t": "run_won"})

## The final boss of the boss place fell and its loot is taken: the level is done (dwp_level_complete).
func level_done(title: String) -> void:
	if over:
		return
	over = true
	won = true
	done_title = title
	account.clear_level(level_index)    # the next level of the campaign opens
	account.end_run(time)
	emit({"t": "run_won", "title": title})

## The same step with a clock on every part (measurements only).
func _step_measured(inp: Dictionary) -> void:
	var parts := [["hero", func(): horde.look(hero.x, hero.y); hero.step(self, inp)], ["nav", func(): nav.step(hero.x, hero.y)], ["bosses", func(): bosses.step(self); course.step(self)],
		["heavy", func(): heavy.step(self); arcane.step(self); wel.step(self)], ["abilities", func(): abilities.step(self); reactions.step(self)], ["horde", func(): horde.step(self)],
		["shots", func(): shots.step(self)], ["hazards", func(): hazards.step(self)], ["population", func(): population.step(self)],
		["progress", func(): progress.step(self); pickups.step(self); places.step(self); mev.step(self); elements.step(self); gear.step(self)]]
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

## The bonus of a finishing hit (3, 6, 9): equipment and talents (equipment_hit_bonus, Klingenecho).
func finish_factor(hit: int) -> float:
	if hit <= 0 or hit % 3 != 0:
		return 1.0
	return gear.finish_factor(hit) + talents.stat("finish_pct")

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

## The element of auto hit k (weapon_element, rx_hit_element): the version of the stage that owns it (hits 1-3 the
## first, 4-6 the second, 7-9 the finale), while all its ranks are learned; -1 plain steel.
func hit_element(k: int) -> int:
	var g := talents.group_for_hit(k)
	var e := bank.active_of(g) if g != "" and talents.reached(g) else -1
	return e if e >= 0 else elements.weapon_el      # K85: else the orb in the socket of her weapon

## The element of a discharge (combo_element): "Ladung" for the charges, the last stage for the flawless ones.
func charge_element(flawless: bool) -> int:
	var g := talents.group_id("form3" if flawless else "form2")
	return bank.active_of(g) if talents.reached(g) else -1

## The elements on her weapon (rx_offers): the versions of the stages that own hits, while they are complete.
func weapon_elements() -> Array:
	var out: Array = []
	for fam in ["core", "flow", "form3"]:
		var g := talents.group_id(fam)
		if talents.reached(g):
			var e := bank.active_of(g)
			if e >= 0 and not out.has(e):
				out.append(e)
	if elements.weapon_el >= 0 and not out.has(elements.weapon_el):
		out.append(elements.weapon_el)       # K85: the orb in the socket of her weapon
	return out

## The cards of a level-up or a chest (spell_offers): the gifts need the elements on her weapon.
func offers(level: int, source: String) -> Array:
	reactions.weapon_els = weapon_elements()
	return abilities.offers(level, source)

## Her weapon is at work (K85, Abilities.step): a blow under way or an enemy in its reach. Then the ready abilities wait
## for its next hit; else they cast by themselves.
func weapon_engaged() -> bool:
	if hero.klass == "samurai":
		return heavy.on or horde.nearest(hero.x, hero.y, float(Heavy.SHAPE[heavy.seq_peek() - 1][0]) + 8.0) >= 0
	return arcane.on or arcane.pending > 0 or arcane.target(self, Arcane.RANGE) >= 0

## Her weapon strikes at all (tests let it rest): without it nothing waits for a hit.
func weapon_enabled() -> bool:
	return hero.hp > 0.0 and (heavy.enabled if hero.klass == "samurai" else arcane.enabled)

## A hit of her weapon landed (apply_attack_damage for spell id 0): what its element does, then a finishing hit (3, 6,
## 9) with an element sets the state of another element on the enemy off (weapon_element_hit, rx_weapon_hit).
func weapon_landed(i: int, dealt: float, k: int, el: int) -> void:
	if dealt <= 0.0:
		return
	wel.on_hit(self, i, dealt, el)
	reactions.finisher(self, i, dealt, k, el)

## A combo of her weapon finished (spell_event_combo): Kriegeratem heals 0.75 for every enemy near her, at most 6.
func on_finish() -> void:
	if talents.stat("war_breath") <= 0.0:
		return
	var n := mini(6, horde.in_radius(hero.x, hero.y - 10.0, 120.0).size())
	if n > 0:
		hero.heal(self, n * 0.75)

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
		story.life_lost()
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
		progress.level, snappedf(progress.xp, 0.001), lives, hazards.list.size(), pickups.list.size(), pickups.rng_state, abilities.state(), elements.state(), reactions.state(), bosses.state_of(), course.state_of(), places.state_of()])
	for i in horde.count:
		h = hash([h, snappedf(horde.x[i], 0.001), snappedf(horde.y[i], 0.001), snappedf(horde.hp[i], 0.001)])
	return h
