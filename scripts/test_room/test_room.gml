/// Test room (user 02.12.2026: "ich will einen Testraum, in dem ich alles testen kann. Eine Puppe, so wie die
/// Trainingspuppe in WoW, dann will ich unendlich skillen koennen, Level hoch und runter, Monster spawnen lassen usw.").
/// A free scene in the forest (test menu, mode "Testraum", development builds) where time stands still: no horde, no
/// boss schedule, no closing forest. Key P opens the test room menu (the game pauses meanwhile):
///   - training dummy: never dies, stands still, measures the damage it takes (per second over 5 s, total, the
///     largest hit) and shows it above itself;
///   - every ability of the pool at any rank 0-9, run level up and down, talent points without limit (the talent
///     tab is editable here), equipment of every rarity, protection and one-hit test helpers;
///   - spawning: skeleton warrior, scout, guard, forest fairy, snake, wisp (also elite), the minibosses and the main
///     bosses (all nine abilities); the game minute sets the strength of what is spawned.
/// Hooks: boss_test_menu_* (mode "room"), scene_test_pending_start (set-up), test_restart, boss_test_end (reset),
/// ObjectController Step (input, frozen world, dummy) and Draw GUI (menu, damage box), ObjectMonster Draw (the dummy's
/// look), dwp_level_enabled (no temple, no closing forest).
function troom_active() {return variable_global_exists("test_room") && is_struct(global.test_room) && global.test_room.active && variable_global_exists("boss_test") && is_struct(global.boss_test) && global.boss_test.active;}
function troom() {return global.test_room;}
/// From the test menu: a free scene in the forest at the chosen minute, empty build, no enemies, then the set-up.
function troom_start(_s) {
    if(!boss_test_enabled())return false;
    var actor=_s.class_name;if(actor=="random"){var classes=["Sword","Mage","Ranger","Samurai"];actor=classes[irandom(3)];}actor=probe_test_class(_s.level,actor);
    var existing=variable_global_exists("boss_test") && is_struct(global.boss_test) && global.boss_test.active;
    var again=json_parse(json_stringify(_s));again.class_name=actor;global.test_restart_request={kind:"room",s:again};
    global.boss_test_pending={scene:true,room:true,level:_s.level,minute:_s.room_minute,class_name:actor,seed:_s.seed,build:0,spell:-1,spell_level:1,gear:0,enemies:1,talents:0,
        restore_character:existing ? global.boss_test.restore_character : global.selected_character,restore_level:existing ? global.boss_test.restore_level : global.selected_level};
    global.selected_character=actor;global.selected_level=_s.level;global.menu_transition_lock=true;
    reset_round();room_goto(level_room(_s.level));return true;
}
/// Second half of the set-up (end of scene_test_pending_start).
function troom_setup(_minute) {
    global.test_room={active:true,minute:_minute,panel:false,dummy:noone,count:1,meter:{total:0,first:-1,maxhit:0,hist:[],last_hp:0,clock:0},note:"",note_t:0,scroll:0};
    global.boss_test.unlock=9; // main bosses with all nine abilities
    troom_minute(_minute);troom_dummy_spawn();
    feedback_toast_add("Testraum: P oeffnet das Testmenue",make_color_rgb(238,207,133));
}
function troom_note(_t) {var T=troom();T.note=_t;T.note_t=2.5;}

// ---------------------------------------------------------------- the frozen world
/// Per frame (ObjectController Step, before the pause logic). True while the menu owns the frame.
function troom_step() {
    if(!troom_active())return false;
    var T=troom(),dt=clamp(delta_time/1000000,0,.1);
    T.note_t=max(0,T.note_t-dt);
    global.round_seconds=T.minute*60;for(var i=0;i<array_length(global.boss_spawned);i++)global.boss_spawned[i]=true;
    if(instance_exists(ObjectSpawner))ObjectSpawner.population_timer=1000000000;
    var key=keyboard_check_pressed(ord("P")) || pad_pressed("map"); // pad: the view button (the map is not needed here)
    if(T.panel) {
        if(key || keyboard_check_pressed(vk_escape) || pad_pressed("back")){troom_panel(false);return true;}
        troom_menu_step();return true;
    }
    if(key && !global.game_paused && !global.game_over){troom_panel(true);return true;}
    return false;
}
function troom_panel(_open) {
    var T=troom();T.panel=_open;global.game_paused=_open;global.normal_pause_active=false;global.talent_mouse_armed=false;
    fg_sfx(_open ? "ui_click" : "ui_back");
}
function troom_minute(_m) {
    var T=troom();T.minute=clamp(_m,0,30);global.round_seconds=T.minute*60;
    global.monster_hp_multiplier=global.base_monster_hp_multiplier*(1+T.minute*.07);global.monster_damage_multiplier=global.base_monster_damage_multiplier*(1+T.minute*.06);
}

// ---------------------------------------------------------------- training dummy
function troom_dummy_spawn() {
    var T=troom();if(instance_exists(T.dummy) || !instance_exists(ObjectPlayer))return;
    var pl=ObjectPlayer,e=population_spawn_enemy_base(pl.x+170,pl.y,"test");
    e.troom_dummy=true;e.max_hp=1000000000;e.hp=e.max_hp;e.damage=0;e.base_move_speed=0;e.monster_scale=1;e.anchor_x=e.x;e.anchor_y=e.y;e.dummy_hit=0;
    T.dummy=e;T.meter.last_hp=e.hp;troom_meter_reset();
}
function troom_dummy_remove() {var T=troom();if(instance_exists(T.dummy))with(T.dummy)instance_destroy();T.dummy=noone;}
function troom_meter_reset() {var M=troom().meter;M.total=0;M.first=-1;M.maxhit=0;M.hist=[];if(instance_exists(troom().dummy))M.last_hp=troom().dummy.hp;}
/// Pins the dummy to its place, keeps its life far from zero and counts what it takes (ObjectMonster Step, before death).
function troom_dummy_step(_dt) {
    var T=troom(),M=T.meter,e=T.dummy;M.clock+=_dt;
    if(!instance_exists(e))return;
    e.x=e.anchor_x;e.y=e.anchor_y;e.damage=0;
    var dmg=max(0,M.last_hp-e.hp);
    if(dmg>0){if(M.first<0)M.first=M.clock;M.total+=dmg;M.maxhit=max(M.maxhit,dmg);array_push(M.hist,[M.clock,dmg]);e.dummy_hit=.25;}
    while(array_length(M.hist)>0 && M.hist[0][0]<M.clock-5)array_delete(M.hist,0,1);
    if(e.hp<e.max_hp*.5)e.hp=e.max_hp;M.last_hp=e.hp;e.dummy_hit=max(0,e.dummy_hit-_dt);
}
/// Damage per second over the last five seconds (or since the first hit, if that is shorter).
function troom_dps() {
    var M=troom().meter;if(M.first<0)return 0;
    var s=0;for(var i=0;i<array_length(M.hist);i++)s+=M.hist[i][1];
    return s/max(.5,min(5,M.clock-M.first));
}
/// The dummy's look: a straw puppet on a post with a target on its chest, it sways when hit (ObjectMonster Draw).
function troom_dummy_draw(_e) {
    var x0=round(_e.x),y0=round(_e.y),w=round(sin(current_time/40)*2*(_e.dummy_hit/.25));
    master_shadow_draw(x0,y0,16,6,.4);
    // post, arms, straw, straw edge, head, target, legs; a spell state or the freeze colours the whole puppet like every
    // enemy (user 05.12.2026), the finishing hit that uses it up flashes it (rx_status_color, the CPU form of the ramp)
    var C=[make_color_rgb(92,62,36),make_color_rgb(120,82,46),make_color_rgb(196,164,92),make_color_rgb(150,118,60),make_color_rgb(206,176,104),make_color_rgb(190,40,36),make_color_rgb(120,90,50)];
    var now=global.round_seconds,sd=rx_status_el(_e),pop=_e.rx_pop>now ? (_e.rx_pop-now)/.22 : 0;if(pop>0 && sd<0)sd=_e.rx_pop_el;
    var lift=sd>=0 ? (pop>0 ? pop : rx_status_pulse(sd)) : -1;
    if(lift>=0)for(var i=0;i<array_length(C);i++){C[i]=rx_status_color(C[i],sd);if(lift>0)C[i]=merge_color(C[i],c_white,lift*.35);}
    draw_set_color(C[0]);draw_rectangle(x0-2,y0-44,x0+2,y0,false);                                         // post
    draw_set_color(C[1]);draw_rectangle(x0-18+w,y0-40,x0+18+w,y0-36,false);                                // arms
    draw_set_color(C[2]);draw_ellipse(x0-11+w,y0-46,x0+11+w,y0-18,false);                                  // straw body
    draw_set_color(C[3]);draw_ellipse(x0-11+w,y0-46,x0+11+w,y0-18,true);
    draw_set_color(C[4]);draw_circle(x0+w,y0-54,7,false);                                                     // head
    draw_set_color(C[3]);draw_circle(x0+w,y0-54,7,true);
    draw_set_color(C[5]);draw_circle(x0+w,y0-32,6,true);draw_circle(x0+w,y0-32,3,false);                    // target
    draw_set_color(C[6]);draw_line(x0-5+w,y0-26,x0-9+w,y0-20);draw_line(x0+5+w,y0-26,x0+9+w,y0-20);
    var M=troom().meter;draw_set_font(-1);draw_set_halign(fa_center);draw_set_valign(fa_bottom);
    draw_set_color(c_black);ui_text(x0+1,y0-63,"DPS "+string(round(troom_dps())),.5);
    draw_set_color(make_color_rgb(255,226,150));ui_text(x0,y0-64,"DPS "+string(round(troom_dps())),.5);
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(c_white);
}

// ---------------------------------------------------------------- abilities, level, gear
function troom_spell_ids(_active) {
    var out=[],cat=spell_catalog();
    for(var i=0;i<array_length(cat);i++){var d=cat[i];if(d.implemented && spell_in_pool(d) && (d.type==1)==_active)array_push(out,d.id);}
    return out;
}
function troom_spell_level(_sid) {
    var lists=[global.active_spells,global.passive_spells];
    for(var l=0;l<2;l++)for(var i=0;i<array_length(lists[l]);i++)if(lists[l][i].id==_sid)return lists[l][i].level;
    return 0;
}
/// Sets an ability to rank _lv (0 removes it). A new ability needs a free slot (three active, three passive).
function troom_spell_set(_sid,_lv) {
    _lv=clamp(_lv,0,9);var d=GetSpellData(_sid);if(!is_struct(d))return false;
    var act=d.type==1,list=act ? global.active_spells : global.passive_spells,idx=-1;
    for(var i=0;i<array_length(list);i++)if(list[i].id==_sid)idx=i;
    if(_lv==0){if(idx>=0)array_delete(list,idx,1);}
    else if(idx>=0)list[idx].level=_lv;
    else {
        if(array_length(list)>=spell_slot_limit(act)){troom_note("Alle "+string(spell_slot_limit(act))+" Plaetze belegt - erst eine Faehigkeit auf 0 setzen");return false;}
        array_push(list,{id:_sid,name:d.name,type:act ? "active" : "passive",level:_lv,cooldown:act ? d.cooldown : 0,cooldown_timer:0});
    }
    if(act)global.active_spells=list;else global.passive_spells=list;
    if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);
    return true;
}
function troom_level(_delta) {
    global.current_level=max(1,global.current_level+_delta);global.xp=0;global.xp_needed=progression_cost(global.current_level);
    if(instance_exists(ObjectPlayer)){apply_passives(ObjectPlayer);ObjectPlayer.hp=ObjectPlayer.max_hp;}
}
function troom_gear(_rarity) {
    if(_rarity<0){var s=equipment_slots();for(var i=0;i<array_length(s);i++)global.equipment[$ s[i]]=undefined;}
    else equipment_equip(equipment_generate(equipment_random_slot(),_rarity,equipment_item_level()+_rarity));
    if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);
}

// ---------------------------------------------------------------- spawning
function troom_enemy_kinds() {static k=[["warrior","Skelettkrieger"],["scout","Skelettspaeher"],["guard","Skelettwache"],["fairy","Waldfee"],["snake","Waldschlange"],["wisp","Irrwisch"],["wisp_elite","Irrwisch (Elite)"],["elite","Elite-Krieger"]];return k;}
function troom_spawn(_kind,_n) {
    if(!instance_exists(ObjectPlayer))return 0;
    var pl=ObjectPlayer,made=0;
    for(var i=0;i<_n;i++) {
        var a=i*137.5+random(30),d=240+random(120),e=population_spawn_enemy_base(clamp(pl.x+lengthdir_x(d,a),40,room_width-40),clamp(pl.y+lengthdir_y(d,a),40,room_height-40),"test");
        if(!instance_exists(e))continue;
        switch(_kind) {
            case "scout":e.max_hp=50*global.monster_hp_multiplier;e.damage=8*global.monster_damage_multiplier;e.base_move_speed=1.55;e.monster_scale=1.25;e.skeleton_role="scout";break;
            case "guard":e.max_hp=165*global.monster_hp_multiplier;e.damage=15*global.monster_damage_multiplier;e.base_move_speed=.82;e.monster_scale=1.65;e.skeleton_role="guard";foe_heavy_enable(e);break; // with its heavy strike (scripts/foe_heavy)
            case "fairy":case "snake":case "wisp":case "wisp_elite":forest_enemy_setup(e,_kind);break;
            case "elite":elite_force(e);break;
        }
        e.hp=e.max_hp;made++;
    }
    return made;
}
function troom_clear_enemies() {var T=troom();with(ObjectMonster)if(id!=T.dummy && !(variable_instance_exists(id,"boss_twin") && boss_twin))instance_destroy();}
function troom_boss(_id) {
    troom_clear_boss();
    if(_id=="hydra" && !hydra_world_ok()){troom_note("Die Hydra lebt im Versunkenen Tempel (Level 3)");return false;}
    var b=boss_spawn(_id);if(!instance_exists(b)){troom_note("Dieser Boss laesst sich gerade nicht rufen");return false;}
    hydra_test_place(b); // the hero in front of the pool (no-op for other bosses)
    return true;
}
function troom_clear_boss() {
    with(ObjectBossMonster){bv2_clear_owner(id);instance_destroy();}
    with(ObjectMonster)if(variable_instance_exists(id,"boss_twin") && boss_twin)instance_destroy(); // the second witch
    global.active_boss=noone;global.boss_exists=false;global.hostile_bullets=[];global.dult_cage=undefined;
}

// ---------------------------------------------------------------- the menu
/// Buttons of the menu: {id, x, y, w, h, label, on} (on: a switch that is on). Rebuilt every frame (labels change).
function troom_buttons() {
    var out=[],T=troom(),x0=36,yy=88,bw=270,bh=24,gap=6;
    var add=function(_out,_id,_x,_y,_w,_h,_label,_on=false){array_push(_out,{id:_id,x:_x,y:_y,w:_w,h:_h,label:_label,on:_on});};
    // column 1: dummy, figure, gear, game minute, protection
    add(out,"dummy",x0,yy,bw,bh,instance_exists(T.dummy) ? "Puppe entfernen" : "Puppe aufstellen");yy+=bh+gap;
    add(out,"meter",x0,yy,bw,bh,"Schadenszaehler zuruecksetzen");yy+=bh+gap*3+18;
    var tw=floor((bw-2*gap)/3);
    add(out,"lv-1",x0,yy,tw,bh,"Stufe -1");add(out,"lv+1",x0+tw+gap,yy,tw,bh,"Stufe +1");add(out,"lv+10",x0+2*(tw+gap),yy,tw,bh,"Stufe +10");yy+=bh+gap;
    add(out,"tp10",x0,yy,tw,bh,"+10 Punkte");add(out,"tp100",x0+tw+gap,yy,tw,bh,"+100 Punkte");add(out,"respec",x0+2*(tw+gap),yy,tw,bh,"Talente neu");yy+=bh+gap;
    add(out,"talents",x0,yy,bw,bh,"Talente verteilen (T)");yy+=bh+gap;
    add(out,"heal",x0,yy,bw,bh,"Voll heilen");yy+=bh+gap;
    add(out,"god",x0,yy,bw,bh,"Unverwundbar: "+(dev_cheats().god ? "an" : "aus"),dev_cheats().god);yy+=bh+gap;
    add(out,"oneshot",x0,yy,bw,bh,"Jeder Treffer toetet: "+(dev_cheats().oneshot ? "an" : "aus"),dev_cheats().oneshot);yy+=bh+gap*3+18;
    add(out,"gear1",x0,yy,tw,bh,"Magisch");add(out,"gear2",x0+tw+gap,yy,tw,bh,"Selten");add(out,"gear3",x0+2*(tw+gap),yy,tw,bh,"Legendaer");yy+=bh+gap;
    add(out,"gear0",x0,yy,bw,bh,"Ausruestung ablegen");yy+=bh+gap*3+18;
    add(out,"min-5",x0,yy,tw,bh,"Minute -5");add(out,"min-1",x0+tw+gap,yy,tw,bh,"Minute -1");add(out,"min+1",x0+2*(tw+gap),yy,tw,bh,"Minute +1");yy+=bh+gap;
    add(out,"min+5",x0,yy,tw,bh,"Minute +5");
    // column 2: abilities 0-9
    var x1=340,y1=88,rh=22;
    for(var p=0;p<2;p++){var ids=troom_spell_ids(p==0);
        for(var i=0;i<array_length(ids);i++){var lv=troom_spell_level(ids[i]);
            add(out,"sp-:"+string(ids[i]),x1+178,y1,22,rh-2,"-");add(out,"sp+:"+string(ids[i]),x1+226,y1,22,rh-2,"+",lv>0);add(out,"sp9:"+string(ids[i]),x1+252,y1,24,rh-2,"9");add(out,"spw:"+string(ids[i]),x1+280,y1,46,rh-2,troom_variant_label(ids[i]));y1+=rh;}
        y1+=18;}
    // column 3: spawning
    var x2=680,y2=88,sw=270,hw=floor((sw-gap)/2);
    var kinds=troom_enemy_kinds();
    for(var i=0;i<array_length(kinds);i++)add(out,"en:"+kinds[i][0],x2+(i mod 2)*(hw+gap),y2+(i div 2)*(bh+gap),hw,bh,kinds[i][1]);
    y2+=ceil(array_length(kinds)/2)*(bh+gap);
    // count in steps of ten (user 05.12.2026): 1, 10, 20 ... 100; minus and plus at both ends of the field
    add(out,"cnt-",x2,y2,26,bh,"-");add(out,"count",x2+28,y2,hw-56,bh,"Anzahl: "+string(T.count));add(out,"cnt+",x2+hw-26,y2,26,bh,"+");
    add(out,"clear",x2+hw+gap,y2,hw,bh,"Monster entfernen");y2+=bh+gap*3+18;
    var bosses=[["mini_sentinel","Waldwaechter"],["mini_warden","Runenwaechter"],["mini_thornkeeper","Dornenhueter"],["behemoth","Sumpfbehemoth"],["twins","Zwillingshexen"],["storm_warden","Drache (Ultimate)"],["hydra","Hydra (Level 3)"]];
    var roster=court_roster();
    for(var i=0;i<array_length(roster);i++)array_push(bosses,[roster[i].id,roster[i].name]);
    for(var i=0;i<array_length(bosses);i++)add(out,"boss:"+bosses[i][0],x2+(i mod 2)*(hw+gap),y2+(i div 2)*(bh+gap),hw,bh,bosses[i][1]);
    y2+=ceil(array_length(bosses)/2)*(bh+gap);add(out,"noboss",x2,y2,sw,bh,"Boss entfernen");
    add(out,"close",x2,640,sw,30,pad_hint("Zurueck ins Spiel (P)","Zurueck ins Spiel (B)"));
    return out;
}
function troom_menu_step() {
    var T=troom(),mx=ui_mx(),my=ui_my(),B=troom_buttons(),click=mouse_check_button_pressed(mb_left) || pad_pressed("click");
    if(!click)return;
    for(var i=0;i<array_length(B);i++){var b=B[i];if(!point_in_rectangle(mx,my,b.x,b.y,b.x+b.w,b.y+b.h))continue;fg_sfx("ui_click");troom_action(b.id);return;}
}
/// Next spawn count in steps of ten (user 05.12.2026): 1 -> 10 -> 20 ... 100; the middle field goes on from 100 to 1.
function troom_count_step(_n,_dir) {if(_dir<0)return _n<=10 ? 1 : _n-10;return _n<10 ? 10 : (_n>=100 ? (_dir>1 ? 100 : 1) : _n+10);}
function troom_action(_id) {
    var T=troom();
    switch(_id) {
        case "dummy":if(instance_exists(T.dummy))troom_dummy_remove();else troom_dummy_spawn();return;
        case "meter":troom_meter_reset();return;
        case "lv-1":troom_level(-1);return;case "lv+1":troom_level(1);return;case "lv+10":troom_level(10);return;
        case "tp10":talent_test_points(10);return;case "tp100":talent_test_points(100);return;
        case "respec":talent_respec();if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);troom_note("Talente zurueckgesetzt");return;
        case "talents":troom_panel(false);talent_menu_open();return;
        case "heal":if(instance_exists(ObjectPlayer))ObjectPlayer.hp=ObjectPlayer.max_hp;return;
        case "god":dev_cheats().god=!dev_cheats().god;return;
        case "oneshot":dev_cheats().oneshot=!dev_cheats().oneshot;return;
        case "gear1":troom_gear(1);return;case "gear2":troom_gear(2);return;case "gear3":troom_gear(3);return;case "gear0":troom_gear(-1);return;
        case "min-5":troom_minute(T.minute-5);return;case "min-1":troom_minute(T.minute-1);return;case "min+1":troom_minute(T.minute+1);return;case "min+5":troom_minute(T.minute+5);return;
        case "count":T.count=troom_count_step(T.count,1);return;
        case "cnt+":T.count=troom_count_step(T.count,2);return;
        case "cnt-":T.count=troom_count_step(T.count,-1);return;
        case "clear":troom_clear_enemies();return;
        case "noboss":troom_clear_boss();return;
        case "close":troom_panel(false);return;
    }
    var c=string_pos(":",_id);if(c==0)return;
    var head=string_copy(_id,1,c-1),arg=string_delete(_id,1,c);
    switch(head) {
        case "sp-":troom_spell_set(real(arg),troom_spell_level(real(arg))-1);return;
        case "sp+":troom_spell_set(real(arg),troom_spell_level(real(arg))+1);return;
        case "sp9":troom_spell_set(real(arg),9);return;
        case "spw":troom_variant_cycle(real(arg));return;
        case "en":troom_spawn(arg,T.count);return;
        case "boss":troom_panel(false);troom_boss(arg);return;
    }
}
/// Draw GUI: the damage box in the corner, the hint, and the menu when it is open.
function troom_draw_gui() {
    if(!troom_active())return;
    var T=troom(),M=T.meter,gw=display_get_gui_width();
    // damage box (always)
    var bx=gw-250,by=150,dps=troom_dps(),secs=M.first<0 ? 0 : M.clock-M.first;
    mv3_rect(bx,by,230,82,make_color_rgb(12,10,18),.8);mv3_line_rect(bx,by,230,82,mv3_col("gold"));
    mv3_text(bx+10,by+6,"Trainingspuppe",mv3_col("gold_light"),.85);mv3_text(bx+220,by+8,"Minute "+string(T.minute),make_color_rgb(200,190,160),.72,fa_right);
    mv3_text(bx+10,by+26,"DPS (5 s): "+string(round(dps)),c_white,.8);
    mv3_text(bx+10,by+44,"Gesamt: "+string(round(M.total))+" in "+string_format(secs,0,1)+" s",c_white,.75);
    mv3_text(bx+10,by+60,"Groesster Treffer: "+string(round(M.maxhit)),c_white,.75);
    if(!T.panel){mv3_text(bx,by+90,pad_hint("P: Testmenue","View: Testmenue"),make_color_rgb(200,190,160),.75);}
    if(!T.panel){troom_note_draw(gw/2-280,640,560);return;}
    // menu
    draw_set_alpha(.82);draw_set_color(make_color_rgb(8,10,20));draw_rectangle(0,0,gw,display_get_gui_height(),false);draw_set_alpha(1);
    mv3_text(gw/2,24,"TESTRAUM",mv3_col("gold_light"),1.6,fa_center);
    mv3_text(340,66,"Faehigkeiten (Rang 0-9)",mv3_col("gold"),.9);
    var mx=ui_mx(),my=ui_my(),B=troom_buttons();
    // a heading above the first button of every group
    var heads=[["dummy","Puppe"],["lv-1","Figur  (Stufe "+string(global.current_level)+", "+string(global.talent_points)+" Talentpunkte)"],["gear1","Ausruestung (ein Teil je Klick)"],
        ["min-5","Spielminute "+string(T.minute)+" (Staerke der Monster)"],["en:warrior","Monster rufen"],["boss:mini_sentinel","Bosse (alle Faehigkeiten)"]];
    for(var h=0;h<array_length(heads);h++)for(var i=0;i<array_length(B);i++)if(B[i].id==heads[h][0])mv3_text(B[i].x,B[i].y-22,heads[h][1],mv3_col("gold"),.9);
    // one cut per row of a column: when one label needs the regular cut, its whole row takes it (no bold next to regular)
    var tight={};for(var i=0;i<array_length(B);i++){var b=B[i];if(ui_text_w(string_upper(b.label),1)>b.w-10)tight[$ string(b.y)+"_"+string(b.x<330 ? 0 : (b.x<670 ? 1 : 2))]=true;}
    for(var i=0;i<array_length(B);i++){var b=B[i],hv=point_in_rectangle(mx,my,b.x,b.y,b.x+b.w,b.y+b.h);
        mv3_button(b.x,b.y,b.w,b.h,b.label,hv ? 1 : (b.on ? 2 : 0),.75,!variable_struct_exists(tight,string(b.y)+"_"+string(b.x<330 ? 0 : (b.x<670 ? 1 : 2))));}
    // ability rows: names and ranks
    var y1=88;
    for(var p=0;p<2;p++){var ids=troom_spell_ids(p==0);
        for(var i=0;i<array_length(ids);i++){var lv=troom_spell_level(ids[i]);mv3_text(340,y1+2,spell_title(ids[i]),lv>0 ? c_white : make_color_rgb(150,150,160),.75);mv3_text(340+206,y1+2,string(lv),lv>0 ? mv3_col("gold_light") : make_color_rgb(120,120,130),.8,fa_center);y1+=22;}
        y1+=18;}
    mv3_text(340,y1,"Aktiv: "+string(array_length(global.active_spells))+"/"+string(spell_slot_limit(true))+"   Passiv: "+string(array_length(global.passive_spells))+"/"+string(spell_slot_limit(false)),make_color_rgb(190,190,200),.72);
    troom_note_draw(340,y1+30,312); // the answer to the last click, below the abilities (inside their column)
}
/// Short answer to a click (full slots, a boss that cannot come), on a dark backing so it reads over the world.
function troom_note_draw(_x,_y,_w) {
    var T=troom();if(T.note_t<=0)return;
    draw_set_font(-1);var tw=(_w-16)/.85,h=ui_text_ext_h(T.note,16,tw,.85)+8;
    mv3_rect(_x,_y-4,_w,h,make_color_rgb(12,10,18),.85);
    draw_set_color(make_color_rgb(255,140,120));draw_set_halign(fa_center);draw_set_valign(fa_top);ui_text_ext(_x+_w/2,_y,T.note,16,tw,.85);
    draw_set_halign(fa_left);
}

/// Picks of the choice ranks 3, 6, 9 of an ability as three letters (A without a pick): the label of its test room button.
function troom_variant_label(_sid) {var s="";for(var r=3;r<=9;r+=3){var p=spell_variant_pick(_sid,r);s+=p=="b" ? "B" : "A";}return s;}
/// Next of the eight combinations (AAA, BAA, ABA, ... BBB); the note names the changes now in force.
function troom_variant_cycle(_sid) {
    var n=0;for(var r=0;r<3;r++)if(spell_variant_pick(_sid,(r+1)*3)=="b")n+=1<<r;
    n=(n+1) mod 8;
    for(var r=0;r<3;r++)spell_variant_set(_sid,(r+1)*3,(n>>r)&1 ? "b" : "a");
    var defs=spell_variant_defs(_sid),s="";
    if(is_array(defs))for(var r=0;r<3;r++)s+=(r>0 ? " | " : "")+string((r+1)*3)+": "+(((n>>r)&1) ? defs[r][4] : defs[r][1]);
    troom_note(spell_title(_sid)+"  "+s);
    if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);
}
