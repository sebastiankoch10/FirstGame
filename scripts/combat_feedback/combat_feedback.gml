/// Shared real hit feedback. Simulation values live here, never in cosmetic draw code.
function combat_config() {
    // no base knockback since 07.12.2026 (user: nothing but an ability that says so pushes enemies); knockback_decay
    // brakes the pushes of those abilities
    static cfg={monster_speed:1.08,stun:0.12,stun_lockout:0.42,knockback_decay:13,
        // Faster than Ranger + Fleet Footed's normal/jump pace; pickup range stays independent.
        sword_range:116,orb_radius:18,particle_speed:420,magnet_start:1000,magnet_max:2400,magnet_acceleration:1800};
    return cfg;
}
function magnet_pickup_mask() {
    if(!variable_global_exists("orb_pickup_mask") || !sprite_exists(global.orb_pickup_mask)) {
        global.orb_pickup_mask=sprite_duplicate(spr_fg_magnet_orb);sprite_set_offset(global.orb_pickup_mask,20,32);
        sprite_collision_mask(global.orb_pickup_mask,false,2,2,2,38,38,2,0);
    }
    return global.orb_pickup_mask;
}
function magnet_touching(_orb,_pl) {
    if(!instance_exists(_orb) || !instance_exists(_pl))return false;
    var radius=combat_config().orb_radius+_pl.contact_radius;
    var distance=point_distance(_orb.x,_orb.y-12,_pl.x,_pl.y-12);
    if(variable_instance_exists(_pl,"pickup_prev_x") && point_distance(_pl.x,_pl.y,_pl.pickup_prev_x,_pl.pickup_prev_y)<72) {
        distance=min(distance,boss_point_segment_distance(_orb.x,_orb.y-12,_pl.pickup_prev_x,_pl.pickup_prev_y-12,_pl.x,_pl.y-12));
    }
    return distance<=radius;
}
function magnet_collect(_orb,_pl=undefined,_collision_event=false) {
    if(is_undefined(_pl))_pl=variable_global_exists("player") ? global.player : noone;
    if(!instance_exists(_orb) || !instance_exists(_pl) || _orb.object_index!=ObjectMagnetOrb || _pl.object_index!=ObjectPlayer)return false;
    if(global.game_paused || global.game_over || _orb.collected || _orb.run_token!=global.run_token || !magnet_touching(_orb,_pl))return false;
    _orb.collected=true;global.magnet_sequence++;global.magnet_metrics.activations++;
    if(_collision_event)global.magnet_metrics.collision_activations++;else global.magnet_metrics.swept_activations++;
    // Include particles on any instance layer, including accidentally deactivated legacy instances.
    instance_activate_object(ObjectElementParticle);
    with(ObjectElementParticle) if(!particle_collected) {
        magnetized=true;magnet_generation=global.magnet_sequence;magnet_velocity=combat_config().magnet_start;
        global.magnet_metrics.marked++;
    }
    fg_sfx("spell_upgrade");light_pulse(_orb.x,_orb.y-12,140,make_color_rgb(98,239,231),0.7,0.25);
    with(_orb)instance_destroy();return true;
}
/// Particles far outside the view are deactivated (no step, draw, depth sort or collision test) and reactivated when the
/// view comes near again. Nothing changes for the player: a particle is only collected inside the pickup radius or when a
/// boss magnet pulls it, and magnet_collect and reset_round activate every particle first. Value, position and number of
/// particles stay identical. Reason (audit 26.11.): particles never expire and ranged kills leave them behind; 2500 particles on
/// the ground cost 3.9 ms per frame and pushed the horde below 60 FPS (72.6 -> 56.7 uncapped; perf scenario horde_coins).
#macro PARTICLE_CULL_MARGIN 260
function particle_cull_step() {
    if(!instance_exists(ObjectPlayer))return;
    if(!variable_global_exists("particle_cull_tick"))global.particle_cull_tick=0;
    global.particle_cull_tick++;if(global.particle_cull_tick mod 10!=0)return;
    var cam=view_camera[0],m=max(PARTICLE_CULL_MARGIN,ObjectPlayer.pickup_radius),l=camera_get_view_x(cam)-m,t=camera_get_view_y(cam)-m,r=l+camera_get_view_width(cam)+2*m,b=t+camera_get_view_height(cam)+2*m;
    instance_activate_region(l,t,r-l,b-t,true); // only particles are ever deactivated, so only particles come back
    with(ObjectElementParticle)if(!magnetized && !particle_collected && (x<l || x>r || y<t || y>b))instance_deactivate_object(id);
}
function hit_reaction(_target,_source,_sid,_crit=false,_dmg=0) {
    var cfg=combat_config();
    if(!variable_instance_exists(_target,"hit_stun")) {_target.hit_stun=0;_target.stun_lockout=0;_target.knock_vx=0;_target.knock_vy=0;}
    var boss=_target.object_index==ObjectBossMonster || (variable_instance_exists(_target,"boss_twin") && _target.boss_twin);
    if(!boss && !elite_is(_target) && _target.stun_lockout<=0 && hit_is_heavy(_source,_sid)) {_target.hit_stun=cfg.stun;_target.stun_lockout=cfg.stun_lockout;}
    // No knockback (user 07.12.2026): a heavy hit staggers the enemy in place; only abilities whose text says so push or pull.
    // Hitstop (Kampf & Begegnungen 9; since K76, 19.12.2026, every class): weapon hits freeze the enemy's picture for
    // HITSTOP_FRAMES, crits and heavy spell hits (a quarter of its life or more) for HITSTOP_FRAMES_HEAVY. Visual only:
    // position and stun keep running underneath, the player is never affected. The Samurai's heavy hits set their own
    // longer hitstop with a stronger shake (scripts/samurai_heavy). Bosses keep their rhythm (G1).
    if(boss)return;
    _target.trail_hold=.3; // the gold trail of its bar holds a moment (K76, enemy_reaction_step)
    var heavy=_crit || (_sid>0 && _dmg>=_target.max_hp*.25);
    if((_sid<=0 || heavy) && (!variable_instance_exists(_target,"hitstop_t") || _target.hitstop_t<=-.1)) {
        _target.hitstop_t=(heavy ? HITSTOP_FRAMES_HEAVY : HITSTOP_FRAMES)/60;_target.hitstop_x=_target.x;_target.hitstop_y=_target.y;_target.hitstop_img=_target.image_index;_target.hitstop_amp=_crit ? 1.5 : 1;
    }
    // the picture twitches along the blow and springs back (no knockback: the position never changes, user 07.12.2026)
    if(instance_exists(ObjectPlayer)){_target.hit_dir=point_direction(ObjectPlayer.x,ObjectPlayer.y,_target.x,_target.y);_target.twitch_t=heavy ? .13 : .1;}
}
/// Which hits stagger (user 08.12.2026, the horde was too harmless: a staggered enemy neither walks nor touches): only
/// heavy ones - the finishing hits of the auto hit sequence (3, 6, 9), every blow of the Samurai (each one is heavy) and
/// the discharges (-3). Plain hits, spells, their ticks and reaction fields no longer hold an enemy; elites never
/// stagger (hit_reaction). Abilities that stun say so and set hit_stun themselves.
function hit_is_heavy(_source,_sid) {
    if(_sid==-3)return true;
    if(_sid!=0 || !instance_exists(ObjectPlayer))return false;
    if(variable_global_exists("selected_character") && global.selected_character=="Samurai")return true;
    return rx_is_finisher(rx_hit_info(_source)[0]);
}
#macro HITSTOP_FRAMES 2
#macro HITSTOP_FRAMES_HEAVY 3 // crits and heavy spell hits (K76)
#macro TWITCH_PX 3 // how far the picture of a struck enemy jumps along the blow (K76)
/// Draw-time swap for the hitstop picture: returns the real state to restore with enemy_hitstop_end (or undefined).
/// Since K76 also the twitch along the blow (twitch_t, hit_dir: ObjectMonster Create, set by hit_reaction).
function enemy_hitstop_begin() {
    var stop=variable_instance_exists(id,"hitstop_t") && hitstop_t>0,tw=variable_instance_exists(id,"twitch_t") && twitch_t>0;
    if(!stop && !tw)return undefined;
    var real_state={x:x,y:y,img:image_index};
    if(stop){var shake=((current_time div 33) mod 2==0 ? 1 : -1)*(variable_instance_exists(id,"hitstop_amp") ? hitstop_amp : 1);x=hitstop_x+shake;y=hitstop_y;image_index=hitstop_img;}
    if(tw){var k=min(1,twitch_t/.1),d=TWITCH_PX*k*k;x+=lengthdir_x(d,hit_dir);y+=lengthdir_y(d,hit_dir)*.6;}
    return real_state;
}
function enemy_hitstop_end(_s) {if(is_struct(_s)){x=_s.x;y=_s.y;image_index=_s.img;}}
function enemy_reaction_step(_dt) {
    // only ObjectMonster calls it (enemy_pursue, guardian_hold): its Create sets every field read here (perf 15.12.2026)
    hit_stun=max(0,hit_stun-_dt);stun_lockout=max(0,stun_lockout-_dt);
    hitstop_t-=_dt; // visual hitstop timer (runs to -0.1: short lockout)
    if(twitch_t>0)twitch_t-=_dt; // K76: the twitch along the blow
    if(hp_trail<hp)hp_trail=hp;else if(hp_trail>hp){if(trail_hold>0)trail_hold-=_dt;else hp_trail=max(hp,hp_trail-max_hp*1.5*_dt);} // gold trail of the bar (K76)
    // Perf 02.12.2026 (twice the horde): no knockback, nothing to move; a push under 0.5 px/s ends (invisible).
    if(knock_vx==0 && knock_vy==0)return;
    x=clamp(x+knock_vx*_dt,12,room_width-12);y=clamp(y+knock_vy*_dt,12,room_height-12);
    var decay=exp(-combat_config().knockback_decay*_dt);knock_vx*=decay;knock_vy*=decay;
    if(abs(knock_vx)<.5 && abs(knock_vy)<.5){knock_vx=0;knock_vy=0;}
}
function damage_source_kind(_sid,_status=false) {
    if(_status)return "Status Damage";if(_sid<=0)return "Base Weapon";
    var data=GetSpellData(_sid);return is_struct(data) && data.type==SPELL_TYPE.PASSIVE ? "Passive Effect" : "Active Spell";
}
function damage_number_add(_target,_amount,_sid,_status=false,_crit=false) {
    if(!variable_global_exists("damage_labels"))global.damage_labels=[];
    var mode=gf_dmg_mode();if(mode==2)return; // setting "Schadenszahlen: Aus" (K76, scripts/game_feel)
    // K76: weapon hits white, spells and their ticks in the bright tone of their element, crits amber and larger
    var source_kind=damage_source_kind(_sid,_status),el=_sid>0 ? fx_hit_element(_sid) : 0,color=_crit ? DMG_CRIT_COL : (el>0 ? style_base(el)[1] : c_white);
    // summed up (default): every hit of one target within DMG_SUM s adds into its newest number of the same kind; the
    // number swells a moment on each add. A crit stays its own number (it adds only into a crit).
    if(mode==1 && !_status) for(var i=array_length(global.damage_labels)-1;i>=0;i--) {
        var l=global.damage_labels[i];if(l.target!=_target.id || l.status || l.crit!=_crit || l.age>=DMG_SUM)continue;
        l.amount+=_amount;l.pop=1;if(!_crit)l.color=color;return;
    }
    // DoT ticks aggregate per target/source; never allocate sixty labels per second.
    if(_status) for(var i=0;i<array_length(global.damage_labels);i++) {
        var label=global.damage_labels[i];if(label.target==_target.id && label.sid==_sid && label.status && label.age<0.45) {label.amount+=_amount;label.pop=max(label.pop,.5);return;}
    }
    // Readable per target (visual-qa 27.11. and 09.12.2026: numbers stacked on the health bar, and two 22 a moment apart
    // read as "222"): a number starts just above the target's health bar; while earlier numbers of the same target are
    // still near that start, the new one sits one line above the highest of them; once that stack is full it adds into
    // the newest number of the same kind instead of covering more of the field.
    var s=variable_instance_exists(_target,"monster_scale") ? _target.monster_scale : 1,y0=_target.y-max(45,40*s+6),top=y0,n=0,last=undefined;
    for(var i=0;i<array_length(global.damage_labels);i++) {
        var l=global.damage_labels[i];if(l.target!=_target.id || l.status)continue;
        var ly=damage_label_y(l);if(ly<=y0-DMG_STACK-DMG_LINE)continue; // risen out of the stack
        top=min(top,ly);n++;if(l.source_kind==source_kind)last=l;
    }
    var ny=n>0 ? top-DMG_LINE : y0;
    if(ny<y0-DMG_STACK && is_struct(last)){last.amount+=_amount;last.pop=1;return;}
    if(array_length(global.damage_labels)>=96)array_delete(global.damage_labels,0,1);
    array_push(global.damage_labels,{target:_target.id,sid:_sid,source_kind:source_kind,status:_status,crit:_crit,amount:_amount,x:_target.x+(n mod 2==0 ? -3 : 3),y:ny,fy:_target.y,age:0,pop:1,color:color}); // fy: the feet (3D level: the number stands over them)
}
#macro DMG_SUM .35 // "Zusammengefasst": hits of one target within this time add into one number (K76)
#macro DMG_CRIT_COL $3EB2FF // amber of a critical hit (GameMaker BGR: #FFB23E)
/// K76: the damage numbers in the GUI over their place in the world, in the number face of the kit (UKF_NUM, with an
/// outline): crits larger and amber, a number swells a moment when it starts or grows. hud_draw calls it before the HUD.
function damage_numbers_draw() {
    heal_numbers_draw(); // K78: the green numbers of the hero's heals
    var L=global.damage_labels,n=array_length(L);if(n==0)return;
    var w3=w3_on(),k=display_get_gui_height()/VIEW_H,S=map_marker_screen(),H=S.hole;
    uk_begin(true);
    for(var i=0;i<n;i++) {
        var d=L[i];if(d.amount<.1)continue; // ticks below 0,1 are noise in a horde
        var h=damage_label_y(d),q=map_marker_gui(d.x,w3 ? d.fy : h);if(!q[2])continue;
        var gy=q[1]+(w3 ? (h-d.fy)*k : 0);if(gy<S.t || (q[0]>=H.x0 && gy<=H.y1))continue; // not under the time, the boss bar or the minimap
        var a=min(1,(.7-d.age)*4),px=(d.crit ? 22 : (d.status ? 12 : 15))*(1+.35*d.pop*d.pop);
        uk_textm(q[0],gy,uk_num(d.amount,(d.amount<1 || d.status) ? 1 : 0),UKF_NUM,px,d.color,a,1); // decimal comma like the rest of the UI
    }
    uk_end();
}
#macro HEAL_SUM .5       // "Zusammengefasst": heals within this time add into one green number (K78)
#macro HEAL_COL $7AE35B  // green of a heal number (GameMaker BGR: #5BE37A)
#macro HEAL_Y 54         // a heal number starts this far above the hero's feet
/// K78: every heal of the hero shows a green number over the figure, whatever gave it (ability, talent, equipment,
/// potion). The step watches the hero's life and shows what it rose by, so no source is missed. No heal: a rise that
/// only follows a larger maximum (bonus life of talents and equipment), the life of a new run and a life given back
/// after a fall. Parts below one point collect until they make a whole one (slow regeneration).
function heal_numbers_step(_dt) {
    if(!variable_global_exists("heal_labels"))global.heal_labels=[];
    var L=global.heal_labels,pl=ObjectPlayer,have=instance_exists(pl);
    for(var i=array_length(L)-1;i>=0;i--){var l=L[i];l.age+=_dt;l.pop=max(0,l.pop-_dt/.14);if(l.age>=.7){array_delete(L,i,1);continue;}
        if(have){l.x=pl.x;l.fy=pl.y;}} // the number stays with the hero
    if(!have)return;
    var token=variable_global_exists("run_token") ? global.run_token : 0;
    if(!variable_instance_exists(pl,"heal_token") || pl.heal_token!=token){pl.heal_seen=pl.hp;pl.heal_seen_max=pl.max_hp;pl.heal_part=0;pl.heal_token=token;return;}
    var up=pl.hp-pl.heal_seen,grown=max(0,pl.max_hp-pl.heal_seen_max),fallen=pl.heal_seen<=0;
    pl.heal_seen=pl.hp;pl.heal_seen_max=pl.max_hp;
    if(up<=grown || fallen || pl.hp<=0)return;
    pl.heal_part+=up-grown;if(pl.heal_part<1)return;
    var whole=floor(pl.heal_part);pl.heal_part-=whole;heal_number_add(whole);
}
/// One heal number over the hero. The setting "Schadenszahlen" holds for it too: summed up (default) heals within
/// HEAL_SUM s grow one number, "Alle" gives each heal its own line, "Aus" shows none.
function heal_number_add(_amount) {
    if(!variable_global_exists("heal_labels"))global.heal_labels=[];
    var mode=gf_dmg_mode(),L=global.heal_labels,pl=ObjectPlayer;if(mode==2 || _amount<=0 || !instance_exists(pl))return;
    var row=0;
    for(var i=array_length(L)-1;i>=0;i--){var l=L[i];
        if(mode==1 && l.age<HEAL_SUM){l.amount+=_amount;l.pop=1;return;}
        if(l.age<.3)row=max(row,l.row+1);} // "Alle": a heal right after another stands one line higher
    if(array_length(L)>=12)array_delete(L,0,1);
    array_push(L,{amount:_amount,x:pl.x,fy:pl.y,row:row mod 3,age:0,pop:1});
}
/// The heal numbers in the GUI (damage_numbers_draw): green, with a plus, in the number face of the kit.
function heal_numbers_draw() {
    if(!variable_global_exists("heal_labels"))return;
    var L=global.heal_labels,n=array_length(L);if(n==0)return;
    var w3=w3_on(),k=display_get_gui_height()/VIEW_H;
    uk_begin(true);
    for(var i=0;i<n;i++) {
        var d=L[i],up=HEAL_Y+d.row*DMG_LINE+d.age*DMG_RISE,q=map_marker_gui(d.x,w3 ? d.fy : d.fy-up);if(!q[2])continue;
        uk_textm(q[0],q[1]-(w3 ? up*k : 0),"+"+uk_num(d.amount,0),UKF_NUM,17*(1+.35*d.pop*d.pop),HEAL_COL,min(1,(.7-d.age)*4),1);
    }
    uk_end();
}
#macro DMG_LINE 10  // height of one damage number line (pixel font 5x7 with outline, plus a gap)
#macro DMG_STACK 30 // numbers of one target stack this far above their start; beyond, they add up
#macro DMG_RISE 27  // pixels a damage number rises over its life
/// Current height of a damage number (it rises over its life).
function damage_label_y(_l) {return _l.y-_l.age*DMG_RISE;}
function impact_add(_x,_y,_kind,_direction=0) {
    if(!variable_global_exists("impact_fx"))global.impact_fx=[];
    if(array_length(global.impact_fx)>=72)array_delete(global.impact_fx,0,1);
    array_push(global.impact_fx,{x:_x,y:_y,kind:_kind,dir:_direction,age:0});
}
function feedback_step(_dt) {
    heal_numbers_step(_dt); // K78: green numbers for every heal of the hero
    for(var i=array_length(global.impact_fx)-1;i>=0;i--) {global.impact_fx[i].age+=_dt;if(global.impact_fx[i].age>=0.22)array_delete(global.impact_fx,i,1);}
    for(var i=array_length(global.damage_labels)-1;i>=0;i--) {var l=global.damage_labels[i];l.age+=_dt;l.pop=max(0,l.pop-_dt/.14);if(l.age>=0.7)array_delete(global.damage_labels,i,1);}
}
function feedback_draw() {
    var w3=global.w3_fx; // 3D level: hit sparks and numbers stand upright at the body (scripts/world3d)
    for(var i=0;i<array_length(global.impact_fx);i++) {
        var e=global.impact_fx[i],f=e.age/0.22,col=style_ramp(style_kind_element(e.kind))[1]; // central table (style_colors, K46)
        if(w3)w3_up(e.x,e.y);
        draw_set_alpha(1-f);draw_set_color(col);
        for(var n=0;n<5;n++) {
            var a=e.dir+n*72,r=5+f*18;
            draw_line_width(round(e.x+lengthdir_x(r*0.4,a)),round(e.y+lengthdir_y(r*0.4,a)),round(e.x+lengthdir_x(r,a)),round(e.y+lengthdir_y(r,a)),2);
        }
        if(e.kind!="bolt"){draw_set_alpha(.28*(1-f));draw_circle(e.x,e.y,4+f*7,false);}
    }
    draw_set_alpha(1);gf_corpses_draw(w3); // K76: slain enemies tip over and flash (scripts/game_feel)
    if(w3)w3_ground(); // the damage numbers stand in the GUI since K76 (damage_numbers_draw)
    draw_set_alpha(1);draw_set_color(c_white);
}
#macro FIREBALL_CONTACT_RADIUS 18
function projectile_setup() {
    hit_targets=[];hit_done=false;damage_radius=20;visual_width=104;visual_height=104;
    if(object_index==ObjectFireball) {damage_radius=FIREBALL_CONTACT_RADIUS;visual_width=84;visual_height=84;}
    speed=0;
}
function projectile_draw() {
    if(variable_instance_exists(id,"class_weapon_v2") && class_weapon_v2) {
        var arrow=projectile_kind=="bolt",vel=variable_instance_exists(id,"shot_vel") ? shot_vel : 0;
        // its band grows out of the bow or the staff (K52, scripts/hit_bands): steel or the element of the hit
        class_shot_draw(arrow ? 4 : 0,x,y,19+class_tier*3,direction,1,vel,min(arrow ? HB_TRAIL_ARROW : HB_TRAIL_BOLT,point_distance(xstart,ystart,x,y)));
        return;
    }
    // the fireball (the only projectile besides the class shots)
    if(S3D_BODIES && object_index==ObjectFireball && spell_id==101)return; // with the bodies of K68, s3d_classics owns the entire fireball
    var kind=object_index==ObjectFireball ? "fire" : projectile_kind;
    vfx_projectile_draw(kind,x,y,direction,damage_radius,variable_instance_exists(id,"spell_id") && spell_id>0 ? vfx_spell_band(spell_id) : 1,sprite_index,image_index,spell_element_color(style_kind_element(kind))); // central table (style_colors, K46)
    draw_set_alpha(1);draw_set_color(c_white);
}
function pickup_hint_draw() {
    with(ObjectMagnetOrb) {
        w3_fx_up(x,y);
        draw_set_color(make_color_rgb(122,255,242));draw_circle(x,y-12,21,true);
        if(instance_exists(ObjectPlayer) && point_distance(x,y,ObjectPlayer.x,ObjectPlayer.y)<100) {draw_set_halign(fa_center);draw_set_font(world_font());world_text(x,y-42,"MAGNET");draw_set_font(-1);draw_set_halign(fa_left);}
    }
    w3_fx_end(global.w3_fx);
    draw_set_color(c_white);
}
/// A label in the world with world_font: the smooth font at half size, filtered (K67, Visuelles Leitbild 4.5).
function world_text(_x,_y,_s) {paint_begin();draw_text_transformed(_x,_y,_s,PAINT_K,PAINT_K,0);paint_end();}
/// Font for numbers and labels in the world: smooth digits and capitals (spr_probe_font, Aileron, generated by
/// tests/tools/art/import_temple_art.py), white fill tinted by the draw colour, dark rim; drawn by world_text.
function world_font() {
    if(!variable_global_exists("world_font_id") || !font_exists(global.world_font_id))global.world_font_id=font_add_sprite_ext(spr_probe_font,"0123456789.,+-%ABCDEFGHIJKLMNOPQRSTUVWXYZ",true,1);
    return global.world_font_id;
}
