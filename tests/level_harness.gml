/// Native level-expansion checks. Injected only into the isolated test copy by tests/tools/run_level_smoke.py.
function gp_key_down(_key) {return global.lv_hold_key==_key;}
function gp_key_pressed(_key) {return global.lv_press_key==_key;}
function gp_mouse_down(_button) {return false;}
function gp_mouse_pressed(_button) {return variable_global_exists("lv_mouse_press") && global.lv_mouse_press==_button;}
function gp_mouse_x() {return instance_exists(ObjectPlayer) ? ObjectPlayer.x+200 : 0;}
function gp_mouse_y() {return instance_exists(ObjectPlayer) ? ObjectPlayer.y : 0;}
function gp_gui_x(_device) {return variable_global_exists("lv_gx") ? global.lv_gx : -100;}
function gp_gui_y(_device) {return variable_global_exists("lv_gy") ? global.lv_gy : -100;}
function lv_check(_ok,_msg) {
    global.lv_checks++;
    if(!_ok){global.lv_failed=true;array_push(global.lv_failures,"L"+string(global.lv_level)+" "+_msg);show_debug_message("LEVEL FAIL L"+string(global.lv_level)+" "+_msg);}
    else show_debug_message("LEVEL PASS L"+string(global.lv_level)+" "+_msg);
}
function lv_metric(_key,_value) {variable_struct_set(global.lv_metrics,"L"+string(global.lv_level)+"_"+_key,_value);}
function lv_capture(_name) {global.lv_capture_name=_name;}
function lv_render_capture() {
    if(!variable_global_exists("lv_capture_name") || global.lv_capture_name=="")return;
    if(surface_exists(application_surface))surface_save(application_surface,"lvcapture-"+global.lv_capture_name+".png");
    show_debug_message("LEVEL_CAPTURE "+global.lv_capture_name);global.lv_capture_name="";
}
function lv_init() {
    if(variable_global_exists("lv_ready"))return;
    global.lv_ready=true;global.lv_checks=0;global.lv_failed=false;global.lv_failures=[];global.lv_metrics={};
    global.lv_level=0;global.lv_classes=["Sword","Ranger","Mage"];global.lv_stage=0;global.lv_frame=0;
    global.lv_hold_key=-1;global.lv_press_key=-1;global.lv_capture_name="";global.lv_done=false;global.lv_restart_count=0;
    global.lv_dt_sum=0;global.lv_dt_n=0;global.lv_dt_max=0;
}
/// Main menu: drive the real menu functions (Neues Spiel -> Klasse -> Level).
function lv_menu_tick() {
    lv_init();
    global.lv_press_key=-1;global.lv_hold_key=-1;global.lv_mouse_press=-1;
    if(global.lv_done) {
        show_debug_message("LEVEL_RESULT "+json_stringify({passed:!global.lv_failed,checks:global.lv_checks,failures:global.lv_failures,metrics:global.lv_metrics}));
        game_end();return;
    }
    if(global.lv_stage==99) {
        // Returned to title: nothing from the previous world may survive the room change.
        lv_check(instance_number(ObjectMonster)==0,"title screen holds no enemies");
        global.lv_level++;global.lv_stage=0;
        if(global.lv_level>=1){global.lv_done=true;return;} // the suite plays the forest once; the further campaign levels are the same world with factors
    }
    // Title screens (30.11.2026): each one is shown for a few frames and captured; the talent screen also takes a click.
    var screens=["splash","slots","main","credits","characters","talents","levels"];
    if(!variable_global_exists("lv_menu_k"))global.lv_menu_k=0;
    if(global.lv_stage==10) {
        global.lv_menu_wait--;
        if(screens[global.lv_menu_k]=="talents") {
            if(global.lv_menu_wait==5){var tp=talent_node_pos(talent_menu_layout(),talent_find("g_focus"));global.lv_gx=tp.x;global.lv_gy=tp.y;global.lv_talent_rank=talent_rank("g_focus");talent_grant(1);}
            if(global.lv_menu_wait==4)global.lv_mouse_press=mb_left;
            if(global.lv_menu_wait==2){lv_check(talent_rank("g_focus")==global.lv_talent_rank+1,"title talent screen: a click on an orb learns the talent");global.lv_gx=-100;global.lv_gy=-100;}
        }
        if(global.lv_menu_wait>0)return;
        global.lv_stage=0;
        if(global.lv_menu_k<array_length(screens)-1){global.lv_menu_k++;}else {global.lv_menu_k=0;global.lv_menu_done=true;}
    }
    if(global.lv_stage!=0)return;
    if(!variable_global_exists("lv_menu_done") || !global.lv_menu_done) {
        var scr=screens[global.lv_menu_k];
        if(scr=="talents"){global.selected_character="Sword";title_talents_open();lv_check(menu_mode=="talents","the title opens the talent screen");}
        else {menu_mode=scr;menu_index=scr=="levels" ? global.lv_level : 0;if(scr=="splash")title_state().splash=.9;} // the splash fades in: capture it fully shown
        if(scr=="main"){run_resume_delete();lv_check(menu_labels("main")[0]=="Neues Spiel" && title_main_index("Talente")==1 && title_main_index("Musik und Lizenzen")==3 && title_main_index("Beenden")>title_main_index("Spielstand wechseln"),"main list without a saved run: new game, talents, settings, music and licences, save games, quit");}
        if(scr=="credits")lv_check(array_length(music_credits())==8 && string_pos("Creative Commons",music_credit_line())>0,"the title names every piece of music and its licence (K74)");
        if(scr=="slots") {
            lv_check(SAVE_SLOTS==3 && !savegame_peek(2).exists,"three save games, an unused one is empty");
            // the files of a save game: written, read back, deleted (in the save folder of this test copy)
            global.save_persist_override=true;global.talent_persist_override=true;
            savegame_delete(2);var s2=savegame_select(2);s2.xp=4321;s2.runs=3;s2.cleared=2;s2.dirty=true;savegame_write();
            global.save=undefined;var s3=savegame_select(2),pk=savegame_peek(2);
            lv_check(s3.slot==2 && s3.xp==4321 && s3.runs==3 && s3.cleared==2 && pk.exists && pk.level==savegame_level_of(4321) && pk.cleared==2 && !savegame_peek(3).exists,"a save game is written and read back from its file; another slot stays empty");
            global.selected_character="Sword";talent_reset_run();talent_grant(1,"",true);var inv=talent_invest("g_focus");
            talent_reset_run();
            lv_check(inv && talent_rank("g_focus")==1 && global.talent_points==savegame_points_total()-1,"talents of the save game are saved at once and loaded again; points follow the account level");
            talent_respec();savegame_delete(2);
            lv_check(!savegame_peek(2).exists && !file_exists(savegame_talent_file()),"deleting a save game removes its files");
            global.save_persist_override=false;global.talent_persist_override=false;global.save=undefined;talent_reset_run();
        }
        global.lv_menu_shot=scr=="levels" ? "menu-levels-"+string(global.lv_level) : "menu-"+scr;global.lv_menu_wait=scr=="talents" ? 7 : (scr=="splash" ? 40 : 4);global.lv_stage=10;return;
    }
    global.lv_menu_done=false;
    // campaign (30.11.2026): nine levels in three acts with rising factors and two or three elements each
    var lv4=level_def(4),lv0=level_def(0),two=true;for(var ci=0;ci<level_count();ci++)if(array_length(level_def(ci).elements)>3)two=false;
    lv_check(level_count()==9 && array_length(menu_labels("levels"))==9 && lv4.act==2 && lv4.stage==2 && lv4.hp_mult>lv0.hp_mult && lv4.damage_mult>lv0.damage_mult && lv4.xp_mult>lv0.xp_mult && lv0.hp_mult==1 && two,"nine campaign levels in three acts with rising factors, at most three elements each");
    // since 17.12.2026 (user): the main elements of a level and those its bosses scatter (element_boss_elements) react
    // with each other; the foreign ones that fall now and then (K57, all seven in every level) are not part of the rule
    var keep_sel=global.selected_level,rx_bad="";
    for(var ci=0;ci<level_count();ci++){
        global.selected_level=ci;
        var lw=element_level_weights(),offer=[],ids=array_concat(level_def(ci).boss_order,["mini_sentinel","mini_warden","mini_thornkeeper"]);
        for(var k=0;k<array_length(lw);k++)array_push(offer,element_index(lw[k][0]));
        for(var k=0;k<array_length(ids);k++)offer=array_concat(offer,element_boss_elements(ids[k]));
        if(array_length(lw)<2 && rx_bad=="")rx_bad=level_def(ci).name+": fewer than two elements";
        for(var a=0;a<array_length(offer);a++)for(var b=0;b<array_length(offer);b++)
            if(rx_bad=="" && offer[a]!=offer[b] && !is_struct(rx_pair(offer[a],offer[b])))rx_bad=level_def(ci).name+": "+element_definitions()[offer[a]].name+" + "+element_definitions()[offer[b]].name;
    }
    global.selected_level=keep_sel;
    lv_check(rx_bad=="","the main elements of every level and those of its bosses have a reaction between each two"+(rx_bad=="" ? "" : ": "+rx_bad));
    // since 17.12.2026 (user: "verteile die bosse so, das ueberall jeder boss nur einmal vorkommt"): three different main
    // bosses per level, each known to the catalog, and every main boss the end boss of exactly one level
    var ends=[],boss_bad="";
    for(var ci=0;ci<level_count();ci++){
        var o=level_def(ci).boss_order;
        if(array_length(o)!=3 || o[0]==o[1] || o[0]==o[2] || o[1]==o[2])boss_bad=level_def(ci).name+": a boss twice";
        for(var k=0;k<array_length(o);k++)if(!is_struct(boss_v2_definition(o[k])))boss_bad=level_def(ci).name+": "+string(o[k])+" unknown";
        if(array_contains(ends,o[2]))boss_bad=level_def(ci).name+": end boss "+o[2]+" again";
        array_push(ends,o[2]);
    }
    lv_check(boss_bad=="" && array_length(ends)==level_count(),"no level has a boss twice, every end boss is different ("+string(array_length(ends))+" levels)"+(boss_bad=="" ? "" : ": "+boss_bad));
    lv_check(campaign_unlocked(0) && campaign_unlocked(8),"test copies may enter every level");
    var sc=savegame_state(),keep_c=sc.cleared;sc.cleared=0;global.selected_level=0;
    lv_check(campaign_level_cleared() && sc.cleared==1 && !campaign_level_cleared(),"the end boss of a level opens the next one, once");
    sc.cleared=keep_c;
    menu_mode="main";menu_activate(0);
    lv_check(menu_mode=="characters","new game opens character select");
    menu_activate(global.lv_level mod 3);
    lv_check(menu_mode=="levels","character choice opens level select");
    var labels=menu_labels("levels");
    lv_check(labels[global.lv_level]==level_def(global.lv_level).name,"level label "+labels[global.lv_level]);
    global.lv_stage=1;global.lv_frame=0;
    menu_activate(global.lv_level);
}
/// Coin culling (combat_feedback particle_cull_step): far coins sleep, near coins stay, activation restores every coin with
/// its value and position. Deactivation takes effect at the end of an event, so the check spans three frames (42-44).
function lv_coin_cull_check(_f) {
    var pl=ObjectPlayer;
    if(_f==42) {
        global.lv_cc_n=instance_number(ObjectElementParticle);
        global.lv_cc_far=instance_create_layer(pl.x<room_width*.5 ? pl.x+1600 : pl.x-1600,pl.y,"Instances",ObjectElementParticle);global.lv_cc_far.xp_value=7;
        global.lv_cc_near=instance_create_layer(pl.x+150,pl.y,"Instances",ObjectElementParticle);
        global.lv_cc_x=global.lv_cc_far.x;global.particle_cull_tick=9; // the controller's own call this frame runs the cull
    }
    if(_f==43) {
        lv_check(instance_number(ObjectElementParticle)==global.lv_cc_n+1 && instance_exists(global.lv_cc_near) && !instance_exists(global.lv_cc_far),"coin culling: the far coin sleeps, the near coin stays active ("+string(instance_number(ObjectElementParticle)-global.lv_cc_n)+" of 2 active)");
        global.particle_cull_tick=0;instance_activate_object(ObjectElementParticle); // what magnet_collect and reset_round do first
    }
    if(_f==44) {
        var ok=instance_number(ObjectElementParticle)==global.lv_cc_n+2 && instance_exists(global.lv_cc_far) && global.lv_cc_far.xp_value==7 && global.lv_cc_far.x==global.lv_cc_x;
        lv_check(ok,"coin culling: activation restores every coin with value and position");
        with(global.lv_cc_far)instance_destroy();with(global.lv_cc_near)instance_destroy();
    }
}
function lv_kill(_e) {if(instance_exists(_e)){_e.hp=0;}}
function lv_resolve_choice() {
    if(!(global.levelup_active || global.chest_collected))return false;
    if(array_length(global.spell_options)>0 && is_struct(global.spell_options[0]) && variable_struct_exists(global.spell_options[0],"id"))learn_spell(global.spell_options[0].id);
    global.choice_open=false;global.choice_mouse_armed=false;global.chest_collected=false;global.levelup_active=false;global.game_paused=false;
    instance_activate_all();global.pause_initialized=false;global.next_levelup_time=global.round_seconds+progression_config().min_gap;
    if(instance_exists(ObjectPlayer)){ObjectPlayer.menu_input_guard=1;apply_passives(ObjectPlayer);}
    return true;
}
function lv_place(_x,_y) {
    var pl=ObjectPlayer;pl.x=_x;pl.y=_y;pl.pickup_prev_x=_x;pl.pickup_prev_y=_y;pl.motion_state=player_motion_state.grounded;pl.dodge_timer=0;pl.jump_height=0;
    camera_set_view_pos(pl.camera,clamp(_x-VIEW_W/2,0,room_width-VIEW_W),clamp(_y-VIEW_H/2,0,room_height-VIEW_H));
}
function lv_clear_enemies() {with(ObjectMonster)instance_destroy();with(ObjectBossMonster)instance_destroy();with(ObjectElementParticle)instance_destroy();with(ObjectChest)instance_destroy();with(ObjectMagnetOrb)instance_destroy();global.active_boss=noone;global.boss_exists=false;}
/// Controller tick: a frame-driven script per level. Real Step/Draw code runs after this prefix every frame.
function lv_controller_tick() {
    lv_init();
    global.lv_press_key=-1;global.lv_hold_key=-1;
    if(global.lv_stage==0 || global.lv_stage==99)return;
    var f=global.lv_frame;global.lv_frame++;
    var pl=instance_exists(ObjectPlayer) ? ObjectPlayer : noone,lv=level_def();
    var dt=max(0,delta_time/1000000);
    if(global.lv_stage!=6 && (global.levelup_active || global.chest_collected))lv_resolve_choice();
    if(global.lv_stage==1) {
        if(f==0) {
            lv_check(room==level_room(global.lv_level),"selected level opens its own room ("+room_get_name(room)+")");
            lv_check(instance_exists(pl) && instance_number(ObjectPlayer)==1,"exactly one player");
            lv_check(global.round_seconds<1 && global.current_level==1 && global.xp==0,"fresh run state (time, level, coins)");
            lv_check(audio_exists(level_music_asset()) && level_music_asset()==asset_get_index("mus_fg_"+lv.w3_key),"level music is the piece of its world (K74: mus_fg_"+lv.w3_key+")");
            ObjectSpawner.population_timer=999;
        }
        if(f==40)lv_capture("start-"+lv.id);
        lv_coin_cull_check(f);
        if(f==45)lv_check(surface_exists(application_surface) && surface_get_width(application_surface)==APP_W && surface_get_height(application_surface)==APP_H,"world drawn on the "+string(APP_W)+"x"+string(APP_H)+" surface (application surface "+string(surface_get_width(application_surface))+"x"+string(surface_get_height(application_surface))+")");
        if(f==74) {lv_place(2112,1952);global.lv_stage=2;global.lv_frame=0;}
        return;
    }
    if(global.lv_stage==2) { // movement + collision
        if(f==0){global.lv_x0=pl.x;}
        if(f<30)global.lv_hold_key=ord("D");
        if(f==31)lv_check(pl.x>global.lv_x0+40 || scenery_point_blocked(pl.x+14,pl.y-6,10),"WASD moves the player ("+string(pl.x-global.lv_x0)+" px)");
        if(f==82){global.lv_stage=3;global.lv_frame=0;lv_place(2112,1952);}
        return;
    }
    if(global.lv_stage==3) { // natural spawns
        if(f==0){lv_clear_enemies();ObjectSpawner.population_timer=0;}
        if(f==120) {
            var n=instance_number(ObjectMonster);lv_check(n>=8,"population spawns enemies ("+string(n)+")");
            var ok=true;
            with(ObjectMonster)if(!master_skeleton)ok=false;
            lv_check(ok,"every spawned enemy belongs to this level's pool");
            global.lv_stage=6;global.lv_frame=0;
        }
        return;
    }
    if(global.lv_stage==6) { // XP, level-up, pause
        if(f==0){lv_clear_enemies();lv_place(2112,1952);pl.hp=pl.max_hp;global.lv_skills0=lv_skill_points();global.lv_lv0=global.current_level;global.next_levelup_time=0;global.xp=global.xp_needed-1;instance_create_layer(pl.x,pl.y,"Instances",ObjectElementParticle);global.lv_coins0=global.xp;}
        if(f==25)lv_check(global.levelup_active && global.current_level>global.lv_lv0,"collected XP opens a level-up choice");
        if(f==26)lv_check(lv_resolve_choice() && lv_skill_points()==global.lv_skills0+1 && !global.game_paused,"level-up choice adds exactly one skill level and resumes");
        if(f==30)global.lv_press_key=vk_escape;
        if(f==32)lv_check(global.game_paused && global.normal_pause_active,"escape pauses the round");
        if(f==34)global.lv_press_key=vk_escape;
        if(f==36){lv_check(!global.game_paused,"escape resumes the round");global.lv_stage=12;global.lv_frame=0;}
        return;
    }
    if(global.lv_stage==12) { // K74: the run is saved, the title offers it, resuming puts it back
        if(f==0) {
            lv_clear_enemies();global.round_seconds=95.5;global.run_kills=37;pl.hp=round(pl.max_hp*.5);
            var p=run_progress(),ok=run_resume_write();
            lv_check(ok && run_resume_exists() && menu_labels("main")[0]=="Spiel fortsetzen" && title_main_index("Neues Spiel")==1,"a running run is saved; the title offers \"Spiel fortsetzen\" above \"Neues Spiel\"");
            var S=run_resume_read();
            lv_check(is_struct(S) && S.cls==global.selected_character && S.lvl==global.selected_level && S.seconds==95.5 && S.level==global.current_level && array_length(S.active)==array_length(global.active_spells) && S.seed==p.seed,"the saved run holds class, level, time, player level, abilities and the seed of the map");
            global.lv_resume={level:global.current_level,points:lv_skill_points(),seed:p.seed,pois:array_length(p.pois),xp:global.xp,lives:global.run_lives};
            // what the room start of a resumed run does (run_resume_start, ObjectController Create): a new round, then the saved run
            run_resume_forget();reset_round();
            lv_check(!run_resume_exists(),"a new start drops the saved run");
            global.rr_snap=S;run_resume_early();
        }
        if(f==2) {
            var R=global.lv_resume,p=run_progress();
            lv_check(global.current_level==R.level && lv_skill_points()==R.points && global.xp==R.xp && abs(global.round_seconds-95.5)<1 && global.run_kills==37 && global.run_lives==R.lives,"resuming puts back the player level, every ability rank, experience, time, kills and lives ("+string(global.current_level)+", "+string(lv_skill_points())+"/"+string(R.points)+")");
            lv_check(p.seed==R.seed && array_length(p.pois)==R.pois && abs(pl.hp/pl.max_hp-.5)<.02,"resuming keeps the map, its places and the share of life");
            run_resume_delete();global.lv_stage=7;global.lv_frame=0;
        }
        return;
    }
    if(global.lv_stage==7) { // schedule of every level since 28.11.: minibosses of minute 5/15/25, main bosses of minute 10/20/30 with abilities 3/6/9 by encounter
        // The forest's final boss belongs to the world progression (tests/world_harness.gml); here only the timed schedule is checked.
        if(f==0){lv_clear_enemies();global.dwp_disabled=true;global.round_seconds=global.boss_spawn_times[0];ObjectSpawner.population_timer=0;
            var bt=global.boss_spawn_times;
            lv_check(bt[0]==300 && bt[2]==900 && bt[4]==1500,"miniboss times of the level ("+string(bt[0])+"/"+string(bt[2])+"/"+string(bt[4])+")");
            lv_check(bt[1]==600 && bt[3]==1200 && bt[5]==1800,"main boss times of the level ("+string(bt[1])+"/"+string(bt[3])+"/"+string(bt[5])+")");}
        if(f==8){var b=global.active_boss;lv_check(instance_exists(b) && b.boss_id=="mini_sentinel" && !b.boss_data.main,"minute 5: the first miniboss spawns ("+(instance_exists(b) ? b.boss_id : "none")+")");
            if(instance_exists(b)){lv_check(b.mini_sprite>=0 && sprite_exists(b.mini_sprite) && b.visual_height==116,"miniboss has its own baked model");b.hp=0;}}
        if(f==12){lv_check(!instance_exists(ObjectBossMonster),"defeated miniboss is removed");global.round_seconds=global.boss_spawn_times[1];}
        if(f==20) {
            var b=global.active_boss;lv_check(instance_exists(b) && b.boss_data.main,"minute 10: the first main boss spawns ("+(instance_exists(b) ? b.boss_id : "none")+")");
            if(instance_exists(b)){lv_check(b.v2_unlocked==3,"first main boss: abilities 1-3 ("+string(b.v2_unlocked)+")");lv_metric("boss5",b.boss_id);
                if(global.lv_level==0)lv_check(b.boss_id=="behemoth","forest, minute 10: fixed main boss Sumpfbehemoth ("+b.boss_id+")");}
            lv_capture("boss5-"+lv.id);
        }
        if(f==24 && instance_exists(global.active_boss))global.active_boss.hp=0;
        if(f==130){lv_check(!instance_exists(global.active_boss),"defeated boss is removed");lv_clear_enemies();with(ObjectSkeletonRemains)instance_destroy();global.round_seconds=global.boss_spawn_times[2];}
        if(f==138){var b=global.active_boss;lv_check(instance_exists(b) && b.boss_id=="mini_warden","minute 15: the second miniboss spawns ("+(instance_exists(b) ? b.boss_id : "none")+")");if(instance_exists(b))b.hp=0;}
        if(f==142)global.round_seconds=global.boss_spawn_times[3];
        if(f==150){var b=global.active_boss;lv_check(instance_exists(b) && b.boss_data.main && b.v2_unlocked==6,"minute 20: second main boss with abilities 1-6");if(instance_exists(b)){lv_metric("boss10",b.boss_id);if(global.lv_level==0)lv_check(b.boss_id=="twins","forest, minute 20: fixed main boss Zwillingshexen ("+b.boss_id+")");b.hp=0;}}
        if(f==260){lv_clear_enemies();global.round_seconds=global.boss_spawn_times[4];}
        if(f==268){var b=global.active_boss;lv_check(instance_exists(b) && b.boss_id=="mini_thornkeeper" && b.boss_data.tier==2,"minute 25: the third miniboss spawns ("+(instance_exists(b) ? b.boss_id : "none")+")");if(instance_exists(b))b.hp=0;}
        if(f==272)global.round_seconds=global.boss_spawn_times[5];
        if(f==280){var b=global.active_boss;lv_check(instance_exists(b) && b.boss_data.main && b.v2_unlocked==9,"minute 30: third main boss unlocks abilities 1-9");if(instance_exists(b)){lv_metric("boss15",b.boss_id);if(global.lv_level==0)lv_check(b.boss_id=="storm_warden","forest, minute 30: the dragon is the final boss ("+b.boss_id+")");}}
        if(f>=280 && f<520)pl.hp=pl.max_hp;
        if(f==300)lv_capture("boss15-"+lv.id);
        if(f==320){if(instance_exists(global.active_boss))global.active_boss.hp=0;}
        // The crowd is measured with a figure that cannot be hit: an elite or a lingering boss area that kills the idle
        // test figure ends the run, the game pauses and the population stops growing (seen once on 28.11.: 24 instead of 80).
        if(f==430){lv_clear_enemies();global.round_seconds=600;ObjectSpawner.population_timer=0;global.lv_dt_sum=0;global.lv_dt_n=0;global.lv_dt_max=0;for(var i=0;i<8;i++)global.boss_spawned[i]=true;dev_cheats().god=true;}
        if(f>430 && f<760){global.lv_dt_sum+=dt;global.lv_dt_n++;global.lv_dt_max=max(global.lv_dt_max,dt);pl.hp=pl.max_hp;}
        if(f==760)dev_cheats().god=false;
        if(f==700)lv_capture("crowd10-"+lv.id);
        if(f==760) {
            var n=instance_number(ObjectMonster);lv_metric("crowd_minute10",n);lv_metric("frame_ms_avg",global.lv_dt_sum/max(1,global.lv_dt_n)*1000);lv_metric("frame_ms_max",global.lv_dt_max*1000);
            lv_check(n>=40,"minute-10 population builds a large crowd ("+string(n)+")");
            global.lv_stage=8;global.lv_frame=0;
        }
        return;
    }
    if(global.lv_stage==8) { // death -> restart -> clean state
        if(f==0){global.run_lives=1;player_receive_damage(pl,99999,"all");} // three lives since 01.12.2026: the death of the last one ends the run
        if(f==3)lv_check(global.game_over,"lethal damage ends the run");
        if(f==5)round_menu_activate(0);
        if(f==8) {
            lv_check(!global.game_over && global.round_seconds<1 && global.xp==0 && global.current_level==1 && instance_number(ObjectBossMonster)==0 && array_length(global.active_spells)+array_length(global.passive_spells)==0,"restart begins a clean run");
        }
        if(f==12){global.lv_stage=99;round_end_to_title();}
        return;
    }
}
function lv_show_error(_msg,_abort=false) {show_debug_message("LEVEL_EXCEPTION show_error "+string(_msg));throw string(_msg);}
function lv_skill_points() {
    var n=0;
    for(var i=0;i<array_length(global.active_spells);i++)n+=global.active_spells[i].level;
    for(var i=0;i<array_length(global.passive_spells);i++)n+=global.passive_spells[i].level;
    return n;
}
function lv_menu_capture_begin() {
    if(!variable_global_exists("lv_menu_shot") || global.lv_menu_shot=="")return;
    global.lv_menu_surface=surface_create(display_get_gui_width(),display_get_gui_height());
    surface_set_target(global.lv_menu_surface);draw_clear_alpha(c_black,1);
}
function lv_menu_capture_end() {
    if(!variable_global_exists("lv_menu_shot") || global.lv_menu_shot=="" || !surface_exists(global.lv_menu_surface))return;
    surface_reset_target();surface_save(global.lv_menu_surface,"lvcapture-"+global.lv_menu_shot+".png");
    draw_surface(global.lv_menu_surface,0,0);surface_free(global.lv_menu_surface);
    show_debug_message("LEVEL_CAPTURE "+global.lv_menu_shot);global.lv_menu_shot="";
}
