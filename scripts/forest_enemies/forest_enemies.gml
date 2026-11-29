/// The other enemies of the forest next to the three skeletons (user order 29.11.2026, figures of Codex): the Waldfee
/// keeps her distance and lets a swirl of leaves burst under the player, the Waldschlange is a fast biter that spits
/// poison from mid range, the Wald-Irrwisch floats in and bursts around itself; rarely a large elite wisp appears.
/// They share the pipeline of the skeletons (ObjectMonster with master_skeleton, sprites by role, hit stop, death
/// effect) and add their own attack. Every attack is announced: by the body pose (wind-up row of the figure) and, for
/// areas, by a warning on the ground (shared hazards bv2_*, owner: the spawner, like the elites). The skeletons stay
/// the horde; these are rare additions. All numbers are new, untested design values.
function forest_enemy_config() {
    static c={
        // share: chance in percent that a spawn is this enemy; from: second of the run it first appears; hit: share of
        // the enemy's damage its attack deals
        fairy:{share:5,from:240,hp:62,damage:12,spd:.9,keep:215,cast_from:120,cast_to:340,gap:4.8,warn:.95,radius:50,hit:1},
        snake:{share:7,from:150,hp:54,damage:9,spd:1.5,keep:0,cast_from:120,cast_to:280,gap:4.2,warn:.55,radius:7,hit:.9,shot:215},
        wisp:{share:5,from:330,hp:74,damage:12,spd:.8,keep:0,cast_from:0,cast_to:74,gap:3.6,warn:.9,radius:66,hit:1.1},
        wisp_elite:{share:.6,from:600,hp:420,damage:16,spd:.7,keep:0,cast_from:0,cast_to:110,gap:4.4,warn:1.1,radius:116,hit:1.3}
    };
    return c;
}
function forest_enemy_is(_e) {return variable_instance_exists(_e,"forest_role") && _e.forest_role!="";}
/// Role for a new spawn ("" = a skeleton).
function forest_enemy_roll(_elapsed) {
    var c=forest_enemy_config(),names=["wisp_elite","fairy","wisp","snake"],r=random(100),acc=0;
    for(var i=0;i<4;i++){var d=c[$ names[i]];if(_elapsed<d.from)continue;acc+=d.share;if(r<acc)return names[i];}
    return "";
}
function forest_enemy_setup(_e,_role) {
    var d=forest_enemy_config()[$ _role];
    _e.forest_role=_role;_e.skeleton_role=_role;_e.monster_scale=1;
    // spirits discharge, the snake bursts (fx_death_style reads the species name)
    _e.monster_species=_role=="snake" ? "forest_crawler_snake" : ("forest_spirit_"+_role);
    _e.max_hp=d.hp*global.monster_hp_multiplier;_e.hp=_e.max_hp;_e.damage=d.damage*global.monster_damage_multiplier;
    _e.base_move_speed=d.spd;_e.forest_timer=d.gap*random_range(.4,1);_e.forest_cast=-1;_e.forest_fired=false;_e.forest_pose=-1;_e.forest_aim=0;_e.forest_zx=0;_e.forest_zy=0;
    return _e;
}
/// Attack of a forest enemy (from master_skeleton_step). Returns the action to show, "" = the usual walk / idle.
function forest_enemy_step(_e,_dt,_dist) {
    var role=_e.forest_role,d=forest_enemy_config()[$ role],own=elite_owner(),pl=ObjectPlayer;
    _e.forest_pose=-1;
    if(!instance_exists(own) || !instance_exists(pl))return "";
    // the fairy stops at her distance; everyone stands still while the attack runs
    _e.base_move_speed=(_e.forest_cast>=0 || (d.keep>0 && _dist<d.keep)) ? 0 : d.spd;
    if(_e.forest_cast>=0) {
        _e.forest_cast+=_dt;
        if(_e.forest_cast<d.warn){_e.forest_pose=0;return "attack";}
        if(!_e.forest_fired) {
            _e.forest_fired=true;
            if(role=="snake") {
                if(array_length(global.hostile_bullets)<256)array_push(global.hostile_bullets,{owner:own,x:_e.x+lengthdir_x(14,_e.forest_aim),y:_e.y-14+lengthdir_y(14,_e.forest_aim),
                    vx:lengthdir_x(d.shot,_e.forest_aim),vy:lengthdir_y(d.shot,_e.forest_aim),radius:d.radius,age:0,life:1.5,damage:_e.damage*d.hit,forest:"spit"});
                fg_sfx("dodge");
            } else forest_fx_add(role=="fairy" ? "leaves" : "wisp",_e.forest_zx,_e.forest_zy,.45,0,d.radius*2.2/(role=="fairy" ? 108 : 140),0,2,true);
        }
        _e.forest_pose=1;
        if(_e.forest_cast>=d.warn+.35){_e.forest_cast=-1;_e.forest_timer=d.gap;}
        return "attack";
    }
    _e.forest_timer-=_dt;
    if(_e.forest_timer>0 || _e.hit_stun>0 || _dist<d.cast_from || _dist>d.cast_to || !combat_target_visible(_e))return "";
    // the target is fixed when the warning appears (Kampf & Begegnungen 5.5)
    var zone=undefined; // plain: no flat base and no bright rim, the burst is the enemy's effect picture
    if(role=="fairy"){_e.forest_zx=pl.x;_e.forest_zy=pl.y-10;zone=bv2_zone(own,"forest_fairy",pl.x,pl.y-10,d.radius,d.warn,.25,_e.damage*d.hit,"ground");}
    else if(role=="snake")_e.forest_aim=point_direction(_e.x,_e.y-14,pl.x,pl.y-24);
    else {_e.forest_zx=_e.x;_e.forest_zy=_e.y-10;zone=bv2_zone(own,"forest_wisp",_e.x,_e.y-10,d.radius,d.warn,.25,_e.damage*d.hit,"ground");}
    if(is_struct(zone))zone.plain=true;
    _e.forest_cast=0;_e.forest_fired=false;_e.forest_pose=0;
    return "attack";
}
/// Attack pictures of the enemies (effect board of Codex): spr_fx_en_<name>, three phases. _f0.._f1: frames to play.
function forest_fx_add(_name,_x,_y,_dur,_rot=0,_scale=1,_f0=0,_f1=2,_glow=false) {
    if(!variable_global_exists("forest_fx"))global.forest_fx=[];
    if(array_length(global.forest_fx)>=40)array_delete(global.forest_fx,0,1);
    array_push(global.forest_fx,{spr:asset_get_index("spr_fx_en_"+_name),x:_x,y:_y,age:0,dur:_dur,rot:_rot,scale:_scale,f0:_f0,f1:_f1,glow:_glow});
}
/// Drawn with the hostile projectiles (boss_hazards_draw): ages the pictures and shows them.
function forest_fx_draw() {
    if(!variable_global_exists("forest_fx"))return;
    var dt=global.game_paused ? 0 : min(.05,delta_time/1000000);
    for(var i=array_length(global.forest_fx)-1;i>=0;i--) {
        var f=global.forest_fx[i];f.age+=dt;
        if(f.age>=f.dur || !sprite_exists(f.spr)){array_delete(global.forest_fx,i,1);continue;}
        var p=f.age/f.dur,fr=clamp(f.f0+floor(p*(f.f1-f.f0+1)),f.f0,f.f1),al=p>.7 ? (1-p)/.3 : 1;
        if(f.glow)gpu_set_blendmode(bm_add);
        draw_sprite_ext(f.spr,fr,round(f.x),round(f.y),f.scale,f.scale,f.rot,c_white,al);
        if(f.glow)gpu_set_blendmode(bm_normal);
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
/// The snake's spit in flight: the first two phases of its effect, turned into its flight.
function forest_bullet_draw(_b) {
    var spr=asset_get_index("spr_fx_en_spit");
    if(sprite_exists(spr))draw_sprite_ext(spr,floor(_b.age*10) mod 2,round(_b.x),round(_b.y),1,1,point_direction(0,0,_b.vx,_b.vy),c_white,1);
    else {draw_set_color(make_color_rgb(170,220,60));draw_circle(_b.x,_b.y,_b.radius,false);draw_set_color(c_white);}
}
/// Warning of a fairy's or a wisp's burst, clear and sparse (user order 29.11.2026): a thin ring on the exact hit
/// circle, a second ring that grows out to it as the countdown and a faint veil. No flat bright disc; the burst itself
/// is the effect picture (forest_fx_add).
function forest_warning_draw(_h) {
    var g=_h.g,p=clamp(_h.age/max(.05,_h.warning),0,1),col=_h.kind=="forest_fairy" ? make_color_rgb(196,224,96) : make_color_rgb(96,232,204);
    draw_set_color(col);draw_set_alpha(.07+.1*p);draw_circle(g.x,g.y,g.radius,false);
    draw_set_alpha(.5+.45*p);draw_circle(g.x,g.y,g.radius,true);
    draw_set_alpha(.55);draw_circle(g.x,g.y,max(2,g.radius*p),true);
    draw_set_alpha(1);draw_set_color(c_white);
}
