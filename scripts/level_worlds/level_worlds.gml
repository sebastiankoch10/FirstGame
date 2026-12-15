/// Data-driven level definitions shared by menu, world generation, spawning, lighting, weather, audio and bosses.
/// Index order equals global.selected_level. The forest keeps its values and spawn rules unchanged.
/// The world every campaign level is built from for now (user 30.11.2026: until the levels of the story exist, levels
/// 2-9 are copies of the forest with their own scaling; later only enemies, bosses and scenery change).
/// Since 06.12.2026 the forest is a 3D world (w3_key "wald", room RoomWorld3D, kit of Codex); the 2D forest is gone
/// (user 09.12.2026).
function level_forest_base() {
    static base=
        {id:"forest",name:"Verzauberter Wald",room_name:"RoomWorld3D",preview:"spr_lv_forest_preview",
         desc:"Daemmriger Waldruinen-Grund mit Feuerschalen, Moos und alten Mauern. Skelettkrieger, -spaeher und -wachen.",
         tagline:"Ausgewogen",palette:[make_color_rgb(42,70,72),make_color_rgb(110,92,60),make_color_rgb(170,62,48),make_color_rgb(230,160,70)],
         hp_mult:1,damage_mult:1,music:"mus_fg_level1_main",music_late:"mus_fg_level1_phase25",ambient_loop:"",world:"w3",w3_key:"wald",layout:"",
         weather:{fog:0,rain:0,wind:.1,ambient:make_color_rgb(178,186,206)},
         ambient_min:[152,165,183],ambient_max:[210,220,235],boss_weights:{storm_warden:1,twins:1,behemoth:1},boss_order:["behemoth","twins","storm_warden"], // fixed main bosses of minute 10 / 20 / 30 (user decision 28.11., forest only)
         elements:[["fire",45],["lightning",35],["ice",20]], // dominant elements of the particles enemies leave (scripts/elements)
         // World progression (scripts/world_progression): three main bosses, the last one in the boss place.
         progression:"dwp"};
    return base;
}
/// Campaign (user decisions 30.11.2026): three acts with three levels each, 30 minutes per level. A level is unlocked by
/// the end boss of the level before. Per level: life and damage factor of enemies and bosses, factor of the account
/// experience, and the elements of its particles: since 09.12.2026 (user) every element in the first act, two or three
/// per level (Wald fire, lightning, wind; Tempel earth, light; Versunkener Tempel ice, dark); the acts 2 and 3 keep
/// their two of 30.11.2026 until their own levels exist. All numbers are first values for the balancing (K4).
function campaign_config() {
    static cfg={levels:[
        {hp:1.00,dmg:1.00,xp:1.0,elements:[["fire",40],["lightning",35],["wind",25]]},
        {hp:1.35,dmg:1.15,xp:1.3,elements:[["earth",55],["light",45]]},
        {hp:1.80,dmg:1.30,xp:1.6,elements:[["ice",55],["dark",45]]},
        {hp:2.40,dmg:1.50,xp:2.0,elements:[["wind",60],["earth",40]]},
        {hp:3.20,dmg:1.70,xp:2.4,elements:[["earth",55],["fire",45]]},
        {hp:4.20,dmg:1.95,xp:2.9,elements:[["fire",50],["wind",50]]},
        {hp:5.50,dmg:2.20,xp:3.4,elements:[["light",60],["dark",40]]},
        {hp:7.20,dmg:2.50,xp:4.0,elements:[["dark",55],["ice",45]]},
        {hp:9.50,dmg:2.85,xp:4.7,elements:[["ice",50],["light",50]]}]};
    return cfg;
}
function level_definitions() {
    static defs=undefined;
    if(is_undefined(defs)) {
        var c=campaign_config().levels,base=level_forest_base();defs=[];
        for(var i=0;i<array_length(c);i++) {
            var d=variable_clone(base),act=i div 3+1,stage=i mod 3+1;
            d.index=i;d.act=act;d.stage=stage;d.hp_mult=c[i].hp;d.damage_mult=c[i].dmg;d.xp_mult=c[i].xp;d.elements=c[i].elements;
            d.label="Akt "+string(act)+" - Level "+string(stage);d.world_name=base.name; // world_name: the name of the world alone (level choice)
            if(i>0){d.id="forest_"+string(i+1);d.name=d.label+": "+base.name;d.tagline="Gegner x"+string_format(c[i].hp,0,2)+" Leben, x"+string_format(c[i].dmg,0,2)+" Schaden";}
            // Act 1 is one way (user 06.12.2026): forest, temple, sunken temple, all worlds in real 3D (user 05./06.12.2026,
            // scripts/world3d): they share the room RoomWorld3D and name their world with w3_key (floor plan data in
            // scripts/w3_worlds). The course of the level (scripts/world_progression) runs with the boss place of the floor plan.
            if(i==1 || i==2){d.preview=""; // no picture of its own yet: none instead of the forest
                if(i==1){d.w3_key="tempel";d.world_name="Tempel";d.horde_art="spr_probe_baboon_"; // the Laubpavian (K67)
                    d.desc="Tempel im Wald: offene Hoefe, Becken, Saeulengaenge, im Norden die Halle des Abstiegs. Die Horde sind Laubpaviane.";}
                else{d.w3_key="schrein";d.world_name="Versunkener Tempel";
                    d.desc="Versunkener Tempel: knoecheltiefes Wasser, alte Saeulen und ein trockener Saal in der Mitte. Gegner des Waldes.";
                    d.boss_order=["behemoth","twins","hydra"];} // the hydra is its end boss (Boss-Design E4, part 3, 08.12.2026)
                d.name=d.label+": "+d.world_name;}
            // Act 2 opens with the castle Nebelgrat (user 08.12.2026, built by Claude from the selection boards of Codex):
            // a 3D world in the same room, by day; enemies and bosses are those of the forest for now
            if(i==3){d.preview="";d.w3_key="nebelgrat";d.world_name="Burg Nebelgrat";
                d.desc="Schieferburg auf dem Bergruecken: Hoefe, Wachstube, Schlafsaal und Lager, Wehrgang ueber dem Nebeltal. Gegner des Waldes.";
                d.name=d.label+": "+d.world_name;}
            // The five new final encounters keep the two earlier slots and the level's existing multipliers.
            var finale=court_for_level(i);
            if(finale!="")d.boss_order=[base.boss_order[0],base.boss_order[1],finale];
            array_push(defs,d);
        }
        // The probe level (K66, user 14.12.2026): the temple of level 2 in the new standard, outside the campaign; its
        // factors are those of level 2, its three bosses the court bosses painted for it (scripts/probe_level)
        var p=variable_clone(defs[1]);
        p.index=PROBE_LEVEL;p.id="probe_tempel";p.probe=true;p.act=4;p.stage=1;p.label="Probe";p.world_name="Tempel (Probe)";
        p.name="Probe: Tempel";p.boss_order=["silk","glass","ash"];
        p.desc="Der Tempel im neuen Grafikstandard: gemalte Figuren ohne Pixelraster, der Laubpavian als Horde, Seidenkoenigin, Glasheilige und Aschebraut als Bosse.";
        array_push(defs,p);
    }
    return defs;
}
/// A level can be chosen when the end boss of the level before has fallen in this save game. Test builds, test mode
/// and review scenarios may enter every level; so does a development build (test tools on, user order 05.12.2026).
function campaign_unlocked(_index) {
    if(_index<=0 || level_is_probe(_index) || game_project_name!="FirstGame" || dev_session_active() || boss_test_enabled())return true;
    return _index<=savegame_state().cleared;
}
/// The end boss of the current level fell: the next level opens (called once from the level's end).
function campaign_level_cleared() {
    if(dev_session_active())return false;
    var s=savegame_state(),lv=variable_global_exists("selected_level") ? global.selected_level : 0;
    if(lv>=campaign_level_count() || lv+1<=s.cleared)return false; // the probe level moves no campaign
    if(lv>s.cleared && game_project_name=="FirstGame")return false; // entered ahead of the campaign (development build): the save game does not move
    s.cleared=lv+1;s.dirty=true;
    return lv+1<campaign_level_count();
}
/// After a won level the end screen offers the next one.
function campaign_next_available() {
    return variable_global_exists("level_complete") && global.level_complete && !review_active() && global.selected_level+1<campaign_level_count() && campaign_unlocked(global.selected_level+1);
}
/// The levels of the campaign (the probe level comes after them, outside of it).
function campaign_level_count() {return array_length(campaign_config().levels);}
function level_count() {return array_length(level_definitions());}
function level_names() {var names=[];for(var i=0;i<level_count();i++)array_push(names,level_def(i).name);return names;}
function level_def(_index=-1) {
    var defs=level_definitions(),i=_index<0 ? (variable_global_exists("selected_level") ? global.selected_level : 0) : _index;
    return defs[clamp(i,0,array_length(defs)-1)];
}
/// Room of a level; a level whose room is missing falls back to the 3D room instead of a broken state.
function level_room(_index) {
    var r=asset_get_index(level_def(_index).room_name);
    return room_exists(r) ? r : RoomWorld3D;
}
/// Enters a level. The 3D levels share one room: from one of them into the next the room starts again.
function level_enter(_index) {var r=level_room(_index);if(room==r)room_restart();else room_goto(r);}
/// Rooms whose figures follow the level rules: the skeleton cast, soft shadows under figures and bosses (the 3D levels,
/// which keep the forest enemies until their own exist).
function level_actor_room() {return room==RoomWorld3D;}
/// Music of the level. Level 1 (prototypes of Codex, 29.11.2026): the main theme, and from minute 25 on (the forest
/// closes) the variation of the same theme; fg_music_set cross-fades between them.
function level_music_asset() {
    var d=level_def(),name=d.music;
    if(variable_struct_exists(d,"music_late") && variable_global_exists("dwp") && is_struct(global.dwp) && global.dwp.phase!="open")name=d.music_late;
    var a=asset_get_index(name);
    return audio_exists(a) ? a : mus_fg_level1_main;
}

/// Sprite scale divisor (monster_art_div below): forest skeletons with baked role sets are drawn 1:1.
/// Switch (on): an earlier suspicion that it broke the level suite was the suite's real frame time (fixed 26.11.).
#macro ENEMY_MOTION_ENABLED true
/// Movement identity per species (Phase 2B, docs/Design/Kampf & Begegnungen.md 7): whole-pixel body offsets layered on
/// the frame animation. Rhythm and weight differ (light scuttle, bouncy hop, heavy stomp, stiff jerk, floating drift);
/// the wind-up pulls back from the target and the strike lunges toward it, so the body announces the attack.
function enemy_motion_profile(_kind) {
    static p={
        // forest skeletons (master_skeleton) by role: stiff warrior, quick forward-leaning scout, heavy guard
        forest_warrior:{rate:7,bob:1,side:0,hop:0,heavy:0,back:2,lunge:3,jerk:1},
        forest_scout:{rate:10,bob:1,side:0,hop:0,heavy:0,back:1,lunge:5,jerk:0},
        forest_guard:{rate:4.6,bob:2,side:0,hop:0,heavy:1,back:3,lunge:3,jerk:0}
    };
    return variable_struct_exists(p,_kind) ? p[$ _kind] : undefined;
}
/// Writes motion_dx / motion_dy on the calling enemy. No allocations per frame: the profile is resolved once per
/// instance (perf run 26.11.: 150 enemies left only ~6 % headroom; a struct per enemy and frame was avoidable).
function enemy_motion_offset() {
    motion_dx=0;motion_dy=0;
    if(!variable_instance_exists(id,"motion_pr")) {
        motion_pr=undefined;motion_forest=false;
        if(variable_instance_exists(id,"master_skeleton") && self.master_skeleton){motion_pr=enemy_motion_profile("forest_"+skeleton_role);motion_forest=true;} // strike window .20-.36 s
    }
    var pr=motion_pr;if(!is_struct(pr))return;
    var wu=.2,se=.36;
    var t=current_time/1000+particle_phase*.37,moving=abs(x-xprevious)+abs(y-yprevious)>.15;
    var ph=t*pr.rate,face=instance_exists(ObjectPlayer) ? sign(ObjectPlayer.x-x) : 1;if(face==0)face=1;
    if(moving) {
        if(pr.heavy){var s=abs(sin(ph));motion_dy=-round(pr.bob*s*s*s);}                 // heavy: long ground contact, short lift
        else motion_dy=-round(pr.bob*abs(sin(ph)));
        if(pr.hop>0)motion_dy=-round(pr.hop*abs(sin(ph)));                              // bouncy hop
        if(pr.side>0)motion_dx=round(pr.side*sin(ph*(pr.hop>0 ? 1 : 2)));                 // scuttle / drift
        if(pr.jerk && (floor(ph*2) mod 3)==0)motion_dx+=face;                            // stiff, jerky gait
        if(motion_forest && skeleton_role=="scout")motion_dx+=face;                      // the scout leans into its run
    } else if(motion_forest && (floor(t*1.6) mod 5)==0)motion_dx+=(floor(t*12) mod 2==0) ? 1 : 0; // idle: bones settle with a short rattle
    if(skeleton_attacking) {
        var at=skeleton_attack_time;
        if(at<wu){var k=at/wu;motion_dx=-face*round(pr.back*k);motion_dy=pr.heavy ? -round(k) : round(k*.6);}
        else if(at<se){var k=clamp((at-wu)/max(.01,se-wu),0,1);motion_dx=face*round(pr.lunge*sin(pi*min(1,k*1.4)));motion_dy=pr.heavy ? round(2*sin(pi*k)) : 0;}
    }
    // hit reaction of the forest skeletons: knocked back from the player, bones rattle for a moment
    if(motion_forest && skeleton_action=="hurt"){var hk=clamp(1-skeleton_clock*5,0,1);motion_dx=-face*round(3*hk)+((floor(skeleton_clock*30) mod 2==0) ? 1 : -1)*(hk>0 ? 1 : 0);motion_dy=-round(hk);}
}
/// Painted horde of the running level (level_def().horde_art, a sprite prefix like spr_probe_baboon_), "" for the
/// skeletons: the temple of level 2 has the Laubpavian of the probe delivery (K67, Visuelles Leitbild 4.5).
function level_horde_art() {
    if(room!=RoomWorld3D || !variable_global_exists("selected_level"))return "";
    var d=level_def(global.selected_level);
    return variable_struct_exists(d,"horde_art") ? d.horde_art : "";
}
function monster_art_div(_e) {
    if(variable_instance_exists(_e,"art_px") && _e.art_px>0)return _e.art_px; // painted horde (level_horde_art)
    if(variable_instance_exists(_e,"skeleton_baked") && _e.skeleton_baked)return _e.monster_scale; // forest skeletons drawn 1:1 (role sets)
    return 1;
}

