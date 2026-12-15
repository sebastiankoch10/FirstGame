// Load measurement (prefix pf, tag PERF): python tests/tools/run_native_harness.py perf
// Real frame time (no fixed dt). Scenarios, each 120 warm-up + 600 sampled frames with an invulnerable player:
//   horde        forest, minute 15 build, 150 enemies
//   twins_adds   Zwillingshexen minute 20, phase 3 rotation (overlapping mechanics), 60 enemies
//   dragon_adds  Drache minute 20, phase 3 rotation, 60 enemies
//   horde_coins  the horde plus 2500 coins on the ground; rare_salvo  forest minute 20, 150 enemies, about 55 of them Rares (K61)
// Metrics per scenario: fps_real (uncapped fps from the frame's CPU work), frame time (delta_time) mean/p95/max,
// enemies, hostile bullets, bv2 hazards, spell particles, hazard-fx particles, light sources and light pass time,
// instances. GameMaker exposes neither draw calls nor process memory to GML: fps_real, the light pass time and the
// instance count are the substitute indicators (documented in docs/Systeme/Tests & QA.md).
function gp_key_down(_key) {return false;}
function gp_key_pressed(_key) {return false;}
function gp_mouse_down(_button) {return false;}
function gp_mouse_pressed(_button) {return false;}
function gp_mouse_x() {return instance_exists(ObjectPlayer) ? ObjectPlayer.x + 200 : 0;}
function gp_mouse_y() {return instance_exists(ObjectPlayer) ? ObjectPlayer.y : 0;}
function gp_gui_x(_device) {return -100;}
function gp_gui_y(_device) {return -100;}
function pf_show_error(_msg, _abort = false) {show_debug_message("PERF_EXCEPTION show_error " + string(_msg)); throw string(_msg);}
function pf_init() {
    if (variable_global_exists("pf_ready")) return;
    global.pf_ready = true; global.pf_i = 0; global.pf_frame = 0; global.pf_started = false; global.pf_metrics = {}; global.pf_done = false;
    // horde_coins: the horde plus 2500 coins left on the ground beyond the pickup radius (about 3 minutes of ranged
    // kills from minute 10 on, bot cohorts: ~900 kills per minute; coins stay until a boss magnet collects them)
    global.pf_scn = [{name: "horde", boss: "", enemies: 150, coins: 0}, {name: "twins_adds", boss: "twins", enemies: 60, coins: 0}, {name: "dragon_adds", boss: "storm_warden", enemies: 60, coins: 0},
        {name: "horde_coins", boss: "", enemies: 150, coins: 2500},
        // rare_salvo (K61, user 10.12.2026: the frame rate broke down under the shots of many Rares): the forest at minute
        // 20 with 150 enemies; besides the Rares the spawn rolls itself (about 18 %), every fourth other one becomes a Rare
        // too (fairy, wisp, snake, large wisp in turn): about 55 Rares, their share at about 300 enemies. Must hold at
        // least 30 fps (Technische Architektur 6)
        {name: "rare_salvo", boss: "", enemies: 150, coins: 0, minute: 20, rares: 4}];
    // FG_PERF_SCN="rare_salvo,horde" measures only the named scenarios (K61)
    // K68 opt-in stress pass. Leave the two normal reference scenarios unchanged.
    global.pf_skill3d = environment_get_variable("FG_PERF_SKILL3D") == "1";
    global.pf_fixed = environment_get_variable("FG_PERF_FIXED") == "1";
    var only = environment_get_variable("FG_PERF_SCN");
    if (only != "") {var keep = [], want = string_split(only, ","); for (var i = 0; i < array_length(global.pf_scn); i++) if (array_contains(want, global.pf_scn[i].name)) array_push(keep, global.pf_scn[i]); global.pf_scn = keep;}
    // Frame pacing (order 28.11.): FG_PERF_PACING=1 replaces the load scenarios by a calm scene (minute 1, 12 enemies) measured with
    // vsync off / on, on the primary monitor and, with FG_PERF_PACING_X set, on the monitor at that desktop x position.
    // Reported per scenario: display_hz, frame_ms_std and the share of frames more than 2 ms off the 60 Hz frame time.
    if (environment_get_variable("FG_PERF_PACING") == "1") {
        global.pf_scn = [{name: "calm_sleep", boss: "", enemies: 12, coins: 0, vsync: false, wx: "", minute: 1}, {name: "calm_vsync", boss: "", enemies: 12, coins: 0, vsync: true, wx: "", minute: 1}];
        var px2 = environment_get_variable("FG_PERF_PACING_X");
        if (px2 != "") {array_push(global.pf_scn, {name: "calm_sleep_m2", boss: "", enemies: 12, coins: 0, vsync: false, wx: px2, minute: 1}); array_push(global.pf_scn, {name: "calm_vsync_m2", boss: "", enemies: 12, coins: 0, vsync: true, wx: px2, minute: 1});}
    }
    // Horde sizes (order 02.12.2026, about 300 enemies): FG_PERF_HORDE="150,300,450" measures only the horde scenario at these counts.
    var hs = environment_get_variable("FG_PERF_HORDE");
    if (hs != "") {global.pf_scn = []; var parts = string_split(hs, ","); for (var i = 0; i < array_length(parts); i++) array_push(global.pf_scn, {name: "horde_" + parts[i], boss: "", enemies: real(parts[i]), coins: 0});}
    global.pf_dt = []; global.pf_fps = []; global.pf_acc = {};
}
function pf_menu_tick() {
    pf_init();
    if (global.pf_done) {
        // at least 30 fps (Technische Architektur 6, user 10.12.2026; checked since K61): 95 % of the frames of every
        // scenario within 33.4 ms; the slowest twentieth (texture loads, deaths of many enemies at once) stays a metric
        var fails = [];
        for (var i = 0; i < array_length(global.pf_scn); i++) {var nm = global.pf_scn[i].name; if (!variable_struct_exists(global.pf_metrics, nm)) continue; var pm = global.pf_metrics[$ nm];
            if (variable_struct_exists(pm,"frames_off_target") && pm.frames_off_target>0) array_push(fails,nm + ": enemy count changed in fixed run");
            if (variable_struct_exists(pm,"skill3d_together") && pm.skill3d_together==0) array_push(fails,nm + ": no overlap of all three K68 casts");
            if (pm.frame_ms_p95 > 33.4) array_push(fails, nm + ": 95 % of the frames within " + string_format(pm.frame_ms_p95, 1, 1) + " ms, more than 33.4 ms (under 30 fps; mean " + string_format(pm.frame_ms_mean, 1, 1) + " ms)");}
        show_debug_message("PERF_RESULT " + json_stringify({passed: array_length(fails) == 0, checks: array_length(global.pf_scn), failures: fails, metrics: global.pf_metrics}));
        game_end(); return;
    }
    if (global.pf_started) return;
    global.pf_frame++;
    // First scenario: stay in the menu until the texture warm-up is done (render_pipeline), measuring its cost there.
    if (global.pf_i == 0 && !variable_global_exists("pf_menu")) global.pf_menu = {frames: 0, max_ms: 0, done: false};
    if (global.pf_i == 0 && !global.pf_menu.done) {
        global.pf_menu.frames++; global.pf_menu.max_ms = max(global.pf_menu.max_ms, delta_time / 1000);
        if (!texture_warmup_done() && global.pf_menu.frames < 900) return;
        global.pf_menu.done = true; global.pf_menu.pages = array_length(texture_warmup_pages()); global.pf_metrics[$ "menu_warmup"] = global.pf_menu;
        show_debug_message("PERF menu_warmup " + json_stringify(global.pf_menu));
    }
    if (global.pf_frame < 10) return;
    var s = global.pf_scn[global.pf_i]; global.pf_started = true; global.pf_frame = 0; global.pf_dt = []; global.pf_fps = [];
    global.pf_acc = {seen_3d: 0, overlap_3d: 0, off_target: 0, enemies: 0, bullets: 0, hazards: 0, particles: 0, hz: 0, lights: 0, light_ms: 0, instances: 0, n: 0, spikes: 0, coins: 0};
    texture_debug_messages(true);
    if (variable_struct_exists(s, "vsync")) {display_reset(0, s.vsync); if (s.wx != "") window_set_position(real(s.wx), 80);}
    // FG_PERF_LEVEL (K66): the level of the scene scenarios, e.g. 1 for the temple with the Laubpavian
    var plv = environment_get_variable("FG_PERF_LEVEL"), lvl = plv != "" ? real(plv) : 0;
    if (s.boss == "") scene_test_start({level: lvl, scene_minute: variable_struct_exists(s, "minute") ? s.minute : 15, class_name: "Mage", seed: 1337, build: 1, spell: 0, spell_level: 9, gear: 2, enemies: 0});
    else boss_test_start(s.boss, 20, "Mage", 1337, -1, false, 1);
}
function pf_controller_tick() {
    pf_init();
    if (!instance_exists(ObjectPlayer) || !variable_global_exists("boss_test") || !is_struct(global.boss_test) || !global.boss_test.active) return;
    var s = global.pf_scn[global.pf_i], pl = ObjectPlayer; global.pf_frame++;
    global.boss_test.invulnerable = true; pl.hp = pl.max_hp; global.next_levelup_time = 1000000000;
    if (global.pf_frame == 30) {
        if (instance_exists(global.active_boss)) global.active_boss.hp = global.active_boss.max_hp * .45; // phase 3: complex, overlapping patterns
        for (var k = 0; k < s.coins; k++) {var ca = k * 137.5, cd = 420 + (k mod 40) * 45; instance_create_layer(clamp(pl.x + lengthdir_x(cd, ca), 40, room_width - 40), clamp(pl.y + lengthdir_y(cd, ca), 40, room_height - 40), "Instances", ObjectElementParticle);}
    }
    // keep the enemy count at the target (kills are replaced), spawned on a ring around the player
    // A normal run also gets the level's steady inflow. In paired runs only the harness refills the horde.
    var fixed_count=global.pf_fixed && (s.name=="horde" || s.name=="rare_salvo");
    if (fixed_count && instance_exists(ObjectSpawner)) ObjectSpawner.population_timer=999;
    if (global.pf_frame >= 30 && (fixed_count || global.pf_frame mod 4 == 0)) {
        var have = instance_number(ObjectMonster);
        var refill_to=fixed_count && global.pf_frame>120 ? s.enemies : min(s.enemies,have+12);
        for (var k = have; k < refill_to; k++) {var a = k * 37 + global.pf_frame, d = 260 + (k mod 5) * 60, e = population_spawn_enemy(clamp(pl.x + lengthdir_x(d, a), 80, room_width - 80), clamp(pl.y + lengthdir_y(d, a), 80, room_height - 80));
            if (variable_struct_exists(s, "rares") && instance_exists(e) && !forest_enemy_is(e) && (k mod s.rares) == 0) {global.pf_rare_k = (variable_global_exists("pf_rare_k") ? global.pf_rare_k : 0) + 1; forest_enemy_setup(e, ["fairy", "wisp", "snake", "wisp_elite"][global.pf_rare_k mod 4]);}}
    }
    if (global.pf_frame == 121) show_debug_message("PERF WINDOW " + s.name); // texture loads logged after this line fall inside the window
    if (global.pf_skill3d && s.boss=="" && global.pf_frame>=90 && global.pf_frame mod 90==0) {
        var victim=instance_nearest(pl.x,pl.y,ObjectMonster);
        if (instance_exists(victim)) {
            var extra=[612,601,630];
            for(var j=0;j<array_length(extra);j++)if(instance_exists(victim))
                cast_spell({id:extra[j],level:9,cooldown:0,cooldown_timer:0},victim);
        }
    }
    if (global.pf_frame > 120 && global.pf_frame <= 720) {
        var acc = global.pf_acc; acc.n++;
        if(fixed_count && instance_number(ObjectMonster)!=s.enemies) acc.off_target++;
        if(global.pf_skill3d && s.boss=="" && variable_global_exists("fm")){
            var slots=global.fm.fx,mask=0;
            for(var k=0;k<array_length(slots);k++){
                var def=slots[k]; if(!variable_struct_exists(def,"sid"))continue;
                switch(def.sid){case 630:mask|=1;break;case 601:mask|=2;break;case 612:mask|=4;break;}
            }
            acc.seen_3d |= mask;
            if(mask==7)acc.overlap_3d++;
        }
        array_push(global.pf_dt, delta_time / 1000); array_push(global.pf_fps, fps_real);
        // spikes: logged with frame and counts; texture page loads (texture_debug_messages) appear just before them in the log
        if (delta_time > 50000) {acc.spikes++; show_debug_message("PERF SPIKE " + s.name + " frame " + string(global.pf_frame) + " ms " + string(delta_time / 1000) + " enemies " + string(instance_number(ObjectMonster)) + " instances " + string(instance_count));}
        acc.enemies += instance_number(ObjectMonster); acc.bullets += array_length(global.hostile_bullets); acc.bullets_max = max(variable_struct_exists(acc, "bullets_max") ? acc.bullets_max : 0, array_length(global.hostile_bullets));
        acc.hazards += variable_global_exists("bv2_hazards") ? array_length(global.bv2_hazards) : 0;
        acc.particles += variable_global_exists("spell_particles") ? array_length(global.spell_particles) : 0;
        acc.hz += variable_global_exists("hz_last") ? global.hz_last : 0;
        acc.lights += variable_global_exists("light_metrics") ? global.light_metrics.sources : 0;
        acc.light_ms += (variable_global_exists("light_metrics") && variable_struct_exists(global.light_metrics, "draw_ms")) ? global.light_metrics.draw_ms : 0;
        acc.instances += instance_count; acc.coins += instance_number(ObjectElementParticle); // active coins only
        // graphics overhaul: pixel particles, post pass CPU time
        acc.fxp = (variable_struct_exists(acc, "fxp") ? acc.fxp : 0) + (variable_global_exists("fxp") ? array_length(global.fxp) : 0);
        acc.post_ms = (variable_struct_exists(acc, "post_ms") ? acc.post_ms : 0) + ((variable_global_exists("fx") && is_struct(global.fx)) ? global.fx.metrics.ms : 0);
    }
    if (global.pf_frame == 721) {
        var acc = global.pf_acc, n = max(1, acc.n), dt = global.pf_dt, fp = global.pf_fps, sum = 0, fsum = 0, fmin = 99999;
        array_sort(dt, true);
        for (var i = 0; i < array_length(dt); i++) sum += dt[i];
        var pm = sum / max(1, array_length(dt)), pvar = 0, poff = 0;
        for (var i = 0; i < array_length(dt); i++) {pvar += sqr(dt[i] - pm); if (abs(dt[i] - 1000 / 60) > 2) poff++;}
        for (var i = 0; i < array_length(fp); i++) {fsum += fp[i]; fmin = min(fmin, fp[i]);}
        global.pf_metrics[$ s.name] = {frames: n, frame_ms_mean: sum / n, frame_ms_p95: dt[floor(.95 * (array_length(dt) - 1))], frame_ms_max: dt[array_length(dt) - 1],
            fps_real_mean: fsum / n, fps_real_min: fmin, enemies: acc.enemies / n, hostile_bullets: acc.bullets / n, hazards: acc.hazards / n,
            spell_particles: acc.particles / n, hazard_particles: acc.hz / n, lights: acc.lights / n, light_pass_ms: acc.light_ms / n, instances: acc.instances / n, spikes_over_50ms: acc.spikes, active_coins: acc.coins / n,
            fx_particles: (variable_struct_exists(acc, "fxp") ? acc.fxp : 0) / n, hostile_bullets_max: variable_struct_exists(acc, "bullets_max") ? acc.bullets_max : 0, post_ms: (variable_struct_exists(acc, "post_ms") ? acc.post_ms : 0) / n};
        var pmx = global.pf_metrics[$ s.name]; pmx.frame_ms_std = sqrt(pvar / max(1, array_length(dt))); pmx.frames_off_2ms = poff / max(1, array_length(dt)); pmx.display_hz = display_get_frequency();
        pmx.frame_ms_p05 = dt[floor(.05 * (array_length(dt) - 1))]; pmx.frame_ms_p50 = dt[floor(.5 * (array_length(dt) - 1))];
        if(fixed_count)pmx.frames_off_target=acc.off_target;
        if(global.pf_skill3d && s.boss==""){
            pmx.skill3d_mask = acc.seen_3d; pmx.skill3d_together = acc.overlap_3d;
        }
        show_debug_message("PERF " + s.name + " " + json_stringify(global.pf_metrics[$ s.name]));
        global.pf_i++; global.pf_started = false; global.pf_frame = 0;
        if (global.pf_i >= array_length(global.pf_scn)) global.pf_done = true;
        round_end_to_title();
    }
}
function pf_world_capture() {}
function pf_gui_capture_begin() {}
function pf_gui_capture_end() {}
