/// Data-driven level definitions shared by menu, world generation, spawning, lighting, weather, audio and bosses.
/// Index order equals global.selected_level. The forest keeps its previous room, values and spawn rules unchanged.
function level_definitions() {
    static defs=[
        {id:"forest",name:"Verzauberter Wald",room_name:"Room1",preview:"spr_lv_forest_preview",
         desc:"Daemmriger Waldruinen-Grund mit Feuerschalen, Moos und alten Mauern. Skelettkrieger, -spaeher und -wachen.",
         tagline:"Ausgewogen",palette:[make_color_rgb(42,70,72),make_color_rgb(110,92,60),make_color_rgb(170,62,48),make_color_rgb(230,160,70)],
         hp_mult:1,damage_mult:1,music:"mus_fg_level1_main",music_late:"mus_fg_level1_phase25",ambient_loop:"",world:"master",layout:"",
         weather:{fog:0.045,rain:1,wind:0.45,ambient:make_color_rgb(187,202,219)},ambient_min:[152,165,183],ambient_max:[210,220,235],
         leaves:[make_color_rgb(188,128,55),make_color_rgb(172,62,48)],boss_weights:{storm_warden:1,twins:1,behemoth:1},boss_order:["behemoth","twins","storm_warden"], // fixed main bosses of minute 10 / 20 / 30 (user decision 28.11., forest only)
         elements:[["fire",45],["lightning",35],["ice",20]], // dominant elements of the particles enemies leave (scripts/elements)
         // Dynamic World Progression (prototype 27.11.): three main bosses, the last one in the temple court.
         // The forest is the only level since 29.11.2026 (user order: swamp and ash-frost ruins are out of the game).
         progression:"dwp",
         // pieces of a ruin of the run (scripts/run_progress): frames of ObjectMasterScenery
         poi_kit:{floor:14,pillar:8,wall:10,light:11}}
    ];
    return defs;
}
function level_count() {return array_length(level_definitions());}
function level_names() {var names=[];for(var i=0;i<level_count();i++)array_push(names,level_def(i).name);return names;}
function level_def(_index=-1) {
    var defs=level_definitions(),i=_index<0 ? (variable_global_exists("selected_level") ? global.selected_level : 0) : _index;
    return defs[clamp(i,0,array_length(defs)-1)];
}
/// Room of a level; a level whose room is missing falls back to the forest instead of a broken state.
function level_room(_index) {
    var r=asset_get_index(level_def(_index).room_name);
    return room_exists(r) ? r : Room1;
}
/// Shared world rules (shadows, scenery collision, occlusion) apply in every authored world room.
function level_world_room() {return room==Room1;}
/// Music of the level. Level 1 (prototypes of Codex, 29.11.2026): the main theme, and from minute 25 on (the forest
/// closes) the variation of the same theme; fg_music_set cross-fades between them.
function level_music_asset() {
    var d=level_def(),name=d.music;
    if(variable_struct_exists(d,"music_late") && variable_global_exists("dwp") && is_struct(global.dwp) && global.dwp.phase!="open")name=d.music_late;
    var a=asset_get_index(name);
    return audio_exists(a) ? a : mus_fg_level1_main;
}

/// Sprite scale divisor: creatures marked baked are rendered at their cfg.scale (pixel density 1:1, see
/// tests/tools/levels/enemies.py creature_spec), so they are drawn at monster_scale/cfg.scale (1 unless elite).
/// Switch (on): an earlier suspicion that it broke the level suite was the suite's real frame time (fixed 26.11.).
#macro ENEMY_MOTION_ENABLED true
/// Movement identity per species (Phase 2B, docs/Design/Kampf & Begegnungen.md 7): whole-pixel body offsets layered on
/// the frame animation. Rhythm and weight differ (light scuttle, bouncy hop, heavy stomp, stiff jerk, floating drift);
/// the wind-up pulls back from the target and the strike lunges toward it, so the body announces the attack.
function enemy_motion_profile(_kind) {
    static p={
        // forest skeletons (Room1, master_skeleton) by role: stiff warrior, quick forward-leaning scout, heavy guard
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
function monster_art_div(_e) {
    if(variable_instance_exists(_e,"skeleton_baked") && _e.skeleton_baked)return _e.monster_scale; // forest skeletons drawn 1:1 (role sets)
    return 1;
}

/// Level select panel: real world preview, name, short description and the level's palette.
function level_select_preview_draw(_index,_gw,_gh) {
    var d=level_def(_index),spr=asset_get_index(d.preview);
    var pw=min(_gw*0.44,560),ph=pw*9/16,px=_gw*0.52,py=_gh*0.26;
    draw_set_alpha(1);draw_set_color(make_color_rgb(8,12,16));draw_rectangle(px-6,py-6,px+pw+6,py+ph+6,false);
    draw_set_color(d.palette[3]);draw_rectangle(px-6,py-6,px+pw+6,py+ph+6,true);
    if(sprite_exists(spr)) {
        var sc=min(pw/sprite_get_width(spr),ph/sprite_get_height(spr));
        draw_sprite_ext(spr,0,px+pw/2-sprite_get_width(spr)*sc/2+sprite_get_xoffset(spr)*sc,py+ph/2-sprite_get_height(spr)*sc/2+sprite_get_yoffset(spr)*sc,sc,sc,0,c_white,1);
    } else {draw_set_color(d.palette[0]);draw_rectangle(px,py,px+pw,py+ph,false);}
    draw_set_halign(fa_left);draw_set_valign(fa_top);
    draw_set_color(make_color_rgb(236,210,150));draw_text(px,py+ph+16,d.name);
    draw_set_color(make_color_rgb(150,170,170));draw_text(px,py+ph+40,d.tagline);
    draw_set_color(make_color_rgb(210,218,210));draw_text_ext(px,py+ph+66,d.desc,20,pw);
    for(var i=0;i<array_length(d.palette);i++){var sx=px+pw-4-(array_length(d.palette)-i)*26;draw_set_color(d.palette[i]);draw_rectangle(sx,py+ph+18,sx+20,py+ph+34,false);draw_set_color(make_color_rgb(20,24,28));draw_rectangle(sx,py+ph+18,sx+20,py+ph+34,true);}
    draw_set_halign(fa_center);draw_set_valign(fa_middle);draw_set_color(c_white);
}
