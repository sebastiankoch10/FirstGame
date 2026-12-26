extends Node3D
## Entry of the game: a whole run in one level of the campaign (without campaign= the Versunkener Tempel).
## Options after "--" on the command line: campaign=N (the level 1..9 of the campaign, Campaign.LEVELS: 1 Wald, 2 Tempel,
## 3 Versunkener Tempel, 4 Burg Nebelgrat, 5-9 the forest with their factors), world=wald|tempel|schrein|nebelgrat (the
## first level of that world), class=mage (the Arkanistin with her fox; without it the Samurai), demo (she
## plays by herself), nofx (no own effects), seed=N,
## at=x,y (start, metres), goto=x,y,N (she is set there at step N, speed=1: pictures of what changed out of view), walk=x,y:x,y (films of a level: she walks through these points in turn, metres; solve: when a boss sets her a task she does it as the bot would), time=S (the run starts at this second), level=N (hero level), build=101:6,103 (abilities she starts with, "all" for the six; rank=N is the rank of those without one, alone: the Feuerball),
## speed=K (steps of the game per picture step), nodeath (a lost life costs nothing: recordings), protect (nothing hurts
## her, as F1 Schutz of the boss test), hurt=F (she starts with this share of her life), nolife (the Samurai's figure without LivingHero, for films side by side),
## shot=<png> shot_at=<step>, frames=<folder> frames_every=K frames_from=N frames_at=A-B,C-D frames_width=W,
## frames_on=<event,event> (pictures only from such an event on, for frames_after=N steps; frames_min=N: only when N
## enemies are in the picture, frames_skip=K: not the first K such moments, frames_takes=N moments, then the run ends;
## frames_near=N: only events at most N units from her, frames_len=N: only chains over at least N enemies),
## choose=401,b (with wait: the open windows take these cards in turn, by ability or by rune, each after choose_wait=S seconds), quit_at=<step>, mute, nohud, nonumbers, background (set by the picture tool: the settings keep their defaults), wait (the bot leaves the windows open), pause_at=<step>, noweapon (her weapon strikes nothing), fx_probe=air,nolight,others and events_log (measuring the five rules: tests/tools/godot/rules.py), load=N (the load test, LoadTest: the horde held at N enemies on a ring around her, no inflow, no bosses, no level-ups, she cannot be hurt, no V-Sync; 600 pictures after 120 are measured, one line PERF_RESULT, then it quits; with load_parts what each part of the picture costs: LoadParts), perf (prints the
## pictures per second every two seconds), boss=dragon (boss test mode: one boss as in its encounter stage=1..3, its
## script or only ability=<key>; boss_hp=0.45: it starts with this share of its life; boss_from=A: it stands off her at this angle, 90 above, boss_dist=N units away; without build= and level= she
## gets the test build of its minute, bare: none), test (the keys of the boss test also in a run: F1, F2, F9 to F12),
## noplaces (a run without the places and goals of the run), nogen (the floor plan of the world instead of a generated
## map: at=, goto= and the pictures of the earlier parts are in its metres), beat_boss=S (pictures: the boss of a
## boss place falls after S seconds of the fight, so the portal opens), late_mini (with time=595: the miniboss of five
## minutes before still lives, so clock and horde are held; late_mini=S: it falls after S seconds of that),
## skip (a roll hurries the jump from the start), portal_show=entry+dragon+... (pictures: these portals stand round her), map_at=<step> (the map over the game goes on there; reveal: all of it
## explored, every second place done; tour=U: she walks to the places at most U units off in turn, then to the portal), marks=x:y,x:y (marks of the map at the start, metres), bodies (the circles of F10 from the start), loot=N (N finds of equipment at the start: she picks them up as from the
## ground), drops=N (N finds lie round her), gear_at=<step> (the character window opens there; gear_hover=N: that cell,
## 0-6 a place, 100 + i the backpack, counts as under the pointer),
## account_xp=N (the account starts with this much experience), end_at=<step> (she falls there with her last life: the
## end screen), versions=0 or 0,1,2,0 (the stages of her class tree play these elements: one for all or one per group;
## `test` and the boss test start with 5000 of every element), talents=N (a talent preset: 1-3 the points of the end of act 1-3, 4 every node, 0 none; the boss test
## takes the act of its minute without it, demo spends the account's points as the bots do), talent_at=<step> (the
## talent window opens there; talent_hover=<node id> counts as under the pointer, talent_zoom=Z, talent_cam=x,y,
## talent_plan: plan mode, talent_search=<text>), cards_at=<step>:103,721,113 (a level-up there
## with these cards; pointer=x,y or x,y>x,y: the pointer in every open window,
## drag=<place>:<rune> with it in the pause: _show_pointer), difficulty=F (boss test: life and damage of the boss times F),
## random_build (the test build as random chest choices), preset=M (the heroine of minute M: level and ability ranks of
## the test, as the boss test gives them), extra=ID:RANK (one more ability at that rank, on the last active place when
## all are taken), gear=1..3 (a full set of that rarity: magic, rare, legendary), scene (no bosses, no places),
## noenemies (no horde), run=M (a run from minute M: level-ups go on from here, the bosses before it count as won; with
## time= of the start), talents_free=N (the points of a talent preset, not spent), room=M (the test room, TestRoom: the
## training dummy, the list of all abilities [L], the test menu [P], the enemies with the strength of minute M;
## pictures: room_panel_at=<step> opens the menu, room_nolist, room_scroll=N rows, room_drag=<row of the book> carries
## it, room_mouse=x,y puts the pointer there), pack=N (films of one ability: a group of N skeletons stands pack_dx=U units right of
## her, with the strength of the run's minute; pack_refill: a new group when it is gone),
## pack_show=fire,yellow:storm+beam (films of the packs, FoePacks: one blue pack after the other with the next ability,
## "yellow:" a yellow one; 1: the whole pool; pack_n=N bodies, pack_kind=<role>, pack_secs=S each,
## pack_life=F share of its life, foe_dist=U,
## foe_from=<degrees>), nolevelup (no level-up window), stop_on=<event,event> (the run ends stop_after=N steps after the stop_n-th such event, default 3),
## story (the sentences of the story as in a real game, a save game without any found; story_all: all of them found,
## for the page Chronik with pause_at=N pause_tab=4, story_say=<id>:<step> says the one of data/story.json there,
## story_whisper=S a skeleton whispers from that second, story_end=N the question at the very end begins at step N,
## story_answer=TEXT it is answered with that, "-" for silence; story_board=N with the board of letters, cell N marked),
## stones=101:faecher+echo,103:salve (these runes in her abilities, whatever their rank), rune=60:faecher,500:echo (she finds
## this rune at that step, films), roll_every=N (without the bot she rolls every N steps, to and fro),
## rx=a_b (pictures of one reaction: every rx_every steps, 90 by default,
## the reaction of the elements a and b goes off on the nearest enemy; several keys rx=0_1,2_3 take turns). The test mode of the title (TestMenu)
## starts the game with such options (Saves.launch["opts"]); a restart plays the same test again.
## inter=N (the Zwischenlevel behind level N, Interlude, with the test build of minute 30; boss_hp=F it is awake with this
## share of its life, inter_row=star,beat,wheel the attacks of the place in this order, inter_wait=S seconds until the first,
## inter_fall=A,B: at these steps its life is gone, first it gets up again, then it goes: films;
## win_at=A: the level is won at that step, next_at=B: there she takes the way into the Zwischenlevel behind it).
## rival_show=1 or cleave:left+kneel:down (films of the Erzrivale before he has a fight, RivalShow: his motions one after the
## other, each looking there; with inter=1 on his place without the boss that stands in for him, else best with scene noenemies).
## Without options the game begins in the title (scenes/title.tscn: save games, class and level); the title starts
## the run it chose (Saves.launch) and the end of the run leads back to it. Her equipment and talents per class, the
## account and the element account are kept in the save game in play (Saves, user://slot<N>/), but only in a real
## game (from the title, or no option except campaign, world, class, mute, nofx, nonumbers, perf). A real game from the
## title keeps its run when it is left (RunSave, K74: back to the title, Beenden, the window closed) and writes it every
## 20 s; "Spiel fortsetzen" in the title brings it back (Saves.launch["resume"]). A death, a victory and a restart
## remove it.

const REAL_OPTS := ["campaign", "world", "class", "mute", "nofx", "nonumbers", "perf"]   # options a real game may have: equipment and account are kept

const PAD := preload("res://scripts/ui/pad_input.gd")
var _pad: CanvasLayer
var _pointer_t := 0.0
var opt := {}
var sim: Sim
var world := WorldView.new()
var rig := CameraRig.new()
var vista := Vista.new()          # where the camera looks and when it stands back: vistas of the map
var fx := Fx.new()
var portal := PortalView.new()
var more_portals: Array[PortalView] = []
var passage := Passage.new()        # the picture breaks and is drawn into a portal (Course)
var audio := Sfx.new()
var hud := Hud.new()
var overlay := Overlay.new()
var screens := Screens.new()
var room_ui: TestRoomUi            # the test room: its list, its menu and the damage box (made only with room=)
var land := MapLand.new()          # what the map of the run knows: outline, mist, openings, signs
var map := MapOverlay.new()        # the map over the running game (Tab)
var bot: Bot
var load_test: LoadTest = null  # load=N: the horde held at N enemies, 600 pictures measured (LoadTest)
var load_parts: LoadParts = null   # load_parts: what each part of the picture costs in it (LoadParts)
var steps := 0
var speed := 1
var _ctrl_was := false
var _space_was := false
var _shot_done := false
var _frame_step := -1
var _on_events: Array = []        # frames_on: the events that start a row of pictures
var _frames_until := -1
var _moment_step := 0
var _takes_left := 1
var _choose: Array = []           # choose=: the cards recordings take in the open windows
var _skip_left := 0
var _beat := 0.0
var _perf_t := 0.0
var _perf_n := 0
var _testing := false             # boss= or test: the keys of the boss test (boss_test_tick)
var _keep := false                # a real game: her equipment is read at the start and written when it changes
var _resumable := false           # a real game from the title: its run is kept for "Spiel fortsetzen" (RunSave)
var _run_t := 0.0                 # seconds of play since the run was last written
var _run_gone := false            # the run ended: its saved copy is removed
var _stop_on: Array = []          # stop_on: the events counted towards the end of a film
var _stop_n := 0                  # how many came
var _stop_at := -1                # the step the film ends, -1 not yet
var _foe_n := 0                   # pack_show: how many packs have come
var _shown_t := 0                 # ... and the steps the one there still has
var _pack_wait := 0               # pack_refill: steps until the next group
var _rx_wait := 30               # rx=: steps until the next reaction
var _rx_count := 0
var _roll_side := 1.0             # roll_every: the side of the next roll
var _walk: Array = []              # walk=: the points still ahead of her (units)
var _walk_read := false
var _solver: Bot = null

## Pictures and films: the runes she finds, rune=60:faecher,500:echo (step:rune); without a name one of three.
func _give_rune() -> void:
	for pr in String(opt["rune"]).split(","):
		var kv: PackedStringArray = pr.split(":")
		if kv.size() == 2 and int(kv[0]) == steps:
			sim.runes.pick_up(sim, {"rune": kv[1]})

func _ready() -> void:
	opt = Ui.options()
	Settings.begin(get_window(), opt)     # the settings of all save games; pictures keep the defaults
	opt.merge(Saves.launch.get("opts", {}))   # the test mode of the title (TestMenu): its options, again on a restart
	var lv := Campaign.DEFAULT
	var klass := String(opt.get("class", "")).to_lower()
	if opt.has("world"):
		lv = Campaign.first_in(String(opt["world"]).to_lower())
	if opt.has("campaign") or opt.has("inter"):
		lv = Campaign.clamp_index(int(opt.get("inter", opt.get("campaign", "1"))) - 1)
	var resume: Dictionary = Saves.launch.get("resume", {})   # "Spiel fortsetzen": the saved run (RunSave)
	Saves.launch.erase("resume")          # a restart of this run begins anew
	if not Saves.launch.is_empty():        # the run the title chose
		lv = Campaign.clamp_index(int(Saves.launch.get("level", lv)))
		klass = String(Saves.launch.get("class", "samurai"))
	sim = Sim.new(lv, Sim.seed_for(resume, opt))
	sim.course.may_skip = Settings.v["passage"] or opt.has("skip")
	sim.set_class("mage" if klass in ["mage", "arkanistin", "arcanist"] else "samurai")
	var story_pics: bool = opt.keys().any(func(k): return String(k).begins_with("story"))
	sim.story.on = story_pics             # a picture with one of its options has the names of the story from the start
	if not resume.is_empty():
		RunSave.early(sim, resume)        # the same map and the same gate as before
	elif not opt.has("seed"):
		# a real game adds the clock to the seed of the gate draw, so the way into the boss place changes from run to
		# run (dwp: get_timer + date); a given seed keeps it fixed
		sim.course.clock = (Time.get_ticks_usec() + int(Time.get_unix_time_from_system())) % 2147483646
		sim.places.clock = sim.course.clock      # and the places of the run lie elsewhere every time
	# the places and goals of a run (run_progress_enabled): in the game and its pictures, not in the boss test
	sim.places.on = not opt.has("boss") and not opt.has("noplaces") and not opt.has("scene")
	# a generated map of the world with arenas and wave circles (w3g_world, K73): in the game and its
	# pictures; the boss test and nogen keep the floor plan
	if (bool(resume.get("inter", false)) or opt.has("inter")) and Campaign.has_inter(lv):
		Interlude.enter(sim, lv)          # the place behind the level she won
	elif not opt.has("boss") and not opt.has("nogen"):
		sim.use_gen(maxi(Course.stage_at(float(opt.get("time", "0"))), int(resume.get("stage", 1))))
	_keep = true
	for k in opt:
		if not REAL_OPTS.has(k):
			_keep = false
	if _keep:
		Saves.select(Saves.slot)          # a start without the title plays slot 1 (it takes the files from before the slots)
		sim.gear.load_from(Saves.read(Saves.gear_file(sim.hero.klass)), sim)
		sim.account.load_from(Saves.read(Saves.ACCOUNT))
		sim.bank.load_from(Saves.read(Saves.ELEMENTS))
		sim.talents.load_from(Saves.read(Saves.talents_file(sim.hero.klass)), sim)
		sim.account.went(lv, sim.inter != null)      # there she stands on the map
	_resumable = _keep and Saves.from_title
	if not resume.is_empty():
		RunSave.restore(sim, resume)      # after the save game: talents and equipment are on her
	if opt.has("frames_on"):
		_on_events = Array(String(opt["frames_on"]).split(","))
		_takes_left = int(opt.get("frames_takes", "1"))
		_skip_left = int(opt.get("frames_skip", "0"))
	sim.test_no_death = opt.has("nodeath")
	sim.test_invulnerable = opt.has("protect")   # the protection of the boss test (F1) from the start: recordings
	speed = maxi(1, int(opt.get("speed", "1")))
	if opt.has("at"):
		var at: PackedStringArray = opt["at"].split(",")
		var p := U.m_to_u(float(at[0]), float(at[1]))
		sim.hero.x = p.x
		sim.hero.y = p.y
	if opt.has("time"):
		sim.time = float(opt["time"])
		sim.set_multipliers()
		sim.bosses.start_at(sim.time)
		if opt.has("late_mini") and sim.bosses.next_slot % 2 == 1:
			sim.bosses.next_slot -= 1
	if opt.has("level"):
		sim.progress.level = maxi(1, int(opt["level"]))
		sim.progress.xp_needed = float(Progress.cost(sim.progress.level))
		sim.hero.apply_level(sim.progress.level)
		sim.hero.hp = sim.hero.max_hp
	sim.abilities.start_with(sim, opt.get("build", ""), int(opt.get("rank", "0")))
	sim.runes.set_text(sim, opt.get("stones", ""))
	if opt.has("boss"):
		sim.bosses.difficulty = clampf(float(opt.get("difficulty", "1")), 0.5, 2.0)
		var b: Dictionary = sim.bosses.start_test(sim, opt["boss"], int(opt.get("stage", "3")), opt.get("ability", ""))
		sim.bosses.test["step"] = opt.get("step", "")   # one strike or task again and again: step=strike:gust
		if not b.is_empty() and opt.has("boss_hp"):
			var i := sim.horde.index_of(b["hid"])
			sim.horde.hp[i] = sim.horde.max_hp[i] * clampf(float(opt["boss_hp"]), 0.01, 1.0)
			sim.horde.hp_trail[i] = sim.horde.hp[i]
		if not b.is_empty() and opt.has("boss_from"):      # picture tests: it stands off her at this angle (90 above)
			b["x"] = sim.hero.x + U.ldx(float(opt.get("boss_dist", "330")), float(opt["boss_from"]))
			b["y"] = sim.hero.y + U.ldy(330.0, float(opt["boss_from"]))
			var i := sim.horde.index_of(b["hid"])
			sim.horde.x[i] = b["x"]
			sim.horde.y[i] = b["y"]
		if not b.is_empty() and opt.has("rage"):           # picture tests: its Vernichtungsangriff starts at once
			b["rage_t"] = 1.0e9
		if not b.is_empty() and not opt.has("build") and not opt.has("level") and not opt.has("bare"):
			sim.bosses.test_equip(sim, -1.0, opt.has("random_build"))
		if not b.is_empty() and not opt.has("talents") and not opt.has("bare"):
			var m: float = sim.bosses.test_minute()
			sim.talents.preset(sim, 1 if m <= 10.0 else (2 if m <= 20.0 else 3))   # the talents of the act of its minute
			sim.hero.hp = sim.hero.max_hp
	if sim.inter != null and resume.is_empty():        # a film or a test: the heroine of minute 30
		if not opt.has("build") and not opt.has("level") and not opt.has("bare"):
			sim.bosses.test_equip(sim, 30.0, opt.has("random_build"))
		if not opt.has("talents") and not opt.has("bare"):
			sim.talents.preset(sim, 3)
		sim.blows._have(Blows.count_at(Sim.RUN_SECONDS))
	TestMenu.setup_game(sim, opt)      # the scene and the run of the test mode
	if opt.has("room"):                # the test room (TestRoom): the dummy, the strength of one minute
		sim.room = TestRoom.new()
		sim.room.setup(sim, int(opt["room"]))
	_testing = opt.has("boss") or opt.has("test")
	if opt.has("boss"):
		sim.blows._have(Blows.count_at(sim.bosses.test_minute() * 60.0))
	sim.account.frozen = _testing      # the boss test changes no account (dev_session_active)
	if _testing:
		sim.bank.set_dev()             # and starts with 5000 of every element (dev_stock)
	if opt.has("versions"):
		# pictures and tests: the stages of her class tree play these elements (one for all, or one per group in order)
		var vs: PackedStringArray = String(opt["versions"]).split(",")
		var gs: Array = sim.talents.groups()
		for gi in gs.size():
			var el := clampi(int(vs[mini(gi, vs.size() - 1)]), -1, ElementBank.COUNT - 1)
			if el >= 0:
				sim.bank.owned[ElementBank.key(gs[gi], el)] = true
				sim.bank.active[gs[gi]] = el
		sim.refresh_stats()
	if opt.has("account_xp"):
		sim.account.load_from({"xp": float(opt["account_xp"])})
	if opt.has("talents"):
		var tp := int(opt["talents"])
		if tp > 0:
			sim.talents.preset(sim, tp)
		else:
			sim.talents.respec(sim)
		sim.hero.hp = sim.hero.max_hp
	elif opt.has("talents_free"):
		sim.talents.preset(sim, int(opt["talents_free"]), false)
	elif opt.has("demo"):
		sim.talents.bot_invest(sim)
	if opt.has("run"):
		TestMenu.run_from(sim, int(opt["run"]))
	if opt.has("loot"):
		for k in int(opt["loot"]):
			var g := sim.gear
			g.receive(sim, g.generate(g.random_slot(), g.roll_rarity(3), g.item_level(sim) + k % 3))
		sim.take_events()
	if opt.has("drops"):
		var n := int(opt["drops"])
		for k in n:
			var g := sim.gear
			var a := TAU * k / maxf(1.0, n) + 0.4
			g.drop(sim.hero.x + cos(a) * 90.0, sim.hero.y + sin(a) * 60.0, g.generate(g.random_slot(), k % 4, g.item_level(sim) + 2), sim)
		sim.take_events()
	if _keep or story_pics:      # the sentences of the story: a real game keeps them, pictures begin without any
		if _keep:
			sim.story.load_from(Saves.read(Saves.STORY))
		if opt.has("story_all"):
			sim.story.found = Story.data()["final"].map(func(e): return e["id"]) + Story.data()["places"].map(func(e): return e["id"]) \
				+ Story.data()["items"].map(func(e): return e["id"]) + Story.data()["whisper"].map(func(e): return e["id"])
			sim.story.fresh = ["f9", "p1_altar_1"]
		sim.story.begin(sim, int(Time.get_ticks_usec()) if _keep else int(opt.get("seed", "1")), resume.get("story", {}))
		if opt.has("story_whisper"):
			sim.story.whisper_at = float(opt["story_whisper"])
	if opt.has("finds"):               # picture tests: a potion, a bomb, a magnet and a chest lie round her
		var kinds := ["heal", "bomb", "magnet", "chest"]
		for k in 4:
			sim.pickups.list.append({"kind": kinds[k], "x": sim.hero.x - 120.0 + k * 80.0, "y": sim.hero.y + 70.0, "id": 9000 + k})
	if opt.has("demo"):
		bot = Bot.new()
		bot.answers = not opt.has("wait")
	if opt.has("noweapon"):            # measuring the five rules: only her abilities act, no hit of her weapon
		sim.heavy.enabled = false
		sim.arcane.enabled = false
	if opt.has("load"):
		load_test = LoadTest.new()
		load_test.setup(sim, int(opt["load"]))
	if opt.has("choose"):
		_choose = Array(String(opt["choose"]).split(","))
	if opt.has("nolevelup"):
		sim.progress.next_level_time = 1.0e12
	if opt.has("stop_on"):
		_stop_on = Array(String(opt["stop_on"]).split(","))
	if opt.has("pack"):
		_pack()
	if opt.has("guard"):                # films of the guardian: one rises right of her (guard=rest: it keeps resting, weak: one hit fells it)
		var gp: Vector2 = sim.map.resolve(sim.hero.x + 260.0, sim.hero.y - 20.0, Horde.GD_BODY)
		var g: int = sim.horde.make_guardian(sim, gp.x, gp.y)
		if String(opt["guard"]) != "rest":
			sim.horde.wake_t[g] = 0.0
		if String(opt["guard"]) == "weak":
			sim.horde.hp[g] = 1.0
	if sim.inter != null:
		sim.inter.begin(sim)
		var F: Dictionary = sim.inter.boss["free"]
		if opt.has("inter_row"):
			F["row"] = Array(String(opt["inter_row"]).split(","))
		F["wait"] = float(opt.get("inter_wait", F["wait"]))
		if opt.has("boss_hp"):
			var bi := sim.horde.index_of(sim.inter.boss["hid"])
			sim.horde.hp[bi] = sim.horde.max_hp[bi] * clampf(float(opt["boss_hp"]), 0.01, 1.0)
		if opt.has("rival_show"):           # his place, without the boss that stands in for him until his fight is there
			sim.bosses.remove_all(sim)
			sim.inter.boss = {}
	add_child(world)
	world.life = not opt.has("nolife")
	world.setup(sim)
	if world.storm != null:               # the desert of glass: a stroke of its storm is heard, far off
		world.storm.struck.connect(func() -> void: audio.play("e_bolt_big", 0.32))
	add_child(rig)
	rig.snap(U.to3(sim.hero.x, sim.hero.y, sim.map.floor_h(sim.hero.x, sim.hero.y)))
	audio.muted = opt.has("mute")
	add_child(audio)
	add_child(fx)
	fx.setup(sim, world, rig, audio)
	world.answer.bind(fx)
	world.dodge.fx = fx
	fx.enabled = not opt.has("nofx")
	fx.probe = String(opt.get("fx_probe", ""))
	if fx.probe.contains("air"):
		rig.cam.cull_mask &= ~Fx.PROBE_LAYER        # the effects above the ground are left out of the picture
	fx.tracing = opt.has("events_log")
	passage.setup()
	passage.portal = portal
	passage.ready_for(Vector2(get_window().size))
	add_child(passage)
	add_child(portal)
	if opt.has("portal_show"):                                          # pictures: these portals stand round her all the time
		var keys := String(opt["portal_show"]).split("+")
		for i in keys.size():
			var p := portal if i == 0 else PortalView.new()
			p.shown = keys[i]
			p.shown_at = Vector2((i % 5 - 2) * 150.0, -110.0 + 200.0 * floorf(i / 5.0))
			if i > 0:
				add_child(p)
				more_portals.append(p)
	if opt.has("rival_show"):
		var show := RivalShow.new()
		show.setup(world, Vector2(sim.hero.x, sim.hero.y) + Vector2(float(opt.get("rival_dx", "0")), float(opt.get("rival_dy", "-150"))), String(opt["rival_show"]))
		add_child(show)
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	land.setup(sim)
	add_child(land)
	map.setup(sim, land)
	layer.add_child(map)               # under the numbers and the HUD
	overlay.setup(sim, rig.cam)
	overlay.show_numbers = not opt.has("nonumbers")
	overlay.show_bodies = opt.has("bodies")
	layer.add_child(overlay)
	layer.add_child(map.column)
	hud.setup(sim)
	overlay.hud = hud
	hud.visible = not opt.has("nohud")
	layer.add_child(hud)
	screens.setup(sim, audio)
	screens.pause.land = land
	screens.restart.connect(_restart)
	screens.leave.connect(_leave)
	screens.next_level.connect(_next_level)
	screens.quit.connect(_quit)
	screens.to_title = Saves.from_title
	screens.dev = not _keep
	layer.add_child(screens)
	var pad := PAD.new()      # gamepad: keys and pointer for the run and its windows
	pad.in_menu = func() -> bool: return screens.open() or screens.paused
	pad.on_map = func() -> bool: return map.on and map.free
	add_child(pad)
	_pad = pad
	if sim.room != null:               # after the screens: its list and its menu get the input first
		room_ui = TestRoomUi.new()
		room_ui.setup(sim, screens, rig.cam, audio)
		layer.add_child(room_ui)
		sim.room.show_list = not opt.has("room_nolist")
		if opt.has("room_scroll"):
			room_ui.scroll_by(float(opt["room_scroll"]) * TestRoomUi.RH)
		if opt.has("room_mouse"):
			var rm: PackedStringArray = String(opt["room_mouse"]).split(",")
			room_ui.force_mouse = Vector2(float(rm[0]), float(rm[1]))
		if opt.has("room_drag"):
			room_ui.mode = "drag"
			room_ui.row = int(opt["room_drag"])
	hud.land = land
	screens.map = map
	screens.hud = hud
	screens.talent_win.preview.restore = world.apply_floor
	if opt.has("marks"):               # pictures: marks of the map, metres x:y,x:y
		for pr in String(opt["marks"]).split(","):
			var xy: PackedStringArray = pr.split(":")
			var mp := U.m_to_u(float(xy[0]), float(xy[1]))
			sim.markers.add(mp.x, mp.y, U.size, -100000)
	if load_test != null and opt.has("load_parts"):
		load_parts = LoadParts.new()
		load_parts.setup(self, world, get_viewport(), String(opt["load_parts"]))
	_test_hint()
	audio.play("game_start", 0.7)
	RenderingServer.frame_post_draw.connect(_after_draw)

func _restart() -> void:
	_close_run(false)
	get_tree().reload_current_scene()

## Back to the title when the game came from there, else the game ends. A run that goes on is kept (round_end_to_title).
func _leave() -> void:
	if not _suspend():
		_close_run()
	if Saves.from_title:
		get_tree().change_scene_to_file("res://scenes/title.tscn")
	else:
		get_tree().quit()

## Beenden in the pause: the game closes, from the title as well; a run that goes on is kept (game_end, savegame_flush).
func _quit() -> void:
	if not _suspend():
		_close_run()
	get_tree().quit()

## A level is won and a Zwischenlevel lies behind it: her run goes on there (RunSave.before_inter).
func _goes_on() -> bool:
	return sim.over and sim.won and sim.done_title != "" and sim.inter == null and Campaign.has_inter(sim.level_index)

## After a level done the end screen offers the next one (campaign_next_available): the same class, the next level; the
## Zwischenlevel between the two with the build she has.
func _next_level() -> void:
	var next := {"class": sim.hero.klass, "level": sim.level_index + 1}
	if _goes_on():
		next = {"class": sim.hero.klass, "level": sim.level_index, "resume": RunSave.before_inter(sim)}
	_close_run()
	Saves.launch = next
	get_tree().reload_current_scene()

## The window is closed (Alt+F4, the cross): like Beenden, a run that goes on is kept (savegame_flush).
## Without focus the sound goes quiet unless Ton im Hintergrund is on (Settings.focus).
func _exit_tree() -> void:
	_take_ahead(true)
	U.view_k = 1.0

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and sim != null:
		if not _suspend():
			_close_run()
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		Settings.focus(what == NOTIFICATION_APPLICATION_FOCUS_IN)

## However the run ends, it counts once on the account, and a real game writes what it has; nothing is left to resume but
## the way into the Zwischenlevel (onward false: a restart gives it up).
func _close_run(onward: bool = true) -> void:
	sim.account.end_run(sim.time if sim.inter == null else sim.inter.seconds, 1 if sim.inter == null else 0)
	if _resumable:
		_end_saved(onward)
	if _keep:
		_write_account()
		if sim.gear.changed:
			_write_gear()
		if sim.talents.changed:
			_write_talents()
		if sim.bank.changed:
			_write_bank()
		if sim.story.changed:
			_write_story()

func _input_state() -> Dictionary:
	if sim.story.telling():               # the end of the story: only her answer counts
		if opt.has("story_answer"):
			if opt.has("story_board"):
				screens.tale.cell = int(opt["story_board"])
			screens.tale.play("" if opt["story_answer"] == "-" else String(opt["story_answer"]).to_upper())
		elif bot != null:
			return bot.input(sim)
		return {"answer": screens.tale.take_answer()}
	if bot != null:
		return bot.input(sim)
	if opt.has("tour"):                    # films of the map: to the nearest places in turn, then to the exit
		if _solver == null:
			_solver = Bot.new()
		var goal := MapLand.aim(sim)
		if goal == Vector2.INF:
			goal = Vector2(sim.hero.x, sim.hero.y)
		var best := INF
		for o in sim.places.list:
			var d := U.pdist(sim.hero.x, sim.hero.y, o["x"], o["y"])
			if not o["done"] and sim.places.explore_kind(o["kind"]) and d < minf(best, float(opt["tour"])):
				best = d
				goal = Vector2(o["x"], o["y"] + 40.0)
		var by := _solver._toward(sim, goal) if U.pdist(sim.hero.x, sim.hero.y, goal.x, goal.y) > 50.0 else Vector2(sim.hero.x, sim.hero.y)
		return {"mx": by.x - sim.hero.x, "my": by.y - sim.hero.y, "dodge": false, "jump": false, "choose": -1, "reroll": false, "confirm": false}
	if opt.has("walk"):                    # films of a level: she walks through its points in turn
		if not _walk_read:
			_walk_read = true
			for pt in String(opt["walk"]).split(":"):
				var c := pt.split(",")
				if c.size() == 2:
					_walk.append(U.m_to_u(float(c[0]), float(c[1])))
		while not _walk.is_empty() and U.pdist(sim.hero.x, sim.hero.y, _walk[0].x, _walk[0].y) < 20.0:
			_walk.pop_front()
		var wx := 0.0 if _walk.is_empty() else float(_walk[0].x) - sim.hero.x
		var wy := 0.0 if _walk.is_empty() else float(_walk[0].y) - sim.hero.y
		if opt.has("solve"):
			if _solver == null:
				_solver = Bot.new()
			var to := _solver.task_goal(sim)
			if to != Vector2.INF:
				wx = to.x - sim.hero.x
				wy = to.y - sim.hero.y
		return {"mx": wx, "my": wy, "dodge": false, "jump": false, "choose": -1, "reroll": false, "confirm": false}
	if opt.has("roll_every"):              # films of the Schritt: she rolls in place, to and fro
		var every := maxi(10, int(opt["roll_every"]))
		if steps % every == every - 1:
			_roll_side = -_roll_side
			return {"mx": _roll_side, "my": 0.0, "dodge": true, "jump": false, "choose": -1, "reroll": false, "confirm": false}
	var mx := Input.get_axis("ui_left", "ui_right") + (1.0 if Input.is_physical_key_pressed(KEY_D) else 0.0) - (1.0 if Input.is_physical_key_pressed(KEY_A) else 0.0)
	var my := Input.get_axis("ui_up", "ui_down") + (1.0 if Input.is_physical_key_pressed(KEY_S) else 0.0) - (1.0 if Input.is_physical_key_pressed(KEY_W) else 0.0)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and mx == 0.0 and my == 0.0 and not screens.open() and not screens.mouse_guard:
		var p := rig.ground_point(get_viewport().get_mouse_position(), sim.map.floor_h(sim.hero.x, sim.hero.y) / U.UNITS_PER_M)
		if U.pdist(sim.hero.x, sim.hero.y, p.x, p.y) > 6.0:
			mx = p.x - sim.hero.x
			my = p.y - sim.hero.y
	var ctrl := Input.is_physical_key_pressed(KEY_CTRL)
	var roll := ctrl and not _ctrl_was
	_ctrl_was = ctrl
	var space := Input.is_physical_key_pressed(KEY_SPACE)
	var jump := space and not _space_was
	_space_was = space
	return {"mx": mx, "my": my, "dodge": roll, "jump": jump, "choose": screens.take_choose(), "reroll": screens.take_reroll(), "confirm": screens.take_confirm(), "answer": screens.tale.take_answer()}

## rx=a_b: the reaction goes off on the nearest enemy, again and again (only for pictures).
func _demo_reaction() -> void:
	var every := maxi(10, int(opt.get("rx_every", "90")))
	if _rx_wait > 0:
		_rx_wait -= 1
		return
	var keys: PackedStringArray = String(opt["rx"]).split(",")
	var k: String = keys[_rx_count % keys.size()]
	var H: Horde = sim.horde
	var best := -1
	var far := 1.0e9
	for i in H.count:
		var d := U.pdist(sim.hero.x, sim.hero.y, H.x[i], H.y[i])
		if H.hp[i] > 0.0 and d < far and d > 30.0:
			far = d
			best = i
	if best < 0:
		return
	_rx_wait = every
	_rx_count += 1
	sim.reactions.fire(sim, int(k.get_slice("_", 0)), int(k.get_slice("_", 1)), H.ids[best], 12.0)

## Films of one ability (pack=N): a group of skeletons close together right of her, warriors with a guard and a scout
## here and there, with the strength of the run's minute.
func _pack() -> void:
	var hero := sim.hero
	var n := clampi(int(opt["pack"]), 1, 60)
	var cx := hero.x + float(opt.get("pack_dx", "300"))
	for k in n:
		var a := deg_to_rad(k * 137.5)
		var d := float(opt.get("pack_gap", "16")) * sqrt(float(k))      # pack_gap=U: how far apart they stand
		var p: Vector2 = sim.map.resolve(cx + cos(a) * d, hero.y + sin(a) * d * 0.8, Horde.BODY_R)
		var kd := Horde.K_GUARD if k % 4 == 3 else (Horde.K_SCOUT if k % 5 == 4 else Horde.K_WARRIOR)
		if opt.has("pack_kind"):           # films of one figure: pack_kind=0 warrior, 1 scout, 2 guard
			kd = int(opt["pack_kind"])
		sim.horde.spawn_kind(sim, p.x, p.y, kd)

## Films of the packs (pack_show=<ability>[+<ability>],...: blue packs one after the other; "yellow:" before it: a yellow
## one; 1: all of the pool): when nobody is left, the next pack comes from the right.
func _pack_show() -> void:
	var H := sim.horde
	for i in H.count:
		if H.hp[i] > 0.0 and H.flags[i] & Horde.F_BOSS == 0 and _shown_t > 0:
			_shown_t -= 1
			return
	if _shown_t <= 0:
		for i in range(H.count - 1, -1, -1):
			if H.pack[i] != 0:
				H.drop(i)
	_pack_wait -= 1
	if _pack_wait > 0:
		return
	_pack_wait = 50
	_shown_t = int(opt.get("pack_secs", "9")) * 60
	var want := PackedStringArray(FoePacks.POOL.keys()) if opt["pack_show"] == "1" else String(opt["pack_show"]).split(",")
	var w := want[_foe_n % want.size()]
	_foe_n += 1
	var yellow := w.begins_with("yellow:")
	var abils: Array = Array(w.trim_prefix("yellow:").split("+"))
	if not FoePacks.POOL[abils[0]]["blue"]:
		yellow = true
	var n := int(opt.get("pack_n", "7"))
	var a := float(opt.get("foe_from", "0"))
	var d := float(opt.get("foe_dist", "330"))
	var who: Array = []
	for k in n:
		var q := Population._spot(Vector2(sim.hero.x + U.ldx(d, a), sim.hero.y + U.ldy(d, a)), k, 40.0)
		var p: Vector2 = sim.map.resolve(q.x, q.y, Horde.BODY_R)
		who.append(H.spawn_kind(sim, p.x, p.y, int(opt.get("pack_kind", "0"))))
	sim.foe_packs.make(sim, who, FoePacks.YELLOW if yellow else FoePacks.BLUE, abils, false)
	for i in who:
		H.hp[i] *= float(opt.get("pack_life", "1"))

## pack_refill: when no ordinary enemy is left, a new group a second later.
func _pack_refill() -> void:
	for i in sim.horde.count:
		if sim.horde.hp[i] > 0.0 and sim.horde.flags[i] & Horde.F_BOSS == 0:
			_pack_wait = 60
			return
	_pack_wait -= 1
	if _pack_wait <= 0:
		_pack()
		_pack_wait = 60

## The card of the open choice that recordings name (choose=): by ability id or by rune; else the first.
func _card_of(want: String) -> int:
	var cards: Array = sim.progress.choice
	for k in cards.size():
		if str(cards[k]["id"]) == want or (cards[k].get("type", "") == "rune" and cards[k]["rune"] == want):
			return k
	return 0

func _physics_process(_dt: float) -> void:
	var room_hold := sim.room != null and sim.room.panel    # the menu of the test room holds the game
	if screens.paused or screens.holding() or room_hold:
		if (screens.gear_open and opt.has("gear_at")) or (screens.talent_open and opt.has("talent_at")) or (screens.paused and opt.has("pause_at")) or (room_hold and opt.has("room_panel_at")):
			steps += 1                 # pictures of the window: shot_at counts on while it holds the run
		return
	if opt.has("hurt") and sim.tick == 2:           # after build= and level= filled her up
		sim.hero.hp = sim.hero.max_hp * float(opt["hurt"])
	if opt.has("pause_at") and steps == int(opt["pause_at"]):
		steps += 1
		screens.open_pause(int(opt.get("pause_tab", "0")))   # pictures: pause_tab=0..5, pause_spell= the marked place
		screens.pause.spell_sel = int(opt.get("pause_spell", "0"))
		if opt.has("cheats"):
			sim.cheat_god = true
			sim.cheat_oneshot = true
		return
	if opt.has("room_panel_at") and steps == int(opt["room_panel_at"]) and sim.room != null:
		steps += 1
		room_ui.open_panel()
		return
	if opt.has("goto"):
		var g: PackedStringArray = String(opt["goto"]).split(",")
		if g.size() == 3 and steps == int(g[2]):
			var p := U.m_to_u(float(g[0]), float(g[1]))
			sim.hero.x = p.x
			sim.hero.y = p.y
	if opt.has("end_at") and steps == int(opt["end_at"]) and not sim.over:
		steps += 1
		sim.lives = 1
		sim.hero_fell()
		return
	if opt.has("win_at") and steps == int(opt["win_at"]) and sim.inter == null:
		sim.level_done("LEVEL GESCHAFFT")
	if opt.has("next_at") and steps == int(opt["next_at"]) and _goes_on():
		steps += 1
		_next_level()
		return
	if opt.has("inter_fall") and sim.inter != null and not sim.inter.boss.is_empty() and String(opt["inter_fall"]).split(",").has(str(steps)):
		var fi := sim.horde.index_of(sim.inter.boss["hid"])
		if fi >= 0:
			sim.horde.hp[fi] = 0.0
	if opt.has("talent_at") and steps == int(opt["talent_at"]):
		steps += 1
		screens.open_talents()
		var tw := screens.talent_win
		tw.force_hover = String(opt.get("talent_hover", ""))
		if opt.has("talent_zoom"):
			tw.zoom = clampf(float(opt["talent_zoom"]), TalentWindow.ZOOM_MIN, TalentWindow.ZOOM_MAX)
		if opt.has("talent_cam"):
			var c: PackedStringArray = String(opt["talent_cam"]).split(",")
			tw.cam = Vector2(float(c[0]), float(c[1]))
		tw.planning = opt.has("talent_plan")
		if opt.has("talent_gem"):
			var gm: PackedStringArray = String(opt["talent_gem"]).split(":")
			tw.force_gem = [int(gm[0]), int(gm[1])]
		if opt.has("talent_search"):
			tw.search = String(opt["talent_search"]).replace("_", " ")
			tw._find()
		return
	if opt.has("story_say"):             # pictures: story_say=<id>:<step>
		var ss: PackedStringArray = String(opt["story_say"]).split(":")
		if steps == int(ss[1]) if ss.size() > 1 else steps == 30:
			sim.story.say(ss[0])
	if opt.has("story_end") and steps == int(opt["story_end"]):      # pictures: the end of the story begins (story_answer=)
		if not sim.course.built:
			sim.course.prepare(sim)
		sim.hero.x = sim.course.c.x         # in the boss place, as in the game
		sim.hero.y = sim.course.c.y
		sim.course.zone_r = 700.0
		sim.story.finale.begin(sim)
	if opt.has("cards_at") and sim.progress.choice.is_empty():      # pictures: a level-up with these cards (cards_at=60:103,721,113)
		var ca: PackedStringArray = String(opt["cards_at"]).split(":")
		if steps == int(ca[0]):
			steps += 1
			sim.progress.open_choice(sim, "levelup")
			sim.progress.choice.clear()
			for t in ca[1].split(","):
				sim.progress.choice.append(sim.abilities.card(sim, {"id": int(t), "level": sim.abilities.rank_of(int(t)), "active": AbilityData.is_active(int(t))}))
			return
	if opt.has("beat_boss") and sim.course.phase == "fight" and sim.course.t >= float(opt["beat_boss"]):
		var bi := sim.horde.index_of(sim.course.hid)      # pictures of the way after the fight: the boss falls by itself
		if bi >= 0:
			sim.horde.hp[bi] = 0.0
	if float(opt.get("late_mini", "0")) > 0.0 and sim.held >= float(opt["late_mini"]) and sim.course.holder(sim) != Vector2.INF:
		sim.horde.hp[sim.horde.index_of(sim.bosses.list[0]["hid"])] = 0.0
	if opt.has("map_at") and steps == int(opt["map_at"]):
		if opt.has("reveal"):            # pictures: the whole map explored
			sim.places.explored.fill(1)
			for i in sim.places.list.size():
				sim.places.list[i]["found"] = true
				sim.places.list[i]["done"] = i % 2 == 0
			for i in sim.mev.list.size():
				sim.mev.list[i]["found"] = true
				sim.mev.list[i]["state"] = "done" if i % 2 == 0 else "idle"
		if opt["map_at"] != "0":
			screens.switch_map()
	if opt.has("gear_at") and steps == int(opt["gear_at"]):
		steps += 1
		screens.open_gear()
		screens.gear_win.force_hover = int(opt.get("gear_hover", "-1"))
		return
	for n in speed:
		var inp := _input_state()
		if not _choose.is_empty() and not sim.progress.choice.is_empty() and sim.progress.choice_age >= float(opt.get("choose_wait", "0.6")):
			inp["choose"] = _card_of(_choose.pop_front())
		if load_test != null:
			load_test.step(sim)
		if opt.has("pack_refill"):
			_pack_refill()
		if opt.has("rune"):
			_give_rune()
		if opt.has("pack_show"):
			_pack_show()
		if opt.has("rx"):
			_demo_reaction()
		_take_ahead()
		sim.step(inp)
		if load_test != null:
			load_test.step(sim)          # the kills of the step are replaced before the picture
		steps += 1
		for e in sim.take_events():
			if e["t"] == "enemy_death" and not e.get("eaten", false):
				world.add_ghost(e)   # an eaten one leaves no body
			elif e["t"] == "lie_down":
				world.lie_down(e)
			if _on_events.has(e["t"]):
				_frames_moment(e)
			if _stop_on.has(e["t"]) and _stop_at < 0:
				_stop_n += 1
				if _stop_n >= int(opt.get("stop_n", "3")):
					_stop_at = steps + int(opt.get("stop_after", "60"))
			if e["t"] == "stage_next":
				_stage_changed()
			elif e["t"] == "jump_arrive":
				var gate := sim.course.look()
				rig.snap(U.to3(gate.x, gate.y, sim.map.floor_h(gate.x, gate.y)))
			elif e["t"] == "portal_open":
				_draw_ahead()
			elif e["t"] == "portal_landed":
				Settings.passage_seen()
				sim.course.may_skip = Settings.v["passage"] or opt.has("skip")
			if fx.tracing:
				_trace(e)
			elif e["t"] == "enemy_hit":
				overlay.handle(e)   # only the damage numbers show it, and a full fight brings over a hundred in one step
				continue
			else:
				fx.handle(e)
			hud.handle(e)
			overlay.handle(e)
			world.handle(e)

## Pictures and films of the windows: the pointer stands at x,y in every open window (pointer=x,y) or moves on from point
## to point, one second each (pointer=x,y>x,y>...); drag=<place>:<rune> holds that rune of the spells tab at it.
func _show_pointer(dt: float) -> void:
	if screens.mode == "" and not screens.paused:
		return
	_pointer_t += dt
	var way: Array = Array(String(opt["pointer"]).split(">")).map(func(q: String): return Vector2(float(q.get_slice(",", 0)), float(q.get_slice(",", 1))))
	var k := mini(int(_pointer_t), way.size() - 1)
	_pad.show_at((way[k] as Vector2).lerp(way[mini(k + 1, way.size() - 1)], smoothstep(0.35, 0.95, _pointer_t - k)))
	if opt.has("drag") and screens.pause.drag.is_empty() and screens.paused:
		screens.pause.drag = {"f": screens.pause.spell_rows()[int(String(opt["drag"]).get_slice(":", 0))]["f"], "rune": String(opt["drag"]).get_slice(":", 1)}

func _process(dt: float) -> void:
	if opt.has("pointer"):
		_show_pointer(dt)
	world.update(dt)
	var hero := sim.hero
	rig.pull_want = vista.step(sim, 0.0 if sim.paused() or screens.paused else dt)
	if opt.has("rival_show"):
		rig.pull_want = 1.0             # his raised sword stays in the picture
	var look := sim.course.look()                 # the passages of the course: the gate that shuts, then her
	if look == Vector2.INF:
		rig.follow(vista.target(sim), dt)
	else:
		rig.follow(U.to3(look.x, look.y, sim.map.floor_h(look.x, look.y)), dt)
	U.view_k = rig.wide() + vista.lean.length() / U.VIEW_BOTTOM   # what the game keeps out of the picture stays out of the wider one
	world.clear_round_hero(rig.cam)
	portal.update(sim, dt)
	for p in more_portals:
		p.update(sim, dt)
	passage.update(sim, rig, dt)
	world.atmos.frame(0.0 if sim.paused() or screens.paused else dt, rig)   # the air stands with the game
	fx.frame(dt)
	_music()
	if load_parts != null:
		if load_parts.frame():
			get_tree().quit()
	elif load_test != null and load_test.frame(sim, dt):
		get_tree().quit()
	var away := passage.on or sim.course.phase in ["arrive", "away"]      # the picture changes places; what the portal takes is the world without the HUD
	hud.visible = not opt.has("nohud") and not screens.paused and not sim.story.telling() and screens.mode != "choice" and not away   # the pages of the pause fill the screen
	overlay.visible = not sim.story.telling() and not away
	map.free = not screens.open() and not screens.paused and not away
	map.said = hud.messages_end
	map.meter.top = hud.meter_y()
	map.meter.stands = sim.room == null or not sim.room.show_list
	map.feet = overlay.feet()
	hud.map_on = map.on and map.free
	hud.map_hole = map.hole() if hud.map_on else Hud.MAP_HOLE
	if _testing:
		hud.test_line = TestMenu.game_line(sim, opt)
	if _keep and sim.gear.changed:
		_write_gear()
	if _keep and sim.talents.changed and not screens.talent_open:
		_write_talents()
	if _keep and (sim.account.due(dt) or (sim.over and sim.account.changed)):
		_write_account()
	if _keep and (sim.bank.due(dt) or ((sim.over or screens.talent_open) and sim.bank.changed)):
		_write_bank()
	if _keep and sim.story.changed:
		_write_story()
	if _resumable and sim.over and not _run_gone:
		_run_gone = true                  # died or won: the saved copy goes at once (savegame_run_end)
		_end_saved(true)
	elif _resumable and not sim.over and not sim.paused() and not screens.paused and not sim.course.passing() and sim.time >= 1.0:
		_run_t += dt                      # run_resume_step: every 20 s of play, not while a choice or the pause is open
		if _run_t >= RunSave.INTERVAL:
			_write_run()
	# her heart beats while her life is low
	if hero.hp > 0.0 and hero.hp <= hero.max_hp * 0.3 and not sim.paused() and not screens.paused:
		_beat -= dt
		if _beat <= 0.0:
			_beat = 0.9
			audio.play("heartbeat", 0.7)
	if opt.has("perf"):
		_perf_t += dt
		_perf_n += 1
		if _perf_t >= 2.0:
			print("perf: %.1f pictures per second, %d enemies, %d shots, %d particles, minute %.1f" % [_perf_n / _perf_t, sim.horde.count, sim.shots.n, sim.progress.n, sim.time / 60.0])
			_perf_t = 0.0
			_perf_n = 0
	if opt.has("quit_at") and steps >= int(opt["quit_at"]):
		get_tree().quit()
	if _stop_at >= 0 and steps >= _stop_at:
		get_tree().quit()
	if not _on_events.is_empty() and _takes_left <= 0 and steps > _frames_until + 2:
		get_tree().quit()

var _ahead := {}                  # the next map as the other thread made it (_draw_ahead)
var _ahead_ground := {}           # and the pictures of its ground
var _ahead_task := -1

## While the portal stands open the next map is made beside the game: drawn at the jump it would hold the picture up.
func _draw_ahead() -> void:
	if not sim.gen_on or sim.course.slot == 5 or _ahead_task >= 0:
		return
	var base := sim.base_map
	var sd := sim.places.seed_of(sim)
	var n := sim.stage + 1
	_ahead_task = WorkerThreadPool.add_task(func() -> void:
		_ahead = Sim.draw_map(base, sd, n)
		_ahead_ground = StageBuilder.draw((_ahead["map"] as WorldMap).data["gen"]))

## Hands the finished map over; at the end of the game it waits for the thread.
func _take_ahead(wait: bool = false) -> void:
	if _ahead_task < 0 or not (wait or WorkerThreadPool.is_task_completed(_ahead_task)):
		return
	WorkerThreadPool.wait_for_task_completion(_ahead_task)
	_ahead_task = -1
	sim.ahead = _ahead
	StageBuilder.ahead = _ahead_ground
	_ahead = {}
	_ahead_ground = {}

## Through the portal the level is a new map: its stage, ground, water and lights, the sparks' floors, the camera at her.
func _stage_changed() -> void:
	world.rebuild_stage()
	fx.stage_changed()
	rig.snap(U.to3(sim.hero.x, sim.hero.y, sim.map.floor_h(sim.hero.x, sim.hero.y)))

## Pictures for checks: one picture (shot=) or a row of small ones (frames=<folder>, every frames_every-th step).
func _after_draw() -> void:
	if opt.has("shot") and not _shot_done and steps >= int(opt.get("shot_at", "120")):
		_shot_done = true
		get_viewport().get_texture().get_image().save_png(opt["shot"])
		if not opt.has("quit_at"):
			get_tree().quit()
	if opt.has("frames") and steps != _frame_step and _in_ranges(steps) and (steps - _moment_step) % int(opt.get("frames_every", "6")) == 0:
		_frame_step = steps
		var img := get_viewport().get_texture().get_image()
		var w := int(opt.get("frames_width", "480"))
		if w < img.get_width():
			@warning_ignore("integer_division")
			img.resize(w, w * img.get_height() / img.get_width(), Image.INTERPOLATE_BILINEAR)
		img.save_png("%s/f%05d.png" % [opt["frames"], steps])

## events_log (measuring the five rules): the event with what the effects did for it, one line EV step type form
## element sound=N shake=N kit=part:count,... (only events of her abilities and reactions).
func _trace(e: Dictionary) -> void:
	var t: String = e["t"]
	var s0 := audio.calls
	var k0 := rig.kicks
	fx.trace.clear()
	fx.handle(e)
	if t.begins_with("ab_") or t.begins_with("rx_"):
		var parts: Array = []
		for k in fx.trace:
			parts.append("%s:%d" % [k, fx.trace[k]])
		print("EV %d %s %s %d sound=%d shake=%d kit=%s" % [steps, t, String(e.get("form", "")), int(e.get("el", -9)), audio.calls - s0, rig.kicks - k0, ",".join(parts)])

## The music of the run (fg_audio_tick): the world's piece, the boss themes while a boss fights, none once the run is
## over; quieter while a window or the pause holds the run and while a boss hazard warns.
func _music() -> void:
	var m := Music.at(get_tree())
	m.muted = opt.has("mute")
	m.want(Music.run_context(sim), Music.run_track(sim))
	m.paused = not sim.over and (sim.paused() or screens.paused or screens.holding())
	m.warn = Music.warning(sim.hazards.list)

## A moment worth a row of pictures (frames_on): it counts when enough enemies are in the picture and no row runs.
func _frames_moment(e: Dictionary) -> void:
	if steps <= _frames_until or _takes_left <= 0:
		return
	# frames_near=N: the moment has to happen this close to her, so it is in the middle of the picture
	if opt.has("frames_near") and e.has("x") and U.pdist(sim.hero.x, sim.hero.y, e["x"], e["y"]) > float(opt["frames_near"]):
		return
	# frames_len=N: a chain has to reach at least N enemies
	if opt.has("frames_len") and e.has("points") and e["points"].size() < int(opt["frames_len"]):
		return
	var seen := 0
	for i in sim.horde.count:
		if sim.horde.visible(i):
			seen += 1
	if seen < int(opt.get("frames_min", "0")):
		return
	if _skip_left > 0:
		_skip_left -= 1
		return
	_takes_left -= 1
	_moment_step = steps + 1
	_frames_until = steps + int(opt.get("frames_after", "30"))
	print("frames: moment at step %d, %d enemies in the picture" % [steps, seen])

## frames_at=400-440,1028-1068 limits the row of pictures to these steps.
func _in_ranges(step: int) -> bool:
	if not _on_events.is_empty():
		return step <= _frames_until
	if not opt.has("frames_at"):
		return step >= int(opt.get("frames_from", "0"))
	for r in opt["frames_at"].split(","):
		var ab: PackedStringArray = r.split("-")
		if step >= int(ab[0]) and step <= int(ab[1]):
			return true
	return false

## The files of a real game, in its save game (Saves): her equipment and talents per class (equipment_save_*,
## talent_save), the account and the element account for all classes (savegame, element_save).
func _write_gear() -> void:
	sim.gear.changed = false
	Saves.write(Saves.gear_file(sim.hero.klass), sim.gear.snapshot())

func _write_talents() -> void:
	Saves.write(Saves.talents_file(sim.hero.klass), sim.talents.snapshot())

func _write_account() -> void:
	sim.account.last = Saves.stamp()
	if sim.account.created == "":
		sim.account.created = sim.account.last
	Saves.write(Saves.ACCOUNT, sim.account.snapshot())

func _write_bank() -> void:
	Saves.write(Saves.ELEMENTS, sim.bank.snapshot())

func _write_story() -> void:
	sim.story.changed = false
	Saves.write(Saves.STORY, sim.story.snapshot())

func _write_run() -> void:
	_run_t = 0.0
	Saves.run_write(RunSave.capture(sim))

## The run is over: its saved copy goes, or the one that leads into the Zwischenlevel takes its place.
func _end_saved(onward: bool) -> void:
	if onward and _goes_on():
		Saves.run_write(RunSave.before_inter(sim))
	else:
		Saves.run_delete(Saves.slot, sim.hero.klass)

## Leave the run and keep it (run_resume_suspend): written with the account, equipment, talents and element account;
## the run does not count yet. False when it cannot be kept (not a real game from the title, over, never begun).
func _suspend() -> bool:
	if sim.inter != null:
		sim.inter.settle(sim)
	if not _resumable or sim.over or sim.time < 1.0:
		return false
	_write_run()
	_write_account()
	_write_gear()
	_write_talents()
	_write_bank()
	_write_story()
	Saves.note = "Lauf gespeichert: im Titel mit \"Spiel fortsetzen\" weiterspielen"
	return true

## The lines of a test above the keys.
func _test_hint() -> void:
	hud.test_keys = ["F1 Schutz %s   F2 Heilen   F3 Phase   F4 HP 25 %%   F5 Attacke" % ("EIN" if sim.test_invulnerable else "AUS"),
		"F6 Attacke wechseln   F7 Aufholen   F9 Testgegenstand   F10 Koerperboxen   F11 vor den Sprung   F12 Minute 30"] if _testing else []
	hud.test_line = TestMenu.game_line(sim, opt) if _testing else ""

func _unhandled_key_input(ev: InputEvent) -> void:
	if not ev.pressed or ev.echo:
		return
	if ev.physical_keycode == KEY_F:
		fx.enabled = not fx.enabled
		hud.toast("Eigene Effekte an" if fx.enabled else "Eigene Effekte aus")
	elif _testing:
		_test_key(ev.physical_keycode)

## The keys of the boss test (boss_test_tick); F8 talents comes with the talents.
func _test_key(code: int) -> void:
	var said := ""
	match code:
		KEY_F1:
			sim.test_invulnerable = not sim.test_invulnerable
			said = "Schutz " + ("EIN" if sim.test_invulnerable else "AUS")
		KEY_F2:
			sim.hero.hp = sim.hero.max_hp
			sim.hero.hp_trail = sim.hero.hp
			said = "Geheilt"
		KEY_F3:
			said = sim.bosses.test_key(sim, "phase")
		KEY_F4:
			said = sim.bosses.test_key(sim, "quarter")
		KEY_F5:
			said = sim.bosses.test_key(sim, "attack")
		KEY_F6:
			said = sim.bosses.test_key(sim, "next")
		KEY_F7:
			said = sim.bosses.test_key(sim, "catch")
		KEY_F9:
			# a legendary test item beside her (boss_test_tick: equipment_generate(random slot, 3, item level + 2))
			var g := sim.gear
			g.drop(sim.hero.x + 50.0, sim.hero.y + 20.0, g.generate(g.random_slot(), 3, g.item_level(sim) + 2), sim)
			said = "Testgegenstand (legendaer)"
		KEY_F10:
			overlay.show_bodies = not overlay.show_bodies
			said = "Koerperboxen " + ("EIN" if overlay.show_bodies else "AUS")
		KEY_F11, KEY_F12:
			if sim.room != null:           # the test room keeps its clock: the strength of minute 25 or 30
				sim.room.set_minute(sim, 25 if code == KEY_F11 else 30)
				said = "Minute %d" % sim.room.minute
			else:
				# shortly before the next jump into the boss place, or before the last one; the bosses until then count as beaten
				var s := sim.course.next_main(sim) if code == KEY_F11 else 5
				if s > 0 and sim.course.phase == "open":
					sim.time = maxf(sim.time, Bosses.SLOTS[s] - 5.0 + sim.held)
					sim.bosses.start_at(sim.clock())
					sim.set_multipliers()
				said = "Minute %d" % int(sim.clock() / 60.0)
	if said != "":
		hud.toast(said, Color("A7DEDC"))
	_test_hint()
