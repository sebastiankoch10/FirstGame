/// Native visual checks for the layered characters (base model + visible equipment), all three classes.
/// Injected only into the isolated copy built by tests/tools/run_native_harness.py visual (prefix vh, tag VISUAL).
/// Saves contact sheets (8 directions x 11 states x 5 equipment sets) and a live world shot per class.
function gp_key_down(_key) {return false;}
function gp_key_pressed(_key) {return false;}
function gp_mouse_down(_button) {return false;}
function gp_mouse_pressed(_button) {return false;}
function gp_mouse_x() {return instance_exists(ObjectPlayer) ? ObjectPlayer.x + 200 : 0;}
function gp_mouse_y() {return instance_exists(ObjectPlayer) ? ObjectPlayer.y : 0;}
function gp_gui_x(_device) {return -100;}
function gp_gui_y(_device) {return -100;}

function vh_check(_ok, _msg) {
    global.vh_checks++;
    var tag = global.vh_classes[min(global.vh_class, 2)];
    if (!_ok) {global.vh_failed = true; array_push(global.vh_failures, tag + " " + _msg); show_debug_message("VISUAL FAIL " + tag + " " + _msg);}
}
function vh_init() {
    if (variable_global_exists("vh_ready")) return;
    global.vh_ready = true; global.vh_checks = 0; global.vh_failed = false; global.vh_failures = []; global.vh_metrics = {};
    global.vh_classes = ["Sword", "Mage", "Ranger", "Samurai"]; global.vh_actors = ["hero", "arcanist", "ranger", "samurai"]; // hero and Arkanistin of Codex since 03.12.2026
    global.vh_class = 0; global.vh_stage = 0; global.vh_frame = 0; global.vh_render = false; global.vh_world_shot = ""; global.vh_done = false;
}
function vh_show_error(_msg, _abort = false) {show_debug_message("VISUAL_EXCEPTION show_error " + string(_msg)); throw string(_msg);}
function vh_menu_tick() {
    vh_init();
    if (global.vh_done) {
        show_debug_message("VISUAL_RESULT " + json_stringify({passed: !global.vh_failed, checks: global.vh_checks, failures: global.vh_failures, metrics: global.vh_metrics}));
        game_end(); return;
    }
    if (global.vh_stage != 0) return;
    menu_mode = "main"; run_resume_delete(); menu_activate(0); menu_activate(global.vh_class); // a new run, not the kept one (K74)
    global.vh_stage = 1; global.vh_frame = 0; menu_activate(0);
}
/// The live figure and the eight directions of every state (five drawn sprites, three mirrored).
function vh_api_checks(_actor) {
    var pl = ObjectPlayer;
    vh_check(pl.visual_actor == _actor && string_pos(pl.visual_prefix + _actor + "_", sprite_get_name(pl.visual_sprite_index)) == 1, "live player sprite is the class figure in its chosen look (" + sprite_get_name(pl.visual_sprite_index) + ")");
    var dirs = ["right", "up_right", "up", "up_left", "left", "down_left", "down", "down_right"], acts = player_actions(_actor), ok = true, mirrored = 0;
    for (var a = 0; a < array_length(acts); a++) for (var d = 0; d < 8; d++) {
        var v = player_visual_asset(_actor, acts[a], dirs[d]);
        if (!sprite_exists(v.sprite) || sprite_get_xoffset(v.sprite) * 2 != sprite_get_width(v.sprite) || sprite_get_yoffset(v.sprite) != sprite_get_height(v.sprite) - 15) ok = false; // a wider canvas keeps the origin on the body axis, 15 px above the bottom
        if (v.mirror < 0) mirrored++;
    }
    vh_check(ok && mirrored == 3 * array_length(acts), "all " + string(array_length(acts)) + " states resolve in eight directions with the origin on the body axis below the feet, three mirrored");
    // the new look (K65, scripts/player_looks): every action in the five drawn directions with eight frames, the
    // painted ones drawn by the sharp layer at the resolution of the output, never into the pixel grid
    var aa = player_alt_actions(_actor), drawn = ["down", "down_left", "left", "up_left", "up"], ok_alt = true;
    if (_actor == "arcanist") {var fa = fox_alt_actions(); for (var a = 0; a < array_length(fa); a++) array_push(aa, "fox:" + fa[a]);}
    for (var a = 0; a < array_length(aa); a++) for (var d = 0; d < 5; d++) {
        var nm = string_pos("fox:", aa[a]) == 1 ? "spr_alt_fox_" + string_delete(aa[a], 1, 4) : "spr_alt_" + _actor + "_" + aa[a];
        var sp = asset_get_index(nm + "_" + drawn[d]);
        if (!sprite_exists(sp) || sprite_get_number(sp) != 8) {ok_alt = false; global.vh_metrics[$ "alt_missing_" + _actor] = nm + "_" + drawn[d];}
    }
    vh_check(ok_alt, "new look of " + _actor + ": all " + string(array_length(aa)) + " actions in the five drawn directions with eight frames");
    var hv = player_visual_asset(_actor, "attack", "down", 1, 5, true, true);
    vh_check(sprite_get_name(hv.sprite) == (_actor == "hero" ? "spr_alt_hero_wirbel_run_down" : (_actor == "samurai" ? "spr_alt_samurai_hit5_run_down" : "spr_alt_" + _actor + "_hit5_down")) && hv.size == (player_look_painted(_actor) ? ALT_SCALE : 1), "new look: hit 5 while moving picks its own sheet and scale");
    vh_check(surface_get_width(application_surface) == APP_W && pl.visual_size == (player_look_painted(_actor) ? ALT_SCALE : 1), "the figure is drawn in the surface of " + string(APP_W) + " px, a painted look at half size (K67)");
    vh_check(weapon_definition(global.selected_character).kind != "" && pl.weapon_cooldown >= 0, "start weapon mechanics independent of the figure");
    if (_actor == "hero") { // hitstop (combat_feedback): physical base-weapon hits freeze the enemy picture, visual only
        var e = instance_create_layer(pl.x + 60, pl.y, "Instances", ObjectMonster), keep = global.selected_character, ok_pic = false, ok_back = false;
        global.selected_character = "Sword"; hit_reaction(e, pl, 0);
        var hs_set = variable_instance_exists(e, "hitstop_t") && abs(e.hitstop_t - HITSTOP_FRAMES / 60) < .001;
        with (e) {var rx = x, s = enemy_hitstop_begin(); ok_pic = is_struct(s) && abs(x - hitstop_x) <= 1 + TWITCH_PX && image_index == hitstop_img; enemy_hitstop_end(s); ok_back = x == rx;}
        vh_check(hs_set && ok_pic && ok_back, "hitstop: a sword hit freezes the enemy picture for 2 frames (twitching along the blow, K76) and restores the real state");
        var m = instance_create_layer(pl.x - 60, pl.y, "Instances", ObjectMonster); global.selected_character = "Mage"; hit_reaction(m, pl, 0);
        vh_check(m.hitstop_t > 0, "hitstop: since K76 (19.12.2026) also for the arcanist's base weapon"); // every enemy has the field since 15.12.2026
        global.selected_character = keep; with (e) instance_destroy(); with (m) instance_destroy();
    }
}

/// Contact sheet: rows = 8 directions, columns = 11 states. Returns a buffer of the pixels.
#macro VH_CW 120
#macro VH_FEET 110
function vh_sheet(_actor, _name) {
    var dirs = ["right", "up_right", "up", "up_left", "left", "down_left", "down", "down_right"];
    var acts = [["idle", 0, 1], ["walk", 2, 1], ["run", 5, 1], ["attack", 1, 1], ["attack", 1, 2], ["attack", 1, 3], ["jump", 1, 1], ["slide", 1, 1], ["dodge", 1, 1], ["hurt", 1, 1], ["death", 4, 1]]; // attack: stage 1-3 (hit sheets of hero and Arkanistin)
    var W = VH_CW * array_length(acts), H = VH_CW * 8;   // cells fit the 1:1 figures
    var s = surface_create(W, H);
    surface_set_target(s); draw_clear_alpha(c_black, 0);
    for (var r = 0; r < 8; r++) for (var c = 0; c < array_length(acts); c++) {
        var v = player_visual_asset(_actor, acts[c][0], dirs[r], acts[c][2]);
        draw_sprite_ext(v.sprite, min(acts[c][1], sprite_get_number(v.sprite) - 1), c * VH_CW + 60, r * VH_CW + VH_FEET, v.mirror, 1, 0, c_white, 1);
    }
    surface_reset_target();
    if (_name != "") surface_save(s, "vhcapture-" + _name + ".png");
    var b = buffer_create(W * H * 4, buffer_fixed, 1); buffer_get_surface(b, s, 0); surface_free(s);
    return b;
}
function vh_same(_a, _b) {return buffer_md5(_a, 0, buffer_get_size(_a)) == buffer_md5(_b, 0, buffer_get_size(_b));}
/// Opaque rows of one sheet cell: [top, bottom] in cell coordinates, or [-1, -1] if empty.
function vh_cell_rows(_b, _W, _c, _r) {
    var top = -1, bottom = -1;
    for (var py = 0; py < VH_CW; py++) {
        var row = (_r * VH_CW + py) * _W;
        for (var px = 0; px < VH_CW; px++) if ((buffer_peek(_b, (row + _c * VH_CW + px) * 4 + 3, buffer_u8)) > 0) {if (top < 0) top = py; bottom = py; break;}
    }
    return [top, bottom];
}
/// Standing height range of a figure: Samurai and hero 84 (import rule STAND, the hero's hair may add a pixel), the
/// Arkanistin 88 with her hat (her staff's orb reaches up to 92 seen from the front), the Waldlaeufer 80.
function vh_stand(_actor) {return _actor == "samurai" ? [81, 86] : (_actor == "hero" ? [83, 86] : (_actor == "arcanist" ? [86, 93] : [80, 80]));}
/// Rendering checks (called from the GUI draw hook so surfaces are legal everywhere).
function vh_render_checks(_actor, _cls) {
    var sheet = vh_sheet(_actor, _cls + "-figure"), W = VH_CW * 11, heights = "", ok = true, filled = 0;
    // standing figure: feet on the foot line and 80 px high in all eight directions (import rule STAND)
    for (var r = 0; r < 8; r++) {
        var rows = vh_cell_rows(sheet, W, 0, r), h = rows[1] - rows[0] + 1;
        heights += string(h) + " ";
        // the hero's morning star rests on the ground in front of his feet and may lie one row lower
        if (rows[0] < 0 || rows[1] < VH_FEET - 1 || rows[1] > VH_FEET - 1 + (_actor == "hero" ? 1 : 0) || h < vh_stand(_actor)[0] || h > vh_stand(_actor)[1]) ok = false;
    }
    vh_check(ok, "standing figure " + string(vh_stand(_actor)[0]) + "-" + string(vh_stand(_actor)[1]) + " px high with the feet on the foot line in every direction (" + heights + ")");
    for (var r = 0; r < 8; r++) for (var c = 0; c < 11; c++) if (vh_cell_rows(sheet, W, c, r)[0] >= 0) filled++;
    vh_check(filled == 88, "every state of the sheet shows the figure in every direction (" + string(filled) + " of 88 cells)");
    global.vh_metrics[$ _actor + "_cells"] = filled;
    var again = vh_sheet(_actor, "");
    vh_check(vh_same(again, sheet), "rendering is deterministic (same sheet -> identical pixels)");
    buffer_delete(sheet); buffer_delete(again);
}

function vh_controller_tick() {
    vh_init();
    if (!instance_exists(ObjectPlayer)) return;
    var pl = ObjectPlayer, actor = global.vh_actors[global.vh_class], cls = global.vh_classes[global.vh_class];
    global.vh_frame++;
    pl.hp = pl.max_hp; global.next_levelup_time = 999999;
    with (ObjectMonster) instance_destroy();
    switch (global.vh_stage) {
        case 1:
            if (global.vh_frame < 20) return;
            vh_check(global.selected_character == cls, "class selected");
            vh_api_checks(actor);
            global.vh_render = true; global.vh_stage = 2; global.vh_frame = 0; break;
        case 2:
            if (global.vh_render) return;
            // live game look: the real player in the lit world
            global.vh_stage = 3; global.vh_frame = 0; break;
        case 3:
            if (global.vh_frame == 30) global.vh_world_shot = cls + "-world";
            // post effects of the 3D level (17.12.2026): shock ring, colour shift and offset at the hero, one picture
            if (global.vh_class == 0 && global.vh_frame == 32 && instance_exists(ObjectPlayer)) {fx_shock(ObjectPlayer.x, ObjectPlayer.y, 150, 6, 1.2); fx_scene_tint(make_color_rgb(255, 120, 40), .35, 1); fx_aberration(3, 1);}
            if (global.vh_class == 0 && global.vh_frame == 44) global.vh_world_shot = cls + "-postfx";
            if (global.vh_class == 0 && global.vh_frame == 45) vh_check(w3_on() && global.fx.metrics.active && global.fx.metrics.shocks >= 1, "3D level: the post pass of the pixel layer runs while a shock ring is active");
            if (global.vh_frame < (global.vh_class == 0 ? 50 : 40)) return;
            global.vh_stage = 0; global.vh_class++;
            if (global.vh_class >= array_length(global.vh_classes)) global.vh_done = true;
            round_end_to_title(); break;
    }
}
function vh_world_capture() {
    if (!variable_global_exists("vh_ready")) return;
    if (global.vh_world_shot != "" && surface_exists(application_surface)) {if (w3_on()) w3_capture("vhcapture-" + global.vh_world_shot + ".png", true); else surface_save(application_surface, "vhcapture-" + global.vh_world_shot + ".png"); global.vh_world_shot = "";} // 3D level: world, pixel layer and the sharp layer of a painted figure
    if (global.vh_render) {
        global.vh_render = false;
        vh_render_checks(global.vh_actors[global.vh_class], global.vh_classes[global.vh_class]);
    }
}
function vh_gui_capture_begin() {}
function vh_gui_capture_end() {}
