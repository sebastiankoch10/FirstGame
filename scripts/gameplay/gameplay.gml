/// Independent weapons, movement/contact rules, common menus and bounded effects.
// World camera size in world units: 16:9 like the window, so pixels stay square (was 800x600 = 4:3 stretched to 16:9).
// 960x540 scales by exactly 2 at 1080p. See docs/Design/Technische Architektur.md, R1.
#macro VIEW_W 960
#macro VIEW_H 540
// drawing surface of every level (K67, Visuelles Leitbild 4.5): 2 screen pixels per world unit on Full HD, scaled
// to the window by render_present; the camera still spans VIEW_W x VIEW_H world units
#macro APP_W 1920
#macro APP_H 1080
#macro APP_K 2
function combat_mask() {
    if (!variable_global_exists("body_mask") || !sprite_exists(global.body_mask)) {
        global.body_mask=sprite_duplicate(spr_fg_hero_idle_down);
        // Same physical offsets (-10,-29)..(10,-7) around the foot origin, whatever the art canvas is
        // (was hard-coded 38,59..58,81 for the 96 px frame; the density switch moved the origin to 80,145).
        var ox=sprite_get_xoffset(global.body_mask),oy=sprite_get_yoffset(global.body_mask);
        sprite_collision_mask(global.body_mask,false,2,ox-10,oy-29,ox+10,oy-7,2,0);
    }
    return global.body_mask;
}
function weapon_definition(_class) {
    var w=weapon_definition_base(_class);
    var k=weapon_balance(_class);w.damage=k.damage;w.cooldown=k.cooldown;
    return w;
}
/// Start weapons of the current game (K4 1.12.2026, user targets of 30.11.: auto hits 30-40 % of the damage, all classes
/// about equally fast; bot measurements in QA/data/balance-2026-12-01). +40 % damage for every class; the mage +84 % and a third
/// faster (a new mage dealt a quarter of the sword's auto-hit damage; 56 made her the fastest class from account level
/// 7 on). First values, not played by a person.
function weapon_balance(_class) {
    switch(_class) {
        case "Mage":return {damage:56,cooldown:72}; // 46 from 01.12. (fastest class from account level 7 on); 56 again since 03.12.2026: the ranged classes could not beat the miniboss of minute 5 (K33)
        case "Ranger":return {damage:11,cooldown:18}; // 8 until 03.12.2026 (K33, same reason)
        case "Samurai":return {damage:40,cooldown:60}; // combo 1: one heavy hit per second (user 08.12.2026; 56/96 from 07.12., 28/48 before; scripts/samurai_heavy)
    }
    return {damage:25,cooldown:44};
}
function weapon_definition_base(_class) {
    switch(_class) {
        case "Mage": return {name:"Sternenstab",damage:25,power_scale:1,cooldown:96,range:480,kind:"wand",speed:10};
        case "Ranger": return {name:"Waldbogen",damage:6,power_scale:0.5,cooldown:18,range:580,kind:"bolt",speed:16};
        // Samurai (fourth class, 29.11.2026): own base values since 30.11.2026 (user: every class has its own). The long
        // nodachi hits harder and slower with more reach; the figure is lighter and faster (ObjectPlayer Create). Untested.
        case "Samurai": return {name:"Nodachi",damage:20,power_scale:1.5,cooldown:48,range:136,kind:"sword",speed:0};
        default: return {name:"Schwert",damage:18,power_scale:1.5,cooldown:44,range:116,kind:"sword",speed:0};
    }
}
function player_combat_init() {
    weapon=weapon_definition(global.selected_character);
    weapon_cooldown=0; attack_timer=0; attack_direction=0;
    class_weapon_init();
    boss_root_time=0;boss_poison_time=0;boss_poison_dps=0;boss_poison_tick=0;
    attack_duration=18;sword_combo_active=false;sword_combo_clock=0;sword_combo_event=0;
    spell_area=1;spell_cdr=1;crit_chance=0;crit_damage=1.6;
    fire_bonus=0;cold_bonus=0;storm_bonus=0;armor_flat=0;regen_rate=0;regen_clock=0;pickup_radius=96;
    dodge_timer=0; dodge_cooldown=0; dodge_direction=0; dodge_buffer=0; jump_buffer=0; dodge_ready_flash=0; dodge_was_ready=true; // K76: input buffer and the flash of a ready roll (movement_step)
    mobility_cooldown=0; motion_protected=false;
    mouse_move_armed=false; menu_input_guard=1;
    weapon_haste=0; passive_hp_bonus=0;
    weapon_damage_mult=1;weapon_range_mult=1;extra_hp_bonus=0;weapon_seq=0;weapon_seq_abort=false;weapon_seq_broken=-10;sword_chain_base=0;sword_chain_limit=3;
    heavy_reset(id); // the Samurai's heavy hits (scripts/samurai_heavy)
    __base_max_hp=max_hp;
    health_visible_time=0;last_damage_taken=0;
    jump_time=0;jump_second_used=false;dive_time=0;dive_start_height=0;dodge_elapsed=0;
    hud_hp_trail=hp; hud_damage_hold=0; hud_hit_flash=0;
    player_scale=1; // art is drawn 1:1 since the density switch (was 1.65 with 96 px frames)
    mask_index=combat_mask();
    collision_half_width=11; collision_half_height=12;
    contact_radius=10;slide_iframe_time=0;
}
/// Nearest visible target within _range. A boss within the same range always comes first (user 01.12.2026: in a full
/// horde the automatic attacks of melee and ranged classes never reached the boss): main bosses, minibosses and both
/// twin witches, not their adds. Auto hits, autocast spells and companions all ask here.
function combat_nearest(_pl,_range) {
    var target=noone,best=_range+0.001,boss=noone,boss_best=_range+0.001,focus=true;
    var types=[ObjectMonster,ObjectBossMonster];
    for(var t=0;t<2;t++) {
        for(var i=0;i<instance_number(types[t]);i++) {
            var e=instance_find(types[t],i);
            if (e.hp<=0 || !combat_target_visible(e)) continue;
            var dist=combat_body_distance(e,_pl.x,_pl.y);
            if(focus && dist<boss_best && (t==1 || boss_is_actor(e))){boss_best=dist;boss=e;}
            if (dist<best) {best=dist; target=e;}
        }
    }
    return instance_exists(boss) ? boss : target;
}
function weapon_auto_step() {
    if(global.game_paused || global.game_over || hp<=0)return;
    if (weapon_cooldown>0) weapon_cooldown--;
    if (attack_timer>0) attack_timer--;
    // No auto hit starts in a jump (user 30.11.2026): contact of normal enemies misses a figure in the air, so endless
    // jumping would beat dodging. A swing or shot already under way finishes; the next one starts after landing.
    var airborne=motion_state==player_motion_state.rising || motion_state==player_motion_state.falling;
    if(talent_class_key()!="Samurai")heavy_fx_step(false); // the bands of the other classes' auto hits age (scripts/hit_bands)
    if(weapon.kind!="sword") {if(airborne && class_pending<=0)return;class_weapon_auto_step();return;}
    if(talent_class_key()=="Samurai"){heavy_auto_step(airborne);return;} // one heavy hit per attack (scripts/samurai_heavy)
    if(weapon.kind=="sword") {
        if(sword_combo_active){master_sword_step();return;}
        if(weapon_cooldown>0 || airborne)return;
        var sword_target=combat_nearest(id,weapon.range);
        if(instance_exists(sword_target))master_sword_start(sword_target);
        return;
    }
}

function player_is_protected(_pl) {
    return _pl.motion_state!=player_motion_state.grounded || _pl.dodge_timer>0;
}
/// Enemies block the way (user 08.12.2026: "Gegner sperren den Weg", the hero should get into trouble): a step on foot
/// may not go into an enemy's body. The part of the step toward each touched enemy is taken away, so the hero slides
/// along the horde and a ring of enemies holds him; nothing ever pushes him (he may always step away, also out of one
/// that stands in him). Roll, jump, dive and slide pass through (movement_step calls this only for walking).
/// Bodies: horde_block_r (the two contact radii, a little less, so a blocking enemy still touches).
function horde_block_r(_pl,_e) {return (_pl.contact_radius+_e.contact_radius)*.9;}
function horde_block(_pl,_sx,_sy) {
    var mx=_pl.x-_sx,my=_pl.y-_sy;if(mx==0 && my==0)return;
    if(!variable_global_exists("horde_block_list") || !ds_exists(global.horde_block_list,ds_type_list))global.horde_block_list=ds_list_create();
    var L=global.horde_block_list;ds_list_clear(L);
    collision_circle_list(_pl.x,_pl.y,48,ObjectMonster,false,true,L,false);
    for(var pass=0;pass<2;pass++)for(var i=0;i<ds_list_size(L);i++) {
        var e=L[| i];if(e.object_index!=ObjectMonster || e.hp<=0 || boss_is_actor(e))continue; // also hidden ones: the 3D level draws the horde as billboards; bosses (twin) never block
        var R=horde_block_r(_pl,e),nx=_sx+mx-e.x,ny=_sy+my-e.y,d=point_distance(0,0,nx,ny);
        if(d>=R)continue;
        var ox=_sx-e.x,oy=_sy-e.y,od=point_distance(0,0,ox,oy);if(od<.01){ox=-mx;oy=-my;od=max(.01,point_distance(0,0,ox,oy));} // the normal from the body out to where he stood
        ox/=od;oy/=od;var dot=mx*ox+my*oy;if(dot<0){mx-=dot*ox;my-=dot*oy;} // take away the part of the step into it
    }
    _pl.x=_sx+mx;_pl.y=_sy+my;
}
function player_contact(_pl,_enemy,_reach=43) { // _reach: of a skeleton's blow (the guardians reach further)
    if (global.game_paused || !instance_exists(_enemy) || _enemy.hp<=0) return false;
    // Against ordinary enemies only the roll and the start of a slide protect; a jump does not since 17.12.2026 (user:
    // running through a group must be punished hard). A jump still clears the body of a boss. Checked after the reach:
    // a strike met during the roll is a perfect dodge (Geisterschritt).
    var dodge_now=player_protected_from(_pl),protected_now=dodge_now || (_enemy.object_index==ObjectBossMonster && player_is_protected(_pl));
    if(variable_instance_exists(_enemy,"hit_stun") && _enemy.hit_stun>0)return false;
    var skeleton=variable_instance_exists(_enemy,"master_skeleton") && _enemy.master_skeleton;
    if(skeleton && !_enemy.skeleton_strike)return false;
    if(_enemy.object_index==ObjectBossMonster) {
        var xx=clamp(_pl.x,_enemy.bbox_left,_enemy.bbox_right),yy=clamp(_pl.y-10,_enemy.bbox_top,_enemy.bbox_bottom);
        if(point_distance(_pl.x,_pl.y-10,xx,yy)>_pl.contact_radius) return false;
    } else if (point_distance(_pl.x,_pl.y-10,_enemy.x,_enemy.y-10)>(skeleton ? _reach : _pl.contact_radius+_enemy.contact_radius)) return false;
    spell_event_touch(_pl,_enemy); // Dornenwall
    if(protected_now){if(dodge_now)spell_event_perfect_dodge(_pl);return false;}
    if(variable_instance_exists(_enemy,"contact_next") && global.round_seconds<_enemy.contact_next) return false;
    // Burst cap for ordinary enemies: bosses, their attacks and hazards of the world are never capped.
    var amount=_enemy.damage,capped=_enemy.object_index!=ObjectBossMonster;
    if(variable_instance_exists(_enemy,"weak_until") && _enemy.weak_until>global.round_seconds)amount*=.7; // weakened by the broken life shield
    if(capped){amount=min(max(amount,_pl.max_hp*hurt_config().normal),contact_burst_left(_pl));if(amount<=0)return false;}
    fm_hit_by(_enemy); // the shield abilities answer who strikes (scripts/form_schild)
    if(!player_receive_damage(_pl,amount,"ground",capped ? min(hurt_config().normal,amount/max(1,_pl.max_hp)) : 0,_enemy.object_index==ObjectBossMonster ? "Boss im Nahkampf" : (elite_is(_enemy) ? "Elite im Nahkampf" : "Gegner im Nahkampf"))) return false; // armour cannot push an ordinary hit below its floor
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
/// Small core in the middle of the hero's body (Leitbild G4, user 09.12.2026): flying shots hit only this point, plus
/// at most 4 px of their own size; the body from feet to head (player_body_hit) is for everything else.
#macro PLAYER_CORE_R 4
/// Height of the core above the feet (2D convention: up is -y). Every hostile shot flies at this height (spawned
/// PLAYER_CORE_H above its shooter's feet, aimed at the core), so in the 3D level it stands upright PLAYER_CORE_H above
/// its ground point (b.x, b.y+PLAYER_CORE_H).
#macro PLAYER_CORE_H 34
function player_core(_pl) {return {x:_pl.x,y:_pl.y-PLAYER_CORE_H-(variable_instance_exists(_pl,"jump_height") ? _pl.jump_height : 0)};}
/// Does a shot moving from (_x0,_y0) to (_x1,_y1) touch the core? In a jump the core column from the standing core up
/// to the raised one counts (G4: jumping dodges nothing).
function player_core_hit(_pl,_x0,_y0,_x1,_y1,_radius) {
    var jh=variable_instance_exists(_pl,"jump_height") ? max(0,_pl.jump_height) : 0,cy=_pl.y-PLAYER_CORE_H,r=min(_radius,4)+PLAYER_CORE_R;
    if(jh<=0)return boss_point_segment_distance(_pl.x,cy,_x0,_y0,_x1,_y1)<=r;
    return seg_seg_distance(_x0,_y0,_x1,_y1,_pl.x,cy,_pl.x,cy-jh)<=r;
}
/// Shortest distance between the segments AB and CD.
function seg_seg_distance(_ax,_ay,_bx,_by,_cx,_cy,_dx,_dy) {
    var d1=(_bx-_ax)*(_cy-_ay)-(_by-_ay)*(_cx-_ax),d2=(_bx-_ax)*(_dy-_ay)-(_by-_ay)*(_dx-_ax);
    var d3=(_dx-_cx)*(_ay-_cy)-(_dy-_cy)*(_ax-_cx),d4=(_dx-_cx)*(_by-_cy)-(_dy-_cy)*(_bx-_cx);
    if(((d1>0 && d2<0) || (d1<0 && d2>0)) && ((d3>0 && d4<0) || (d3<0 && d4>0)))return 0;
    return min(boss_point_segment_distance(_ax,_ay,_cx,_cy,_dx,_dy),boss_point_segment_distance(_bx,_by,_cx,_cy,_dx,_dy),
        boss_point_segment_distance(_cx,_cy,_ax,_ay,_bx,_by),boss_point_segment_distance(_dx,_dy,_ax,_ay,_bx,_by));
}
function player_body_hit(_pl,_x0,_y0,_x1,_y1,_radius) {
    var bx=_pl.x,by0=_pl.y-PLAYER_BODY_FOOT,by1=_pl.y-PLAYER_BODY_TOP-(variable_instance_exists(_pl,"jump_height") ? _pl.jump_height : 0),rr=_radius+PLAYER_BODY_R;
    if(max(_x0,_x1)<bx-rr || min(_x0,_x1)>bx+rr || max(_y0,_y1)<by1-rr || min(_y0,_y1)>by0+rr)return false;
    // the path crosses the body axis
    if((_x0-bx)*(_x1-bx)<0){var yy=_y0+(_y1-_y0)*(bx-_x0)/(_x1-_x0);if(yy<=by0 && yy>=by1)return true;}
    return min(boss_point_segment_distance(bx,by0,_x0,_y0,_x1,_y1),boss_point_segment_distance(bx,by1,_x0,_y0,_x1,_y1),
        boss_point_segment_distance(_x0,_y0,bx,by0,bx,by1),boss_point_segment_distance(_x1,_y1,bx,by0,bx,by1))<=rr;
}
/// Orientation line of the player's hit area on the ground (user order 29.11.2026, review picture 5): one thin continuous
/// ellipse around the feet, where ground areas test the figure (bv2_hazard_hit reads x, y-10). No dots, no glow, no
/// particles. The share of the line that a shield passive still covers is drawn in the pale colour of that shield
/// (burst shield from the top clockwise, life shield counter-clockwise); it replaces the dotted shield rings and the
/// equipment aura, which read like markers.
function player_hit_outline_draw(_pl) {
    if(_pl.hp<=0)return;
    var cx=round(_pl.x)+.5,cy=round(_pl.y)-7.5,rx=PLAYER_BODY_R+3,ry=6,n=36,base=make_color_rgb(236,228,204),k1=0,k2=0,c1=base,c2=base;
    if(variable_instance_exists(_pl,"pv3") && is_struct(_pl.pv3)) {
        var st=_pl.pv3;
        if(st.burst.max>0){k1=round(clamp(st.burst.cur/st.burst.max,0,1)*n);c1=merge_color(vfx_palette(4)[1],c_white,.45);}
        if(st.life.max>0){k2=round(clamp(st.life.cur/st.life.max,0,1)*n);c2=merge_color(vfx_palette(6)[1],c_white,.45);}
    }
    var al=_pl.jump_height>0 ? .3 : .55;
    draw_primitive_begin(pr_linestrip);
    for(var i=0;i<=n;i++) {
        var col=i<k1 ? c1 : (i>=n-k2 ? c2 : base),ang=90-i*360/n;
        draw_vertex_colour(cx+lengthdir_x(rx,ang),cy+lengthdir_y(ry,ang),col,(col==base ? al : min(1,al+.3)));
    }
    draw_primitive_end();draw_set_alpha(1);draw_set_color(c_white);
}
/// How long the hero blinks red after a hit, in seconds (user 09.12.2026: "rot blinken wie in Mario"; there are no
/// invulnerable frames after ordinary hits, so a crowd keeps him blinking while it hurts him).
#macro PLAYER_HURT_BLINK .6
/// Least share of the hero's maximum life a hit takes after armour and damage reduction (user 09.12.2026: one could stand
/// in the horde from the start; "teilweise prozentual"). A floor, not a sum: early hits keep their own, higher value.
/// Shields still absorb. Crowd: ordinary enemies together at most loot_config().contact_burst_share per window.
function hurt_config() {static c={normal:.07,bullet:.10,heavy:.25,boss_strike:.20};return c;}
/// Last hits on the hero for the death recap (playtest 09.12.2026: "die Ursache war nicht zu erkennen"): _src names the
/// attack for the player; the lethal hit and the hits of the two seconds before it show after a lost life and at the end.
function hurt_log_add(_pl,_src,_taken) {
    if(!variable_global_exists("hurt_log") || !is_array(global.hurt_log))global.hurt_log=[];
    array_push(global.hurt_log,{src:_src,share:_taken/max(1,_pl.max_hp),t:current_time});
    if(array_length(global.hurt_log)>12)array_delete(global.hurt_log,0,1);
}
function hurt_lethal_note(_pl,_src,_taken) {
    var n=0,sum=0,H=variable_global_exists("hurt_log") && is_array(global.hurt_log) ? global.hurt_log : [];
    for(var i=0;i<array_length(H)-1;i++)if(current_time-H[i].t<=2000){n++;sum+=H[i].share;} // the lethal hit is the last entry
    global.hurt_lethal={src:_src,share:_taken/max(1,_pl.max_hp),before:n,before_share:sum};
    show_debug_message("[death] "+hurt_lethal_text()+" | "+string(debug_get_callstack(5)));
}
/// Name of a hazard for the death recap: the boss and its running attack, the known enemy areas, else a plain word
/// (the internal kind only goes to the [death] line of the output).
function hurt_hazard_name(_h,_by_boss) {
    if(_h.kind=="elite_slam")return "Sprung einer Elite";
    if(_by_boss){var b=_h.owner,n=variable_instance_exists(b,"boss_data") ? b.boss_data.name : "Boss";
        if(variable_instance_exists(b,"dragon_enabled") && b.dragon_enabled && variable_instance_exists(b,"boss_cast") && is_string(b.boss_cast)){var a=dragon_pattern_label(b.boss_cast);if(a!=b.boss_cast)return n+": "+a;}
        return n;}
    switch(_h.kind){case "forest_fairy":return "Waldfee";case "forest_wisp":return "Irrwisch";case "elite_frost":return "Frostspur einer Elite";}
    if(string_pos("elite",_h.kind)==1)return "Gift einer Elite";
    return "Gefahrenflaeche";
}
/// "Schwerer Hieb (140 % der Lebenspunkte), davor 3 Treffer in 2 s (45 %)"; _short without the hits before (head of the pause);
/// empty before the first death of the run.
function hurt_lethal_text(_short=false) {
    if(!variable_global_exists("hurt_lethal") || !is_struct(global.hurt_lethal))return "";
    var L=global.hurt_lethal,t=L.src+" ("+string(round(L.share*100))+" % der Lebenspunkte)";
    if(L.before>0 && !_short)t+=", davor "+string(L.before)+" Treffer in 2 s ("+string(round(L.before_share*100))+" %)";
    return t;
}
function player_receive_damage(_pl,_amount,_height="ground",_floor=0,_src="Treffer") {
    if(variable_global_exists("boss_test") && global.boss_test.active && global.boss_test.invulnerable)return false;
    if(dev_cheats().god)return false; // test helper of the options tab
    if(global.game_paused || global.game_over || !instance_exists(_pl) || _pl.hp<=0 || _amount<=0) return false;
    if(player_protected_from(_pl,_height)){spell_event_perfect_dodge(_pl);return false;} // Geisterschritt
    if(variable_instance_exists(_pl,"guard_time") && _pl.guard_time>0) return false; // Ueberlebenswille: short invulnerability after the saved hit
    _amount=max(1,_amount-_pl.armor_flat);
    _amount*=spell_variant_damage_taken(_pl); // Eispanzer, Geisterpakt (choice ranks, scripts/spell_variants)
    if(!variable_instance_exists(_pl,"hud_hp_trail")) _pl.hud_hp_trail=_pl.hp;
    _pl.hud_hp_trail=max(_pl.hud_hp_trail,_pl.hp);
    combo_on_hit(_pl); // any hit clears the flawless charges, also one a shield takes (02.12.2026)
    var dealt=_amount*(1-_pl.damage_reduction);if(_floor>0)dealt=max(dealt,_pl.max_hp*_floor); // the floor of hurt_config
    var hp_before=_pl.hp,taken=pv3_absorb(_pl,dealt); // shields (passives 302 / 303) take what armour let through
    _pl.hp=max(0,_pl.hp-taken);pv3_after_damage(_pl);if(taken>0){hurt_log_add(_pl,_src,taken);run_totals().hits_taken++;weapon_seq_break(_pl);} // damage ends the auto-hit flow (talents.gml)
    if(_pl.armor_flat>0 || _pl.damage_reduction>0)fx_ward_flash(_pl);
    _pl.last_damage_taken=hp_before-_pl.hp;_pl.health_visible_time=3;
    fg_sfx("player_hit");
    _pl.hud_damage_hold=0.25; _pl.hud_hit_flash=0.2; _pl.hurt_blink=PLAYER_HURT_BLINK; // the figure blinks red (ObjectPlayer Draw)
    // Ordinary hits do not grant global invulnerability; attackers own their cooldown.
    // medium talent node Ueberlebenswille: once per run a lethal hit leaves 1 life and 1.5 s without damage
    if(_pl.hp<=0 && talent_stat("last_stand")>0 && !(variable_instance_exists(_pl,"last_stand_used") && _pl.last_stand_used)) {
        _pl.last_stand_used=true;_pl.hp=1;_pl.guard_time=1.5;
        feedback_toast_add("Ueberlebenswille!",make_color_rgb(242,206,120));fg_sfx("spell_upgrade");
    }
    if(_pl.hp<=0)hurt_lethal_note(_pl,_src,taken); // death recap (run_life_banner, run_end_draw)
    if(_pl.hp<=0 && run_life_lost(_pl))return true; // three lives (scripts/run_lives): a life left, the run goes on
    if(_pl.hp<=0) {_pl.death_time=current_time;fg_audio_stop_effects(); fg_sfx("game_over"); fg_music_set("none"); element_save(); savegame_run_end("death"); global.game_over=true; global.game_paused=true; global._pause_index=0;}
    return true;
}
function effect_add(_x,_y,_radius,_color,_life,_style="") {
    if(_style=="icewave")light_own(_x,_y,max(80,_radius*1.4),_color,.45,.3); // the frost nova's wave carries its own light tones
    else if(_style=="fire")light_own(_x,_y,max(80,_radius*1.6),_color,.6,min(.35,_life/60)); // compact explosion light (user 04.12.2026)
    else light_pulse(_x,_y,max(90,_radius*2.8),_color,0.95,min(0.45,_life/60));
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
/// View rectangle of the enemy draw and separation, computed once per frame by the controller (order 02.12.2026:
/// twice the horde; the profile showed every enemy drawn and separated each frame, also far outside the view).
global.enemy_cull={left:-1000000000,top:-1000000000,right:1000000000,bottom:1000000000};
global.enemy_shadow_spr=-2;global.enemy_shadow_col=make_color_rgb(5,10,20);
function enemy_cull_step() {global.enemy_cull=combat_view_rect(-96);global.enemy_shadow_spr=-2;} // shadow sprite: looked up by the first enemy drawn
/// Outside the drawing area (global.enemy_cull: the view plus 96, where ObjectMonster Draw stops drawing) a plain walker
/// thinks every second frame with a doubled step (user 15.12.2026: "ferne Gegner koennten seltener rechnen"): 0 = it rests
/// this frame, 2 = it moves two frames' worth, 1 = every frame. ObjectMonster Step tests the area itself (cheap, most
/// enemies are inside) and asks this only for enemies outside it. Every frame still: elites, heavy strikes, guards and
/// guardians, the forest roles (casters and the snake), and any enemy that attacks, is stunned, hurt or pushed, or while
/// an ability steers the horde (spell_enemy_goal).
function enemy_step_k() {
    if(self.elite || foe_heavy_on || guardian_kind!="" || forest_role!="" || hit_stun>0 || monster_hurt_timer>0 || knock_vx!=0 || knock_vy!=0 || global.ab3_goal_on)return 1;
    if(self.master_skeleton && skeleton_attacking)return 1;
    far_tick=!far_tick;return far_tick ? 2 : 0;
}
/// Chase the hero for _k frames at once (enemy_step_k: 2 for a far walker every second frame, otherwise 1).
function enemy_pursue(_k=1) {
    if (!instance_exists(ObjectPlayer)) {speed=0; return;}
    // Explicit movement avoids GameMaker integrating speed a second time.
    speed=0;
    var dir=point_direction(x,y,ObjectPlayer.x,ObjectPlayer.y),straight=true;
    if(global.ab3_goal_on){var goal=spell_enemy_goal(id);if(is_struct(goal)){dir=point_direction(x,y,goal.x,goal.y);straight=false;}} // after-image, golem, flight
    if(straight && global.w3_nav_on && object_index==ObjectMonster)dir=w3_nav_dir(id,dir,_k); // 3D level: round the walls to the hero (scripts/world3d)
    var start_x=x,start_y=y;
    enemy_reaction_step(min(0.05,max(0,delta_time/1000000))*_k);
    if(object_index==ObjectMonster && (x!=start_x || y!=start_y))scenery_resolve(id,start_x,start_y); // only a push of the reaction needs it
    start_x=x;start_y=y;
    if(hit_stun>0) {chase_vx=0;chase_vy=0;if(slow_time>0)slow_time--;if(shock_time>0)shock_time--;return;}
    if(self.master_skeleton && skeleton_attacking){chase_vx=0;chase_vy=0;return;}
    var pace=base_move_speed*combat_config().monster_speed*global.horde_speed_k*(slow_time>0 ? slow_factor : 1)*(shock_time>0 ? 0.8 : 1);
    // outside the view the horde rushes in (user 04.12.2026: "so richtig in die Mitte zu mir geschoben")
    if(object_index==ObjectMonster){var cv=global.enemy_cull;if(!(x>cv.left && x<cv.right && y>cv.top && y<cv.bottom))pace*=horde_config().rush;}
    var dx=lengthdir_x(pace,dir), dy=lengthdir_y(pace,dir);
    if (object_index==ObjectMonster) {
        // Separation every second frame in view and every fourth outside it (order 02.12.2026, twice the horde);
        // the stored push acts every frame and the low-pass below hides the step. separation_phase spreads the work.
        separation_phase+=_k; // a far walker counts two frames per call: still every fourth frame
        var cr=global.enemy_cull;
        if(separation_phase mod ((x>cr.left && x<cr.right && y>cr.top && y<cr.bottom) ? 2 : 4)<_k) {
            // One shared list, cleared per query (same contents and order as a fresh list, no allocation per enemy and frame).
            if(!variable_global_exists("enemy_neighbors") || !ds_exists(global.enemy_neighbors,ds_type_list))global.enemy_neighbors=ds_list_create();
            var neighbors=global.enemy_neighbors;ds_list_clear(neighbors);
            var sp=horde_config().spacing; // 24 until 04.12.2026 (user: a little more room between enemies)
            collision_circle_list(x,y,sp+6,ObjectMonster,false,true,neighbors,false);
            var nx=0,ny=0;
            for(var i=0;i<ds_list_size(neighbors);i++) {
                var e=neighbors[| i];
                var dist=point_distance(x,y,e.x,e.y);
                if (e.id!=id && dist<sp) {
                    var away=dist>0.01 ? point_direction(e.x,e.y,x,y) : separation_angle;
                    nx+=lengthdir_x((sp-dist)/sp,away); ny+=lengthdir_y((sp-dist)/sp,away);
                }
            }
            sep_x=nx;sep_y=ny;
        }
        var sx=sep_x,sy=sep_y;
        var push=point_distance(0,0,sx,sy);
        if (push>0) {dx+=sx/push*min(push*0.12,pace*0.3); dy+=sy/push*min(push*0.12,pace*0.3);}
    }
    // Low-pass the pursuit vector to avoid abrupt reversal/separation jitter.
    var lp=_k>1 ? .3916 : .22; // two frames of the low-pass: 1-(1-.22)^2
    chase_vx=lerp(chase_vx,dx,lp); chase_vy=lerp(chase_vy,dy,lp);
    // the hero's body blocks the horde as theirs block him (user 08.12.2026): at his body an enemy stops going further
    // in, so they stand around him in a ring (horde_block)
    if(object_index==ObjectMonster){var P=ObjectPlayer,ex=x-P.x,ey=y-P.y,ed=point_distance(0,0,ex,ey);
        if(ed<horde_block_r(P,id)+2 && ed>.01){ex/=ed;ey/=ed;var dot=chase_vx*ex+chase_vy*ey;if(dot<0){chase_vx-=dot*ex;chase_vy-=dot*ey;}}}
    x=clamp(x+chase_vx*_k,12,room_width-12); y=clamp(y+chase_vy*_k,12,room_height-12);
    // every enemy respects the same footprints as the player
    if(object_index==ObjectMonster)scenery_resolve(id,start_x,start_y);
    if(array_length(global.spell_pillars)>0)spell_pillars_push(id); // ice pillars of the frost nova stand like walls
    if (slow_time>0) slow_time=max(0,slow_time-_k);
    if (shock_time>0) shock_time=max(0,shock_time-_k);
}
function enemy_draw(_scale,_boss) {
    // Status illumination is batched by atmosphere_draw, without per-enemy blend passes.
    draw_set_alpha(1);
    // graphics overhaul: one soft sprite. fx_soft_shadow inline (perf 02.12.2026): same sprite, size, colour and strength.
    if(level_actor_room() && !global.w3_draw) { // 3D level: all shadows of the horde in one pass on the floor (w3_shadow_pass)
        var ss=global.enemy_shadow_spr;if(ss==-2){var sp=fx_soft_sprite();ss=(vfx_quality()==0 || !sprite_exists(sp)) ? -1 : sp;global.enemy_shadow_spr=ss;}
        if(ss>=0)draw_sprite_ext(ss,0,round(x-3),round(y+2),.525*_scale,.1875*_scale,0,global.enemy_shadow_col,.468);else fx_soft_shadow(x-3,y+2,14*_scale,5*_scale,.36);
    }
    if(ENEMY_MOTION_ENABLED)enemy_motion_offset();else{motion_dx=0;motion_dy=0;} // species movement identity (level_worlds), allocation-free
    var art=art_px>0 ? art_px : (skeleton_baked ? monster_scale : 1),st=burn_time>0 || slow_time>0 || shock_time>0; // monster_art_div inline; tint only with a status
    // Whole-body state (user 05.12.2026: "komplett blau ... dass ich sehe, der Mob ist eingefroren"): a spell state colours
    // the whole body in its element, frozen enemies are ice and hold their frame; the finishing hit that uses the state
    // up flashes it white and swells the body for 0.22 s (scripts/reactions rx_trigger_fx). Fields: ObjectMonster Create.
    var now=global.round_seconds,frz=rx_frozen_look(id); // a slow alone is no ice (user 08.12.2026)
    var sd=frz ? 1 : (rx_until>now ? rx_el : -1),pop=rx_pop>now ? (rx_pop-now)/.22 : 0,img=image_index;
    if(pop>0 && sd<0)sd=rx_pop_el;
    if(frz){if(frz_img<0)frz_img=image_index;img=frz_img;}else frz_img=-1;
    var sh=sd>=0 && rx_status_shader_begin(sd,pop>0 ? pop : rx_status_pulse(sd,particle_phase)),k=1+.12*pop;
    if(art_px>0)paint_begin(); // a painted horde is filtered (Visuelles Leitbild 4.5)
    draw_sprite_ext(sprite_index,img,x+motion_dx,y+motion_dy,_scale/art*image_xscale*k,_scale/art*image_yscale*k,0,hurt_flash_timer>0 ? make_color_rgb(255,200,170) : ((st && sd<0) ? element_tint(id) : c_white),1);
    if(art_px>0)paint_end();
    if(sh)shader_reset();
    var w=_boss ? 76 : 38, h=_boss ? 8 : 5;
    var yy=y-40*_scale;
    if(!_boss && hp<max_hp) { // once hurt, the bar stays (playtest 09.12.2026; it used to fade half a second after the last hit)
    draw_set_color(make_color_rgb(9,14,21)); draw_rectangle(x-w/2-2,yy-2,x+w/2+2,yy+h+2,false);
    draw_set_color(make_color_rgb(172,153,105)); draw_rectangle(x-w/2-2,yy-2,x+w/2+2,yy+h+2,true);
    draw_set_color(make_color_rgb(56,37,44)); draw_rectangle(x-w/2,yy,x+w/2,yy+h,false);
    draw_set_color(_boss ? make_color_rgb(222,103,72) : make_color_rgb(107,196,115));
    if (hp>0) draw_rectangle(x-w/2,yy,x-w/2+w*clamp(hp/max_hp,0,1),yy+h,false);
    }
    // Bounded, deterministic pixel particles: no per-enemy particle system allocations (none without a status).
    if(!st){draw_set_color(c_white);return;}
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
        case "characters": return ["Held","Arkanistin","Waldlaeufer","Samurai"]; // "Held" since 03.12.2026 (user: the hero with the morning star replaced the Schwertmeister)
        case "levels": return level_names();
        case "settings": return ["Vollbild: Ein/Aus","Gesamtlautstaerke","Musik","Effekte","Ton im Hintergrund abspielen","Effektqualitaet","Lichtblitze","Zurueck zum Titelbildschirm"];
        case "boss_test":return boss_test_menu_labels();
        case "new_confirm":return ["Gespeicherten Lauf verwerfen","Zurueck"]; // K74: a new game would replace the saved run
        case "credits":return ["Zurueck"];
        default: {
            // the entries are found by their label (K74: "Spiel fortsetzen" stands first while a run is saved)
            var l=["Neues Spiel","Talente","Einstellungen","Musik und Lizenzen","Spielstand wechseln","Beenden"];
            if(run_resume_exists())array_insert(l,0,"Spiel fortsetzen");
            if(boss_test_enabled())array_push(l,"Testmodus","Talentbaum-Entwurf"); // the editor of the tree layout (scripts/talent_tree_v4)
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
function menu_activate(_choice) {
    if(menu_mode=="boss_test"){boss_test_menu_change(_choice,1);return;}
    fg_sfx(menu_mode=="characters" ? "character_select" : (menu_mode=="levels" ? "game_start" : (menu_mode=="settings" && _choice==7 ? "ui_back" : "ui_click")));
    if (menu_mode=="characters") {
        var names=["Sword","Mage","Ranger","Samurai"];
        global.selected_character=names[clamp(_choice,0,3)];
        menu_mode="levels"; menu_index=global.selected_level;
    } else if (menu_mode=="levels") {
        if(!campaign_unlocked(clamp(_choice,0,level_count()-1))){fg_sfx("ui_back");title_note("Erst den Endboss von "+level_def(clamp(_choice,0,level_count()-1)-1).label+" besiegen");return;}
        global.selected_level=clamp(_choice,0,level_count()-1);
        pending_new_game=false;
        reset_round();
        room_goto(level_room(global.selected_level));
    } else if (menu_mode=="new_confirm") {
        if (_choice==0) {run_resume_delete(); title_note("Gespeicherter Lauf verworfen"); menu_mode="characters"; menu_index=title_class_index(); pending_new_game=true;}
        else {menu_mode="main"; menu_index=title_main_index("Neues Spiel");}
    } else if (menu_mode=="credits") {
        menu_mode="main"; menu_index=title_main_index("Musik");
    } else if (menu_mode=="settings") {
        if (_choice==0) render_set_fullscreen(!window_get_fullscreen());
        if (_choice>=1 && _choice<=3) {var volume_keys=["master_volume","music_volume","effects_volume"]; fg_audio_cycle_volume(volume_keys[_choice-1]);}
        if (_choice==4) fg_audio_toggle_background();
        if (_choice==5) vfx_quality_cycle();
        if (_choice==6) light_flash_toggle();
        if (_choice==7) {menu_mode="main"; menu_index=title_main_index("Einstellungen");}
    } else {
        var main_label=menu_labels("main")[_choice];
        if (main_label=="Spiel fortsetzen") run_resume_start();
        else if (main_label=="Neues Spiel") {
            if (run_resume_exists()) {menu_mode="new_confirm"; menu_index=1;} // ask first: the saved run would be lost
            else {menu_mode="characters"; menu_index=title_class_index(); pending_new_game=true;}
        }
        else if (main_label=="Musik und Lizenzen") {menu_mode="credits"; menu_index=0;}
        else if (main_label=="Talente") title_talents_open();
        else if (main_label=="Einstellungen") {menu_mode="settings"; menu_index=0;}
        else if (main_label=="Spielstand wechseln") {menu_mode="slots"; menu_index=savegame_state().slot-1;}
        else if (main_label=="Beenden") game_end();
        if (main_label=="Testmodus" && boss_test_enabled()) {menu_mode="boss_test";menu_index=0;boss_test_settings();}
        if (main_label=="Talentbaum-Entwurf" && boss_test_enabled()) {menu_mode="talent_editor";tte_open();}
        if (string_pos("Review-Center",main_label)==1 && review_enabled()) {menu_mode="review";review_center_open();}
    }
}
function round_menu_labels() {
    if (global.game_over) return review_active() ? ["Szenario neu starten","Zurueck zum Review-Center"] : (campaign_next_available() ? ["Naechstes Level","Neustart","Zurueck zum Hauptmenue"] : ["Neustart","Zurueck zum Hauptmenue"]);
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
    } else if (action=="Einstellungen") pause_tab_set(PAUSE_TAB_OPTIONS); // settings are the options tab since 29.11.
    else if (string_pos("Talente",action)==1) pause_tab_set(PAUSE_TAB_TALENTS); // review list: jump to the talent tab
    else if (action=="Neustart" || action=="Neues Spiel") {fg_sfx("game_start"); instance_activate_all(); savegame_run_end("abort"); run_resume_delete(); if(test_restart())return; reset_round(); room_restart();} // a new start drops the saved run (K74)
    else if (action=="Naechstes Level") {fg_sfx("game_start"); instance_activate_all(); global.selected_level=min(global.selected_level+1,level_count()-1); reset_round(); level_enter(global.selected_level);}
    else if(action=="Beenden") game_end();
    else round_end_to_title();
}
function round_end_to_title() {
    // a run that is left is kept for "Spiel fortsetzen" (K74, scripts/run_resume); what was collected is on the account
    // already (user 30.11.2026). A run that cannot be kept (test mode, after its end) counts like a death.
    if(run_resume_suspend())title_note("Lauf gespeichert: im Titel mit \"Spiel fortsetzen\" weiterspielen");
    else {
        var left=savegame_run_end("abort");
        if(is_struct(left) && left.counts && left.xp>0)title_note("Lauf gutgeschrieben: +"+mv3_number(left.xp)+" Erfahrung"+(left.points>0 ? ", +"+string(left.points)+" Talentpunkt"+(left.points>1 ? "e" : "") : ""));
    }
    boss_test_end();review_end();
    fg_sfx("ui_back");
    instance_activate_all(); reset_round(); global.round_active=false; room_goto(RoomMenu);
}
function round_menu_step() {
    review_pause_tick();
    if(global.game_over)run_end_step(); // animation of the end screen (scripts/savegame)
    if(review_feedback_active()){review_feedback_step();return;} // verdict dialog owns keyboard and mouse while open
    var previous_index=global._pause_index;
    var labels=round_menu_labels(), count=array_length(labels), pausing=!global.game_over && !global.settings_active;
    if (keyboard_check_pressed(vk_up) || (pad_pressed("up") && pad_state().snap==0)) global._pause_index=(global._pause_index+count-1) mod count;
    if (keyboard_check_pressed(vk_down) || (pad_pressed("down") && pad_state().snap==0)) global._pause_index=(global._pause_index+1) mod count; // on the talent tree the d-pad jumps between orbs
    var hover=-1, mx=ui_mx(),my=ui_my();
    for(var i=0;i<count;i++){var r=pause_button_rect(i,count);if(point_in_rectangle(mx,my,r.x,r.y,r.x+r.w,r.y+r.h)) hover=i;}
    // In the tab menu the pad's A is a click (orbs, items, buttons); in the plain lists (game over, settings) it confirms.
    var click=(mouse_check_button_pressed(mb_left) || (pausing && pad_pressed("click"))) && hover>=0;
    if (hover>=0 && (ui_pointer_moved() || click)) global._pause_index=hover; // a resting pointer does not undo the arrow keys / d-pad
    if (pausing) pause_tabs_step(); // tab bar and the open tab
    fg_audio_hover(previous_index,global._pause_index);
    var keys=keyboard_check_pressed(vk_enter) || (keyboard_check_pressed(vk_space) && !(pausing && pause_tab_get()==PAUSE_TAB_TALENTS)) || (!pausing && pad_pressed("confirm"));
    if (keys || click) round_menu_activate(global._pause_index);
}
function round_menu_draw() {
    var pausing=!global.game_over && !global.settings_active,labels=round_menu_labels(),count=array_length(labels);
    // the game lies blurred behind it (K75, uk_backdrop_wanted); a light veil keeps the cards apart from it
    draw_set_alpha(uk_backdrop_wanted() ? .3 : .82);draw_set_color(make_color_rgb(8,12,21));
    draw_rectangle(0,0,display_get_gui_width(),display_get_gui_height(),false);draw_set_alpha(1);
    if(pausing) pause_tabs_draw(); // frame, title, tabs and the open tab (scripts/pause_tabs, scripts/menu_v3)
    else {
        var ui=menu_geometry(count),gw=display_get_gui_width(),won=global.game_over && global.level_complete;
        uk_begin(true);
        uk_textm(gw/2,ui.y-34,global.game_over ? (won ? dwp_complete_title() : "GAME OVER") : "EINSTELLUNGEN",UKF_HEAD,26,global.game_over && !won ? UK_HP : UK_TX,1,1,.06);
        if(won)uk_textm(gw/2,ui.y-12,dwp_complete_summary(),UKF_BODY,13,UK_TX2,1,1);
        uk_end();draw_set_halign(fa_left);draw_set_valign(fa_top);
        if(global.game_over)run_end_draw(); // what the run brought in: particles into the crystals, experience, talent points
    }
    for(var i=0;i<count;i++) {
        var r=pause_button_rect(i,count),label=labels[i],sel=i==global._pause_index;
        if(review_active() && review_is_approve_label(label) && pausing) {review_approve_button_draw(r.x,r.y,r.w,r.h,label,sel);continue;}
        if(global.settings_active && i>=1 && i<=3) label+=fg_audio_volume_label(i);
        if(global.settings_active && i==4) label+=global.audio_background ? ": Ein" : ": Aus";
        if(global.settings_active && i==5) label+=vfx_quality_label();
        if(global.settings_active && i==6) label+=light_flash_label();
        if(pausing && !review_active()) {mv3_button(r.x,r.y,r.w,r.h,pause_button_label(label),i==0 ? 2 : (sel ? 1 : 0),.95);continue;}
        mv3_button(r.x,r.y,r.w,r.h,label,sel ? 2 : 0,.95); // run end, settings and the review pause: the buttons of concept C
    }
    draw_set_halign(fa_left);draw_set_valign(fa_top);
    if(pausing) review_pause_extra_draw();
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
/// Test helpers of the pause menu (options tab, user order 29.11.2026): invulnerable, every hit kills, extra talent
/// points. Session only: never saved, off after a restart of the game; the HUD shows a badge while one is on.
function dev_cheats() {
    if(!variable_global_exists("dev_cheat") || !is_struct(global.dev_cheat))global.dev_cheat={god:false,oneshot:false,points:0};
    return global.dev_cheat;
}
/// Give (or take back) test talent points. They live in the run only and never reach the saved talent ranks.
function dev_cheat_points(_amount) {
    var c=dev_cheats();
    if(_amount>0){c.points+=_amount;global.talent_points+=_amount;return;}
    // take back: refund everything, then remove all test points again
    talent_respec();
    global.talent_points=max(0,global.talent_points-c.points);c.points=0;
    global.talent_points_meta=min(global.talent_points_meta,global.talent_points);
}
