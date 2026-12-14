/// Development-only menu; change this macro to false for a release without the test menu.
#macro BOSS_TEST_MENU_ENABLED true
function boss_test_enabled() {return BOSS_TEST_MENU_ENABLED;}
function boss_test_settings() {
    if(!variable_global_exists("boss_test_menu_config"))global.boss_test_menu_config={mode:"boss",boss:"storm_warden",minute:30,class_name:"Sword",seed:1337,random_build:false,difficulty_index:1,attack:0,message:"",
        level:0,scene_minute:5,build:1,spell:0,spell_level:9,gear:0,enemies:0,run_minute:24,run_talents:0,run_gear:0,talents:4,room_minute:10};
    if(!variable_struct_exists(global.boss_test_menu_config,"talents"))global.boss_test_menu_config.talents=4; // all talents by default (user 01.12.2026)
    if(!variable_struct_exists(global.boss_test_menu_config,"room_minute"))global.boss_test_menu_config.room_minute=10; // test room (scripts/test_room)
    return global.boss_test_menu_config;
}
function boss_test_preset(_minute) {
    // Calibrated 26.11. to the measured bot cohorts (median level per minute, QA/tools/analyze_levels.py; user approved),
    // rescaled 28.11. to the shorter level curve. decisions = spell steps at that minute. Bots, not humans: re-check
    // with real run samples (progression_audit). Between the anchors the values are interpolated (run from minute X).
    static modern=[[0,1,0],[5,9,10],[10,17,20],[15,27,28],[20,37,40],[25,45,50],[30,52,56]];
    var a=modern,m=clamp(_minute,0,30);
    for(var k=1;k<array_length(a);k++)if(m<=a[k][0]){var f=(m-a[k-1][0])/(a[k][0]-a[k-1][0]);return {level:round(lerp(a[k-1][1],a[k][1],f)),decisions:round(lerp(a[k-1][2],a[k][2],f))};}
    return {level:a[array_length(a)-1][1],decisions:a[array_length(a)-1][2]};
}
function boss_test_bosses() {
    var source=boss_v2_catalog(),out=[];
    for(var i=0;i<array_length(source);i++){var d=variable_clone(source[i]);d.implemented=boss_v2_available(d);array_push(out,d);}
    for(var m=0;m<6;m+=2){var mini=boss_definition(boss_slot_mini_id(m));if(is_struct(mini))array_push(out,{id:mini.id,name:mini.name,implemented:true,abilities:[],main:false});} // minibosses of minute 5 / 15 / 25
    array_push(out,{id:"random",name:"Zufaelliger Hauptboss",implemented:true,abilities:[],main:true});
    return out;
}
function boss_test_definition(_id) {
    var list=boss_test_bosses();for(var i=0;i<array_length(list);i++)if(list[i].id==_id)return list[i];return undefined;
}
function boss_test_rand(_limit) {global.boss_test_rng=(global.boss_test_rng*16807) mod 2147483647;return floor(global.boss_test_rng/2147483647*max(1,_limit));}
/// _unlock (3, 6 or 9; 0 = by the schedule): fixes the unlock stage independent of the minute. Since 28.11. the stage
/// follows the encounter (third main boss = minute 30), so single attacks and review scenarios name it explicitly.
function boss_test_request(_boss,_minute,_class,_seed,_ability=-1,_random_build=false,_difficulty=1,_unlock=0) {
    var seed=clamp(floor(abs(_seed)),1,2147483646);global.boss_test_rng=seed;
    var chosen=_boss;
    if(chosen=="random") {
        var options=[],defs=boss_v2_catalog();for(var i=0;i<array_length(defs);i++)if(boss_v2_available(defs[i]) && !variable_struct_exists(defs[i],"order_only"))array_push(options,defs[i].id);
        if(array_length(options)==0)return undefined;chosen=options[boss_test_rand(array_length(options))];
    }
    var definition=boss_test_definition(chosen);if(!is_struct(definition) || !definition.implemented)return undefined;
    var actor=_class;if(actor=="random"){var classes=["Sword","Mage","Ranger"];actor=classes[boss_test_rand(3)];} // random stays within the three first classes: seeded boss tests keep their draws
    if(!array_contains(["Sword","Mage","Ranger","Samurai"],actor))actor="Sword";
    var minute=clamp(floor(_minute),5,30),count=_unlock>0 ? clamp(_unlock,3,9) : boss_v2_schedule_count(minute*60);
    if(_ability!=-1 && (!is_real(_ability) || _ability<1 || _ability>min(count,array_length(definition.abilities))))return undefined;
    return {boss:chosen,minute:minute,class_name:actor,seed:seed,ability:_ability,random_build:_random_build,difficulty_multiplier:clamp(_difficulty,.5,2),unlock:_unlock>0 ? clamp(_unlock,3,9) : 0};
}
/// _talents: talent preset of the test (0 none, 1-3 the points at the end of act 1-3, 4 every node; talent_test_preset).
function boss_test_start(_boss="storm_warden",_minute=30,_class="Sword",_seed=1337,_ability=-1,_random_build=false,_difficulty=1,_unlock=0,_talents=0,_level=-1) {
    if(!boss_test_enabled())return false;
    var request=boss_test_request(_boss,_minute,_class,_seed,_ability,_random_build,_difficulty,_unlock);if(!is_struct(request))return false;
    global.test_restart_request={kind:"boss",args:[request.boss,request.minute,request.class_name,request.seed,_ability,_random_build,_difficulty,_unlock,_talents,_level]};request.talents=_talents;
    var existing=variable_global_exists("boss_test") && is_struct(global.boss_test) && global.boss_test.active;
    request.restore_character=existing ? global.boss_test.restore_character : (variable_global_exists("selected_character") ? global.selected_character : "Sword");
    request.restore_level=existing ? global.boss_test.restore_level : (variable_global_exists("selected_level") ? global.selected_level : 0);
    global.boss_test_pending=request;global.selected_character=request.class_name;global.selected_level=0;
    // a boss of one world (the hydra) is tested in its level, every other one in level 1 (the 2D forest is gone, 09.12.2026)
    var lv=_level>=0 ? _level : max(0,boss_test_level(request.boss));global.selected_level=lv; // _level: e.g. the probe level (K66)
    // already in that level with all gates open: start at once in the same room (restart inside a test, regression)
    if(room==RoomWorld3D && instance_exists(ObjectPlayer) && w3_on() && w3_level().key==w3_level_key(lv) && array_length(global.w3.gates_shut)==0){reset_round();return boss_test_pending_start();}
    global.menu_transition_lock=true;reset_round();level_enter(lv);return true;
}
/// Level a boss lives in (catalog field world = w3 key of the level, the hydra since 07.12.2026); -1: any, tested in
/// level 1.
function boss_test_level(_id) {
    var roster=court_roster();for(var n=0;n<array_length(roster);n++)if(roster[n].id==_id)return roster[n].court_level;
    var d=boss_v2_definition(_id);if(!is_struct(d) || !variable_struct_exists(d,"world"))return -1;
    for(var i=0;i<level_count();i++)if(w3_level_key(i)==d.world)return i;
    return -1;
}
function boss_test_add_skill(_sid) {
    var d=GetSpellData(_sid);if(!is_struct(d) || !d.implemented)return false;
    var list=d.type==1 ? global.active_spells : global.passive_spells;
    for(var i=0;i<array_length(list);i++)if(list[i].id==_sid){if(list[i].level>=9)return false;list[i].level++;return true;}
    if(array_length(list)>=spell_slot_limit(d.type==1))return false;
    array_push(list,{id:_sid,name:d.name,type:d.type==1 ? "active" : "passive",level:1,cooldown:d.type==1 ? d.cooldown : 0,cooldown_timer:0});
    if(d.type==1)global.active_spells=list;else global.passive_spells=list;
    return true;
}
function boss_test_apply_build(_minute,_random_build,_seed) {
    global.active_spells=[];global.passive_spells=[];global.choice_rng=_seed;
    var preset=boss_test_preset(_minute),budget=preset.decisions;
    if(_random_build) {
        for(var i=0;i<budget;i++) {
            spell_choices_v2("chest");var options=global.spell_options;
            if(array_length(options)==0)break;var option=options[spell_choice_random(array_length(options))];if(option.id<0)break;
            if(!boss_test_add_skill(option.id))break;
        }
    } else {
        var ids=[101,103,118,301,302,305]; // balanced default: three active, three passive
        for(var i=0;i<budget;i++)boss_test_add_skill(ids[i mod array_length(ids)]);
    }
    global.current_level=preset.level;global.levelup_active=false;global.chest_collected=false;global.game_paused=false;global.normal_pause_active=false;global.choice_open=false;global.spell_options=[];
    global.xp=0;global.xp_needed=progression_cost(global.current_level);global.next_levelup_time=1000000000;
    apply_passives(ObjectPlayer);ObjectPlayer.hp=ObjectPlayer.max_hp;ObjectPlayer.hud_hp_trail=ObjectPlayer.hp;
}
function boss_test_pending_start() {
    if(!variable_global_exists("boss_test_pending") || !is_struct(global.boss_test_pending) || !instance_exists(ObjectPlayer))return false;
    var request=global.boss_test_pending;global.boss_test_pending=undefined;
    if(variable_struct_exists(request,"scene") && request.scene){var scene_ok=scene_test_pending_start(request);review_after_start(scene_ok);return scene_ok;}
    with(ObjectBossMonster)instance_destroy();with(ObjectMonster)instance_destroy();with(ObjectChest)instance_destroy();with(ObjectElementParticle)instance_destroy();with(ObjectMagnetOrb)instance_destroy();
    with(ObjectFireball)instance_destroy();with(ObjectLightningball)instance_destroy();with(ObjectSwordHitbox)instance_destroy();
    global.boss_test={active:true,boss:request.boss,minute:request.minute,class_name:request.class_name,seed:request.seed,ability:request.ability,invulnerable:false,difficulty_multiplier:request.difficulty_multiplier,restore_character:request.restore_character,restore_level:request.restore_level,attack_log:[],debug_hitboxes:false};
    global.boss_test.unlock=variable_struct_exists(request,"unlock") ? request.unlock : 0; // 0 = unlock stage by the schedule
    global.round_seconds=request.minute*60;global.round_active=true;global.game_over=false;global.game_paused=false;
    global.boss_rng=request.seed;global.choice_rng=request.seed;random_set_seed(request.seed);
    global.monster_hp_multiplier=global.base_monster_hp_multiplier*(1+request.minute*.07);
    global.monster_damage_multiplier=global.base_monster_damage_multiplier*(1+request.minute*.06);
    global.boss_spawned=array_create(8,true);global.hostile_bullets=[];global.bv2_hazards=[];global.active_boss=noone;global.boss_exists=false;
    if(instance_exists(ObjectSpawner))ObjectSpawner.population_timer=1000000000;
    boss_test_apply_build(request.minute,request.random_build,request.seed);
    if(variable_struct_exists(request,"talents") && request.talents>0)talent_test_preset(request.talents);
    var boss=boss_spawn(request.boss);if(!instance_exists(boss)){boss_test_end();return false;}
    hydra_test_place(boss); // the hero in front of the pool (no-op for other bosses)
    if(variable_instance_exists(boss,"court"))court_test_place(boss);
    if(request.ability!=-1)boss_v2_force_attack(boss,request.ability);
    show_debug_message("BOSS_TEST_START "+json_stringify({boss:request.boss,minute:request.minute,seed:request.seed,class_name:request.class_name,ability:request.ability,difficulty_multiplier:request.difficulty_multiplier}));
    review_after_start(true); // review scenario overrides (no-op outside the Review Center)
    return true;
}
/// "Neues Spiel" in the pause menu and "Neustart" after the end of a test start exactly the same test again (user
/// 01.12.2026: no new selection in the test menu). A random class is kept as it was drawn. False outside a test.
function test_restart_remember(_kind,_s,_actor) {var again=json_parse(json_stringify(_s));again.class_name=_actor;global.test_restart_request={kind:_kind,s:again};}
function test_restart() {
    if(!variable_global_exists("boss_test") || !is_struct(global.boss_test) || !global.boss_test.active)return false;
    if(!variable_global_exists("test_restart_request") || !is_struct(global.test_restart_request))return false;
    var r=global.test_restart_request;global.game_over=false;global.game_paused=false;global.normal_pause_active=false;global.pause_initialized=false;
    if(r.kind=="boss")return boss_test_start(r.args[0],r.args[1],r.args[2],r.args[3],r.args[4],r.args[5],r.args[6],r.args[7],r.args[8],array_length(r.args)>9 ? r.args[9] : -1);
    if(r.kind=="run")return run_test_start(json_parse(json_stringify(r.s)),variable_struct_exists(r,"lead") ? r.lead : 0);
    if(r.kind=="scene")return scene_test_start(json_parse(json_stringify(r.s)));
    if(r.kind=="room")return troom_start(json_parse(json_stringify(r.s)));
    return false;
}
function boss_test_end() {
    if(variable_global_exists("boss_test") && is_struct(global.boss_test) && global.boss_test.active) {
        global.selected_character=global.boss_test.restore_character;global.selected_level=global.boss_test.restore_level;global.boss_test.active=false;
    }
    global.boss_test_pending=undefined;global.test_room=undefined;
}
function boss_test_tick(_dt) {
    if(!variable_global_exists("boss_test") || !is_struct(global.boss_test) || !global.boss_test.active)return;
    var state=global.boss_test;
    if(keyboard_check_pressed(vk_f1))state.invulnerable=!state.invulnerable;
    if(keyboard_check_pressed(vk_f2) && instance_exists(ObjectPlayer)){
        ObjectPlayer.hp=ObjectPlayer.max_hp;ObjectPlayer.hud_hp_trail=ObjectPlayer.hp;
        if(global.game_over){global.game_over=false;global.game_paused=false;global.normal_pause_active=false;global.pause_initialized=false;instance_activate_all();fg_music_set(instance_exists(global.active_boss) ? "boss" : "level");}
    }
    var boss=global.active_boss;
    if(instance_exists(boss)) {
        if(keyboard_check_pressed(vk_f3)){var next=(boss.boss_phase mod 4)+1;boss.hp=boss.max_hp*(next==1 ? 1 : (next==2 ? .74 : (next==3 ? .49 : .24)));}
        if(keyboard_check_pressed(vk_f4))boss.hp=max(1,boss.max_hp*.25);
        if(keyboard_check_pressed(vk_f5) && state.ability!=-1)boss_v2_force_attack(boss,state.ability);
        // F6: cycle the forced ability (Rotation -> 1 .. unlocked); F7: allow the announced catch-up move at the next pause.
        if(keyboard_check_pressed(vk_f6) && variable_instance_exists(boss,"v2_unlocked")){state.ability=state.ability>=boss.v2_unlocked ? -1 : (state.ability==-1 ? 1 : state.ability+1);if(state.ability!=-1)boss_v2_force_attack(boss,state.ability);}
        if(keyboard_check_pressed(vk_f7) && variable_instance_exists(boss,"bc_far_time")){boss.bc_far_time=99;boss.bc_catch_cd=0;}
    }
    // F8: +5 talent points, F9: an epic test item next to the player (development only).
    if(keyboard_check_pressed(vk_f8))talent_grant(5,"Bosstest");
    if(keyboard_check_pressed(vk_f9) && instance_exists(ObjectPlayer))equipment_drop(ObjectPlayer.x+50,ObjectPlayer.y+20,equipment_generate(equipment_random_slot(),3,equipment_item_level()+2));
    if(keyboard_check_pressed(vk_f10))state.debug_hitboxes=!state.debug_hitboxes;
    // F11: the forest starts to close now (minute 25), F12: the temple boss may awaken (minute 30). World progression.
    if(keyboard_check_pressed(vk_f11))dwp_debug_skip("transition");
    if(keyboard_check_pressed(vk_f12))dwp_debug_skip("boss");
}
function boss_test_draw_gui() {
    if(!variable_global_exists("boss_test") || !is_struct(global.boss_test) || !global.boss_test.active)return;
    var state=global.boss_test;draw_set_font(-1);draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(make_color_rgb(167,222,220));
    var scene=variable_struct_exists(state,"scene") && state.scene;
    var lnames=level_names();
    if(review_active())ui_text(12,display_get_gui_height()-62,"REVIEW | "+global.review.title+" | Rev. "+string(global.review.revision)+" | Esc: pruefen und freigeben",.7);
    if(review_active() && global.review.note_t>0){draw_set_color(make_color_rgb(126,224,140));ui_text(12,display_get_gui_height()-82,global.review.note,.75);draw_set_color(make_color_rgb(167,222,220));}
    ui_text(12,display_get_gui_height()-43,scene ? "TESTSZENE | "+lnames[clamp(global.selected_level,0,array_length(lnames)-1)]+" | ab Minute "+string(state.minute)+" | Seed "+string(state.seed)
        : "BOSSTEST | "+state.boss+" | Min "+string(state.minute)+" | Seed "+string(state.seed)+" | "+(state.ability==-1 ? "Rotation" : "Attacke "+string(state.ability))
        +(instance_exists(global.active_boss) && bc_seq_label(global.active_boss)!="" ? " | Sequenz "+bc_seq_label(global.active_boss) : ""),.7);
    ui_text(12,display_get_gui_height()-24,"F1 Schutz "+(state.invulnerable ? "EIN" : "AUS")+" | F2 Heilen | F3 Phase | F4 HP25% | F5 Attacke | F6 Attacke wechseln | F7 Aufholen | F8 Talente | F9 Gegenstand | F10 Koerperboxen",.65);
    if(state.debug_hitboxes && instance_exists(ObjectPlayer)) {
        var camera=ObjectPlayer.camera,view_x=camera_get_view_x(camera),view_y=camera_get_view_y(camera),sx=display_get_gui_width()/camera_get_view_width(camera),sy=display_get_gui_height()/camera_get_view_height(camera);
        draw_set_color(make_color_rgb(255,111,149));
        with(ObjectBossMonster)draw_rectangle((bbox_left-view_x)*sx,(bbox_top-view_y)*sy,(bbox_right-view_x)*sx,(bbox_bottom-view_y)*sy,true);
        draw_set_color(make_color_rgb(122,227,222));
        with(ObjectPlayer)draw_rectangle((bbox_left-view_x)*sx,(bbox_top-view_y)*sy,(bbox_right-view_x)*sx,(bbox_bottom-view_y)*sy,true);
    }
    draw_set_color(c_white);
}
function boss_test_menu_labels() {
    var s=boss_test_settings(),actor=s.class_name=="random" ? "Zufaellig" : review_class_name(s.class_name);
    if(s.mode=="scene") {
        var spells=scene_test_spells(),names=level_names(),spell="Keiner";
        if(s.spell>0){var sd=GetSpellData(spells[s.spell-1]);spell=sd.name;}
        return ["Modus: Freie Szene","Level: "+names[s.level],"Spielminute: "+string(s.scene_minute),"Klasse: "+actor,"Build: "+["Leer","Ausgewogen","Zufaellig (gueltig)"][s.build],
            "Zauber dazu: "+spell,"Zauberstufe: "+string(s.spell_level),"Ausruestung: "+["Keine","Magisch","Selten","Legendaer"][s.gear],"Gegner: "+["Normal","Keine"][s.enemies],"Talente: "+boss_test_talent_label(s.talents),"Szene starten","Zurueck"];
    }
    if(s.mode=="room")return ["Modus: Testraum (Puppe, Faehigkeiten, Monster)","Level: "+level_names()[s.level],"Spielminute: "+string(s.room_minute)+" (Staerke der Monster)","Klasse: "+actor,"Testraum starten","Zurueck"];
    if(s.mode=="run") {
        var rn=level_names(),pre=boss_test_preset(s.run_minute),fought=run_test_fought(s.run_minute),nx=run_test_next(s.level,s.run_minute);
        return ["Modus: Run ab Minute X","Level: "+rn[s.level],"Startminute: "+string(s.run_minute),"Klasse: "+actor,"Build: "+(s.build==2 ? "Zufaellig (gueltig)" : "Ausgewogen"),
            "Talente: "+(s.run_talents<2 ? ["Automatisch verteilt","Selbst verteilen"][s.run_talents] : boss_test_talent_label(s.run_talents-1)),"Ausruestung: "+["Passend zur Minute","Keine","Magisch","Selten","Legendaer"][s.run_gear],
            "Stand bei Minute "+string(s.run_minute)+": Stufe "+string(pre.level)+", "+string(pre.decisions)+" Faehigkeitsstufen, "+string(fought.mini)+" Minibosse und "+string(fought.main)+" Hauptbosse besiegt",
            "Als Naechstes: "+nx,"Run starten","Direkt: Waldwandel (Start 24:50, zehn Sekunden vor Minute 25)","Zurueck"];
    }
    var d=boss_test_definition(s.boss),name=is_struct(d) ? d.name : s.boss;
    if(is_struct(d) && !d.implemented)name+=" [noch nicht verfuegbar]";
    var attack="Gesamtkampf",count=boss_v2_schedule_count(s.minute*60);
    if(is_struct(d) && s.attack>0 && s.attack<=min(count,array_length(d.abilities)))attack=d.abilities[s.attack-1].name;
    return ["Modus: Bosskampf","Boss: "+name,"Spielminute: "+string(s.minute)+" / "+string(count)+" Faehigkeiten","Klasse: "+actor,"Build: "+(s.random_build ? "Zufaellig (gueltig)" : "Ausgewogen"),"Schwierigkeit: "+["Leicht","Normal","Hart"][s.difficulty_index],"Angriff: "+attack,"Seed: "+string(s.seed)+" (Ziffern tippen / R neu)","Talente: "+boss_test_talent_label(s.talents),"Test starten","Direkt: Drache / Minute 15 / alle neun","Zurueck"];
}
/// Talent presets of the test menu (talent_test_preset): 0 none, 1-3 the points at the end of act 1-3, 4 every node.
function boss_test_talent_label(_i) {
    var p=talent_act_points();
    return ["Keine (selbst verteilen)","Akt 1 ("+string(p[0])+" Punkte)","Akt 2 ("+string(p[1])+" Punkte)","Akt 3 ("+string(p[2])+" Punkte)","Alle Talente"][clamp(_i,0,4)];
}
/// Active spells offered in the scene test (ids from the catalog, implemented only).
function scene_test_spells() {
    var out=[];for(var id_=101;id_<=118;id_++){var d=GetSpellData(id_);if(is_struct(d) && d.implemented)array_push(out,id_);}
    return out;
}
/// Row of the seed field (digits are typed there), -1 in the scene mode.
function boss_test_seed_row() {return boss_test_settings().mode=="boss" ? 7 : -1;}
function boss_test_menu_change(_row,_delta=1) {
    var s=boss_test_settings();s.message="";
    if(_row==0){var modes=["boss","scene","run","room"],mi=0;for(var i=0;i<4;i++)if(modes[i]==s.mode)mi=i;s.mode=modes[(mi+4+_delta) mod 4];menu_index=0;return;}
    if(_row==3){var classes=["Sword","Mage","Ranger","Samurai","random"],index=0;for(var i=0;i<5;i++)if(classes[i]==s.class_name)index=i;s.class_name=classes[(index+5+_delta) mod 5];return;}
    if(s.mode=="room") { // test room (user 02.12.2026, scripts/test_room)
        switch(_row) {
            case 1:s.level=(s.level+level_count()+_delta) mod level_count();break;
            case 2:s.room_minute=clamp(s.room_minute+5*_delta,0,30);break;
            case 4:if(!troom_start(s))s.message="Der Testraum konnte nicht gestartet werden.";break;
            case 5:menu_mode="main";menu_index=title_main_index("Testmodus");break;
        }
        return;
    }
    if(s.mode=="run") {
        switch(_row) {
            case 1:s.level=(s.level+level_count()+_delta) mod level_count();break;
            case 2:s.run_minute=(s.run_minute+30+_delta) mod 30;break; // 0 .. 29; the mouse sets it directly on the slider (boss_test_menu_step)
            case 4:s.build=s.build==2 ? 1 : 2;break;
            case 5:s.run_talents=(s.run_talents+6+_delta) mod 6;break;
            case 6:s.run_gear=(s.run_gear+5+_delta) mod 5;break;
            case 9:if(!run_test_start(s))s.message="Der Run konnte nicht gestartet werden.";break;
            case 10:s.run_minute=25;if(!run_test_start(s,10))s.message="Der Run konnte nicht gestartet werden.";break; // the change of the forest at 25:00 (user 01.12.2026)
            case 11:menu_mode="main";menu_index=title_main_index("Testmodus");break;
        }
        return;
    }
    if(s.mode=="scene") {
        switch(_row) {
            case 1:s.level=(s.level+level_count()+_delta) mod level_count();break;
            case 2:var minutes=[0,1,3,5,10,15,20,25,30],index=0;for(var i=0;i<9;i++)if(minutes[i]==s.scene_minute)index=i;s.scene_minute=minutes[(index+9+_delta) mod 9];break;
            case 4:s.build=(s.build+3+_delta) mod 3;break;
            case 5:var n=array_length(scene_test_spells())+1;s.spell=(s.spell+n+_delta) mod n;break;
            case 6:var levels=[1,3,5,7,9],index=0;for(var i=0;i<5;i++)if(levels[i]==s.spell_level)index=i;s.spell_level=levels[(index+5+_delta) mod 5];break;
            case 7:s.gear=(s.gear+4+_delta) mod 4;break;
            case 8:s.enemies=(s.enemies+2+_delta) mod 2;break;
            case 9:s.talents=(s.talents+5+_delta) mod 5;break;
            case 10:if(!scene_test_start(s))s.message="Die Szene konnte nicht gestartet werden.";break;
            case 11:menu_mode="main";menu_index=title_main_index("Testmodus");break;
        }
        return;
    }
    switch(_row) {
        case 1:var defs=boss_test_bosses(),index=0;for(var i=0;i<array_length(defs);i++)if(defs[i].id==s.boss)index=i;s.boss=defs[(index+array_length(defs)+_delta) mod array_length(defs)].id;s.attack=0;break;
        case 2:var minutes=[5,10,15,20,25,30],index=0;for(var i=0;i<6;i++)if(minutes[i]==s.minute)index=i;s.minute=minutes[(index+6+_delta) mod 6];s.attack=0;break;
        case 4:s.random_build=!s.random_build;break;
        case 5:s.difficulty_index=(s.difficulty_index+3+_delta) mod 3;break;
        case 6:var d=boss_test_definition(s.boss),count=is_struct(d) ? min(boss_v2_schedule_count(s.minute*60),array_length(d.abilities)) : 0;s.attack=(s.attack+count+1+_delta) mod (count+1);break;
        case 7:s.seed=clamp(s.seed+_delta,1,999999999);keyboard_string=string(s.seed);break;
        case 8:s.talents=(s.talents+5+_delta) mod 5;break;
        case 9:if(!boss_test_start(s.boss,s.minute,s.class_name,s.seed,s.attack==0 ? -1 : s.attack,s.random_build,[.8,1,1.25][s.difficulty_index],0,s.talents))s.message="Diese Begegnung oder Attacke ist noch nicht verfuegbar.";break;
        case 10:boss_test_start("storm_warden",15,s.class_name,s.seed,-1,s.random_build,[.8,1,1.25][s.difficulty_index],0,s.talents);break;
        case 11:menu_mode="main";menu_index=title_main_index("Testmodus");break;
    }
}
/// Run from minute X (order 28.11.): a NORMAL run that starts at the chosen minute. The world is as far as it would be
/// (boss slots before that minute count as won, the schedule and the world progression continue from there, enemies have
/// the strength of that minute) and the hero is as strong as after that time: level, abilities and passives by the
/// calibrated presets, talent points for the levels and the bosses, equipment that fits the minute. Elemental particles
/// are the test stock of a development session; the real save is not touched.
function boss_test_run() {return variable_global_exists("boss_test") && is_struct(global.boss_test) && global.boss_test.active && variable_struct_exists(global.boss_test,"run") && global.boss_test.run;}
/// Slots of the default schedule that lie before the start minute.
function run_test_fought(_minute) {
    static times=[300,600,900,1200,1500,1800];
    var out={mini:0,main:0};
    for(var i=0;i<6;i++)if(times[i]<_minute*60){if(boss_slot_main(i))out.main++;else out.mini++;}
    return out;
}
/// Text of the next scheduled event after the start minute.
function run_test_next(_level,_minute) {
    static times=[300,600,900,1200,1500,1800];
    var d=level_def(_level),fixed=variable_struct_exists(d,"boss_order") ? d.boss_order : undefined;
    for(var i=0;i<6;i++)if(times[i]>=_minute*60) {
        var who=boss_slot_main(i) ? (is_array(fixed) ? boss_definition(fixed[i div 2]).name : "Hauptboss (zufaellig)") : boss_definition(boss_slot_mini_id(i)).name;
        var extra=(i==BOSS_SLOT_FINAL-1 && variable_struct_exists(d,"progression") && d.progression=="dwp") ? ", danach schliesst sich der Wald" : "";
        return "Minute "+string(times[i] div 60)+" - "+who+extra;
    }
    return "kein weiteres Ereignis";
}
/// Equipment tier that fits a minute (assumption of 28.11., not measured): none, magic, rare, epic.
function run_test_gear(_minute) {return _minute<6 ? 0 : (_minute<14 ? 1 : (_minute<22 ? 2 : 3));}
/// _lead: seconds before the start minute (the direct start of the change of the forest begins at 24:50).
function run_test_start(_s,_lead=0) {
    if(!boss_test_enabled())return false;
    var actor=_s.class_name;if(actor=="random"){var classes=["Sword","Mage","Ranger"];actor=classes[irandom(2)];}actor=probe_test_class(_s.level,actor);
    var existing=variable_global_exists("boss_test") && is_struct(global.boss_test) && global.boss_test.active;
    test_restart_remember("run",_s,actor);global.test_restart_request.lead=_lead;
    global.boss_test_pending={scene:true,run:true,level:_s.level,minute:clamp(_s.run_minute,0,29),class_name:actor,seed:_s.seed,build:_s.build==2 ? 2 : 1,
        spell:-1,spell_level:1,gear:_s.run_gear==0 ? run_test_gear(_s.run_minute) : _s.run_gear-1,enemies:0,talents:_s.run_talents,lead:_lead,
        restore_character:existing ? global.boss_test.restore_character : global.selected_character,restore_level:existing ? global.boss_test.restore_level : global.selected_level};
    global.selected_character=actor;global.selected_level=_s.level;global.menu_transition_lock=true;
    reset_round();room_goto(level_room(_s.level));return true;
}
/// Second half of the set-up (after the build of the scene): schedule, level-ups and talent points of a run.
function run_test_apply(_r) {
    global.boss_test.run=true;global.boss_test.unlock=0;
    var done=0,mains=0,minis=0;
    for(var i=0;i<6;i++) {
        if(global.boss_spawn_times[i]<_r.minute*60 && !dwp_owns_slot(i)){global.boss_spawned[i]=true;done=i+1;if(boss_slot_main(i))mains++;else minis++;}
    }
    global.boss_index=done;
    // enemy strength of the start minute right away (the spawner refreshes it with its next population step)
    global.monster_hp_multiplier=global.base_monster_hp_multiplier*(1+_r.minute*.07);global.monster_damage_multiplier=global.base_monster_damage_multiplier*(1+_r.minute*.06);
    // level-ups continue normally from here
    global.xp=0;global.xp_needed=progression_cost(global.current_level);global.next_levelup_time=global.round_seconds;
    // talent points: one per level step that grants one, plus the bosses that count as won
    var cfg=talent_config(),pts=0;
    for(var lv=2;lv<=global.current_level;lv++)if(lv>=cfg.first_point_level && (lv-cfg.first_point_level) mod cfg.level_interval==0)pts++;
    pts+=mains*cfg.boss_points+minis*cfg.miniboss_points;
    if(pts>0)talent_grant(pts,"",false);
    if(_r.talents==0)talent_bot_invest();else if(_r.talents>=2)talent_test_preset(_r.talents-1); // 1: spend them yourself
    apply_passives(ObjectPlayer);ObjectPlayer.hp=ObjectPlayer.max_hp;ObjectPlayer.hud_hp_trail=ObjectPlayer.hp;
    feedback_toast_add("Run ab Minute "+string(_r.minute)+": Stufe "+string(global.current_level)+", "+string(mains+minis)+" Bosse gelten als besiegt",make_color_rgb(238,207,133));
}
/// Free scene (development): any level, minute, class, build, one extra spell at a chosen level, a full equipment set.
function scene_test_start(_s) {
    if(!boss_test_enabled())return false;
    var actor=_s.class_name;if(actor=="random"){var classes=["Sword","Mage","Ranger"];actor=classes[irandom(2)];}actor=probe_test_class(_s.level,actor);
    var existing=variable_global_exists("boss_test") && is_struct(global.boss_test) && global.boss_test.active;
    var spells=scene_test_spells();test_restart_remember("scene",_s,actor);
    global.boss_test_pending={scene:true,level:_s.level,minute:_s.scene_minute,class_name:actor,seed:_s.seed,build:_s.build,
        spell:_s.spell==0 ? -1 : spells[_s.spell-1],spell_level:_s.spell_level,gear:_s.gear,enemies:_s.enemies,talents:variable_struct_exists(_s,"talents") ? _s.talents : 0,
        restore_character:existing ? global.boss_test.restore_character : global.selected_character,restore_level:existing ? global.boss_test.restore_level : global.selected_level};
    global.selected_character=actor;global.selected_level=_s.level;global.menu_transition_lock=true;
    reset_round();room_goto(level_room(_s.level));return true;
}
function scene_test_pending_start(_r) {
    global.test_room=undefined; // set again at the end for the test room
    global.boss_test={active:true,scene:true,boss:"Szene",minute:_r.minute,class_name:_r.class_name,seed:_r.seed,ability:-1,invulnerable:false,difficulty_multiplier:1,
        restore_character:_r.restore_character,restore_level:_r.restore_level,attack_log:[],debug_hitboxes:false};
    random_set_seed(_r.seed);global.choice_rng=_r.seed;global.round_seconds=_r.minute*60-(variable_struct_exists(_r,"lead") ? _r.lead : 0);global.round_active=true;global.game_over=false;global.game_paused=false;
    if(_r.build==0){global.active_spells=[];global.passive_spells=[];}
    else boss_test_apply_build((variable_struct_exists(_r,"run") && _r.run) ? _r.minute : max(5,_r.minute),_r.build==2,_r.seed);
    if(_r.spell>0) {
        // make room for the chosen spell, then raise it to the chosen level
        var have=false;for(var i=0;i<array_length(global.active_spells);i++)if(global.active_spells[i].id==_r.spell)have=true;
        var cap=spell_slot_limit(true); // the chosen spell (also one outside the pool) takes the last active slot and is cast with its key
        if(!have && array_length(global.active_spells)>=cap)array_delete(global.active_spells,cap-1,1);
        for(var i=0;i<9;i++){var lv=0;for(var j=0;j<array_length(global.active_spells);j++)if(global.active_spells[j].id==_r.spell)lv=global.active_spells[j].level;if(lv>=_r.spell_level)break;boss_test_add_skill(_r.spell);}
    }
    if(_r.gear>0){var slots=equipment_slots();for(var i=0;i<array_length(slots);i++)equipment_equip(equipment_generate(slots[i],_r.gear,equipment_item_level()+_r.gear));}
    if(_r.enemies==1){with(ObjectMonster)instance_destroy();if(instance_exists(ObjectSpawner))ObjectSpawner.population_timer=1000000000;}
    if(!(variable_struct_exists(_r,"run") && _r.run) && variable_struct_exists(_r,"talents") && _r.talents>0)talent_test_preset(_r.talents); // scene: talent preset
    apply_passives(ObjectPlayer);ObjectPlayer.hp=ObjectPlayer.max_hp;ObjectPlayer.hud_hp_trail=ObjectPlayer.hp;
    if(variable_struct_exists(_r,"run") && _r.run)run_test_apply(_r);
    if(variable_struct_exists(_r,"room") && _r.room)troom_setup(_r.minute); // test room (scripts/test_room)
    show_debug_message("SCENE_TEST_START "+json_stringify({level:_r.level,minute:_r.minute,class_name:_r.class_name,spell:_r.spell,spell_level:_r.spell_level,gear:_r.gear,enemies:_r.enemies}));
    return true;
}
function boss_test_menu_geometry() {return {x:24,y:92,w:display_get_gui_width()-48,h:38,gap:6};}
/// Track of the start-minute slider inside row 2 of the run mode.
function boss_test_slider_track() {var ui=boss_test_menu_geometry(),yy=ui.y+2*(ui.h+ui.gap);return {x0:ui.x+ui.w*.3,x1:ui.x+ui.w-40,y:yy+ui.h*.5};}
function boss_test_menu_step() {
    var s=boss_test_settings(),previous=menu_index,ui=boss_test_menu_geometry(),count=array_length(boss_test_menu_labels()),seed_row=boss_test_seed_row();
    if(keyboard_check_pressed(vk_escape) || pad_pressed("back")){fg_sfx("ui_back");menu_mode="main";menu_index=title_main_index("Testmodus");return;}
    if(keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W")) || pad_pressed("up"))menu_index=(menu_index+count-1) mod count;
    if(keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S")) || pad_pressed("down"))menu_index=(menu_index+1) mod count;
    var mx=ui_mx(),my=ui_my(),hover=-1;
    for(var i=0;i<count;i++)if(point_in_rectangle(mx,my,ui.x,ui.y+i*(ui.h+ui.gap),ui.x+ui.w,ui.y+i*(ui.h+ui.gap)+ui.h))hover=i;
    if(hover>=0 && (ui_pointer_moved() || mouse_check_button_pressed(mb_left)))menu_index=hover;fg_audio_hover(previous,menu_index); // a resting pointer does not undo the arrow keys / d-pad
    if(menu_index==seed_row) {
        if(previous!=seed_row)keyboard_string=string(s.seed);
        if(keyboard_check_pressed(ord("R"))){s.seed=irandom_range(1,999999999);keyboard_string=string(s.seed);}
        var digits="";for(var i=1;i<=string_length(keyboard_string);i++){var c=string_char_at(keyboard_string,i);if(ord(c)>=48 && ord(c)<=57)digits+=c;}
        digits=string_copy(digits,1,9);if(digits!="")s.seed=max(1,real(digits));keyboard_string=digits;
    }
    // run mode: the start minute is a slider; the mouse sets it directly (press or drag on its track)
    var slider=s.mode=="run" && hover==2;
    if(slider && mouse_check_button(mb_left)){var tr=boss_test_slider_track();s.run_minute=clamp(round((mx-tr.x0)/max(1,tr.x1-tr.x0)*29),0,29);}
    if(keyboard_check_pressed(vk_left) || pad_pressed("left"))boss_test_menu_change(menu_index,-1);
    if(keyboard_check_pressed(vk_right) || pad_pressed("right")){fg_sfx("ui_click");boss_test_menu_change(menu_index,1);}
    else if(keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space) || pad_pressed("confirm") || (mouse_check_button_pressed(mb_left) && hover>=0 && !slider)){fg_sfx("ui_click");if(menu_index!=seed_row)boss_test_menu_change(menu_index,1);}
}
function boss_test_menu_draw() {
    var s=boss_test_settings(),ui=boss_test_menu_geometry(),labels=boss_test_menu_labels();
    draw_set_alpha(1);draw_set_color(make_color_rgb(10,16,22));draw_rectangle(0,0,display_get_gui_width(),display_get_gui_height(),false);
    draw_set_font(-1);draw_set_halign(fa_center);draw_set_valign(fa_middle);draw_set_color(make_color_rgb(218,186,112));ui_text(display_get_gui_width()*.5,33,"TESTMODUS - ENTWICKLUNG");
    draw_set_color(make_color_rgb(166,192,205));ui_text(display_get_gui_width()*.5,62,"Links / Rechts aendert Werte. Enter oder Klick bestaetigt.",.8);
    for(var i=0;i<array_length(labels);i++) {
        var yy=ui.y+i*(ui.h+ui.gap);spell_ui_panel(ui.x,yy,ui.w,ui.h,i==menu_index);
        draw_set_halign(fa_left);var go=s.mode=="scene" ? i==10 : (i==9 || i==10);
        if(s.mode=="run" && (i==7 || i==8)){draw_set_alpha(.55);draw_set_color(make_color_rgb(10,16,22));draw_rectangle(ui.x+1,yy+1,ui.x+ui.w-1,yy+ui.h-1,false);draw_set_alpha(1);} // information rows
        if(s.mode=="run" && i==2) {
            // slider: track with a tick every five minutes, the knob at the chosen minute, the boss times marked
            var tr=boss_test_slider_track(),kx=lerp(tr.x0,tr.x1,s.run_minute/29);
            draw_set_color(make_color_rgb(52,62,76));draw_rectangle(tr.x0,tr.y-2,tr.x1,tr.y+2,false);
            draw_set_color(make_color_rgb(218,186,112));draw_rectangle(tr.x0,tr.y-2,kx,tr.y+2,false);
            for(var m5=0;m5<=25;m5+=5){var tx=lerp(tr.x0,tr.x1,m5/29),boss_min=m5>0;draw_set_color(boss_min ? make_color_rgb(222,103,72) : make_color_rgb(120,134,150));draw_rectangle(tx,tr.y-7,tx+1,tr.y+7,false);
                draw_set_halign(fa_center);draw_set_valign(fa_top);draw_set_color(make_color_rgb(120,134,150));ui_text(tx,tr.y+6,string(m5),.6);draw_set_valign(fa_middle);draw_set_halign(fa_left);}
            draw_set_color(c_white);draw_rectangle(kx-4,tr.y-10,kx+4,tr.y+10,false);draw_set_color(make_color_rgb(218,186,112));draw_rectangle(kx-4,tr.y-10,kx+4,tr.y+10,true);
        }draw_set_color(go ? make_color_rgb(238,207,133) : (i==0 ? make_color_rgb(167,222,220) : c_white));
        var scale=ui_text_w(labels[i],.9)<=ui.w-24 ? .9 : .7;ui_text(ui.x+12,yy+ui.h*.5,labels[i],scale);
    }
    draw_set_color(make_color_rgb(198,155,170));draw_set_halign(fa_left);ui_text(24,display_get_gui_height()-36,s.message=="" ? (s.mode=="scene" ? "Freie Szene: ohne Bosse; im Spiel F1 Schutz, F2 Heilen, F8 Talente, F9 Gegenstand, F10 Koerperboxen." : (s.mode=="run" ? "Run ab Minute X: normaler Run ab dieser Zeit, Figur so stark wie nach X Minuten. Regler: Maus ziehen oder Links / Rechts." : "Test-Presets ersetzen nur diese Entwicklungsrunde."))+" Escape: zurueck." : s.message,.75);draw_set_color(c_white);
}
