/// Central encounter schedule and reusable, bounded boss attack components.
/// Life of every boss, main and mini, against the values below (user 06.12.2026: the fight lasted 25 s, aim 2-3 minutes;
/// "Leben aller Bosse x 6"; 09.12.2026 after playing: 30 % less, x 0.7 of it). Applied in boss_configure and
/// boss_v2_init; the minions of a boss keep their life.
#macro BOSS_HP_FACTOR 4.2
function boss_definitions() {
    static defs=[
        // Minibosses of minute 5 / 15 / 25 (since 28.11.). hp are new, untested design values for these times; the damage
        // values are unchanged and follow the time scaling like every enemy.
        {id:"mini_sentinel",name:"Waldwaechter",at:300,main:false,tier:0,hp:4400,contact:10,bullet:6,strike:30,lob:18,species:"golem",reward:8,individual:true}, // 03.12.2026: strike 42, lob 26, bullet 8, contact 12 killed the ranged classes at minute 5 (K33)
        {id:"mini_warden",name:"Runenwaechter",at:900,main:false,tier:1,hp:5800,contact:14,bullet:10,strike:58,lob:30,species:"boar",reward:12,individual:true},
        {id:"mini_thornkeeper",name:"Dornenhueter",at:1500,main:false,tier:2,hp:8000,contact:14,bullet:10,strike:52,lob:30,species:"plant",reward:16,individual:true},
        {id:"storm_warden",name:"ASCHENFLUEGEL",at:300,main:true,tier:2,hp:9200,contact:16,bullet:12,strike:86,lob:44,species:"dragon",reward:30,individual:true},
        {id:"twins",name:"DIE ZWILLINGSHEXEN",at:300,main:true,tier:2,hp:13000,contact:0,bullet:12,strike:50,lob:35,species:"witches",reward:30,individual:true},
        {id:"behemoth",name:"SUMPFBEHEMOTH",at:300,main:true,tier:2,hp:9200,contact:14,bullet:12,strike:55,lob:32,species:"behemoth",reward:30,individual:true},
        // the hydra of the sunken temple (07.12.2026, Boss-Design E4): first values after the dragon, no contact damage
        // (it stays in its pool); lives only there (scripts/hydra_boss)
        {id:"hydra",name:"DIE HYDRA",at:300,main:true,tier:2,hp:9200,contact:0,bullet:12,strike:86,lob:44,species:"hydra",reward:30,individual:true}
    ];
    return defs;
}
#macro BOSS_SLOT_FINAL 5
/// Schedule roles (since 28.11., every level): even slots 0/2/4 are the minibosses of minute 5/15/25, odd slots 1/3/5
/// the main bosses of minute 10/20/30. Slots 6 and 7 are unused.
function boss_slot_main(_i) {return _i<6 && (_i mod 2)==1;}
function boss_slot_mini_id(_i) {static ids=["mini_sentinel","mini_warden","mini_thornkeeper"];return ids[clamp(_i div 2,0,2)];}
/// Size of a miniboss by tier. The heights must match tests/tools/bosses/build_minibosses.py (models drawn unscaled).
function boss_mini_config(_d) {
    static cfg=[{radius:44,height:116},{radius:48,height:130},{radius:54,height:146}];
    return cfg[clamp(_d.tier,0,2)];
}
/// Attack rotation of a miniboss: every one has its own set, the later ones get a second phase below half life.
function boss_mini_rotation(_b) {
    switch(_b.boss_id) {
        case "mini_sentinel":return ["lightning","lob","lightning"];
        case "mini_warden":return _b.boss_phase==1 ? ["fan","charge","lightning"] : ["charge","fan","ring","lightning"];
        case "mini_thornkeeper":return _b.boss_phase==1 ? ["thorns","fan","cage"] : ["cage","thorns","fan","thorns"];
    }
    return _b.boss_data.main ? (_b.boss_phase==1 ? ["lightning","fan","lob","fan"] : ["lightning","fan","lob","ring","fan"]) : ["fan","lightning","fan"];
}
function boss_definition(_id) {
    var defs=boss_definitions();
    for(var i=0;i<array_length(defs);i++) if(defs[i].id==_id) return defs[i];
    return undefined;
}
function boss_dev_allowed() {
    if(debug_mode) return true;
    for(var i=1;i<=parameter_count();i++) if(parameter_string(i)=="--boss-dev") return true;
    return false;
}
function boss_system_reset() {
    global.boss_spawn_times=[300,600,900,1200,1500,1800,1000000000,1000000000]; // roles: boss_slot_main
    // a level may bring its own times for these slots (none does since 28.11.)
    var lv_times=variable_struct_exists(level_def(),"boss_times") ? level_def().boss_times : undefined;
    if(is_array(lv_times))for(var i=0;i<8;i++)global.boss_spawn_times[i]=i<array_length(lv_times) ? lv_times[i] : 1000000000;
    global.boss_spawned=array_create(8,false);global.bv2_hazards=[];
    global.boss_rng=irandom(2147483645)+1;
    global.hostile_bullets=[]; global.active_boss=noone;
    global.boss_index=0; global.boss_exists=false;
    global.boss_victory_name=""; global.boss_victory_time=0;
    global.boss_dev_enabled=boss_dev_allowed();
    if(global.boss_dev_enabled) exception_unhandled_handler(function(ex) {
        var message="BOSS_DEV_EXCEPTION "+json_stringify(ex);
        show_debug_message(message);
        var log=file_text_open_append("boss-dev-errors.log");
        file_text_write_string(log,message); file_text_writeln(log); file_text_close(log);
        game_end(); return true;
    });
    global.boss_dev_speed=1; global.boss_dev_index=2; global.boss_dev_pattern=0;
}
function boss_schedule_step() {
    if(global.game_paused || global.game_over || !global.round_active || !instance_exists(ObjectPlayer)) return;
    if(instance_exists(global.active_boss) || instance_exists(ObjectBossMonster)) return;
    if(variable_global_exists("boss_test") && global.boss_test.active && !boss_test_run())return; // a run from minute X keeps the schedule
    if(dwp_schedule_locked())return; // forest transition and temple court: no boss next to the player, the final boss awakens in the court
    for(var i=0;i<6;i++) {
        if(global.boss_spawned[i] || global.round_seconds<global.boss_spawn_times[i]) continue;
        if(dwp_owns_slot(i))continue; // forest: the miniboss of minute 25 and the final boss appear in the temple court (scripts/world_progression)
        var selected=boss_slot_main(i) ? boss_v2_pick(i) : boss_slot_mini_id(i);
        if(selected=="")return;
        var spawned=boss_spawn(selected);
        if(instance_exists(spawned)) {global.boss_spawned[i]=true; global.boss_index=i+1;}
        return; // At most one boss; overdue encounters queue in deterministic order.
    }
}
function boss_spawn(_id) {
    var d=boss_definition(_id);
    if(!is_struct(d) || !instance_exists(ObjectPlayer) || instance_exists(ObjectBossMonster)) return noone;
    if(d.main && !boss_v2_available(boss_v2_definition(_id)))return noone;
    if(d.species=="hydra" && !hydra_world_ok())return noone; // only in the sunken temple; hydra_init puts it into the pool of the hall
    var pl=ObjectPlayer,px=pl.x,py=pl.y;
    var best_x=clamp(px+280,80,room_width-80),best_y=py,best_distance=0;
    for(var i=0;i<8;i++) {
        var xx=clamp(px+lengthdir_x(290,i*45),80,room_width-80);
        var yy=clamp(py+lengthdir_y(210,i*45),80,room_height-80);
        var dist=point_distance(px,py,xx,yy);
        if(dist>best_distance) {best_distance=dist; best_x=xx; best_y=yy;}
    }
    // 3D level (scripts/world3d): never inside a wall, a pillar or the rim; the first free place round the hero
    if(w3_on() && w3_blocked(best_x,best_y,70))for(var i=0;i<16;i++){var xx=px+lengthdir_x(300,i*22.5),yy=py+lengthdir_y(240,i*22.5);if(!w3_blocked(xx,yy,70)){best_x=xx;best_y=yy;break;}}
    var b=instance_create_layer(best_x,best_y,"Instances",ObjectBossMonster);
    boss_configure(b,d);
    if(b.dragon_enabled) {b.x=clamp(px+245,140,room_width-140);b.y=clamp(py+200,310,room_height-24);if(w3_on() && w3_blocked(b.x,b.y,90)){b.x=best_x;b.y=best_y;}}
    global.active_boss=b; global.boss_exists=true;
    fg_sfx("boss_spawn"); fg_music_set("boss");
    return b;
}
function boss_configure(_b,_d) {
    _b.boss_data=_d; _b.boss_id=_d.id;
    _b.max_hp=BOSS_HP_FACTOR*_d.hp*global.monster_hp_multiplier*((_d.main) ? 1 : [1,1.5,2.2][clamp(_d.tier,0,2)]*tough_level_factor()); _b.hp=_b.max_hp; // minibosses grow with the hero's level (user 04.12.2026) // minibosses of minute 15 and 25 x1.5 / x2.2 since 03.12.2026 (K33: fell in 10-47 s)
    _b.damage=_d.contact*global.monster_damage_multiplier;
    _b.boss_phase=1; _b.boss_state="intro"; _b.boss_timer=1.5;
    _b.boss_rotation=0; _b.boss_fan_uses=0; _b.boss_cast="";
    _b.boss_cast_angle=0; _b.boss_fan_count=1;
    _b.boss_wave_left=0; _b.boss_wave_timer=0;
    _b.boss_completed=false;_b.v2_clock=0; // one hazard clock per boss (boss_v2_init resets it for main bosses)
    var mini_cfg=boss_mini_config(_d);
    _b.body_radius=_d.main ? (_d.tier>=5 ? 132 : 88) : mini_cfg.radius;
    _b.visual_height=_d.main ? (_d.tier>=5 ? 310 : 220) : mini_cfg.height;
    _b.mini_sprite=_d.main ? -1 : asset_get_index("spr_"+_d.id); // baked model (build_minibosses.py), -1 = old scaled golem
    _b.mini_seq_left=0;_b.mini_seq_timer=0;_b.mini_charge_len=0;
    if(_d.id=="storm_warden") {_b.body_radius=108;_b.visual_height=300;}
    _b.contact_radius=_b.body_radius;
    _b.offscreen_time=0;_b.teleport_cooldown=0;_b.teleport_warning=0;
    _b.teleport_x=_b.x;_b.teleport_y=_b.y;_b.contact_next=0;
    _b.boss_scale=1;
    // Shared body mask scaled explicitly for a larger boss body, not by attack-frame dimensions.
    _b.mask_index=boss_body_mask(_b.body_radius,_b.visual_height);
    _b.speed=0; _b.base_move_speed=0.65;
    _b.monster_visual_key="";
    dragon_init(_b);
    boss_v2_init(_b);
    _b.mini_auto_timer=1;
}
function boss_cleanup(_owner,_keep_actors=false) {
    if(_keep_actors)bv2_clear_owner(_owner);else boss_v2_cleanup(_owner);
    if(variable_global_exists("hostile_bullets")) {
        for(var i=array_length(global.hostile_bullets)-1;i>=0;i--) if(global.hostile_bullets[i].owner==_owner) array_delete(global.hostile_bullets,i,1);
    }
    if(variable_global_exists("active_boss") && global.active_boss==_owner) {global.active_boss=noone; global.boss_exists=false;}
}
function boss_reward_once(_b) {
    if(!instance_exists(_b) || _b.boss_completed) return false;
    _b.boss_completed=true;global.run_boss_kills++;
    dwp_on_boss_defeated(_b);
    equipment_boss_drop(_b);
    element_boss_burst(_b); // the boss dissolves into large elemental particles (scripts/elements)
    fg_sfx("boss_defeated");
    if(global.round_active && !global.game_over) fg_music_set("level");
    boss_cleanup(_b.id);
    // Chest and magnet remain valuable; direct XP cannot cross several thresholds on its own.
    var reward_cap=max(0,floor(global.xp_needed*.12));
    global.xp+=min(reward_cap,_b.boss_data.main ? 5 : 2);
    _b.reward_chest=instance_create_layer(_b.x,_b.y,"Instances",ObjectChest);
    _b.reward_orb=magnet_drop(clamp(_b.x+42,24,room_width-24),clamp(_b.y,24,room_height-24),true);
    global.boss_victory_name=_b.boss_data.name;global.boss_victory_time=4;
    return true;
}
function boss_complete(_b) {
    if(!instance_exists(_b)) return;
    boss_reward_once(_b);with(_b) instance_destroy();
}
/// Miniboss zone (lightning, lob). Since 27.11. a shared bv2 hazard on the boss's own clock: the same circle, warning,
/// 0.12 s hit window, one hit, height (lightning all, lob ground); looks and ignition in scripts/hazard_looks.
function boss_zone_add(_boss,_kind,_x,_y,_radius,_warning,_damage,_active=.12) {
    var h=bv2_zone(_boss,"mini_"+_kind,clamp(_x,24,room_width-24),clamp(_y,24,room_height-24),_radius,_warning,_active,_damage,_kind=="lightning" ? "all" : "ground");
    if(!is_struct(h) || h.expired) return false;
    if(_kind!="thorns")h.col=make_color_rgb(255,67,104); // thorns keep the earth look of the environment thorns
    h.src_x=_boss.x;h.src_y=_boss.y-20;
    return true;
}
function boss_fan_pattern(_boss,_angle,_count,_spacing,_speed,_damage) {
    for(var i=0;i<_count;i++) {
        if(array_length(global.hostile_bullets)>=512) break;
        var dir=_angle+(i-(_count-1)*0.5)*_spacing;
        array_push(global.hostile_bullets,{owner:_boss,x:_boss.x,y:_boss.y-20,
            vx:lengthdir_x(_speed,dir),vy:lengthdir_y(_speed,dir),radius:5,age:0,life:6,damage:_damage});
    }
}
function boss_ring_pattern(_boss,_safe_angle) {
    // A deliberate +/-36 degree safe wedge remains open in every ring.
    var count=22;
    for(var i=0;i<count;i++) {
        var angle=i*360/count;
        if(abs(angle_difference(angle,_safe_angle))<36) continue;
        boss_fan_pattern(_boss,angle,1,0,145,_boss.boss_data.bullet);
    }
}
function boss_attack_begin(_b,_pattern) {
    if(!instance_exists(_b) || !instance_exists(ObjectPlayer)) return;
    var d=_b.boss_data,pl=ObjectPlayer;
    _b.boss_cast=_pattern; _b.boss_state="windup";
    _b.boss_cast_angle=point_direction(_b.x,_b.y-20,pl.x,pl.y-10);
    _b.boss_wave_left=0;
    if(_pattern=="lightning") {
        var warning=_b.boss_phase==1 ? 1.15 : 1.0;
        _b.boss_timer=warning;
        var radius=d.main ? 52 : 40;
        boss_zone_add(_b,"lightning",pl.x,pl.y-10,radius,warning,d.strike*global.monster_damage_multiplier);
        if(_b.boss_phase==2 && d.main) {
            for(var side=-1;side<=1;side+=2) boss_zone_add(_b,"lightning",pl.x+lengthdir_x(145,_b.boss_cast_angle+90*side),pl.y-10+lengthdir_y(145,_b.boss_cast_angle+90*side),radius,warning,d.strike*global.monster_damage_multiplier);
        }
    } else if(_pattern=="lob") {
        _b.boss_timer=1.4;
        boss_zone_add(_b,"lob",pl.x,pl.y-10,68,1.4,d.lob*global.monster_damage_multiplier);
        if(_b.boss_phase==2) boss_zone_add(_b,"lob",pl.x+lengthdir_x(165,_b.boss_cast_angle+90),pl.y-10+lengthdir_y(165,_b.boss_cast_angle+90),68,1.65,d.lob*global.monster_damage_multiplier);
    } else if(_pattern=="charge") {
        // Rune guardian: an announced rush along a lane. The body runs the lane during the hit window (boss_step).
        var lane=430,warn=_b.boss_phase==1 ? 1.0 : .85;
        _b.boss_timer=warn;_b.mini_charge_len=lane;
        var hc=bv2_hazard(_b,"mini_charge",telegraph_make("line",_b.x,_b.y-12,lane,warn,_b.boss_cast_angle,0,84),.3,d.strike*global.monster_damage_multiplier,"ground",true,undefined);
        if(is_struct(hc))hc.col=make_color_rgb(190,120,255);
    } else if(_pattern=="thorns") {
        // Thorn keeper: bursts that follow the player one after another (boss_step places the next ones).
        _b.boss_timer=1.0;_b.mini_seq_left=_b.boss_phase==1 ? 2 : 3;_b.mini_seq_timer=.34;
        boss_zone_add(_b,"thorns",pl.x,pl.y-10,58,1.0,d.lob*global.monster_damage_multiplier,.3);
    } else if(_pattern=="cage") {
        // Thorn keeper: a ring of bursts around the player with one gap, then the centre. Safe: inside while the ring
        // bursts and out before the centre does, or out through the gap. Never both at once (G2).
        var cage_n=8,cage_r=150,cage_gap=_b.boss_rotation mod cage_n,cage_w=_b.boss_phase==1 ? 1.35 : 1.15;
        _b.boss_timer=cage_w+.8;
        for(var k=0;k<cage_n;k++)if(k!=cage_gap)boss_zone_add(_b,"thorns",pl.x+lengthdir_x(cage_r,k*45),pl.y-10+lengthdir_y(cage_r,k*45),62,cage_w,d.lob*global.monster_damage_multiplier,.3);
        boss_zone_add(_b,"thorns",pl.x,pl.y-10,96,cage_w+.8,d.strike*global.monster_damage_multiplier,.3);
    } else {
        _b.boss_timer=_pattern=="ring" ? 1.0 : 0.75;
        _b.boss_fan_uses++;
        _b.boss_fan_count=min(5,1+2*min(2,_b.boss_fan_uses-1));
        if(_b.boss_phase==2) _b.boss_fan_count=max(5,_b.boss_fan_count);
        // announcement of the fan / ring as a shared hazard without hit (marker), same sector as before
        var ring=_pattern=="ring",mk=bv2_hazard(_b,"mini_cast",telegraph_make("sector",_b.x,_b.y-20,500,_b.boss_timer,_b.boss_cast_angle+(ring ? 180 : 0),ring ? 288 : max(10,(_b.boss_fan_count-1)*14)),0,0,"all",false,undefined);
        if(is_struct(mk)){mk.marker=true;mk.col=make_color_rgb(255,93,135);}
    }
}
function boss_step(_b,_dt) {
    if(global.game_paused || global.game_over || !instance_exists(_b)) return;
    if(variable_instance_exists(_b,"v2_enabled") && _b.v2_enabled)boss_twin_status(_b);
    if(_b.burn_time>0) {var burn_actual=min(max(0,_b.hp),_b.burn_dps*_dt);_b.hp-=burn_actual;
        if(variable_instance_exists(_b,"burn_spell_id")) {run_stats_damage(_b.burn_spell_id,burn_actual,false);if(!(variable_instance_exists(_b,"burn_quiet") && _b.burn_quiet))damage_number_add(_b,burn_actual,_b.burn_spell_id,true);run_stats_get(_b.burn_spell_id).dot_damage+=burn_actual;} _b.burn_time=max(0,_b.burn_time-_dt*room_speed);}
    _b.slow_time=max(0,_b.slow_time-_dt*room_speed); _b.shock_time=max(0,_b.shock_time-_dt*room_speed);
    _b.hurt_flash_timer=max(0,_b.hurt_flash_timer-1); _b.damage_number_timer=max(0,_b.damage_number_timer-1);
    if(_b.v2_enabled) {boss_encounter_step(_b,_dt);return;} // every main boss, the dragon too (one flow since 30.11.2026)
    if(_b.hp<=0) {boss_complete(_b); return;}
    _b.v2_clock+=_dt; // drives the miniboss's shared hazards (zones, announcements)
    if((_b.boss_data.main || _b.boss_data.tier>=1) && _b.boss_phase==1 && _b.hp<_b.max_hp*0.5) { // minibosses of minute 15 and 25 have a second phase
        boss_cleanup(_b.id); global.active_boss=_b; global.boss_exists=true;
        fg_sfx("boss_phase");
        _b.boss_phase=2; _b.boss_state="transition"; _b.boss_timer=1.4; _b.boss_wave_left=0;
        effect_add(_b.x,_b.y-15,95,style_ramp(4,1)[1],28);
    }
    if(boss_navigation_step(_b,_dt)) return;
    if(_b.boss_id=="mini_sentinel") {
        _b.mini_auto_timer-=_dt;
        if(_b.mini_auto_timer<=0 && instance_exists(ObjectPlayer)){boss_fan_pattern(_b,point_direction(_b.x,_b.y-20,ObjectPlayer.x,ObjectPlayer.y-10),1,0,175,_b.boss_data.bullet*global.monster_damage_multiplier);fg_sfx("magic_projectile");_b.mini_auto_timer=1.6;}
    }
    _b.boss_timer-=_dt;
    if(_b.mini_seq_left>0 && instance_exists(ObjectPlayer)) { // thorn keeper: the next burst of the running sequence
        _b.mini_seq_timer-=_dt;
        if(_b.mini_seq_timer<=0){_b.mini_seq_left--;_b.mini_seq_timer=.34;boss_zone_add(_b,"thorns",ObjectPlayer.x,ObjectPlayer.y-10,58,1.0,_b.boss_data.lob*global.monster_damage_multiplier,.3);}
    }
    if(_b.boss_state=="charge") { // rune guardian: the body runs the announced lane during the hit window
        var rush=_b.mini_charge_len/.3*_dt;
        _b.x=clamp(_b.x+lengthdir_x(rush,_b.boss_cast_angle),_b.body_radius,room_width-_b.body_radius);
        _b.y=clamp(_b.y+lengthdir_y(rush,_b.boss_cast_angle),_b.visual_height,room_height-24);
    }
    if(_b.boss_wave_left>0) {
        _b.boss_wave_timer-=_dt;
        if(_b.boss_wave_timer<=0) {
            boss_fan_pattern(_b,_b.boss_cast_angle+(_b.boss_wave_left mod 2==0 ? 4 : -4),_b.boss_fan_count,14,165,_b.boss_data.bullet*global.monster_damage_multiplier);
            _b.boss_wave_left--; _b.boss_wave_timer=0.28;
        }
    }
    if(_b.boss_timer<=0) {
        if(_b.boss_state=="windup") {
            if(_b.boss_cast=="fan") {
                boss_fan_pattern(_b,_b.boss_cast_angle,_b.boss_fan_count,14,_b.boss_phase==1 ? 130 : 165,_b.boss_data.bullet*global.monster_damage_multiplier);
                if(_b.boss_phase==2) {_b.boss_wave_left=1+min(1,max(0,_b.boss_data.tier-3)); _b.boss_wave_timer=0.28;}
            }
            if(_b.boss_cast=="ring") boss_ring_pattern(_b,_b.boss_cast_angle);
            if(_b.boss_cast=="charge"){_b.boss_state="charge";_b.boss_timer=.3;}
            else {_b.boss_state="recovery"; _b.boss_timer=_b.boss_phase==1 ? 1.0 : 0.8;}
        } else if(_b.boss_state=="charge") {
            _b.boss_state="recovery";_b.boss_timer=1.25; // winded after the rush: the longest melee window of this fight
        } else {
            var rotation=boss_mini_rotation(_b);
            var pattern=rotation[_b.boss_rotation mod array_length(rotation)];
            _b.boss_rotation++;
            boss_attack_begin(_b,pattern);
        }
    }
    // Bosses stop while telegraphing. Recovery offers a stable melee attack window.
    if(_b.boss_state=="recovery" && instance_exists(ObjectPlayer)) {
        var dist=point_distance(_b.x,_b.y,ObjectPlayer.x,ObjectPlayer.y);
        if(dist>_b.body_radius+45) {
            var dir=point_direction(_b.x,_b.y,ObjectPlayer.x,ObjectPlayer.y);
            var factor=(_b.slow_time>0 ? _b.slow_factor : 1)*(_b.shock_time>0 ? 0.8 : 1);
            var blend=1-exp(-4*_dt);
            _b.chase_vx=lerp(_b.chase_vx,lengthdir_x(65*factor,dir),blend);_b.chase_vy=lerp(_b.chase_vy,lengthdir_y(65*factor,dir),blend);
            _b.x+=_b.chase_vx*_dt; _b.y+=_b.chase_vy*_dt;
            _b.x=clamp(_b.x,_b.body_radius,room_width-_b.body_radius);_b.y=clamp(_b.y,_b.visual_height,room_height-24);
        }
    }
    var action=_b.boss_state=="windup" ? "attack" : (_b.boss_state=="recovery" ? "walk" : "idle");
    var key="spr_fg_"+_b.boss_data.species+"_"+action;
    if(_b.monster_visual_key!=key) {
        _b.monster_visual_key=key; _b.sprite_index=player_artpack_sprite(key); _b.image_index=0;
    }
    _b.image_speed=0;
    _b.image_index=(_b.image_index+_dt*6) mod sprite_get_number(_b.sprite_index);
    if(instance_exists(ObjectPlayer) && abs(ObjectPlayer.x-_b.x)>35) _b.image_xscale=ObjectPlayer.x<_b.x ? -1 : 1;
    _b.depth=-_b.y;
}
function boss_point_segment_distance(_px,_py,_ax,_ay,_bx,_by) {
    var dx=_bx-_ax,dy=_by-_ay,den=dx*dx+dy*dy;
    var t=den>0 ? clamp(((_px-_ax)*dx+(_py-_ay)*dy)/den,0,1) : 0;
    return point_distance(_px,_py,_ax+dx*t,_ay+dy*t);
}
function boss_hazards_step(_dt) {
    if(global.game_paused || global.game_over) return;
    var pl=instance_exists(ObjectPlayer) ? ObjectPlayer : noone;
    for(var i=array_length(global.hostile_bullets)-1;i>=0;i--) {
        var b=global.hostile_bullets[i];
        if(!instance_exists(b.owner)) {array_delete(global.hostile_bullets,i,1); continue;}
        var old_x=b.x,old_y=b.y;
        b.x+=b.vx*_dt; b.y+=b.vy*_dt; b.age+=_dt;
        var remove=b.age>=b.life || b.x<0 || b.y<0 || b.x>room_width || b.y>room_height;
        var spit=variable_struct_exists(b,"bv2_kind") && b.bv2_kind=="swamp_spit";
        if(spit){b.travelled+=point_distance(old_x,old_y,b.x,b.y);if(b.travelled>=b.range)remove=true;}
        // flying attacks hit the visible body (feet to head), not only the foot point (order 28.11.)
        if(!remove && instance_exists(pl) && player_body_hit(pl,old_x,old_y,b.x,b.y,b.radius)) {
            var damaged=(spit || spell_bullet_intercept(b,pl)) ? false : player_receive_damage(pl,b.damage,"ground",hurt_config().bullet,"Geschoss"); // bulwark wall, mirror thorns; a bullet takes at least 10 % (09.12.2026)
            if(variable_struct_exists(b,"wind") && b.wind && damaged){var px=pl.x,py=pl.y;pl.x=clamp(pl.x+b.vx*.35,16,room_width-16);pl.y=clamp(pl.y+b.vy*.35,16,room_height-16);scenery_resolve(pl,px,py);}
            if(variable_struct_exists(b,"dragon_void")){class_fx_burst(b.x,b.y,48,3);light_pulse(b.x,b.y,160,style_ramp(4,1)[1],.8,.2);}
            remove=true;
        }
        if(remove){if(spit){var splash=bv2_zone(b.owner,"swamp_spit",b.x,b.y,max(35,b.splash_radius),0,.18,b.damage,"all");splash.poison=b.poison;}
            if(variable_struct_exists(b,"forest"))forest_fx_add("spit",b.x,b.y,.3,0,2,2); // the snake's spit bursts
            array_delete(global.hostile_bullets,i,1);}
    }
}
function boss_world_step(_dt) {
    if(global.game_paused || global.game_over || !global.round_active) return;
    global.round_seconds+=_dt;
    global.boss_victory_time=max(0,global.boss_victory_time-_dt);
    boss_schedule_step();
    var combat_time_scale=global.boss_dev_enabled ? global.boss_dev_speed : 1;
    var combat_dt=min(_dt,1/15)*combat_time_scale; // Hitches cannot consume a new telegraph in one frame.
    var b=instance_exists(global.active_boss) ? global.active_boss : noone;
    if(instance_exists(b)) boss_step(b,combat_dt);
    dwp_step(combat_dt); // world progression of the forest (closing valley, mist, temple court)
    boss_hazards_step(combat_dt);
    bv2_hazards_step(combat_dt);
    foe_heavy_world_step(combat_dt); // pictures of the enemies' heavy strikes (scripts/foe_heavy)
    if(instance_exists(ObjectPlayer))bv2_status_step(ObjectPlayer,combat_dt);
    if(global.boss_dev_enabled) boss_dev_controls();
}
/// Shared mark of every hostile shot (user 30.11.2026: in late minutes one is hit without seeing where the shot came
/// from). Under the picture of the shot: a glowing halo and a fading tail in one hostile colour; on top: a white-hot rim.
/// Drawn in the readability layer, so light, weather and post effects never dim it.
function hostile_bullet_glow(_b) {
    var r=max(6,_b.radius),dir=point_direction(0,0,_b.vx,_b.vy),pulse=.82+.18*sin(_b.age*18);
    gpu_set_blendmode(bm_add);draw_set_color(make_color_rgb(255,70,120));
    if(abs(_b.vx)+abs(_b.vy)>1)for(var k=1;k<=3;k++){draw_set_alpha(.36-.09*k);draw_circle(round(_b.x-lengthdir_x(r*1.15*k,dir)),round(_b.y-lengthdir_y(r*1.15*k,dir)),r*(1.25-.2*k),false);}
    draw_set_alpha(.26*pulse);draw_circle(round(_b.x),round(_b.y),r*2.3,false);
    draw_set_alpha(.42*pulse);draw_circle(round(_b.x),round(_b.y),r*1.5,false);
    gpu_set_blendmode(bm_normal);draw_set_alpha(1);draw_set_color(c_white);
}
function hostile_bullet_rim(_b) {
    draw_set_alpha(.9);draw_set_color(make_color_rgb(255,240,246));draw_circle(round(_b.x),round(_b.y),max(6,_b.radius)+1,true);
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Shared hostile projectiles of every boss (zones and announcements are bv2 hazards since 27.11.).
function boss_hazards_draw() {
    forest_fx_draw(); // attack pictures of the forest enemies
    if(!variable_global_exists("hostile_bullets")) return;
    draw_set_alpha(1);
    for(var i=0;i<array_length(global.hostile_bullets);i++)hostile_bullet_glow(global.hostile_bullets[i]);
    for(var i=0;i<array_length(global.hostile_bullets);i++) {
        var b=global.hostile_bullets[i];
        // every shot flies as the Flug of the technique book in its element (K46, Techniken & Farben 2.1; Stufe 1 for
        // enemies); the older pictures behind it are gone (06.12.2026)
        var ba=variable_struct_exists(b,"age") ? b.age : current_time/1000,bd=point_direction(0,0,b.vx,b.vy);
        if(variable_struct_exists(b,"bv2_kind"))tech_flug_draw(b.x,b.y,b.bv2_kind=="twins_ice" ? 2 : (b.bv2_kind=="twins_fire" ? 1 : hz_element_of(b.bv2_kind)),0,bd,ba);
        else if(variable_struct_exists(b,"dragon_void")){hzd_bullet_fx(b);if(b.wind){vfx_wind_spiral(b.x,b.y,42,bd,1);draw_set_alpha(1);draw_set_color(c_white);}else tech_flug_draw(b.x,b.y,4,0,bd,ba);} // whirlwind or layered tail under the shot (scripts/hazard_depth)
        else if(variable_struct_exists(b,"forest"))forest_bullet_draw(b); // spit of the forest snake
        else tech_flug_draw(b.x,b.y,4,0,bd,ba);
        hostile_bullet_rim(b);
    }
    draw_set_alpha(1); draw_set_color(c_white);
}
function boss_hud_draw(_x,_y,_width) {
    if(!instance_exists(global.active_boss)) {
        if(global.boss_victory_time>0) {
            draw_set_color(make_color_rgb(232,204,133)); ui_text_ext(_x,_y,"BESIEGT: "+global.boss_victory_name,18,_width);
        }
        return;
    }
    // draft G of Codex (29.11.2026): a thin life line held by two brackets, a diamond in its middle; the name stands
    // left above it, the running attack right above it
    var b=global.active_boss,pale=make_color_rgb(226,236,232),x1=_x+_width,ratio=clamp(b.hp/b.max_hp,0,1),by=_y+22,mid=_x+_width*.5;
    draw_set_color(c_black);draw_set_alpha(.7);ui_text(_x+13,_y+1,b.boss_data.name+"  / "+string(b.boss_phase));
    draw_set_alpha(1);draw_set_color(pale);ui_text(_x+12,_y,b.boss_data.name+"  / "+string(b.boss_phase));
    draw_set_alpha(.55);draw_set_color(make_color_rgb(8,14,18));draw_rectangle(_x+10,by-1,x1-10,by+4,false);
    draw_set_alpha(.8);draw_set_color(make_color_rgb(70,44,56));draw_rectangle(_x+12,by+3,x1-12,by+3,false);draw_set_alpha(1);
    if(ratio>0){draw_set_color(make_color_rgb(236,72,104));draw_rectangle(_x+12,by,_x+12+(_width-24)*ratio,by+3,false);}
    draw_set_color(pale);
    draw_line(_x,by-8,_x,by+11);draw_line(_x,by-8,_x+7,by-8);draw_line(_x,by+11,_x+7,by+11);
    draw_line(x1,by-8,x1,by+11);draw_line(x1-7,by-8,x1,by-8);draw_line(x1-7,by+11,x1,by+11);
    draw_set_color(make_color_rgb(8,14,18));draw_triangle(mid-7,by+1,mid,by-6,mid+7,by+1,false);draw_triangle(mid-7,by+1,mid,by+8,mid+7,by+1,false);
    draw_set_color(make_color_rgb(120,224,232));draw_line(mid-6,by+1,mid,by-5);draw_line(mid,by-5,mid+6,by+1);draw_line(mid+6,by+1,mid,by+7);draw_line(mid,by+7,mid-6,by+1);
    var label=b.boss_state=="transition" ? "PHASENWECHSEL" : (b.boss_state=="windup" ? b.boss_cast : "");
    if(b.dragon_enabled && b.boss_state=="windup")label=dragon_pattern_label(b.boss_cast);
    draw_set_halign(fa_right);draw_set_color(c_black);draw_set_alpha(.7);ui_text(x1-11,_y+1,label);
    draw_set_alpha(1);draw_set_color(make_color_rgb(120,224,232));ui_text(x1-12,_y,label);draw_set_halign(fa_left);draw_set_color(c_white);
}
/// Development APIs are inert in normal builds without --boss-dev or the debugger.
function boss_dev_start(_id="storm_warden",_phase=1,_hp_fraction=1,_speed=1) {
    if(!global.boss_dev_enabled) return noone;
    if(instance_exists(global.active_boss)) {var old=global.active_boss; boss_cleanup(old); with(old) instance_destroy();}
    var b=boss_spawn(_id);
    if(instance_exists(b)) {
        b.boss_phase=clamp(_phase,1,b.v2_enabled ? 4 : 2); b.hp=max(1,b.max_hp*clamp(_hp_fraction,0.01,1));
        global.boss_dev_speed=clamp(_speed,0.1,1);
    }
    return b;
}
function boss_dev_controls() {
    if(!global.boss_dev_enabled) return;
    if(keyboard_check_pressed(vk_f6)) {
        var defs=boss_definitions(); boss_dev_start(defs[global.boss_dev_index].id);
        global.boss_dev_index=(global.boss_dev_index+1) mod array_length(defs);
    }
    if(keyboard_check_pressed(vk_f7) && instance_exists(global.active_boss)) global.active_boss.hp=global.active_boss.max_hp*0.49;
    if(keyboard_check_pressed(vk_f8) && instance_exists(global.active_boss)) {
        var b=global.active_boss,count=b.v2_enabled ? 9 : 4,patterns=["lightning","fan","lob","ring"];
        if(b.v2_enabled)boss_encounter_begin(b,global.boss_dev_pattern mod 9+1);else boss_attack_begin(b,patterns[global.boss_dev_pattern mod 4]);
        global.boss_dev_pattern=(global.boss_dev_pattern+1) mod count;
    }
    if(keyboard_check_pressed(vk_f9)) global.boss_dev_speed=global.boss_dev_speed==1 ? 0.35 : 1;
}
