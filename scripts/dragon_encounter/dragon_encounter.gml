/// Four deterministic HP phases; all warnings and hits share the owner's elapsed time.
/// Pacing pass 28.11. (user order: more direct attacks, no blanket speed-up): only the slowest wind-ups were trimmed
/// (meteor 1.8 -> 1.5, slam 1.5 -> 1.3, vortex 1.7 -> 1.45) and the pause after an attack (1.2 -> 1.0 s).
function dragon_encounter_config(_kind,_phase=1) {
    var fast=_phase>=3 ? .88 : 1;
    switch(_kind) {
        case "beam":return {warning:1.2*fast,active:1,damage:36,height:"high",radius:1200,shape:"line",span:0,width:48};
        // arc: 1.0 -> 1.3 s (order 28.11.: nothing hits at once; from the middle of the fan the way out took longer than the old warning)
        case "arc":return {warning:1.3*fast,active:.7,damage:32,height:"ground",radius:360,shape:"sector",span:150,width:48};
        case "sweep":return {warning:1.2*fast,active:1.45,damage:30,height:"high",radius:650,shape:"sector",span:110,width:48};
        case "meteor":return {warning:1.5,active:1.8,damage:38,height:"all",radius:75,shape:"circle",span:360,width:0};
        case "slam":return {warning:1.3,active:1.1,damage:42,height:"ground",radius:320,shape:"circle",span:360,width:40};
        case "wind":return {warning:.9,active:1.7,damage:14,height:"high",radius:720,shape:"sector",span:100,width:48};
        case "void":return {warning:.8,active:1.6,damage:24,height:"high",radius:900,shape:"sector",span:60,width:48};
        case "stomp":return {warning:1.05,active:.55,damage:64,height:"all",radius:125+(_phase>=3 ? 10 : 0),shape:"circle",span:360,width:0};
        case "vortex":return {warning:1.45,active:1.6,damage:32,height:"ground",radius:310,shape:"ring",span:360,width:250};
        case "volley":return {warning:.65,active:1.7,damage:20,height:"high",radius:900,shape:"sector",span:70,width:48};
    }
    return dragon_encounter_config("beam",_phase);
}
function dragon_encounter_begin(_b,_kind) {
    if(!instance_exists(ObjectPlayer) || _b.dragon_dying)return;
    if(!boss_v2_attack_allowed(_b,_kind))return;
    var pl=ObjectPlayer,c=dragon_encounter_config(_kind,_b.boss_phase);
    if(_b.v2_enabled){c=variable_clone(c);c.warning=max(_kind=="stomp" ? .85 : .55,c.warning/_b.v2_scaling.speed);c.damage*=_b.v2_scaling.damage;var def=boss_v2_definition(_b.boss_id);for(var ai=0;ai<9;ai++)if(def.abilities[ai].key==_kind)boss_v2_note(_b,ai+1);}
    _b.dragon_facing=pl.x<_b.x ? -1 : 1;_b.image_xscale=_b.dragon_facing;_b.dragon_pose_locked=false;_b.boss_cast=_kind;
    fg_sfx("dragon_roar"); // every attack begins with the dragon's screech (8-bit cues, 01.12.2026)
    _b.dragon_angle=point_direction(_b.x,_b.y-180,pl.x,pl.y-10);_b.dragon_locked_pose=dragon_fire_pose(_b);_b.dragon_pose_locked=_kind=="beam";
    var mouth=dragon_mouth(_b,true);_b.dragon_angle=point_direction(mouth.x,mouth.y,pl.x,pl.y-10);_b.dragon_base_angle=_b.dragon_angle;
    _b.dragon_origin_x=mouth.x;_b.dragon_origin_y=mouth.y;_b.dragon_beam_length=1200;
    var r=combat_view_rect(),corners=[[r.left,r.top],[r.right,r.top],[r.left,r.bottom],[r.right,r.bottom]];
    for(var i=0;i<4;i++)_b.dragon_beam_length=max(_b.dragon_beam_length,(corners[i][0]-mouth.x)*lengthdir_x(1,_b.dragon_angle)+(corners[i][1]-mouth.y)*lengthdir_y(1,_b.dragon_angle)+100);
    var origin=(_kind=="slam" || _kind=="vortex") ? {x:_b.x,y:_b.y-10} : mouth;
    _b.enc_geometry=telegraph_make(c.shape,origin.x,origin.y,_kind=="beam" ? _b.dragon_beam_length : c.radius,c.warning,_b.dragon_angle,c.span,c.width);
    _b.enc_cfg=c;_b.enc_hits=0;_b.enc_waves=0;_b.dragon_next_hit=0;_b.enc_zones=[];_b.dragon_magma=[];_b.enc_lanes=[];_b.enc_combo=undefined;_b.enc_combo_fired=false;
    // longer attacks (user 01.12.2026: "so 10 Sekunden mit beschaeftigt sein oder 15, 20"): enc_extra lengthens the active
    // state over the whole sequence, so the dragon stands while its fire streams; enc_sweeps are the passes of the beam
    _b.enc_extra=0;_b.enc_sweeps=[];_b.enc_twisters=[];
    // volley lanes: one telegraph per parallel bullet of the first wave, same offsets as dragon_encounter_bullets (WYSIWYG;
    // before 27.11. always 3 lanes, so with 4+ bullets from minute 15 the bullets flew beside the announced lanes)
    if(_kind=="volley"){var lanes=3+_b.v2_scaling.projectiles;for(var lane=0;lane<lanes;lane++){var lo=(lane-(lanes-1)*.5)*46;array_push(_b.enc_lanes,telegraph_make("line",origin.x+lengthdir_x(lo,_b.dragon_angle+90),origin.y+lengthdir_y(lo,_b.dragon_angle+90),880,c.warning,_b.dragon_angle,0,26));}}
    if(_kind=="vortex" && _b.boss_phase==4)_b.enc_combo=telegraph_make("sector",mouth.x,mouth.y,780,c.warning,_b.dragon_angle,65);
    _b.dragon_target_x=pl.x;_b.dragon_target_y=pl.y-10;
    if(_kind=="meteor" || _kind=="stomp") {
        // magma: three rounds of eruptions around the player, 1.4 s apart; meteors: a rain over about eight seconds
        // that keeps falling around the place the player stood (01.12.2026, longer attacks)
        var rounds=_kind=="stomp" ? 3 : 1,count=_kind=="meteor" ? (_b.boss_phase>=3 ? 6 : 4)+12 : 3;
        for(var rd=0;rd<rounds;rd++)for(var i=0;i<count;i++) {
            var angle=30+i*137.5+rd*61,dist=i==0 ? 0 : (_kind=="stomp" ? 350 : (i<6 ? 180+40*(i mod 2) : 160+260*frac(i*.618)));
            var xx=clamp(pl.x+lengthdir_x(dist,angle),c.radius+20,room_width-c.radius-20),yy=clamp(pl.y-10+lengthdir_y(dist,angle),c.radius+20,room_height-c.radius-20),valid=true;
            if(_kind=="stomp")for(var j=0;j<array_length(_b.enc_zones);j++)if(_b.enc_zones[j].warning==c.warning+rd*1.4 && point_distance(xx,yy,_b.enc_zones[j].x,_b.enc_zones[j].y)<c.radius*2+24)valid=false;
            if(!valid)continue;
            var delay=_kind=="meteor" ? (i<6 ? i*.22 : 1.3+(i-6)*.55) : rd*1.4,g=telegraph_make("circle",xx,yy,c.radius,c.warning+delay);
            var z={x:xx,y:yy,age:0,warning:g.duration,g:g,hit:false,erupted:false};array_push(_b.enc_zones,z);
        }
        if(_kind=="stomp")_b.dragon_magma=_b.enc_zones;
        _b.enc_extra=_kind=="stomp" ? 2.8 : 1.3+(count-7)*.55;
    }
    _b.enc_sweep=undefined;
    // Boss design philosophy (docs/Design/Boss-Design.md): same nine abilities, more complex choreography in later phases.
    if(_b.v2_enabled) {
        var phase=_b.boss_phase,cfgc=bc_config();
        if(_kind=="beam") {
            // Very long sweeping fire beam: the swept fan is announced, the hit line turns at a readable speed.
            var span=phase>=2 ? 84 : 64,dir=(_b.v2_cycle mod 2==0) ? 1 : -1,from=_b.dragon_angle-dir*span*.5,to=_b.dragon_angle+dir*span*.5;
            c.active+=.7;
            // three passes, back and forth (01.12.2026, longer attacks): each pass is its own sweep on the dragon's clock
            for(var pass=0;pass<3;pass++){var pf=(pass mod 2)==0 ? from : to,pt=(pass mod 2)==0 ? to : from,sw=bc_sweep(_b,"dragon_beam",mouth.x,mouth.y,pf,pt,48,c.warning+pass*(c.active+.5),c.active,c.damage,"high");
                // The beam leaves the mouth, not a world point: the head turns with the sweep, so the origin travels with it.
                if(DRAGON_PARTS_ENABLED && variable_instance_exists(_b,"dp"))bv2_anchor(sw,_b,"dragon_mouth");else bv2_anchor(sw,_b);
                array_push(_b.enc_sweeps,sw);}
            _b.enc_sweep=_b.enc_sweeps[0];_b.enc_extra=2*(c.active+.5);
            _b.dragon_angle=from; // dragon_beam_length stays the visible length (lights/art); the hitbox is the 2600 px hazard
            if(bc_complex(_b,3))for(var k=0;k<4;k++){var a=k*90+45;bv2_zone(_b,"dragon_meteor",bc_clamp_x(pl.x+lengthdir_x(150,a)),bc_clamp_y(pl.y-10+lengthdir_y(110,a)),75,c.warning+c.active*.6,.35,c.damage,"all");}
        }
        if(_kind=="arc" && bc_complex(_b,3)) {
            // Split breath (user 01.12.2026, picture 5: "es splittet sich random, dann steht man halt drin oder nicht"):
            // after the fan the dragon stays where it is, embers gather in the coming cones (its announcement) and then
            // three giant cones stream for 2 s; a second announcement, then the two cones between them stream 2 s.
            var base=_b.dragon_angle,t1=c.warning+c.active+1.3,t2=t1+2+1.2;
            for(var k=-1;k<=1;k++)bv2_sector(_b,"dragon_cone",mouth.x,mouth.y,900,base+k*70,34,t1,2,c.damage,"ground");
            for(var k=-1;k<=1;k+=2)bv2_sector(_b,"dragon_cone",mouth.x,mouth.y,900,base+k*35,34,t2,2,c.damage,"ground"); // ground: also jumpable
            _b.enc_stream=[{t:t1,angles:[base-70,base,base+70]},{t:t2,angles:[base-35,base+35]}];
            _b.enc_extra=t2+2-c.warning-c.active;
        }
        if(_kind=="stomp" && bc_complex(_b,2)) {
            // Meteor board (order 28.11., back since 02.12.2026: the user wanted it unchanged, only with the new effects;
            // the flame labyrinth of 01.12. was meant for the closing fire rings): meteors fall diagonally onto one colour
            // of the board, the impact hits hard, then those cells burn (weaker ticks). The other colour follows when the
            // fire is out, so a safe cell always exists. Pictures: trails of the meteors, embers over the burning cells.
            _b.enc_zones=[];_b.dragon_magma=[];
            var pp=bc_field_parity(cfgc.cell),bcfg=bc_board_config();
            for(var half=0;half<2;half++) {
                var hit=bc_field_checker(_b,"dragon_meteor_cell",cfgc.cell,half==0 ? pp : 1-pp,c.warning+.6+half*bcfg.second_delay,bcfg.impact_active,c.damage,"all");
                bc_linger(_b,hit,"dragon_burn_cell",bcfg.burn_time,c.damage*bcfg.burn_share);
            }
        }
        if(_kind=="vortex" && !bc_complex(_b,2)) {
            // Fire whirl, phase 1 (user 02.12.2026: "eine Attacke, wo die ganze Zeit Tornados rumfliegen"): three fire
            // tornados rise around the dragon and roam the field between it and the player for eight seconds, each hitting
            // on its own moving circle (40 px, every 0.5 s while inside). Replaces the single expanding ring of phase 1;
            // the closing rings of the later phases stay. Paths: from the start beside the dragon over two seconds into a
            // wandering figure around the middle (dragon_twisters_move); at most about 130 px/s, slower than every class.
            var dirp=point_direction(_b.x,_b.y,pl.x,pl.y),cxm=lerp(_b.x,pl.x,.6),cym=lerp(_b.y,pl.y-10,.6);
            for(var i=0;i<3;i++){var h=vfx_hash(i,_b.v2_cycle+29)*.5+.5,sa=dirp+(i-1)*58;
                array_push(_b.enc_twisters,{sx:clamp(_b.x+lengthdir_x(170,sa),80,room_width-80),sy:clamp(_b.y-10+lengthdir_y(140,sa),80,room_height-80),cx:cxm,cy:cym,
                    ax:150+70*h,ay:90+50*h,wx:.42+.16*i,wy:.55+.12*h,px:i*2.1+h,py:i*1.3+h*2,h:undefined});}
            _b.enc_extra=8-c.active;
        }
        if(_kind=="vortex" && bc_complex(_b,2)) {
            // Fire rings contract from outside toward the dragon (they drive kiters inward): walk through the opening,
            // jump over a narrow band (ground) or dodge through it. Slower and wider since 01.12.2026 (user, picture 1:
            // "einen Ticken zu schnell ... breiter, weiter, aber man muss eine reelle Chance haben auszuweichen"): from
            // 900 px, 4.2 s each, 70 degree opening.
            // circular labyrinth (user 02.12.2026, picture 4 of 01.12.: "ein ganz breites und dann wieder 2 kurze", wider
            // gaps): six rings, one wide band and then two narrow ones, 1.5 s apart (about 270 px), each with its own
            // 70 degree opening, so the way out winds from ring to ring
            var bands=[110,46,46,110,46,46],ga=point_direction(_b.x,_b.y,pl.x,pl.y)+180;
            for(var ri=0;ri<6;ri++){var rh=bc_closing_ring(_b,"dragon_fire_ring",_b.x,_b.y-10,900,150,bands[ri],c.warning+ri*1.5,4.2,c.damage*.8);
                if(is_struct(rh)){rh.hit_once=true;rh.interval=99;rh.gap_width=70;rh.gap_angle=ga+ri*137;rh.rotate_speed=0;}}
            _b.enc_extra=5*1.5+4.2-c.active;
        }
        if(_kind=="meteor" && phase>=2) {
            // Consecutive explosions marching from the dragon through the player's position (reaches far kiters); the
            // meteor rain keeps falling (01.12.2026, longer attacks)
            var a=point_direction(_b.x,_b.y-10,pl.x,pl.y-10);
            bc_line_burst(_b,"dragon_meteor",_b.x+lengthdir_x(140,a),_b.y-10+lengthdir_y(140,a),a,92,12,72,c.warning,.13,.35,c.damage,"all");
            if(phase>=3)bc_in_out(_b,"dragon_meteor_ring",pl.x,pl.y-10,125,300,c.warning+1.2,1.15,.35,c.damage,false,"all");
        }
    }
    if(_kind=="void" || _kind=="volley" || _kind=="wind"){var wv=dragon_wave_plan(_b,_kind);_b.enc_extra=wv.count*wv.gap+.3-c.active;}
    if(_kind=="slam")_b.enc_extra=2*1.5;
    dragon_enc_hazards(_b,_kind,c); // the hit geometry runs as shared bv2 hazards (merged 27.11.)
    boss_encounter_state(_b,"windup",c.warning);_b.v2_warning=c.warning;_b.v2_active=c.active+max(0,_b.enc_extra);_b.v2_attack_age=0;
}
/// Hit geometry of the running attack as shared bv2 hazards (boss paths merged 27.11.): the same shape, warning, active
/// time, height, damage and hit cadence (.35 s) as the dragon's former own hit test. Tagged enc, so a
/// repositioning clears only them. Looks and ignition: scripts/hazard_looks. Projectiles stay in hostile_bullets.
function dragon_enc_hazards(_b,_kind,_c) {
    var g=_b.enc_geometry,col=dragon_hazard_color(_kind),h=undefined;
    switch(_kind) {
        case "arc":h=bv2_sector(_b,"dragon_arc",g.x,g.y,g.radius,g.angle,g.span,_c.warning,_c.active,_c.damage,_c.height);break;
        case "beam":if(!(variable_instance_exists(_b,"enc_sweep") && is_struct(_b.enc_sweep)))h=bv2_hazard(_b,"dragon_beam_line",telegraph_make("line",g.x,g.y,g.radius,_c.warning,g.angle,0,g.width),_c.active,_c.damage,_c.height,false,undefined);break;
        case "slam":case "vortex":{
            if(_kind=="vortex" && array_length(_b.enc_twisters)>0) { // phase 1: roaming tornados instead of the ring
                for(var i=0;i<array_length(_b.enc_twisters);i++){var tw=_b.enc_twisters[i],th=bv2_zone(_b,"dragon_twister",tw.sx,tw.sy,40,_c.warning+i*.25,8-i*.25,_c.damage,"all");
                    if(is_struct(th) && !th.expired){bv2_cadence(th,.5,false);th.enc=true;th.col=col;tw.h=th;if(!variable_instance_exists(_b,"twisters_all"))_b.twisters_all=[];array_push(_b.twisters_all,tw);}}
                break;
            }
            // the slam strikes three times, 1.5 s apart (01.12.2026, longer attacks)
            for(var rep=0;rep<(_kind=="slam" ? 3 : 1);rep++) {
                var o={x:g.x,y:g.y},r0=dragon_ring_geometry(_kind,o,0,_c.active);r0.duration=_c.warning+rep*1.5;r0.elapsed=0;
                var hr=bv2_hazard(_b,"dragon_"+_kind,r0,_c.active,_c.damage,_c.height,false,undefined);
                if(is_struct(hr) && !hr.expired){hr.ring_fn=_kind;hr.ring_origin=o;hr.ring_max=_kind=="slam" ? 320 : 310;hr.warn_g=telegraph_make(g.shape,g.x,g.y,g.radius,_c.warning+rep*1.5,g.angle,g.span,g.width);hr.warn_g.dragon=true; /* the dragon's looks: no flat ground tint in the warning (02.12.2026) */if(_kind=="slam"){hr.core_r=80;hr.core_t=.12;}bv2_cadence(hr,.35,false);hr.enc=true;hr.col=col;}
            }
        }break;
        case "meteor":case "stomp":
            for(var i=0;i<array_length(_b.enc_zones);i++){var z=_b.enc_zones[i],zh=bv2_zone(_b,_kind=="meteor" ? "dragon_meteor" : "dragon_magma",z.x,z.y,_c.radius,z.warning,.55,_c.damage,_c.height);if(is_struct(zh)){zh.enc=true;zh.col=col;z.h=zh;}}
            break;
    }
    if(is_struct(h)){bv2_cadence(h,.35,false);h.enc=true;h.col=col;}
}
/// Waves of the shooting attacks (user 01.12.2026: "wenn der diese Void Orbs verschiesst, dann soll man da wirklich erstmal
/// den ausweichen muessen, weil der das die ganze Zeit schiesst, und vielleicht auch Muster"): void orbs about ten seconds
/// in patterns (aimed fans, every third wave a turning ring with wide gaps), salvos and wind gusts several seconds.
function dragon_wave_plan(_b,_kind) {
    if(_kind=="void")return {count:_b.boss_phase>=3 ? 20 : 16,gap:.5};
    if(_kind=="volley")return {count:10,gap:.6};
    return {count:8,gap:.7};
}
function dragon_hazard_color(_kind) {return (_kind=="void" || _kind=="volley") ? make_color_rgb(181,104,251) : (_kind=="wind" ? make_color_rgb(130,225,211) : ((_kind=="tail" || _kind=="bite") ? make_color_rgb(236,214,170) : make_color_rgb(255,115,58)));}
function dragon_encounter_bullets(_b,_count,_spacing,_speed,_damage,_parallel=false) {
    _speed*=_b.v2_scaling.projectile_speed;
    var g=_b.enc_geometry;
    // aimed fan: with an even count no bullet flew at the aimed point, so standing still was always safe (fixed 27.11.);
    // the fan is shifted by half a spacing, alternating per wave, so one bullet always flies at the target
    var shift=(!_parallel && (_count mod 2)==0) ? ((_b.enc_waves mod 2)==0 ? .5 : -.5)*_spacing : 0;
    for(var i=0;i<_count;i++) {
        if(array_length(global.hostile_bullets)>=256)break;
        var dir=g.angle+(_parallel ? 0 : (i-(_count-1)*.5)*_spacing+shift),off=_parallel ? (i-(_count-1)*.5)*46 : 0;
        array_push(global.hostile_bullets,{owner:_b,x:g.x+lengthdir_x(off,g.angle+90),y:g.y+lengthdir_y(off,g.angle+90),vx:lengthdir_x(_speed,dir),vy:lengthdir_y(_speed,dir),radius:13,age:0,life:4,damage:_damage,dragon_void:true,wind:_b.boss_cast=="wind",volley:_b.boss_cast=="volley"});
    }
    fg_sfx(_b.boss_cast=="wind" ? "dragon_wind" : "dragon_void");
}
/// Own clocks of the dragon: animation, hurt reaction, the timers of bite and tail sweep. The flow itself is the one of
/// every main boss (boss_encounter_flow in scripts/boss_framework_v2, merged 30.11.2026).
function dragon_encounter_tick(_b,_dt) {
    _b.dragon_clock+=_dt;_b.dragon_hit_age+=_dt;
    if(!variable_instance_exists(_b,"dragon_melee_cd")){_b.dragon_melee_cd=0;_b.dragon_close_t=0;}
    _b.dragon_melee_cd=max(0,_b.dragon_melee_cd-_dt);
    _b.dragon_close_t=(instance_exists(ObjectPlayer) && point_distance(_b.x,_b.y,ObjectPlayer.x,ObjectPlayer.y)<dragon_melee_config().range) ? _b.dragon_close_t+_dt : 0;
    if(_b.hp<_b.dragon_last_hp)_b.dragon_hit_age=0;_b.dragon_last_hp=_b.hp;
}
/// A move of the boss breaks the running attack off: its state must end with its hazards, otherwise the head stays
/// locked on the old aim with a stretched neck (29.11.2026).
function dragon_encounter_break(_b) {
    _b.enc_zones=[];_b.dragon_magma=[];bv2_clear_enc(_b);
    if(_b.boss_state=="windup" || _b.boss_state=="active")boss_encounter_state(_b,"recovery",.4);
}
/// The warning geometry of the running attack runs on the state clock.
function dragon_encounter_windup(_b) {_b.enc_geometry.elapsed=_b.v2_state_age;}
/// Ignition of an attack: sound and light.
function dragon_encounter_release(_b) {
    // every attack its own sound (user 01.12.2026); impacts, walls and rings add theirs when they ignite (hazard_looks)
    var k=_b.boss_cast;fg_sfx(k=="beam" ? "dragon_beam" : (k=="arc" ? "dragon_fire" : (k=="volley" ? "dragon_volley" : (k=="wind" ? "dragon_wind" : (k=="vortex" ? "dragon_vortex" : "dragon_charge")))));
    if(_b.boss_cast=="beam" || _b.boss_cast=="arc"){var fm=dragon_mouth(_b,true);light_flash(fm.x,fm.y,240,make_color_rgb(255,146,66),.7,.3,.03);} // breath ignites (softer since 27.11.: it washed out the screen)
    else light_pulse(_b.enc_geometry.x,_b.enc_geometry.y,280,make_color_rgb(255,146,66),1,.3);
}
/// End of the active time: the attack's own zones go.
function dragon_encounter_finish(_b) {_b.enc_zones=[];_b.dragon_magma=[];_b.enc_stream=undefined;}
/// Per frame: the logic of the running attack (combo, sweep aim, bullet waves) and the walk between the attacks.
function dragon_encounter_move(_b,_dt) {
    dragon_twisters_move(_b); // every tornado on the field, also while the next attack runs
    if(_b.boss_state=="windup" || _b.boss_state=="active") {
        // Hit tests run in bv2_hazards_step (shared hazards from dragon_enc_hazards); here only the attack's own logic.
        var kind=_b.boss_cast,c=_b.enc_cfg,g=_b.enc_geometry;
        if(_b.boss_state=="active") {
            var age=_b.v2_state_age;
            if(is_struct(_b.enc_combo) && !_b.enc_combo_fired) {
                var original=_b.enc_geometry;_b.enc_geometry=_b.enc_combo;dragon_encounter_bullets(_b,3,24,190,18*_b.v2_scaling.damage);_b.enc_geometry=original;_b.enc_combo_fired=true;
            }
            var swept=variable_instance_exists(_b,"enc_sweep") && is_struct(_b.enc_sweep);
            if(kind=="beam" && swept)_b.dragon_angle=_b.enc_sweep.g.angle; // the bv2 hazard owns the hitbox
            if(kind=="void" || kind=="volley" || kind=="wind") {
                var wp=dragon_wave_plan(_b,kind);
                if(age>=_b.enc_waves*wp.gap && _b.enc_waves<wp.count) {
                    if(kind=="void" && (_b.enc_waves mod 3)==2) {
                        // a turning ring of twelve orbs, 30 degrees apart (gaps of about 150 px at 300 px distance)
                        var keep=g.angle;g.angle=keep+_b.enc_waves*13;dragon_encounter_bullets(_b,12,30,150,c.damage);g.angle=keep;
                    } else {
                        var count=(kind=="volley" ? ((_b.enc_waves mod 2)==0 ? 3 : 5) : 3)+_b.v2_scaling.projectiles;
                        if(kind=="void" && instance_exists(ObjectPlayer))g.angle=point_direction(g.x,g.y,ObjectPlayer.x,ObjectPlayer.y-10); // aimed fans follow the player
                        dragon_encounter_bullets(_b,count,kind=="void" ? 18 : 13,kind=="wind" ? 170 : 220,c.damage,kind=="volley" && (_b.enc_waves mod 2)==0);
                    }
                    _b.enc_waves++;
                }
            }
            // the beam: the head follows the pass that is burning now
            if(kind=="beam" && variable_instance_exists(_b,"enc_sweeps"))for(var si=0;si<array_length(_b.enc_sweeps);si++){var sw=_b.enc_sweeps[si];if(is_struct(sw) && !sw.expired && sw.age>=sw.warning && sw.age<=sw.warning+sw.active)_b.enc_sweep=sw;}
            // the split breath streams out of the mouth while its cones burn (picture 5: "aus dem Drachen raussprudeln")
            if(kind=="arc" && variable_instance_exists(_b,"enc_stream") && is_array(_b.enc_stream)) {
                var mo=dragon_mouth(_b,false),since=_b.v2_state_age+c.warning;
                for(var si=0;si<array_length(_b.enc_stream);si++){var st=_b.enc_stream[si];if(since>=st.t && since<st.t+2)for(var ai=0;ai<array_length(st.angles);ai++)fxp_flame_line(mo.x,mo.y,st.angles[ai],520,60,1.4,FXP_TOP);}
            }
        }
    }
    if(_b.boss_state=="recovery") {
        var pl=ObjectPlayer,dir=point_direction(_b.x,_b.y,pl.x+(pl.x<_b.x ? 245 : -245),pl.y+200),v=65+bc_config().far_speed_dragon*bc_pressure(_b); // faster when the player keeps away
        _b.chase_vx=lengthdir_x(v,dir);_b.chase_vy=lengthdir_y(v,dir);_b.x=clamp(_b.x+_b.chase_vx*_dt,140,room_width-140);_b.y=clamp(_b.y+_b.chase_vy*_dt,310,room_height-24);
        if(abs(pl.x-_b.x)>40)_b.dragon_facing=pl.x<_b.x ? -1 : 1;
    }
}
/// Roaming tornados of the fire whirl (phase 1): each hazard's circle follows its path on the hazard's own clock (it
/// stands at its start while it forms, then moves; the picture, scripts/hazard_depth, draws where the circle is).
function dragon_twisters_move(_b) {
    if(!variable_instance_exists(_b,"twisters_all"))return;
    for(var i=array_length(_b.twisters_all)-1;i>=0;i--) {
        var tw=_b.twisters_all[i],h=tw.h;if(!is_struct(h) || h.expired){array_delete(_b.twisters_all,i,1);continue;}
        var ta=max(0,h.age-h.warning),m=clamp(ta/2,0,1);m=m*m*(3-2*m);
        var rx=tw.cx+tw.ax*sin(tw.wx*ta+tw.px),ry=tw.cy+tw.ay*sin(tw.wy*ta+tw.py);
        h.g.x=clamp(lerp(tw.sx,rx,m),60,room_width-60);h.g.y=clamp(lerp(tw.sy,ry,m),60,room_height-60);
    }
}
/// Expanding ring of the slam and the vortex at state age _age: the ONE geometry for the hit test (step), the picture
/// (draw) and the boss suite's oracle. Before the audit of 26.11. the formula existed twice, linked only by a comment.
function dragon_ring_geometry(_kind,_g,_age,_active) {
    var r=_kind=="slam" ? max(45,320*_age/_active) : 100+210*_age/_active,ring=telegraph_make("ring",_g.x,_g.y,r,1,0,360,40);
    ring.inner=max(0,r-40);return ring;
}
function dragon_encounter_draw(_b) {
    if(_b.dragon_dying || !variable_instance_exists(_b,"enc_geometry"))return;
    // Warning and active surfaces of every dragon attack are drawn by bv2_hazards_draw (scripts/hazard_looks) since the
    // merge of 27.11.; here only what belongs to the dragon's body: energy gathering at the mouth and the wind gust.
    var kind=_b.boss_cast,g=_b.enc_geometry,c=_b.enc_cfg,age=_b.v2_state_age;
    if(_b.boss_state=="windup" && (kind=="beam" || kind=="arc" || kind=="sweep")){var m=dragon_mouth(_b,false);dragon_mouth_gather(m.x,m.y,clamp(age/max(.1,c.warning),0,1),g.angle,11);}
    if(_b.boss_state=="active" && kind=="wind")dragon_wind_gust_draw(g,age);
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Dragon effects as pixel composites on the world grid (render_pipeline) instead of the scaled painted sheet.
/// _progress keeps its old meaning (0..1 over the 8-frame sheet: bullets loop in .125-.375, impacts run .375-1).
function dragon_fx_sprite(_row,_progress,_x,_y,_radius,_angle=0,_alpha=1) {
    switch(_row) {
        case 2:if(_progress<.35)vfx_meteor(_x,_y,_radius,_angle,_alpha);else vfx_eruption(_x,_y,_radius,clamp((_progress-.375)/.625,0,1),false,_alpha);break;
        case 5:vfx_eruption(_x,_y,_radius,clamp((_progress-.375)/.625,0,1),true,_alpha);break;
        case 3:vfx_wind_spiral(_x,_y,_radius,_angle,_alpha);break;
        case 4:vfx_void_orb(_x,_y,_radius,_alpha);break;
        case 7:vfx_void_bolt(_x,_y,_radius,_angle,_alpha);break; // void volley (the concept shows violet lances, 29.11.2026)
        case 6:vfx_vortex(_x,_y,_radius,_angle,_alpha);break;
        default:var spr=asset_get_index("spr_dragon_fx_"+string(_row));if(sprite_exists(spr))draw_sprite_ext(spr,min(7,floor(clamp(_progress,0,.999)*8)),_x,_y,_radius*2/256,_radius*2/256,_angle,c_white,_alpha);
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Falling meteor: a rock (dark, mid, lit side) with a fire tail against the flight direction.
function vfx_meteor(_x,_y,_r,_dir,_alpha) {
    var t=current_time/1000,r=max(5,_r*.58);
    vfx_fire_tongue(_x,_y,_dir+180,_r*1.5,_r*1.05,t,_alpha*.95);
    draw_set_alpha(_alpha);draw_set_color(make_color_rgb(70,44,40));draw_circle(round(_x),round(_y),r,false);
    draw_set_color(make_color_rgb(140,82,56));draw_circle(round(_x-1),round(_y-1),max(1,r-2),false);
    draw_set_color(make_color_rgb(255,186,104));draw_circle(round(_x+lengthdir_x(r*.4,_dir)),round(_y+lengthdir_y(r*.4,_dir)),max(1,r*.35),false);
}
/// Impact (meteor) or magma eruption: bright core, pixel shock ring, debris arcing out, embers; magma adds lava blobs
/// that linger. q runs 0..1 over the effect.
function vfx_eruption(_x,_y,_r,_q,_magma,_alpha) {
    var pal=vfx_palette(1),k=(1-_q)*_alpha,core=make_color_rgb(255,232,140),x0=round(_x),y0=round(_y);
    if(vfx_quality()>0)vfx_glow_disc(x0,y0,_r*(.4+.6*_q),pal[1],.25*k);
    if(_q<.45){var c=1-_q/.45;draw_set_alpha(c*_alpha);draw_set_color(core);draw_circle(x0,y0,max(2,_r*.45*(1-c*.3)),false);draw_set_color(make_color_rgb(255,250,226));draw_circle(x0,y0,max(1,_r*.22*c),false);}
    vfx_pixel_ring(x0,y0,_r*(.35+.65*_q),pal[1],k,0,0,2);
    vfx_pixel_ring(x0,y0,_r*(.25+.6*_q),pal[0],.8*k,_q*40,3,1);
    var n=vfx_quality()==0 ? 8 : 16;
    for(var i=0;i<n;i++) {
        var a=i*360/n+20*vfx_hash(i,7),d=_r*(.2+.9*_q)*(.7+.3*abs(vfx_hash(i,3))),lift=sin(pi*_q)*_r*.25*abs(vfx_hash(i,5));
        vfx_px(x0+lengthdir_x(d,a),y0+lengthdir_y(d,a)-lift,i mod 3==0 ? 3 : 2,i mod 2 ? make_color_rgb(90,62,48) : pal[1],k);
    }
    if(_magma)for(var b=0;b<6;b++){var a=b*60+15,d=_r*(.35+.25*abs(vfx_hash(b,11)));draw_set_alpha(min(1,(1.3-_q))*_alpha);draw_set_color(b mod 2 ? pal[1] : pal[0]);draw_circle(round(x0+lengthdir_x(d,a)),round(y0+lengthdir_y(d*.6,a)),2+(b mod 3),false);}
}
/// Wind shot of the wing storm (user order 29.11.2026, review picture 7: no crescent, no bar): a corkscrew of wind that
/// drills along its flight. Two strands wind around the axis; the half that passes in front is bright and thick, the
/// half behind thin and dark, so the spiral reads as a turning body. Layers: soft light, strands, core streak, funnel
/// ticks, torn leaves. Picture only: the bullet, its radius and its speed are unchanged.
function vfx_wind_spiral(_x,_y,_r,_dir,_alpha) {
    var dark=make_color_rgb(30,112,92),mid=make_color_rgb(104,222,170),light=make_color_rgb(232,255,240),t=current_time/1000,ph=_x*.013+_y*.017;
    var amp=clamp(_r*.38,6,18),len=_r*2.6,ux=lengthdir_x(1,_dir),uy=lengthdir_y(1,_dir),nx=-uy,ny=ux,seg=14,spin=t*26+ph;
    if(vfx_quality()>0){gpu_set_blendmode(bm_add);hz_soft_glow(round(_x),round(_y),amp*2.6,mid,.3*_alpha);gpu_set_blendmode(bm_normal);}
    for(var s=0;s<2;s++) {
        var px=0,py=0,have=false;
        for(var q=0;q<=seg;q++) {
            var u=q/seg,a=spin-u*9+s*pi,w=amp*(1-u*.55)*sin(a),front=cos(a)>0,d=len*u,qx=_x-ux*d+nx*w,qy=_y-uy*d+ny*w;
            if(have)vfx_pixel_line(px,py,qx,qy,front ? (u<.3 ? 3 : 2) : 1,front ? (u<.35 ? light : mid) : dark,(1-u)*(front ? 1 : .6)*_alpha);
            px=qx;py=qy;have=true;
        }
    }
    vfx_pixel_line(_x+ux*amp*.7,_y+uy*amp*.7,_x-ux*len*.3,_y-uy*len*.3,1,light,.9*_alpha);
    vfx_px(_x+ux*amp*.7-1,_y+uy*amp*.7-1,3,c_white,_alpha);
    for(var i=0;i<3;i++) {
        var u=frac(t*2.4+i/3+ph),d=len*u*.8,w=amp*(1-u*.5);
        vfx_pixel_line(_x-ux*d+nx*w,_y-uy*d+ny*w,_x-ux*(d+4)+nx*w*.35,_y-uy*(d+4)+ny*w*.35,1,mid,(1-u)*.7*_alpha);
        vfx_pixel_line(_x-ux*d-nx*w,_y-uy*d-ny*w,_x-ux*(d+4)-nx*w*.35,_y-uy*(d+4)-ny*w*.35,1,mid,(1-u)*.7*_alpha);
    }
    for(var i=0;i<4;i++) {
        var u=frac(t*1.6+i*.27+ph),d=_r*(.4+1.7*u),side=sin(t*11+i*2.1+ph)*amp*(1.1-u*.5);
        vfx_px(_x-ux*d+nx*side,_y-uy*d+ny*side,2,i mod 2 ? make_color_rgb(236,158,62) : make_color_rgb(255,238,160),(1-u)*_alpha);
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Gust that leaves the wings while the wing storm runs: thin streaks that race outward through the fan and sway like
/// a turning stream. It replaces the large crescent that stood before the mouth (review picture 7).
function dragon_wind_gust_draw(_g,_age) {
    var mid=make_color_rgb(104,222,170),light=make_color_rgb(232,255,240),t=current_time/1000,n=vfx_quality()==0 ? 8 : 18,span=max(40,_g.span);
    for(var i=0;i<n;i++) {
        var h1=vfx_hash(i,71)*.5+.5,h2=vfx_hash(i,73)*.5+.5,u=frac(t*(1.1+h2*.8)+h1),a=_g.angle+(h1-.5)*span*.9,amp=5+9*h2;
        var d0=36+u*300,d1=d0+16+14*h2,w0=sin(u*15+i*2.1)*amp,w1=sin((u+.05)*15+i*2.1)*amp;
        vfx_pixel_line(_g.x+lengthdir_x(d0,a)+lengthdir_x(w0,a+90),_g.y+lengthdir_y(d0,a)+lengthdir_y(w0,a+90),_g.x+lengthdir_x(d1,a)+lengthdir_x(w1,a+90),_g.y+lengthdir_y(d1,a)+lengthdir_y(w1,a+90),h2>.65 ? 2 : 1,u<.3 ? light : mid,(1-u)*.75*clamp(_age/.15,0,1));
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Fire gathering at the mouth during the wind-up of beam, arc and sweep: embers are drawn in, a soft light grows and
/// short tongues lick out along the aim. No disc and no ring (review pictures 3 and 5, 29.11.2026).
function dragon_mouth_gather(_x,_y,_p,_dir,_seed) {
    if(_p<=0)return;
    var pal=vfx_palette(1),t=current_time/1000,n=vfx_quality()==0 ? 10 : 22,x0=round(_x),y0=round(_y);
    for(var i=0;i<n;i++) {
        var h1=vfx_hash(i,_seed+2)*.5+.5,h2=vfx_hash(i,_seed+5)*.5+.5,life=frac(t*(1.4+h2)+h1),a=_dir+(h1-.5)*220,d=70*(1-life)*(.5+.5*h2);
        var px=x0+lengthdir_x(d,a),py=y0+lengthdir_y(d,a);
        vfx_pixel_line(px,py,px+lengthdir_x(2+3*life,a),py+lengthdir_y(2+3*life,a),1,life>.7 ? pal[2] : pal[1],_p*(.3+.7*life));
    }
    gpu_set_blendmode(bm_add);hz_soft_glow(x0,y0,10+30*_p,pal[1],.5*_p);hz_soft_glow(x0,y0,4+11*_p,pal[2],.75*_p);gpu_set_blendmode(bm_normal);
    for(var k=0;k<3;k++){var a=_dir+(k-1)*22+sin(t*17+k*2.1)*8,r1=(6+16*_p)*(.75+.25*sin(t*29+k*1.7));vfx_pixel_line(x0,y0,x0+lengthdir_x(r1,a),y0+lengthdir_y(r1,a),k==1 ? 2 : 1,k==1 ? pal[2] : pal[1],_p);}
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Void orb: a dark halo, three spiral arms of violet light turning into a black heart, a magenta core that pulses to
/// white and sparks circling it (layers: halo, arms, body, core, particles).
function vfx_void_orb(_x,_y,_r,_alpha) {
    var pal=vfx_palette(4),x0=round(_x),y0=round(_y),r=max(3,round(_r*.55)),t=current_time/1000,ph=_x*.011+_y*.019,rot=t*260+ph*40;
    hz_soft_glow(x0,y0,r*2.4,make_color_rgb(14,4,26),.6*_alpha);
    if(vfx_quality()>0)hz_soft_glow(x0,y0,r*3,pal[1],.34*_alpha);
    // spiral arms: pixels on three arms that wind inwards, brighter toward the heart
    for(var arm=0;arm<3;arm++)for(var q=0;q<7;q++) {
        var u=q/6,rr=r*(1.75-1.15*u),aa=rot+arm*120+u*150;
        vfx_px(x0+lengthdir_x(rr,aa)-1,y0+lengthdir_y(rr,aa)-1,u>.5 ? 3 : 2,u>.7 ? pal[2] : pal[1],(.55+.45*u)*_alpha);
    }
    draw_set_alpha(_alpha);draw_set_color(pal[1]);draw_circle(x0,y0,r,false);
    draw_set_color(make_color_rgb(20,6,36));draw_circle(x0,y0,max(1,r-2),false);
    var pulse=.5+.5*sin(t*11+ph);
    draw_set_color(make_color_rgb(255,96,236));draw_circle(x0,y0,max(1,r*(.42+.12*pulse)),false);
    draw_set_color(c_white);draw_circle(x0,y0,max(1,r*(.16+.1*pulse)),false);
    for(var i=0;i<3;i++)vfx_px(x0+lengthdir_x(r+4,-rot*1.4+i*120)-1,y0+lengthdir_y(r+4,-rot*1.4+i*120)-1,2,pal[2],_alpha);
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Bolt of the void volley: a long violet lance along its flight with a dark sheath, a magenta core line, a white tip
/// and torn wisps trailing off it (layers: sheath, body, core, particles).
function vfx_void_bolt(_x,_y,_r,_dir,_alpha) {
    var pal=vfx_palette(4),t=current_time/1000,ph=_x*.015+_y*.012,len=_r*3.4,w=max(3,_r*.5);
    var hx=_x+lengthdir_x(_r*.7,_dir),hy=_y+lengthdir_y(_r*.7,_dir),tx=_x-lengthdir_x(len,_dir),ty=_y-lengthdir_y(len,_dir);
    var nx=lengthdir_x(1,_dir+90),ny=lengthdir_y(1,_dir+90);
    if(vfx_quality()>0)hz_soft_glow(round(_x),round(_y),_r*2.2,pal[1],.3*_alpha);
    draw_set_alpha(.5*_alpha);draw_set_color(make_color_rgb(18,6,34));draw_triangle(hx,hy,_x+nx*w*1.5,_y+ny*w*1.5,tx,ty,false);draw_triangle(hx,hy,_x-nx*w*1.5,_y-ny*w*1.5,tx,ty,false);
    draw_set_alpha(.95*_alpha);draw_set_color(pal[0]);draw_triangle(hx,hy,_x+nx*w,_y+ny*w,tx,ty,false);draw_triangle(hx,hy,_x-nx*w,_y-ny*w,tx,ty,false);
    draw_set_color(pal[1]);draw_triangle(hx,hy,_x+nx*w*.55,_y+ny*w*.55,lerp(_x,tx,.7),lerp(_y,ty,.7),false);draw_triangle(hx,hy,_x-nx*w*.55,_y-ny*w*.55,lerp(_x,tx,.7),lerp(_y,ty,.7),false);
    vfx_pixel_line(hx,hy,lerp(_x,tx,.45),lerp(_y,ty,.45),2,make_color_rgb(255,120,240),_alpha);
    vfx_px(hx-1,hy-1,3,c_white,_alpha);
    // wisps tearing off the tail
    for(var i=0;i<5;i++) {
        var u=frac(t*2.2+i*.21+ph),d=len*(.25+.75*u),side=sin(t*10+i*2.4+ph)*w*(.6+1.4*u);
        vfx_px(_x-lengthdir_x(d,_dir)+nx*side,_y-lengthdir_y(d,_dir)+ny*side,2,i mod 2 ? pal[1] : pal[2],(1-u)*.9*_alpha);
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Fire volley bullet: a bright head with a short flame trail.
function vfx_fire_bolt(_x,_y,_r,_dir,_alpha) {
    vfx_fire_tongue(_x,_y,_dir+180,_r*2.2,_r*.8,current_time/1000,_alpha);
    draw_set_alpha(_alpha);draw_set_color(make_color_rgb(255,232,140));draw_circle(round(_x),round(_y),max(2,_r*.32),false);
}
/// Vortex: three pixel spiral arms turning around a dark core, a dashed outer ring.
function vfx_vortex(_x,_y,_r,_rot,_alpha) {
    var pal=vfx_palette(4),x0=round(_x),y0=round(_y);
    if(vfx_quality()>0)vfx_glow_disc(x0,y0,_r*.6,pal[0],.25*_alpha);
    for(var arm=0;arm<3;arm++)for(var s=0;s<18;s++){var q=s/18,a=_rot+arm*120+q*220,d=_r*(.15+.85*q);vfx_px(x0+lengthdir_x(d,a),y0+lengthdir_y(d,a),q<.5 ? 3 : 2,q<.3 ? pal[2] : (q<.7 ? pal[1] : pal[0]),_alpha*(1-q*.5));}
    vfx_pixel_ring(x0,y0,_r,pal[1],.7*_alpha,_rot*.5,3,1);
    draw_set_alpha(_alpha);draw_set_color(make_color_rgb(20,8,34));draw_circle(x0,y0,max(2,_r*.12),false);
}

// ---------------- Close-range attacks (user decision 25.11.2026) ----------------
/// Bite and tail sweep (alternating) are extra basic attacks: the nine abilities and the
/// rotation stay unchanged. Damage reuses the existing "arc" ability (no new damage numbers). The warning is short but
/// announced (sector + body windup in the rig); the tail sweep is a ground attack (a jump clears it), the bite hits all heights.
function dragon_melee_config() {
    static c={range:230,close_time:.6,cooldown:8,tail:{warning:.75,active:.3,radius:250,span:150,height:"ground"},bite:{warning:.6,active:.22,radius:205,span:70,height:"all"}};
    return c;
}
function dragon_melee_try(_b) {
    var m=dragon_melee_config();
    if(!_b.v2_enabled || _b.dragon_melee_cd>0 || _b.dragon_close_t<m.close_time || !instance_exists(ObjectPlayer))return false;
    var pl=ObjectPlayer,size=_b.visual_height/430;
    // The dragon turns towards the player while recovering, so bite and tail sweep alternate (bite first).
    // The tail sweep comes from the hip on the tail side and fans 150 degrees towards the player.
    if(!variable_instance_exists(_b,"dragon_melee_n"))_b.dragon_melee_n=0;
    var behind=_b.dragon_melee_n mod 2==1,kind=behind ? "tail" : "bite",k=behind ? m.tail : m.bite;_b.dragon_melee_n++;
    var ox=behind ? _b.x-_b.dragon_facing*95*size : _b.x+_b.dragon_facing*85*size,oy=_b.y-(behind ? 70 : 40)*size;
    var c=variable_clone(dragon_encounter_config("arc",_b.boss_phase));
    c.warning=k.warning;c.active=k.active;c.height=k.height;c.radius=k.radius;c.span=k.span;c.shape="sector";
    if(_b.v2_enabled)c.damage*=_b.v2_scaling.damage;
    _b.boss_cast=kind;_b.dragon_pose_locked=false;_b.enc_cfg=c;_b.enc_hits=0;_b.enc_waves=0;_b.dragon_next_hit=0;
    _b.enc_zones=[];_b.dragon_magma=[];_b.enc_lanes=[];_b.enc_combo=undefined;_b.enc_combo_fired=false;_b.enc_sweep=undefined;
    _b.enc_geometry=telegraph_make("sector",ox,oy,k.radius,k.warning,point_direction(ox,oy,pl.x,pl.y-10),k.span);
    var mh=bv2_sector(_b,"dragon_"+kind,ox,oy,k.radius,_b.enc_geometry.angle,k.span,k.warning,k.active,c.damage,k.height); // shared hazard (merged 27.11.)
    if(is_struct(mh)){bv2_cadence(mh,.35,false);mh.enc=true;mh.col=dragon_hazard_color(kind);}
    _b.dragon_melee_cd=m.cooldown;_b.dragon_close_t=0;
    fg_sfx("dragon_charge");
    boss_encounter_state(_b,"windup",k.warning);_b.v2_warning=k.warning;_b.v2_active=k.active;_b.v2_attack_age=0;
    return true;
}
