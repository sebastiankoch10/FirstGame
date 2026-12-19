/// Timing and UI rules added without replacing the existing weapon/spell/audio systems.
function movement_config() {
    // dive_from / dive_to: share of the jump in which a second press starts the dive (was a window of 0.08 s at the apex).
    // Order 28.11. (untested design values): dodge_cooldown 1.5 -> 1.1, landing_recovery 0.35 -> 0.2, wide dive window.
    static cfg={jump_duration:0.66,jump_height:68,dive_from:0.20,dive_to:0.85,dive_duration:0.10,
        slide_duration:0.30,slide_distance:135,slide_speed:9,dodge_duration:0.16,dodge_cooldown:1.1,
        slide_iframes:0.16,landing_recovery:0.20,slide_recovery:0.65,input_buffer:0.15}; // slide_iframes: invulnerable start of a slide (28.11., untested design value; the roll is invulnerable for dodge_duration)
    // input_buffer (K76, user 19.12.2026): a roll or jump pressed up to 0.15 s too early still happens as soon as it can
    return cfg;
}
function movement_step(_pl,_dt,_moving,_direction,_move_amount,_jump_press,_dodge_press) {
    var cfg=movement_config(),dt=min(max(0,_dt),0.05),started=false;
    var start_x=_pl.x,start_y=_pl.y;
    if(variable_instance_exists(_pl,"boss_root_time") && _pl.boss_root_time>0)_move_amount*=.25;
    _pl.invulnerable_timer=max(0,_pl.invulnerable_timer-dt*60);
    if(!variable_instance_exists(_pl,"slide_iframe_time"))_pl.slide_iframe_time=0;
    _pl.slide_iframe_time=max(0,_pl.slide_iframe_time-dt);
    if(!variable_instance_exists(_pl,"dodge_buffer")){_pl.dodge_buffer=0;_pl.jump_buffer=0;_pl.dodge_ready_flash=0;_pl.dodge_was_ready=true;}
    _pl.mobility_cooldown=max(0,_pl.mobility_cooldown-dt);
    _pl.dodge_cooldown=max(0,_pl.dodge_cooldown-dt);
    // K76: the roll becoming ready again (also through a reset by an ability) flashes under the hero and sounds quietly (move_ready_draw)
    var roll_ready=_pl.dodge_cooldown<=0;
    if(roll_ready && !_pl.dodge_was_ready){_pl.dodge_ready_flash=1;fg_sfx("roll_ready");}
    _pl.dodge_was_ready=roll_ready;_pl.dodge_ready_flash=max(0,_pl.dodge_ready_flash-dt*4);
    // K76 input buffer: a press is kept for cfg.input_buffer and spent when the move starts
    _pl.dodge_buffer=_dodge_press ? cfg.input_buffer : max(0,_pl.dodge_buffer-dt);
    _pl.jump_buffer=_jump_press ? cfg.input_buffer : max(0,_pl.jump_buffer-dt);
    if(variable_instance_exists(_pl,"guard_time"))_pl.guard_time=max(0,_pl.guard_time-dt); // talents: Ueberlebenswille
    if(variable_instance_exists(_pl,"rush_time"))_pl.rush_time=max(0,_pl.rush_time-dt);    // talents: Windschritt
    // K76 roll priority: on the ground the roll cuts the recovery after a landing or a slide (mobility_cooldown); in the air it stays blocked
    if(_pl.motion_state==player_motion_state.grounded && _pl.dodge_timer<=0) {
        if(_pl.dodge_buffer>0 && _pl.dodge_cooldown<=0) {
            _pl.dodge_buffer=0;_pl.jump_buffer=0;_pl.mobility_cooldown=0;
            _pl.dodge_direction=_moving ? _direction : _pl.facing_direction;
            _pl.rush_time=2;_pl.dodge_timer=cfg.dodge_duration;_pl.dodge_elapsed=0;_pl.dodge_cooldown=max(.6,cfg.dodge_cooldown-talent_stat("dodge_cd"));fg_sfx("dodge");spell_event_roll(_pl);
        } else if(_pl.jump_buffer>0 && _pl.mobility_cooldown<=0) {
            _pl.jump_buffer=0;
            _pl.jump_direction=_moving ? _direction : _pl.facing_direction;
            _pl.motion_state=player_motion_state.rising;_pl.jump_time=0;_pl.jump_second_used=false;started=true;fg_sfx("jump");
        }
    }
    if(_pl.dodge_timer>0) {
        // movement talents (28.11.): the roll covers a little more ground in the same time, it is not stretched in time
        var roll_speed=510*(1+talent_stat("dodge_pct"));
        _pl.x+=lengthdir_x(roll_speed*dt,_pl.dodge_direction);_pl.y+=lengthdir_y(roll_speed*dt,_pl.dodge_direction);
        _pl.dodge_timer=max(0,_pl.dodge_timer-dt);_pl.dodge_elapsed+=dt;
        if(_pl.dodge_timer<=0) _pl.mobility_cooldown=max(_pl.mobility_cooldown,cfg.landing_recovery*(1-talent_stat("land_pct")));
    } else if(_pl.motion_state==player_motion_state.grounded) {
        if(_moving) {_pl.x+=lengthdir_x(_move_amount*60*dt,_direction);_pl.y+=lengthdir_y(_move_amount*60*dt,_direction);horde_block(_pl,start_x,start_y);}
    } else if(_pl.motion_state==player_motion_state.rising || _pl.motion_state==player_motion_state.falling) {
        var input_time=_pl.jump_time;
        _pl.jump_time+=dt;_pl.jump_elapsed=_pl.jump_time*60;
        if(_moving) _pl.jump_direction=_direction;
        var leap_speed=_pl.moveSpeed*1.25*(1+talent_stat("jump_pct")); // movement talents: wider jump, same duration and height
        _pl.x+=lengthdir_x(leap_speed*60*dt,_pl.jump_direction);_pl.y+=lengthdir_y(leap_speed*60*dt,_pl.jump_direction);
        var progress=clamp(_pl.jump_time/cfg.jump_duration,0,1);
        _pl.jump_height=4*cfg.jump_height*progress*(1-progress);
        _pl.motion_state=progress<0.5 ? player_motion_state.rising : player_motion_state.falling;
        // A press outside the window is ignored and costs nothing; only the dive itself uses up the second press. The dive is
        // not buffered (K76): a double press right after take-off must not turn into a dive.
        if(!started && _jump_press && !_pl.jump_second_used && input_time>=cfg.jump_duration*cfg.dive_from-0.000001 && input_time<=cfg.jump_duration*cfg.dive_to+0.000001) {
            _pl.jump_second_used=true;_pl.jump_buffer=0;
            _pl.motion_state=player_motion_state.diving;_pl.dive_direction=_pl.jump_direction;
            _pl.dive_time=0;_pl.dive_start_height=_pl.jump_height;
        }
        if(progress>=1) {
            _pl.jump_height=0;_pl.jump_time=0;_pl.motion_state=player_motion_state.grounded;
            _pl.mobility_cooldown=cfg.landing_recovery*(1-talent_stat("land_pct"));
        }
    } else if(_pl.motion_state==player_motion_state.diving) {
        _pl.dive_time+=dt;
        _pl.x+=lengthdir_x(_pl.moveSpeed*1.5*60*dt,_pl.dive_direction);_pl.y+=lengthdir_y(_pl.moveSpeed*1.5*60*dt,_pl.dive_direction);
        _pl.jump_height=lerp(_pl.dive_start_height,0,clamp(_pl.dive_time/cfg.dive_duration,0,1));
        if(_pl.dive_time>=cfg.dive_duration) {
            _pl.jump_height=0;_pl.motion_state=player_motion_state.sliding;_pl.slide_timer=0;_pl.slide_iframe_time=cfg.slide_iframes;
            _pl.slide_remaining=cfg.slide_distance;_pl.slide_speed=cfg.slide_speed;_pl.slide_direction=_pl.dive_direction;fg_sfx("slide");
        }
    } else if(_pl.motion_state==player_motion_state.sliding) {
        var distance=min(_pl.slide_remaining,_pl.slide_speed*60*dt);
        _pl.x+=lengthdir_x(distance,_pl.slide_direction);_pl.y+=lengthdir_y(distance,_pl.slide_direction);
        _pl.slide_remaining-=distance;_pl.slide_speed=max(0,_pl.slide_speed-dt*12);_pl.slide_timer+=dt;
        if(_pl.slide_timer>=cfg.slide_duration || _pl.slide_remaining<=0 || _pl.slide_speed<=0) {
            _pl.motion_state=player_motion_state.grounded;_pl.slide_remaining=0;_pl.slide_speed=0;
            _pl.mobility_cooldown=cfg.slide_recovery;
        }
    }
    var old_x=_pl.x,old_y=_pl.y;
    _pl.x=clamp(_pl.x,_pl.collision_half_width,room_width-_pl.collision_half_width);
    _pl.y=clamp(_pl.y,_pl.collision_half_height,room_height-_pl.collision_half_height);
    scenery_resolve(_pl,start_x,start_y);
    if(_pl.motion_state==player_motion_state.sliding && (_pl.x!=old_x || _pl.y!=old_y)) {
        _pl.motion_state=player_motion_state.grounded;_pl.mobility_cooldown=cfg.slide_recovery;
    }
}
/// K76 (user 19.12.2026): readiness of the roll as a small arc on the ground under the hero (GUI). While the roll cools
/// down the arc fills from the middle outwards; when it is ready again it flashes once and fades (dodge_ready_flash).
function move_ready_draw() {
    if(!instance_exists(ObjectPlayer))return;
    var pl=ObjectPlayer;if(pl.hp<=0 || !variable_instance_exists(pl,"dodge_ready_flash"))return;
    var cd=pl.dodge_cooldown,fl=pl.dodge_ready_flash;if(cd<=0 && fl<=0)return;
    var P=map_marker_gui(pl.x,pl.y);if(!P[2])return;
    var full=max(.6,movement_config().dodge_cooldown-talent_stat("dodge_cd")),f=cd>0 ? clamp(1-cd/full,0,1) : 1;
    var r=19,cx=P[0],cy=P[1]-r+7,half=.17,col=uk_hex($bfe6ff);
    uk_begin(true);
    if(cd>0) {
        uk_ring(cx,cy,r,3,c_black,.42,.5-half,half*2);
        uk_ring(cx,cy,r,3,col,.85,.5-half*f,half*2*f);
    }
    if(fl>0){var g=1-fl;uk_ring(cx,cy-g*3,r+g*7,3-g*1.5,c_white,fl*.9,.5-half-g*.06,(half+g*.06)*2);}
    uk_end();
}
function player_health_draw() {
    if(health_visible_time<=0) return;
    var xx=x-31,yy=y-jump_height-68;
    draw_set_alpha(1);draw_set_color(make_color_rgb(12,17,24));draw_rectangle(xx-2,yy-2,xx+64,yy+7,false);
    draw_set_color(make_color_rgb(219,193,137));draw_rectangle(xx-2,yy-2,xx+64,yy+7,true);
    draw_set_color(make_color_rgb(224,173,73));draw_rectangle(xx,yy,xx+60*clamp(hud_hp_trail/max_hp,0,1),yy+5,false);
    draw_set_color(make_color_rgb(213,64,82));draw_rectangle(xx,yy,xx+60*clamp(hp/max_hp,0,1),yy+5,false);
    draw_set_halign(fa_center);draw_set_valign(fa_bottom);draw_set_color(c_white);
    ui_text(x,yy-4,string(ceil(hp))+" / "+string(max_hp));
    if(hud_hit_flash>0) {draw_set_color(make_color_rgb(255,130,112));ui_text(x+50,yy-4,"-"+string_format(last_damage_taken,0,0));}
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(c_white);
}
function format_round_time(_seconds) {
    var seconds=max(0,floor(_seconds)),minutes=seconds div 60;
    return (minutes<10 ? "0" : "")+string(minutes)+":"+(seconds mod 60<10 ? "0" : "")+string(seconds mod 60);
}

function ui_modal_draw() {
 shader_reset();gpu_set_texfilter(false);gpu_set_blendmode(bm_normal);draw_set_alpha(1);draw_set_font(-1);draw_set_halign(fa_left);draw_set_valign(fa_top);
 if(!global.game_paused){feedback_toast_draw();return;}
 if(world_map_active()){world_map_draw();return;} // Tab: world map (scripts/world_map)
 if(edrag_active()){edrag_draw();return;} // drag menu of the element containers (scripts/element_drag)
 if(echoice_active()){echoice_draw();return;} // choice of an element orb (scripts/element_choice, K71)
 if(global.game_over || global.normal_pause_active){round_menu_draw();return;}
 if(global.chest_collected || global.levelup_active)spell_choices_draw();
}

/// Explicit electrical chain: no projectile multiplier and no repeated target per cast.
/// _splash (rank 6 on, user order 01.12.2026): every target also strikes the normal enemies around it (60 % damage).
/// _variants: the choice ranks of Kettenblitz apply (fork: each jump splits once, 75 % damage; ladder: status targets
/// first and double; scripts/spell_variants). The last position is kept for the ball lightning.
function cast_chain_lightning(_first,_damage,_targets,_hop_range,_owner,_splash=0,_variants=false) {
    var visited=[],target=_first,ax=_owner.x,ay=_owner.y-12,fork=_variants && spell_var(103,"fork"),ladder=_variants && spell_var(103,"ladder"),dmg_k=fork ? .75 : 1;
    repeat(_targets) {
        if(!instance_exists(target) || target.hp<=0 || !combat_target_visible(target)) break;
        var bx=target.x,by=target.y-12;
        array_push(visited,target.id);
        apply_attack_damage(target,_damage*dmg_k*((ladder && spell_status_on(target)) ? 2 : 1),_owner,SPELL.LIGHTNING);target.shock_time=max(target.shock_time,round(GetSpellData(SPELL.LIGHTNING).shock_time));impact_add(target.x,target.y-12,"lightning");
        if(_splash>0) {
            var around=spell_targets(bx,by,_splash);
            for(var sp=0;sp<array_length(around);sp++){var s=around[sp];if(s==target || boss_is_actor(s) || (variable_instance_exists(s,"boss_minion") && s.boss_minion))continue;apply_attack_damage(s,_damage*.6,_owner,SPELL.LIGHTNING);}
            // the crackle of the technique book at each target (K46, Kette Stufe 6/9; the impact sheet read as white
            // clouds at seven targets, recording 04.12.2026); the burst gives only its light
            spell_fx_burst(bx,by,_splash,3,.26,2,"none");tech_fx_add("kette",bx,by+8,3,tech_row(spell_level(SPELL.LIGHTNING)),.4,2,1);
        }
        // Visual band from the spell level (docs/Design/Fähigkeiten, VFX & Audio.md 4): compact at 1-3, full at 7-9.
        var band=vfx_spell_band(SPELL.LIGHTNING);
        // one burst per target: with the splash (rank 6 on) its burst already shows the area, no second one on top
        // (no stacking, user 04.12.2026 "weniger leuchten")
        if(_splash<=0){if(band==2)spell_fx_burst(bx,by,56,3,.3,2); else if(band==1)spell_fx_burst(bx,by,34,3,.24,1);}
        light_own(bx,by,band==2 ? 150 : (band==1 ? 130 : 110),style_ramp(3)[2],band==0 ? .5 : .55,.22);
        // the bolt leaves the player and lands on the first target with the strike (no bolt from the sky any more: user
        // 04.12.2026, "der kommt ja vom Spieler"; sky bolts stay for clouds and columns)
        chain_segment_add(ax,ay,bx,by,band,array_length(visited)==1,SPELL.LIGHTNING);
        ax=bx;ay=by;
        var next_target=noone,best=_hop_range*2+0.001,second=noone,best2=best,types=[ObjectMonster,ObjectBossMonster];
        for(var t=0;t<2;t++) for(var i=0;i<instance_number(types[t]);i++) {
            var e=instance_find(types[t],i);
            if(e.hp<=0 || array_contains(visited,e.id) || !combat_target_visible(e)) continue;
            var dist=point_distance(ax,ay,e.x,e.y-12);if(dist>_hop_range)continue;
            if(ladder && spell_status_on(e))dist*=.5; // the ladder prefers burning, slowed, frozen and marked enemies
            if(dist<best) {best2=best;second=next_target;best=dist;next_target=e;} else if(dist<best2){best2=dist;second=e;}
        }
        if(fork && instance_exists(second) && second.hp>0){apply_attack_damage(second,_damage*dmg_k*.5,_owner,SPELL.LIGHTNING);chain_segment_add(ax,ay,second.x,second.y-12,band,false,SPELL.LIGHTNING);} // the fork
        target=next_target;
    }
    global.chain_last_x=ax;global.chain_last_y=ay;
    return array_length(visited);
}
function chain_visual_step(_dt) {
    for(var i=array_length(global.chain_segments)-1;i>=0;i--) {
        global.chain_segments[i].life-=_dt;
        if(global.chain_segments[i].life<=0) array_delete(global.chain_segments,i,1);
    }
}
/// Lightning (spell 103) as a composite pixel effect in three visual bands (docs/Design/Fähigkeiten, VFX & Audio.md 2/4).
/// Purely visual: damage, targets, hop range and timing are unchanged.
/// Band from the spell level: 1-3 basis, 4-6 middle, 7-9 endgame.
function vfx_band(_level) {return _level>=6 ? 2 : (_level>=4 ? 1 : 0);} // the big step of rank 6 is also the visible one (01.12.2026)
/// Intensity of a band: basis .55, middle .8, endgame 1 (alpha/glow multiplier, never the hit radius).
function vfx_band_alpha(_band) {return _band<=0 ? .55 : (_band==1 ? .8 : 1);}
/// Band of a learned spell; global.vfx_band_override (0-2) forces a band for previews and capture tests.
function vfx_spell_band(_sid) {return variable_global_exists("vfx_band_override") ? global.vfx_band_override : vfx_band(spell_level(_sid));}
/// Deterministic hash in [-1,1] (no global RNG: seeded runs stay comparable).
function vfx_hash(_a,_b) {var v=sin(_a*12.9898+_b*78.233)*43758.5453;return (v-floor(v))*2-1;}
/// One chain segment: a jagged core regenerated every 45 ms, short branches, impact cross, sparks.
function chain_segment_add(_ax,_ay,_bx,_by,_band,_strike=false,_spell=0) {
    if(array_length(global.chain_segments)>=96)array_delete(global.chain_segments,0,1);
    var life=_band==2 ? .3 : (_band==1 ? .26 : .22);
    array_push(global.chain_segments,{source_spell:_spell,ax:_ax,ay:_ay,bx:_bx,by:_by,life:life,total:life,band:_band,seed:random_seed_free(),strike:_strike});
    // Player lightning: a strike flashes with the band (basis small, endgame lifts the scene a little); never every hop.
    // softened 27.11.: the endgame strike washed the boss out white (own effects stay below boss dangers, Kampf 8)
    if(_strike && _band>=1)light_own_flash(_bx,_by,_band==2 ? 210 : 150,style_ramp(3)[1],_band==2 ? 1.1 : .9,.22,_band==2 ? .08 : 0,.25);
    // graphics overhaul: a strike lands with a white core, crackling spark lines and a shock ring; every hop sparks
    if(_strike){fxp_impact(_bx,_by,3,.35+.25*_band);if(_band>=2)fx_aberration(1.5,.12);}
    else repeat(fxp_n(2+_band)){var a2=vfx_random(360);fxp_add(_bx,_by,lengthdir_x(180,a2),lengthdir_y(180,a2),vfx_random_range(.06,.14),3,1,FXP_STREAK,FXP_EMIT,0,4,0);}
    // Sparks at the struck point (pixel particles, count by band).
    var n=_band==2 ? 10 : (_band==1 ? 6 : 3);
    for(var i=0;i<n;i++) {
        var a=point_direction(_ax,_ay,_bx,_by)+180+vfx_hash(i,_bx)*80,sp=70+abs(vfx_hash(_by,i))*110;
        spell_particle(_bx,_by,lengthdir_x(sp,a),lengthdir_y(sp,a)-20,.14+abs(vfx_hash(i,_by))*.16,1+(_band>=1 && i mod 3==0),i mod 2==0 ? c_white : make_color_rgb(140,214,255),4,160);
    }
}
/// Seed without touching the global random state.
function random_seed_free() {if(!variable_global_exists("vfx_seed_counter"))global.vfx_seed_counter=0;global.vfx_seed_counter=(global.vfx_seed_counter+1) mod 100000;return global.vfx_seed_counter*7.31;}
function chain_bolt_points(_e,_tick,_amp) {
    var len=point_distance(_e.ax,_e.ay,_e.bx,_e.by),n=clamp(round(len/20),4,14),dir=point_direction(_e.ax,_e.ay,_e.bx,_e.by);
    var nx=lengthdir_x(1,dir+90),ny=lengthdir_y(1,dir+90),pts=[];
    for(var p=0;p<=n;p++) {
        var t=p/n,off=(p==0 || p==n) ? 0 : vfx_hash(_e.seed+p,_tick)*_amp*(1-abs(t-.5)*1.2);
        array_push(pts,[round(lerp(_e.ax,_e.bx,t)+nx*off),round(lerp(_e.ay,_e.by,t)+ny*off)]);
    }
    return pts;
}
function chain_polyline(_pts,_w) {for(var p=1;p<array_length(_pts);p++)draw_line_width(_pts[p-1][0],_pts[p-1][1],_pts[p][0],_pts[p][1],_w);}
function chain_visual_draw() {
    if(!variable_global_exists("chain_segments"))return;
    // colours from the lightning ramp of the central table (style_colors: core, light, body, shadow; K46 8.2)
    var tick=floor(current_time/45),R=style_ramp(3,style_side()),glow2=merge_color(R[2],R[3],.5);gpu_set_blendmode(bm_add);
    for(var i=0;i<array_length(global.chain_segments);i++) {
        var e=global.chain_segments[i],b=variable_struct_exists(e,"band") ? e.band : 1,tot=variable_struct_exists(e,"total") ? e.total : .28;
        if(!variable_struct_exists(e,"seed"))e.seed=i*3.7;
        var k=clamp(e.life/tot,0,1),age=tot-e.life,amp=b==2 ? 9 : (b==1 ? 7 : 5);
        var pts=chain_bolt_points(e,tick,amp);
        // Glow: none at basis, soft at middle, wide double glow at endgame.
        if(b>=1){draw_set_color(R[3]);draw_set_alpha(.30*k);chain_polyline(pts,b==2 ? 9 : 6);}
        if(b==2){draw_set_color(glow2);draw_set_alpha(.18*k);chain_polyline(pts,15);}
        draw_set_color(R[2]);draw_set_alpha(.95*k);chain_polyline(pts,b==2 ? 3 : 2);
        if(b>=1){draw_set_color(R[0]);draw_set_alpha(k);chain_polyline(pts,1);}
        // Branches: short forks, only in the first 60 % of the life.
        if(age<tot*.6) {
            var forks=b==2 ? 4 : (b==1 ? 2 : 1);
            for(var f=0;f<forks;f++) {
                var at=1+floor(abs(vfx_hash(e.seed,f+tick))*(array_length(pts)-2)),p0=pts[at];
                var dir=point_direction(e.ax,e.ay,e.bx,e.by)+(f mod 2==0 ? 1 : -1)*(40+abs(vfx_hash(f,e.seed))*35);
                var l1=10+abs(vfx_hash(tick,f))*(8+b*6),q1=[round(p0[0]+lengthdir_x(l1,dir)),round(p0[1]+lengthdir_y(l1,dir))];
                var q2=[round(q1[0]+lengthdir_x(l1*.6,dir+vfx_hash(f,tick)*40)),round(q1[1]+lengthdir_y(l1*.6,dir+vfx_hash(f,tick)*40))];
                draw_set_color(R[1]);draw_set_alpha(.8*k);chain_polyline([p0,q1,q2],1);
            }
        }
        // Impact cross on the struck point for the first 80 ms.
        if(age<.08){var s=b==2 ? 7 : (b==1 ? 5 : 3),cx=round(e.bx),cy=round(e.by);draw_set_color(c_white);draw_set_alpha(1);draw_rectangle(cx-s,cy,cx+s,cy,false);draw_rectangle(cx,cy-s,cx,cy+s,false);}
    }
    gpu_set_blendmode(bm_normal);draw_set_alpha(1);draw_set_color(c_white);
}
function draw_upgrade_orbs(_x,_y,_level,_spacing=9,_color=12642292) {
    var level=clamp(floor(_level),0,9);
    for(var i=0;i<9;i++) {
        var xx=_x+i*_spacing;
        if(i<level) {
            draw_set_color(make_color_rgb(47,82,106));draw_circle(xx,_y,4,false);
            draw_set_color(_color);draw_circle(xx,_y,2.5,false);
            draw_set_color(make_color_rgb(239,252,255));draw_point(xx-1,_y-1);
        } else {draw_set_color(make_color_rgb(41,48,62));draw_circle(xx,_y,2.5,false);}
    }
    draw_set_color(c_white);
}
function pause_geometry() {
    // normal pause: a narrow action column, the rest of the screen belongs to the tabs (order 28.11., scripts/pause_tabs);
    // review scenarios keep the wide column for their long labels and the verdict buttons
    var w=display_get_gui_width(),h=display_get_gui_height(),wide=review_active();
    return {x:18,y:84,w:wide ? w*0.22 : 190,h:wide ? 48 : 40,gap:14,character_x:w*0.36,ability_x:w*0.55,
        ability_w:w*0.45-18,ability_y:76,row:min(35,(h-140)/12)};
}
/// Row pitch of the pause list: 62 px, compressed only when _count rows would reach the help lines at the bottom
/// (review scenarios with both verdict rows). The normal pause menu keeps 62.
function pause_row_pitch(_count) {var ui=pause_geometry(),bottom=display_get_gui_height()-80,base=review_active() ? 62 : 50;return (_count<2 || ui.y+(_count-1)*base+ui.h<=bottom) ? base : max(ui.h+4,floor((bottom-ui.h-ui.y)/(_count-1)));}

/// Minimap (K75, concept B): a square of 220 HUD pixels in a stone frame top right, a shade over its edge; the temple
/// court is marked as soon as it stands (minute 5). Since 07.12.2026 (user, play test 23) it is the world map in small:
/// its land fitted to the square, the unexplored part dark, the found places, the goal, the dropped gear, the hero's
/// pin with his view and the markers (scripts/map_markers); a left click sets a marker, a right click removes one.
function hud_minimap_geometry() {
    var c=hud_corner(),s=c.size-4,lw=map_land_w(),lh=map_land_h(),k=min(s/lw,s/lh),dw=lw*k,dh=lh*k;
    return {x:c.mx,y:c.my,size:c.size,k:k,ox:c.mx+(c.size-dw)/2,oy:c.my+(c.size-dh)/2,dw:dw,dh:dh};
}
function hud_minimap_hit(_x,_y) {
    if(!variable_global_exists("minimap_visible") || !global.minimap_visible || !level_actor_room())return false;
    var G=hud_minimap_geometry();return point_in_rectangle(_x,_y,G.ox,G.oy,G.ox+G.dw,G.oy+G.dh);
}
/// Clicks on the minimap (hud_step): left sets a marker there, right removes the one under the pointer.
function hud_minimap_step() {
    if(global.game_paused || !instance_exists(ObjectPlayer))return;
    var l=mouse_check_button_pressed(mb_left),r=mouse_check_button_pressed(mb_right),hm=hud_mouse(),mx=hm.x,my=hm.y; // HUD px since K55
    if((!l && !r) || !hud_minimap_hit(mx,my))return;
    var G=hud_minimap_geometry(),wx=(mx-G.ox)/G.k,wy=(my-G.oy)/G.k;
    if(l)map_marker_add(wx,wy);else map_marker_remove_near(wx,wy,8/G.k,5/G.k); // the middle of the 12 px pin
    ObjectPlayer.mouse_move_armed=false; // the click is for the map: the hero does not walk to the corner
}
/// The unexplored part of the level on the minimap: dark cells, drawn into a surface twice a second.
function hud_minimap_fog(_G) {
    var p=run_progress();if(!p.placed || p.room!=room || p.cols<=0)return;
    if(!variable_global_exists("minimap_fog"))global.minimap_fog={surf:-1,t:0,w:0,h:0};
    var F=global.minimap_fog,w=max(1,ceil(_G.dw)),h=max(1,ceil(_G.dh));
    if(!surface_exists(F.surf) || F.w!=w || F.h!=h){if(surface_exists(F.surf))surface_free(F.surf);F.surf=surface_create(w,h);F.w=w;F.h=h;F.t=0;}
    if(current_time>=F.t) {
        F.t=current_time+500;var cw=RP_CELL*_G.k;
        uk_plain_begin(); // the surface is drawn in its own pixels, not on the canvas of the HUD
        surface_set_target(F.surf);draw_clear_alpha(c_black,0);draw_set_alpha(1);draw_set_color(make_color_rgb(8,12,16));
        for(var r=0;r<p.rows;r++)for(var c=0;c<p.cols;c++)if(!p.explored[r*p.cols+c])draw_rectangle(c*cw,r*cw,(c+1)*cw,(r+1)*cw,false);
        surface_reset_target();uk_plain_end();
    }
    draw_surface_ext(F.surf,_G.ox,_G.oy,1,1,0,c_white,.72);
}
function hud_minimap() {
    if(!global.minimap_visible || !instance_exists(ObjectPlayer)) return;
    // HUD pixels, inside the kit block of hud_draw; the icons of the world map at 0.6 of their size
    var c=hud_corner(),G=hud_minimap_geometry(),pl=ObjectPlayer,lvl=level_actor_room(),ik=.6;
    uk_piece(spr_uk_mapframe,0,c.fx,c.fy);uk_rect(c.mx,c.my,c.size,c.size,0,uk_hex($0c0a0e),.8);
    if(lvl) { // the land of the world map, the unexplored part, the found places and the goal
        uk_plain_begin();var L=world_map_layout(),s=world_map_surface(L);uk_plain_end(); // the map is drawn into its surface in its own pixels
        if(surface_exists(s))draw_surface_ext(s,G.ox,G.oy,G.k/L.k,G.k/L.k,0,c_white,.85);
        hud_minimap_fog(G);
        var p=run_progress();
        if(p.room==room)for(var i=0;i<array_length(p.pois);i++){var o=p.pois[i];if(o.found)world_map_icon(o.kind,G.ox+o.x*G.k,G.oy+o.y*G.k,ik);}
        mev_map_icons(G.ox,G.oy,G.k,ik);
        var goal=world_map_goal();if(is_struct(goal))world_map_icon("goal",G.ox+goal.x*G.k,G.oy+goal.y*G.k,ik*1.1);
    }
    draw_set_alpha(1);equipment_minimap_draw(G.ox,G.oy,G.k);
    if(variable_global_exists("dwp") && is_struct(global.dwp) && variable_struct_exists(global.dwp,"built") && global.dwp.built) {
        var tx=G.ox+global.dwp.cx*G.k,ty=G.oy+global.dwp.cy*G.k,tc=uk_hex($ecc880);
        uk_frame(tx-5,ty-3,10,7,0,1.5,tc,.9);uk_rect(tx-1.5,ty-6,3,3,0,tc,.9);
    }
    var r=combat_view_rect(),vx=G.ox+max(0,r.left)*G.k,vy=G.oy+max(0,r.top)*G.k;
    uk_frame(vx,vy,G.ox+min(map_land_w(),r.right)*G.k-vx,G.oy+min(map_land_h(),r.bottom)*G.k-vy,1,1.5,uk_hex($e9dcc0),.45); // what the camera sees
    if(lvl){var M=map_markers();for(var i=0;i<array_length(M);i++)map_marker_draw(M[i],clamp(G.ox+M[i].x*G.k,G.x+9,G.x+G.size-9),clamp(G.oy+M[i].y*G.k,G.y+18,G.y+G.size-2),true,1.5);} // inside the frame
    world_map_icon("player",G.ox+clamp(pl.x,0,map_land_w())*G.k,G.oy+clamp(pl.y,0,map_land_h())*G.k-3,ik); // the pin of the world map
    uk_piece(spr_uk_mapframe,1,c.fx,c.fy); // the shade over the edge of the map and the corners of the frame
    draw_set_alpha(1);draw_set_color(c_white);
}

function element_tint(_e) {
    var color=c_white;
    if(_e.burn_time>0) color=merge_color(color,make_color_rgb(255,157,89),0.18);
    if(_e.slow_time>0) color=merge_color(color,make_color_rgb(140,215,255),0.20);
    if(_e.shock_time>0) color=merge_color(color,make_color_rgb(163,202,255),0.16+0.10*((current_time div 90) mod 2));
    return color;
}
