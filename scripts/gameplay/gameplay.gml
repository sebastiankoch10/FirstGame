/// Independent weapons, movement/contact rules, common menus and bounded effects.
// World camera size in world units: 16:9 like the window, so pixels stay square (was 800x600 = 4:3 stretched to 16:9).
// 960x540 scales by exactly 2 at 1080p. See docs/Design/Technische Architektur.md, R1.
#macro VIEW_W 960
#macro VIEW_H 540
function combat_mask() {
    if (!variable_global_exists("body_mask") || !sprite_exists(global.body_mask)) {
        global.body_mask=sprite_duplicate(spr_fg_swordsmanv3_idle_right);
        // Same physical offsets (-10,-29)..(10,-7) around the foot origin, whatever the art canvas is
        // (was hard-coded 38,59..58,81 for the 96 px frame; the density switch moved the origin to 80,145).
        var ox=sprite_get_xoffset(global.body_mask),oy=sprite_get_yoffset(global.body_mask);
        sprite_collision_mask(global.body_mask,false,2,ox-10,oy-29,ox+10,oy-7,2,0);
    }
    return global.body_mask;
}
function weapon_definition(_class) {
    switch(_class) {
        case "Mage": return {name:"Sternenstab",damage:25,power_scale:1,cooldown:96,range:480,kind:"wand",speed:10};
        case "Ranger": return {name:"Waldbogen",damage:6,power_scale:0.5,cooldown:18,range:580,kind:"bolt",speed:16};
        default: return {name:"Schwert",damage:18,power_scale:1.5,cooldown:44,range:116,kind:"sword",speed:0};
    }
}
function player_combat_init() {
    weapon=weapon_definition(global.selected_character);
    weapon_cooldown=0; attack_timer=0; attack_direction=0;
    class_weapon_init();
    boss_root_time=0;boss_poison_time=0;boss_poison_dps=0;boss_poison_tick=0;
    attack_duration=18;sword_combo_active=false;sword_combo_clock=0;sword_combo_event=0;
    spell_area=1;spell_cdr=1;projectile_factor=1;crit_chance=0;crit_damage=1.6;split_bonus=0;
    fire_bonus=0;cold_bonus=0;storm_bonus=0;armor_flat=0;regen_rate=0;regen_clock=0;pickup_radius=96;status_factor=1;resonance=0;
    dodge_timer=0; dodge_cooldown=0; dodge_direction=0;
    mobility_cooldown=0; motion_protected=false;
    mouse_move_armed=false; menu_input_guard=1;
    weapon_haste=0; extra_projectiles=0; passive_hp_bonus=0;
    weapon_damage_mult=1;weapon_range_mult=1;extra_hp_bonus=0;sword_charge_until=-1;sword_charge_mult=1;sword_whirl_chain=false;last_stand_until=-1;
    __base_max_hp=max_hp;
    health_visible_time=0;last_damage_taken=0;
    jump_time=0;jump_second_used=false;dive_time=0;dive_start_height=0;dodge_elapsed=0;
    hud_hp_trail=hp; hud_damage_hold=0; hud_hit_flash=0;
    player_scale=1; // art is drawn 1:1 since the density switch (was 1.65 with 96 px frames)
    mask_index=combat_mask();
    collision_half_width=11; collision_half_height=12;
    contact_radius=10;slide_iframe_time=0;
}
function combat_nearest(_pl,_range) {
    var target=noone, best=_range+0.001;
    var types=[ObjectMonster,ObjectBossMonster];
    for(var t=0;t<2;t++) {
        for(var i=0;i<instance_number(types[t]);i++) {
            var e=instance_find(types[t],i);
            if (e.hp<=0 || !combat_target_visible(e)) continue;
            var dist=combat_body_distance(e,_pl.x,_pl.y);
            if (dist<best) {best=dist; target=e;}
        }
    }
    return target;
}
function weapon_auto_step() {
    if(global.game_paused || global.game_over || hp<=0)return;
    if (weapon_cooldown>0) weapon_cooldown--;
    if (attack_timer>0) attack_timer--;
    if(weapon.kind!="sword") {class_weapon_auto_step();return;}
    if(weapon.kind=="sword") {
        if(sword_combo_active){master_sword_step();return;}
        if(weapon_cooldown>0)return;
        var sword_target=combat_nearest(id,weapon.range);
        if(instance_exists(sword_target))master_sword_start(sword_target);
        return;
    }
}

function player_is_protected(_pl) {
    return _pl.motion_state!=player_motion_state.grounded || _pl.dodge_timer>0;
}
function player_contact(_pl,_enemy) {
    if (global.game_paused || !instance_exists(_enemy) || _enemy.hp<=0) return false;
    if (player_is_protected(_pl)) return false;
    if(variable_instance_exists(_enemy,"hit_stun") && _enemy.hit_stun>0)return false;
    var authored=variable_instance_exists(_enemy,"lvl_kind");
    var skeleton=(variable_instance_exists(_enemy,"master_skeleton") && _enemy.master_skeleton) || authored;
    if(skeleton && !_enemy.skeleton_strike)return false;
    if(_enemy.object_index==ObjectBossMonster) {
        var xx=clamp(_pl.x,_enemy.bbox_left,_enemy.bbox_right),yy=clamp(_pl.y-10,_enemy.bbox_top,_enemy.bbox_bottom);
        if(point_distance(_pl.x,_pl.y-10,xx,yy)>_pl.contact_radius) return false;
    } else if (point_distance(_pl.x,_pl.y-10,_enemy.x,_enemy.y-10)>(authored ? _enemy.lvl_cfg.reach : (skeleton ? 43 : _pl.contact_radius+_enemy.contact_radius))) return false;
    if(variable_instance_exists(_enemy,"contact_next") && global.round_seconds<_enemy.contact_next) return false;
    // Burst cap for ordinary enemies: bosses, their attacks and hazards of the world are never capped.
    var amount=_enemy.damage,capped=_enemy.object_index!=ObjectBossMonster;
    if(capped){amount=min(amount,contact_burst_left(_pl));if(amount<=0)return false;}
    if(!player_receive_damage(_pl,amount)) return false;
    if(capped)_pl.contact_burst_left-=amount;
    _enemy.contact_next=global.round_seconds+loot_config().contact_interval;return true;
}
/// Damage ordinary enemies may still deal by touch in the running window. A window opens with the first touch after
/// the last one ended and lasts loot_config().contact_burst_window seconds of round time.
function contact_burst_left(_pl) {
    var cfg=loot_config();
    if(!variable_instance_exists(_pl,"contact_burst_until") || global.round_seconds>=_pl.contact_burst_until || global.round_seconds<_pl.contact_burst_until-cfg.contact_burst_window) {
        _pl.contact_burst_until=global.round_seconds+cfg.contact_burst_window;_pl.contact_burst_left=_pl.max_hp*cfg.contact_burst_share;
    }
    return _pl.contact_burst_left;
}
/// Protection against attacks (user decision 28.11., replaces the hit heights of Leitbild G4): every attack hits,
/// whether the figure walks, jumps or slides. Only the few invulnerable frames of the dodge roll (its whole duration)
/// and of the start of a slide (movement_config().slide_iframes) protect. _height is ignored; hazards keep the value
/// only as a hint for their look (flat or tall effect).
function player_protected_from(_pl,_height="") {
    return _pl.dodge_timer>0 || (variable_instance_exists(_pl,"slide_iframe_time") && _pl.slide_iframe_time>0);
}
/// Visible body for flying attacks (orbs, salvos, wind shots): a capsule from the feet on the ground up to the head of
/// the drawn sprite. A jump lifts the head, the column down to the ground stays part of the body, so jumping never
/// dodges. Ground areas keep testing the feet (bv2_hazard_hit): a head that reaches into the next field does not count.
#macro PLAYER_BODY_FOOT 10
#macro PLAYER_BODY_TOP 58
#macro PLAYER_BODY_R 10
function player_body_hit(_pl,_x0,_y0,_x1,_y1,_radius) {
    var bx=_pl.x,by0=_pl.y-PLAYER_BODY_FOOT,by1=_pl.y-PLAYER_BODY_TOP-(variable_instance_exists(_pl,"jump_height") ? _pl.jump_height : 0),rr=_radius+PLAYER_BODY_R;
    if(max(_x0,_x1)<bx-rr || min(_x0,_x1)>bx+rr || max(_y0,_y1)<by1-rr || min(_y0,_y1)>by0+rr)return false;
    // the path crosses the body axis
    if((_x0-bx)*(_x1-bx)<0){var yy=_y0+(_y1-_y0)*(bx-_x0)/(_x1-_x0);if(yy<=by0 && yy>=by1)return true;}
    return min(boss_point_segment_distance(bx,by0,_x0,_y0,_x1,_y1),boss_point_segment_distance(bx,by1,_x0,_y0,_x1,_y1),
        boss_point_segment_distance(_x0,_y0,bx,by0,bx,by1),boss_point_segment_distance(_x1,_y1,bx,by0,bx,by1))<=rr;
}
function player_receive_damage(_pl,_amount,_height="ground") {
    if(variable_global_exists("boss_test") && global.boss_test.active && global.boss_test.invulnerable)return false;
    if(global.game_paused || global.game_over || !instance_exists(_pl) || _pl.hp<=0 || _amount<=0) return false;
    if(player_protected_from(_pl,_height)) return false;
    if(variable_instance_exists(_pl,"last_stand_until") && global.round_seconds<_pl.last_stand_until) return false;
    var original=_amount;_amount=max(1,_amount-_pl.armor_flat);
    run_stats_get(SPELL.ARMOR).blocked+=max(0,min(_pl.hp,original)-min(_pl.hp,_amount));
    if(!variable_instance_exists(_pl,"hud_hp_trail")) _pl.hud_hp_trail=_pl.hp;
    _pl.hud_hp_trail=max(_pl.hud_hp_trail,_pl.hp);
    var hp_before=_pl.hp,taken=pv3_absorb(_pl,_amount*(1-_pl.damage_reduction)); // shields (passives 302 / 303) take what armour let through
    _pl.hp=max(0,_pl.hp-taken);pv3_after_damage(_pl);
    run_stats_get(SPELL.SHIELD).blocked+=max(0,min(hp_before,_amount)-(hp_before-_pl.hp));
    if(_pl.armor_flat>0 || _pl.damage_reduction>0)fx_ward_flash(_pl);
    _pl.last_damage_taken=hp_before-_pl.hp;_pl.health_visible_time=3;
    fg_sfx("player_hit");
    _pl.hud_damage_hold=0.25; _pl.hud_hit_flash=0.2;
    // Ordinary hits do not grant global invulnerability; attackers own their cooldown.
    if(_pl.hp<=0 && talent_last_stand(_pl)) return true;
    if(_pl.hp<=0) {_pl.death_time=current_time;fg_audio_stop_effects(); fg_sfx("game_over"); fg_music_set("none"); element_save(); global.game_over=true; global.game_paused=true; global._pause_index=0;}
    return true;
}
function effect_add(_x,_y,_radius,_color,_life,_style="") {
    light_pulse(_x,_y,max(90,_radius*2.8),_color,0.95,min(0.45,_life/60));
    if (!variable_global_exists("combat_effects")) global.combat_effects=[];
    if (array_length(global.combat_effects)>=96) array_delete(global.combat_effects,0,1);
    array_push(global.combat_effects,{x:_x,y:_y,radius:_radius,color:_color,life:_life,total:_life,style:_style});
}
function effects_step() {
    if (!variable_global_exists("combat_effects")) global.combat_effects=[];
    for(var i=array_length(global.combat_effects)-1;i>=0;i--) {
        global.combat_effects[i].life--;
        if (global.combat_effects[i].life<=0) array_delete(global.combat_effects,i,1);
    }
}
function effects_draw() {
    if (!variable_global_exists("combat_effects")) return;
    for(var i=0;i<array_length(global.combat_effects);i++) {
        vfx_area_effect_draw(global.combat_effects[i]);
    }
    draw_set_alpha(1); draw_set_color(c_white);
}
function enemy_pursue() {
    if (!instance_exists(ObjectPlayer)) {speed=0; return;}
    // Explicit movement avoids GameMaker integrating speed a second time.
    speed=0;
    var dir=point_direction(x,y,ObjectPlayer.x,ObjectPlayer.y);
    var start_x=x,start_y=y;
    enemy_reaction_step(min(0.05,max(0,delta_time/1000000)));
    if(object_index==ObjectMonster)scenery_resolve(id,start_x,start_y);
    start_x=x;start_y=y;
    if(hit_stun>0) {chase_vx=0;chase_vy=0;if(slow_time>0)slow_time--;if(shock_time>0)shock_time--;return;}
    var authored=variable_instance_exists(id,"lvl_kind");
    if(((variable_instance_exists(id,"master_skeleton") && self.master_skeleton) || authored) && skeleton_attacking){chase_vx=0;chase_vy=0;return;}
    var pace=base_move_speed*combat_config().monster_speed*(slow_time>0 ? slow_factor : 1)*(shock_time>0 ? 0.8 : 1);
    // Authored level enemies: crawlers zig-zag, spirits weave in wide arcs instead of a straight chase.
    if(authored && lvl_cfg.weave>0) dir+=sin(current_time/1000*(lvl_cfg.hover>0 ? 1.6 : 4.2)+lvl_weave_phase)*(lvl_cfg.hover>0 ? 38 : 24)*lvl_cfg.weave;
    var dx=lengthdir_x(pace,dir), dy=lengthdir_y(pace,dir);
    if (object_index==ObjectMonster) {
        // One shared list, cleared per query (same contents and order as a fresh list, no allocation per enemy and frame).
        if(!variable_global_exists("enemy_neighbors") || !ds_exists(global.enemy_neighbors,ds_type_list))global.enemy_neighbors=ds_list_create();
        var neighbors=global.enemy_neighbors;ds_list_clear(neighbors);
        collision_circle_list(x,y,30,ObjectMonster,false,true,neighbors,false);
        var sx=0,sy=0;
        for(var i=0;i<ds_list_size(neighbors);i++) {
            var e=neighbors[| i];
            var dist=point_distance(x,y,e.x,e.y);
            if (e.id!=id && dist<24) {
                var away=dist>0.01 ? point_direction(e.x,e.y,x,y) : separation_angle;
                sx+=lengthdir_x((24-dist)/24,away); sy+=lengthdir_y((24-dist)/24,away);
            }
        }
        var push=point_distance(0,0,sx,sy);
        if (push>0) {dx+=sx/push*min(push*0.12,pace*0.3); dy+=sy/push*min(push*0.12,pace*0.3);}
    }
    // Low-pass the pursuit vector to avoid abrupt reversal/separation jitter.
    chase_vx=lerp(chase_vx,dx,0.22); chase_vy=lerp(chase_vy,dy,0.22);
    x=clamp(x+chase_vx,12,room_width-12); y=clamp(y+chase_vy,12,room_height-12);
    // Floating spirits pass over scenery; every grounded enemy respects the same footprints as the player.
    if(object_index==ObjectMonster && !(authored && lvl_cfg.hover>0))scenery_resolve(id,start_x,start_y);
    if (slow_time>0) slow_time--;
    if (shock_time>0) shock_time--;
}
function enemy_draw(_scale,_boss) {
    // Status illumination is batched by atmosphere_draw, without per-enemy blend passes.
    draw_set_alpha(1);
    var hover=variable_instance_exists(id,"lvl_hover") ? lvl_hover*(1+sin(current_time/260+lvl_weave_phase)*.25) : 0;
    if(level_world_room())fx_soft_shadow(x-3,y+2,(hover>0 ? 10 : 14)*_scale,(hover>0 ? 3.5 : 5)*_scale,hover>0 ? .22 : .36); // graphics overhaul: one soft sprite
    if(ENEMY_MOTION_ENABLED)enemy_motion_offset();else{motion_dx=0;motion_dy=0;} // species movement identity (level_worlds), allocation-free
    var art=monster_art_div(id);draw_sprite_ext(sprite_index,image_index,x+motion_dx,y-hover+motion_dy,_scale/art*image_xscale,_scale/art*image_yscale,0,hurt_flash_timer>0 ? make_color_rgb(255,200,170) : element_tint(id),1);
    var w=_boss ? 76 : 38, h=_boss ? 8 : 5;
    var yy=y-40*_scale;
    if(!_boss && hp<max_hp && (hurt_flash_timer>0 || damage_number_timer>0)) {
    draw_set_color(make_color_rgb(9,14,21)); draw_rectangle(x-w/2-2,yy-2,x+w/2+2,yy+h+2,false);
    draw_set_color(make_color_rgb(172,153,105)); draw_rectangle(x-w/2-2,yy-2,x+w/2+2,yy+h+2,true);
    draw_set_color(make_color_rgb(56,37,44)); draw_rectangle(x-w/2,yy,x+w/2,yy+h,false);
    draw_set_color(_boss ? make_color_rgb(222,103,72) : make_color_rgb(107,196,115));
    if (hp>0) draw_rectangle(x-w/2,yy,x-w/2+w*clamp(hp/max_hp,0,1),yy+h,false);
    }
    // Bounded, deterministic pixel particles: no per-enemy particle system allocations.
    var phase=(current_time div 90 + particle_phase) mod 8;
    for(var i=0;i<3;i++) {
        var px=x+lengthdir_x(11,phase*45+i*120), py=y-12-i*5;
        if (burn_time>0) {
            draw_set_color(make_color_rgb(255,133+i*25,40));
            draw_triangle(px-2,py,px+2,py,px,py-7-(phase mod 3),false);
            draw_set_color(make_color_rgb(255,209,99));draw_rectangle(px,py-10-phase,px+1,py-9-phase,false);
        }
        if (slow_time>0) {
            draw_set_color(make_color_rgb(140,226,255));
            draw_triangle(px,py-4,px-3,py,px+3,py,false); draw_triangle(px,py+4,px-3,py,px+3,py,false);
        }
        if (shock_time>0) {
            draw_set_color(make_color_rgb(151,208,255));
            draw_line(px-3,py,px+1,py-3); draw_line(px+1,py-3,px-1,py-6);
        }
    }
    draw_set_alpha(1); draw_set_color(c_white); draw_set_halign(fa_left); draw_set_valign(fa_top);
}
function menu_labels(_mode) {
    switch(_mode) {
        case "characters": return ["Schwertmeister","Arkanistin","Waldlaeufer"];
        case "levels": return level_names();
        case "settings": return ["Vollbild: Ein/Aus","Gesamtlautstaerke","Musik","Effekte","Ton im Hintergrund abspielen","Effektqualitaet","Lichtblitze","Zurueck zum Titelbildschirm"];
        case "boss_test":return boss_test_menu_labels();
        default: {
            var l=boss_test_enabled() ? ["Neues Spiel","Einstellungen","Beenden","Testmodus"] : ["Neues Spiel","Einstellungen","Beenden"];
            if(review_enabled())array_push(l,"Review-Center ("+string(review_open_count())+" offen)"); // dynamic to-do list (review_center)
            return l;
        }
    }
}
function menu_geometry(_count,_characters=false) {
    var w=display_get_gui_width(),h=display_get_gui_height();
    var bw=min(420,w*(_characters ? 0.50 : 0.75));
    return {x:_characters ? w*0.08 : (w-bw)/2,y:h*0.5-_count*62/2+20,w:bw,h:52,gap:10};
}
/// Model choice in the character selection (order 28.11.): a button below the figure, also Left / Right.
function menu_model_rect() {var w=display_get_gui_width(),h=display_get_gui_height();return {x0:round(w*.78)-150,y0:round(h*.66),x1:round(w*.78)+150,y1:round(h*.66)+40};}
function menu_model_draw(_class,_mx,_my) {
    if(!player_model_available(_class))return;
    var r=menu_model_rect(),hot=point_in_rectangle(_mx,_my,r.x0,r.y0,r.x1,r.y1),is_new=player_model_is_new(_class);
    draw_set_color(hot ? make_color_rgb(174,132,62) : make_color_rgb(38,48,58));draw_rectangle(r.x0,r.y0,r.x1,r.y1,false);
    draw_set_color(hot ? make_color_rgb(245,220,150) : make_color_rgb(116,132,130));draw_rectangle(r.x0,r.y0,r.x1,r.y1,true);
    draw_set_halign(fa_center);draw_set_valign(fa_middle);draw_set_color(c_white);
    draw_text((r.x0+r.x1)*.5,(r.y0+r.y1)*.5,"<  "+player_model_label(_class)+"  >");
    draw_set_color(make_color_rgb(150,164,160));
    draw_text_ext((r.x0+r.x1)*.5,r.y1+34,is_new ? "Vorschau des neuen Entwurfs: Standbild in acht Richtungen. Die Animationen fehlen noch." : "Links / Rechts oder Klick: neuen Entwurf ansehen.",18,330);
    draw_set_color(c_white);
}
function menu_model_step(_class,_mx,_my) {
    if(!player_model_available(_class))return false;
    var r=menu_model_rect();
    var press=keyboard_check_pressed(vk_left) || keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("A")) || keyboard_check_pressed(ord("D"))
        || (mouse_check_button_pressed(mb_left) && point_in_rectangle(_mx,_my,r.x0,r.y0,r.x1,r.y1));
    if(!press)return false;
    player_model_set(_class,!player_model_is_new(_class));fg_sfx("ui_click");return true;
}
function menu_activate(_choice) {
    if(menu_mode=="boss_test"){boss_test_menu_change(_choice,1);return;}
    fg_sfx(menu_mode=="characters" ? "character_select" : (menu_mode=="levels" ? "game_start" : (menu_mode=="settings" && _choice==7 ? "ui_back" : "ui_click")));
    if (menu_mode=="characters") {
        var names=["Sword","Mage","Ranger"];
        global.selected_character=names[clamp(_choice,0,2)];
        menu_mode="levels"; menu_index=global.selected_level;
    } else if (menu_mode=="levels") {
        global.selected_level=clamp(_choice,0,level_count()-1);
        pending_new_game=false;
        reset_round();
        room_goto(level_room(global.selected_level));
    } else if (menu_mode=="settings") {
        if (_choice==0) render_set_fullscreen(!window_get_fullscreen());
        if (_choice>=1 && _choice<=3) {var volume_keys=["master_volume","music_volume","effects_volume"]; fg_audio_cycle_volume(volume_keys[_choice-1]);}
        if (_choice==4) fg_audio_toggle_background();
        if (_choice==5) vfx_quality_cycle();
        if (_choice==6) light_flash_toggle();
        if (_choice==7) {menu_mode="main"; menu_index=0;}
    } else {
        if (_choice==0) {menu_mode="characters"; menu_index=0; pending_new_game=true;}
        if (_choice==1) {menu_mode="settings"; menu_index=0;}
        if (_choice==2) game_end();
        var main_label=menu_labels("main")[_choice];
        if (main_label=="Testmodus" && boss_test_enabled()) {menu_mode="boss_test";menu_index=0;boss_test_settings();}
        if (string_pos("Review-Center",main_label)==1 && review_enabled()) {menu_mode="review";review_center_open();}
    }
}
function round_menu_labels() {
    if (global.game_over) return review_active() ? ["Szenario neu starten","Zurueck zum Review-Center"] : ["Neustart","Zurueck zum Hauptmenue"];
    if (review_active() && !global.settings_active) return review_pause_labels();
    if (global.settings_active) return ["Vollbild: Ein/Aus","Gesamtlautstaerke","Musik","Effekte","Ton im Hintergrund abspielen","Effektqualitaet","Lichtblitze","Zurueck zur Runde","Zurueck zum Titelbildschirm"];
    return ["Weiter","Neues Spiel","Einstellungen","Zurueck zum Titelbildschirm","Beenden"]; // talents and equipment are tabs (scripts/pause_tabs)
}
function round_menu_activate(_choice) {
    fg_sfx("ui_click");
    if (global.settings_active && !global.game_over) {
        if (_choice==0) render_set_fullscreen(!window_get_fullscreen());
        if (_choice>=1 && _choice<=3) {var volume_keys=["master_volume","music_volume","effects_volume"]; fg_audio_cycle_volume(volume_keys[_choice-1]);}
        if (_choice==4) fg_audio_toggle_background();
        if (_choice==5) vfx_quality_cycle();
        if (_choice==6) light_flash_toggle();
        if (_choice==7) {fg_sfx("ui_back"); global.settings_active=false; global._pause_index=0;}
        if (_choice==8) round_end_to_title();
        return;
    }
    var action=round_menu_labels()[_choice];
    if (review_active() && action!="Weiter" && string_pos("Talente",action)!=1 && action!="Einstellungen") {review_pause_activate(action);return;}
    if (action=="Weiter") {
        instance_activate_all(); global.game_paused=false; global.normal_pause_active=false; global.pause_initialized=false;
        if (instance_exists(ObjectPlayer)) ObjectPlayer.mouse_move_armed=false; ObjectPlayer.menu_input_guard=1;
    } else if (action=="Einstellungen") {global.settings_active=true; global._pause_index=0;}
    else if (string_pos("Talente",action)==1) pause_tab_set(1); // review list: jump to the talent tab
    else if (action=="Neustart" || action=="Neues Spiel") {fg_sfx("game_start"); instance_activate_all(); reset_round(); room_restart();}
    else if(action=="Beenden") game_end();
    else round_end_to_title();
}
function round_end_to_title() {
    element_save(); // elemental stock collected in this run (real game only; test sessions never write)
    boss_test_end();review_end();
    fg_sfx("ui_back");
    instance_activate_all(); reset_round(); global.round_active=false; room_goto(RoomMenu);
}
function round_menu_step() {
    review_pause_tick();
    if(review_feedback_active()){review_feedback_step();return;} // verdict dialog owns keyboard and mouse while open
    var previous_index=global._pause_index;
    var labels=round_menu_labels(), count=array_length(labels), pausing=!global.game_over && !global.settings_active, ui=pausing ? pause_geometry() : menu_geometry(count), pitch=pausing ? pause_row_pitch(count) : 62;
    if (keyboard_check_pressed(vk_up)) global._pause_index=(global._pause_index+count-1) mod count;
    if (keyboard_check_pressed(vk_down)) global._pause_index=(global._pause_index+1) mod count;
    var hover=-1, mx=device_mouse_x_to_gui(0),my=device_mouse_y_to_gui(0);
    for(var i=0;i<count;i++) if(point_in_rectangle(mx,my,ui.x,ui.y+i*pitch,ui.x+ui.w,ui.y+i*pitch+ui.h)) hover=i;
    if (hover>=0) global._pause_index=hover;
    if (pausing) pause_tabs_step(); // tab bar and the open tab (overview, talents, equipment)
    fg_audio_hover(previous_index,global._pause_index);
    if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space) || (mouse_check_button_pressed(mb_left) && hover>=0)) round_menu_activate(global._pause_index);
}
function round_menu_draw() {
    var inventory=!global.game_over && !global.settings_active;
    var labels=round_menu_labels(),ui=inventory ? pause_geometry() : menu_geometry(array_length(labels)),pitch=inventory ? pause_row_pitch(array_length(labels)) : 62;
    draw_set_alpha(0.88);draw_set_color(make_color_rgb(8,12,21));
    draw_rectangle(0,0,display_get_gui_width(),display_get_gui_height(),false);
    draw_set_alpha(1);draw_set_color(make_color_rgb(239,211,158));draw_set_halign(inventory ? fa_left : fa_center);draw_set_valign(fa_top);
    draw_text(inventory ? 18 : display_get_gui_width()/2,inventory ? 24 : ui.y-46,global.game_over ? (global.level_complete ? dwp_complete_title() : "GAME OVER") : (global.settings_active ? "EINSTELLUNGEN" : "PAUSE"));
    if(global.game_over && global.level_complete)draw_text(display_get_gui_width()/2,ui.y-24,dwp_complete_summary());
    for(var i=0;i<array_length(labels);i++) {
        var yy=ui.y+i*pitch;
        spell_ui_panel(ui.x,yy,ui.w,ui.h,i==global._pause_index);
        draw_set_halign(fa_center);draw_set_valign(fa_middle);
        var label=labels[i];
        if(review_active() && review_is_approve_label(label)) {review_approve_button_draw(ui.x,yy,ui.w,ui.h,label,i==global._pause_index);continue;}
        if(global.settings_active && i>=1 && i<=3) label+=fg_audio_volume_label(i);
        if(global.settings_active && i==4) label+=global.audio_background ? ": Ein" : ": Aus";
        if(global.settings_active && i==5) label+=vfx_quality_label();
        if(global.settings_active && i==6) label+=light_flash_label();
        if(string_width(label)>ui.w-18) {
            draw_set_valign(fa_top);draw_text_ext(ui.x+ui.w/2,yy+6,label,18,ui.w-18);
        } else draw_text(ui.x+ui.w/2,yy+ui.h/2,label);
    }
    draw_set_halign(fa_left);draw_set_valign(fa_top);
    if(inventory) pause_tabs_draw(); // tabs: overview (pause_inventory_draw), talents, equipment
    if(inventory) review_pause_extra_draw();
    if(review_feedback_active()) review_feedback_draw();
}

function combat_area_hit(_x,_y,_radius,_damage,_owner,_burn_time,_burn_dps,_slow_time,_slow_factor,_sid=0) {
    var types=[ObjectMonster,ObjectBossMonster],count=0;
    for(var t=0;t<2;t++) for(var i=0;i<instance_number(types[t]);i++) {
        var e=instance_find(types[t],i);
        if(e.hp<=0 || combat_body_distance(e,_x,_y)>_radius) continue;
        apply_attack_damage(e,_damage,_owner,_sid); count++;
        if(_burn_time>0) {if(e.burn_time<=0 || _burn_dps>=e.burn_dps){e.burn_dps=_burn_dps;e.burn_spell_id=_sid;}e.burn_time=max(e.burn_time,_burn_time);}
        if(_slow_time>0) {e.slow_factor=min(e.slow_time>0 ? e.slow_factor : 1,_slow_factor);e.slow_time=max(e.slow_time,_slow_time);}
    }
    return count;
}
