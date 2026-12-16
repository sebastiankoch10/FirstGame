/// Native boss-mechanics checks (docs/Design/Boss-Design.md): forced abilities per boss and phase with an oracle
/// "dodger" bot (does a reachable safe position exist?), plus a max-range kiting bot (does kiting still meet
/// the mechanics, do catch-up moves happen?). Injected only into the copy built by run_native_harness.py boss.
function gp_key_down(_key) {return false;}
function gp_key_pressed(_key) {return _key==vk_control && variable_global_exists("bh_roll") && global.bh_roll;} // a real roll for the hydra's bite (bh_hydra_tick)
function gp_mouse_down(_button) {return false;}
function gp_mouse_pressed(_button) {return false;}
function gp_mouse_x() {return instance_exists(ObjectPlayer) ? ObjectPlayer.x+200 : 0;}
function gp_mouse_y() {return instance_exists(ObjectPlayer) ? ObjectPlayer.y : 0;}
function gp_gui_x(_device) {return -100;}
function gp_gui_y(_device) {return -100;}
function bh_show_error(_msg,_abort=false) {show_debug_message("BOSSMECH_EXCEPTION show_error "+string(_msg));throw string(_msg);}
function bh_check(_ok,_msg) {
    global.bh_checks++;
    if(!_ok){global.bh_failed=true;array_push(global.bh_failures,_msg);show_debug_message("BOSSMECH FAIL "+_msg);}
    else show_debug_message("BOSSMECH PASS "+_msg);
}
function bh_init() {
    if(variable_global_exists("bh_ready"))return;
    global.bh_ready=true;global.bh_checks=0;global.bh_failed=false;global.bh_failures=[];global.bh_metrics={};global.bh_rows=[];
    // runs: [boss, class, mode]
    global.bh_runs=[["storm_warden","Mage","units"],["storm_warden","Mage","patterns"],["twins","Mage","patterns"],["behemoth","Mage","patterns"],
        ["storm_warden","Ranger","kite"],["twins","Ranger","kite"],["behemoth","Ranger","kite"],["storm_warden","Mage","sequences"],
        ["hydra","Mage","hydra"]]; // the hydra in its level (Boss-Design E4, part 3): bh_hydra_tick
    var roster=court_roster();
    for(var i=0;i<array_length(roster);i++)array_insert(global.bh_runs,i,[roster[i].id,"Mage","court"]);
    global.bh_run=0;global.bh_stage=0;global.bh_frame=0;global.bh_case=0;global.bh_done=false;global.bh_shot="";global.bh_world_shot="";
}
function bh_menu_tick() {
    bh_init();
    if(global.bh_done){show_debug_message("BOSSMECH_RESULT "+json_stringify({passed:!global.bh_failed,checks:global.bh_checks,failures:global.bh_failures,metrics:global.bh_metrics,rows:global.bh_rows}));game_end();return;}
    if(global.bh_stage!=0)return;
    var r=global.bh_runs[global.bh_run];
    global.bh_stage=1;global.bh_frame=0;global.bh_case=0;
    var seed=4242+global.bh_run-(r[2]=="court" ? 0 : array_length(court_roster()));
    boss_test_start(r[0],30,r[1],seed,-1,false,1);
}
function bh_boss() {return instance_exists(global.active_boss) ? global.active_boss : noone;}
function bh_center(_b) {
    if(variable_instance_exists(_b,"v2_kind") && _b.v2_kind=="twins" && instance_exists(_b.v2_child))return {x:(_b.x+_b.v2_child.x)*.5,y:(_b.y+_b.v2_child.y)*.5};
    return {x:_b.x,y:_b.y};
}
/// Per-frame list of hazards that matter within _horizon seconds, each with a bounding circle (cheap prefilter).
function bh_relevant(_horizon) {
    var out=[];if(!variable_global_exists("bv2_hazards"))return out;
    for(var i=0;i<array_length(global.bv2_hazards);i++) {
        var h=global.bv2_hazards[i];
        if(h.age>=h.warning+h.active || h.warning-h.age>_horizon)continue;
        if(h.active<=0 || h.damage<=0)continue; // announcement only (marker), never hits
        var g=h.g,cx=g.x,cy=g.y,r=g.radius+16;
        if(variable_struct_exists(h,"ring_fn"))r=h.ring_max+16; // expanding ring: bounded by its final radius
        if(g.shape=="line" || g.shape=="rectangle"){cx=g.x+lengthdir_x(g.radius*.5,g.angle);cy=g.y+lengthdir_y(g.radius*.5,g.angle);r=sqrt(sqr(g.radius*.5)+sqr(g.width*.5))+16;}
        if(variable_struct_exists(h,"sweep_from")){cx=g.x;cy=g.y;r=g.radius+40;}
        if(variable_struct_exists(h,"expand_from"))r=max(r,h.expand_from+16);
        if(g.shape=="checker"){cx=room_width*.5;cy=room_height*.5;r=room_width+room_height;} // field-wide board covers the arena
        array_push(out,{h:h,cx:cx,cy:cy,r:r,horizon:_horizon});
    }
    var hb=bh_boss();if(instance_exists(hb) && variable_instance_exists(hb,"hyd"))array_push(out,{legacy:"hydra",b:hb,horizon:_horizon}); // flood and bite (bh_hydra_unsafe)
    // Since 27.11. every boss attack is a bv2 hazard (dragon encounter and miniboss zones merged): no legacy branch.
    // Projectiles of every boss: the flight path until the horizon, with the same hit rule as boss_hazards_step
    // (since 10.12.2026 the small core in the middle of the body: distance <= min(bullet radius,4) + PLAYER_CORE_R).
    if(variable_global_exists("hostile_bullets") && instance_exists(ObjectPlayer))for(var i=0;i<array_length(global.hostile_bullets);i++) {
        var hb=global.hostile_bullets[i];
        if(!instance_exists(hb.owner))continue;
        var t=min(_horizon,max(0,hb.life-hb.age));
        array_push(out,{legacy:"bullet",x0:hb.x,y0:hb.y,x1:hb.x+hb.vx*t,y1:hb.y+hb.vy*t,r:min(hb.radius,4)+PLAYER_CORE_R});
    }
    return out;
}
/// Oracle danger test of a world point against the prefiltered hazards (12 px player margin on circles/rings).
function bh_point_unsafe_list(_list,_px,_py) {
    var probe={x:_px,y:_py};
    for(var i=0;i<array_length(_list);i++) {
        var e=_list[i];
        if(variable_struct_exists(e,"legacy")) {
            if(e.legacy=="bullet"){if(boss_point_segment_distance(_px,_py-(PLAYER_BODY_FOOT+PLAYER_BODY_TOP)*.5,e.x0,e.y0,e.x1,e.y1)<=e.r)return true;}
            if(e.legacy=="hydra" && instance_exists(e.b) && bh_hydra_unsafe(e.b,_px,_py,e.horizon))return true;
            continue;
        }
        if(point_distance(e.cx,e.cy,_px,_py-10)>e.r)continue;
        var h=e.h;
        if(variable_struct_exists(h,"ring_fn")) { // band the expanding ring sweeps from now until the horizon (12 px player margin)
            var t0=max(0,h.age-h.warning),d=point_distance(h.ring_origin.x,h.ring_origin.y,_px,_py-10),r0=hz_ring_at(h,t0),r1=hz_ring_at(h,min(h.active,t0+e.horizon));
            if(d>=r0.inner-12 && d<=r1.radius+12)return true;
            continue;
        }
        if(h.expand_from>=0 && h.expand_to>=0 && string_pos("hydra_",h.kind)==1) { // the hydra's closing wave: the band it sweeps from now until the horizon
            var a=point_direction(h.g.x,h.g.y,_px,_py-10);
            if(h.gap_width>0 && abs(angle_difference(a,h.gap_angle))<h.gap_width*.5)continue;
            var w=variable_struct_exists(h,"ring_width") ? h.ring_width : 40,d=point_distance(h.g.x,h.g.y,_px,_py-10);
            var ra=lerp(h.expand_from,h.expand_to,clamp((h.age-h.warning)/max(.001,h.active),0,1)),rb=lerp(h.expand_from,h.expand_to,clamp((h.age+e.horizon-h.warning)/max(.001,h.active),0,1));
            if(d>=min(ra,rb)-w-PLAYER_BODY_R-12 && d<=max(ra,rb)+PLAYER_BODY_R+12)return true;
            continue;
        }
        if(variable_struct_exists(h,"sweep_from")) {
            var d=point_distance(h.g.x,h.g.y,_px,_py-10);
            var a=point_direction(h.g.x,h.g.y,_px,_py-10),lo=min(h.sweep_from,h.sweep_to),hi=max(h.sweep_from,h.sweep_to);
            var halfspan=(hi-lo)*.5+(h.g.shape=="sector" ? h.g.span*.5 : 0)+radtodeg(arctan2(h.g.width*.5+14,max(30,d)));
            if(abs(angle_difference(a,(lo+hi)*.5))<=halfspan)return true;
            continue;
        }
        if(bv2_hazard_hit(h,probe))return true;
        if(h.g.shape!="line" && h.g.shape!="rectangle")for(var k=0;k<4;k++)if(bv2_hazard_hit(h,{x:_px+lengthdir_x(12,k*90),y:_py+lengthdir_y(12,k*90)}))return true;
    }
    return false;
}
function bh_point_unsafe(_px,_py,_horizon) {return bh_point_unsafe_list(bh_relevant(_horizon),_px,_py);}
function bh_move_toward(_pl,_tx,_ty,_speed,_dt) {
    var d=point_distance(_pl.x,_pl.y,_tx,_ty);if(d<1)return;
    var step=min(d,_speed*_dt),a=point_direction(_pl.x,_pl.y,_tx,_ty),ox=_pl.x,oy=_pl.y;
    _pl.x=clamp(_pl.x+lengthdir_x(step,a),20,room_width-20);_pl.y=clamp(_pl.y+lengthdir_y(step,a),20,room_height-20);
    scenery_resolve(_pl,ox,oy);
}
/// Counts every bv2 hazard that actually touches the (unprotected) player once.
function bh_contacts(_pl,_rec) {
    if(!variable_global_exists("bv2_hazards"))return;
    for(var i=0;i<array_length(global.bv2_hazards);i++) {
        var h=global.bv2_hazards[i];
        if(!variable_struct_exists(h,"bh_seen")){h.bh_seen=true;_rec.hazards++;if(variable_struct_exists(h,"sweep_from"))_rec.max_beam=max(_rec.max_beam,h.g.radius);if(h.g.shape=="line" || h.g.shape=="rectangle")_rec.max_line=max(_rec.max_line,variable_struct_exists(h,"wave_length") ? h.wave_length : h.g.radius);
            if(_rec.mode=="kite"){var b=bh_boss();if(instance_exists(b)){var c=bh_center(b),reach=false;for(var s=0;s<36 && !reach;s++){var px=c.x+lengthdir_x(560,s*10),py=c.y+lengthdir_y(560,s*10);if(variable_struct_exists(h,"sweep_from")){var a=point_direction(h.g.x,h.g.y,px,py-10),lo=min(h.sweep_from,h.sweep_to),hi=max(h.sweep_from,h.sweep_to);if(point_distance(h.g.x,h.g.y,px,py-10)<=h.g.radius && abs(angle_difference(a,(lo+hi)*.5))<=(hi-lo)*.5+5)reach=true;}else if(bv2_hazard_hit(h,{x:px,y:py}))reach=true;}if(reach){_rec.reach++;var ab=b.v2_enabled && b.dragon_enabled ? b.boss_cast : string(b.v2_attack);if(!array_contains(_rec.reach_abilities,ab))array_push(_rec.reach_abilities,ab);}}}}
        if(h.age>=h.warning && h.age<h.warning+h.active && !variable_struct_exists(h,"bh_contact") && bv2_hazard_hit(h,_pl) && !player_protected_from(_pl,h.height)){h.bh_contact=true;_rec.contacts++;if(!array_contains(_rec.contact_kinds,h.kind))array_push(_rec.contact_kinds,h.kind);}
    }
}
function bh_case_list(_boss) {
    var out=[];
    for(var a=1;a<=9;a++){array_push(out,[a,1]);array_push(out,[a,3]);}
    return out;
}
function bh_new_rec(_mode,_label) {return {bullets:0,bullet_frames:0,natural:0,forced_catchup:false,dist_sum:0,mode:_mode,label:_label,hazards:0,contacts:0,contact_kinds:[],unsafe_frames:0,frames:0,moved:0,max_beam:0,max_line:0,reach:0,reach_abilities:[],catchups:0,start_unsafe:false};}
function bh_controller_tick() {
    bh_init();
    if(!instance_exists(ObjectPlayer) || global.bh_stage==0)return;
    var pl=ObjectPlayer,dt=1/60,run=global.bh_runs[global.bh_run],b=bh_boss();
    global.bh_frame++;
    if(variable_global_exists("bh_roll") && global.bh_roll && global.bh_frame>global.bh_roll_at)global.bh_roll=false; // one frame of the roll key
    if(variable_global_exists("boss_test") && is_struct(global.boss_test))global.boss_test.invulnerable=true;
    pl.hp=pl.max_hp;with(ObjectMonster)if(!self.boss_twin && !self.boss_minion)instance_destroy(); // every enemy has both fields since 15.12.2026
    if(run[2]=="court"){
        if(instance_exists(b))bh_court_tick(b,pl,dt);
        else if(global.bh_frame>120){bh_check(false,run[0]+" missing in court test");bh_next_run();}
        return;
    }
    if(global.bh_stage==1) { // wait until the boss of this run exists
        if(!instance_exists(b) || global.bh_frame<20)return;
        bh_check(b.boss_id==run[0],run[0]+" spawned in boss test mode");
        if(run[0]=="hydra")bh_check(b.v2_unlocked==8,"hydra shows all eight mechanics");else bh_check(b.v2_unlocked==9,run[0]+" third encounter (minute 30) unlocks 9 abilities");
        if(run[2]=="hydra"){global.bh_stage=10;global.bh_frame=0;return;}
        if(run[2]=="units"){bh_unit_checks();bh_next_run();return;}
        // Attack anchors (Boss-Design H3, 28.11.): an attack leaves a body part and follows it, never a fixed world point.
        if(run[0]=="storm_warden" && run[2]=="patterns") {
            boss_v2_force_attack(b,1);
            var hs=variable_instance_exists(b,"enc_sweep") ? b.enc_sweep : undefined;
            bh_check(is_struct(hs) && variable_struct_exists(hs,"anchor_inst"),"dragon beam is anchored to the body");
            if(is_struct(hs)) {
                var m0=dragon_parts_fire_mouth(b,hs.g.angle);
                bh_check(point_distance(hs.g.x,hs.g.y,m0.x,m0.y)<=.5,"beam origin sits on the fire mouth when announced");
                var ox=hs.g.x,oy=hs.g.y;b.x+=37;b.y-=21;bv2_anchor_update(hs);
                bh_check(abs(hs.g.x-ox-37)<=.5 && abs(hs.g.y-oy+21)<=.5,"beam origin moves with the dragon ("+string(hs.g.x-ox)+","+string(hs.g.y-oy)+")");
                hs.g.angle+=40;bv2_anchor_update(hs);var m1=dragon_parts_fire_mouth(b,hs.g.angle);
                bh_check(point_distance(hs.g.x,hs.g.y,m1.x,m1.y)<=.5 && point_distance(hs.g.x,hs.g.y,ox+37,oy-21)>20,"beam origin travels with the turning head");
                b.x-=37;b.y+=21;
            }
            bv2_clear_owner(b);
        }
        if(run[0]=="behemoth" && run[2]=="patterns") {
            boss_v2_force_attack(b,7);var hb=undefined;
            for(var hi=0;hi<array_length(global.bv2_hazards);hi++)if(global.bv2_hazards[hi].kind=="swamp_breath")hb=global.bv2_hazards[hi];
            bh_check(is_struct(hb) && variable_struct_exists(hb,"anchor_inst"),"behemoth breath is anchored to the body");
            if(is_struct(hb)){var bm=bv2_behemoth_mouth(b);bh_check(point_distance(hb.g.x,hb.g.y,bm.x,bm.y)<=.5,"breath origin sits on the mouth");b.x+=30;bv2_anchor_update(hb);bm=bv2_behemoth_mouth(b);bh_check(point_distance(hb.g.x,hb.g.y,bm.x,bm.y)<=.5,"breath origin moves with the behemoth");b.x-=30;}
            bv2_clear_owner(b);
        }
        global.bh_stage=run[2]=="patterns" ? 2 : (run[2]=="sequences" ? 6 : 5);global.bh_frame=0;global.bh_case=0;
        global.bh_cases=run[2]=="sequences" ? bh_sequence_cases(b) : bh_case_list(run[0]);
        if(run[2]=="sequences")bh_check(array_length(global.bh_cases)>=10,"dragon has 2-3 sequences per phase ("+string(array_length(global.bh_cases))+" with 9 abilities)");
        return;
    }
    if(!instance_exists(b)) {bh_check(false,run[0]+" boss vanished during "+run[2]);bh_next_run();return;}
    if(global.bh_stage>=10){bh_hydra_tick(pl,b,dt);return;} // the hydra (its own run)
    if(global.bh_stage>=6){bh_sequence_tick(pl,b,dt);return;} // choreographed sequences (own HP per phase)
    b.hp=max(b.hp,b.max_hp*.3);
    if(global.bh_stage==2) { // start a forced case
        var c=global.bh_cases[global.bh_case],ab=c[0],ph=c[1];
        bv2_clear_owner(b);global.hostile_bullets=[];
        b.boss_phase=ph;b.hp=b.max_hp*(ph==1 ? .95 : .35);
        if(variable_instance_exists(b,"bc_catch")){b.bc_catch=undefined;b.bc_far_time=0;b.bc_catch_cd=999;b.bc_alpha=1;b.bc_lift=0;}
        // put the player in a neutral spot 330 px in front of the boss
        var cen=bh_center(b);pl.x=clamp(cen.x+(cen.x>room_width/2 ? -330 : 330),200,room_width-200);pl.y=clamp(cen.y+60,250,room_height-200);
        global.boss_test.ability=ab;
        var ok=boss_v2_force_attack(b,ab);
        global.bh_rec=bh_new_rec("patterns",run[0]+" A"+string(ab)+" P"+string(ph));
        bh_check(ok,global.bh_rec.label+" can be forced");
        global.bh_case_frame=0;global.bh_stage=3;global.bh_start_x=pl.x;global.bh_start_y=pl.y;
        return;
    }
    if(global.bh_stage==3) { // oracle dodger: move to the nearest point that stays safe for the next 0.9 s
        var rec=global.bh_rec;global.bh_case_frame++;
        bh_oracle_tick(pl,rec,dt);
        if(run[0]=="storm_warden" && variable_instance_exists(b,"enc_sweep") && is_struct(b.enc_sweep) && b.enc_sweep.age<b.enc_sweep.warning+b.enc_sweep.active) {
            // every frame of the sweep: the hit line starts at the mouth of the turning head
            var sw=b.enc_sweep,mm=dragon_parts_fire_mouth(b,sw.g.angle);
            if(!variable_struct_exists(rec,"anchor_n")){rec.anchor_n=0;rec.anchor_err=0;rec.anchor_travel=0;rec.anchor_x0=sw.g.x;rec.anchor_y0=sw.g.y;}
            rec.anchor_n++;rec.anchor_err=max(rec.anchor_err,point_distance(sw.g.x,sw.g.y,mm.x,mm.y));rec.anchor_travel=max(rec.anchor_travel,point_distance(sw.g.x,sw.g.y,rec.anchor_x0,rec.anchor_y0));
        }
        if(global.bh_case==4 && global.bh_case_frame==70 && run[0]=="storm_warden")global.bh_world_shot="dragon-beam-sweep";
        if(global.bh_case_frame==72){var c=global.bh_cases[global.bh_case];if(c[1]==3 && ((run[0]=="storm_warden" && c[0]==3) || (run[0]=="twins" && (c[0]==3 || c[0]==4 || c[0]==8)) || (run[0]=="behemoth" && (c[0]==2 || c[0]==5 || c[0]==6))))global.bh_world_shot=string_replace_all(rec.label," ","-");}
        if(global.bh_case_frame>=390) {
            if(variable_struct_exists(rec,"anchor_n"))bh_check(rec.anchor_err<=4 && rec.anchor_travel>20,rec.label+" beam stays on the mouth while the head turns (max "+string(rec.anchor_err)+" px off in "+string(rec.anchor_n)+" frames, origin travelled "+string(round(rec.anchor_travel))+" px)");
            array_push(global.bh_rows,{label:rec.label,hazards:rec.hazards,contacts:rec.contacts,kinds:rec.contact_kinds,unsafe_frames:rec.unsafe_frames,frames:rec.frames,moved:rec.moved,start_unsafe:rec.start_unsafe,max_beam:rec.max_beam,max_line:rec.max_line,bullets:rec.bullets,bullet_frames:rec.bullet_frames});
            global.bh_case++;global.bh_stage=global.bh_case<array_length(global.bh_cases) ? 2 : 4;
        }
        return;
    }
    if(global.bh_stage==4) {
        bh_pattern_checks(run[0]);
        // Escalation rule: complex variants of abilities 1-3 only for bosses with >= 6 unlocked abilities (minute 10+).
        var probe=run[0]=="storm_warden" ? 3 : (run[0]=="twins" ? 3 : 2),saved=b.v2_unlocked;
        for(var tier=0;tier<2;tier++) {
            bv2_clear_owner(b);b.v2_unlocked=tier==0 ? 3 : 9;b.boss_phase=3;b.hp=b.max_hp*.35;boss_v2_force_attack(b,probe);
            var cells=0;for(var i=0;i<array_length(global.bv2_hazards);i++)if(global.bv2_hazards[i].owner==b && (variable_struct_exists(global.bv2_hazards[i],"cell") || variable_struct_exists(global.bv2_hazards[i],"field")))cells++; // field-wide boards count as pattern cells
            bh_check(tier==0 ? cells==0 : cells>0,run[0]+" ability "+string(probe)+" phase 3 with "+string(b.v2_unlocked)+" unlocked: "+(tier==0 ? "no" : "has")+" pattern cells ("+string(cells)+")");
        }
        b.v2_unlocked=saved;bv2_clear_owner(b);
        bh_next_run();return;
    }
    if(global.bh_stage==5) { // max-range kiting with the fastest class, normal rotation incl. catch-up moves
        if(global.bh_frame==1){global.boss_test.ability=-1;bv2_clear_owner(b);b.boss_phase=3;b.hp=b.max_hp*.35;global.bh_rec=bh_new_rec("kite",run[0]+" kite 560px");global.bh_kite_a=point_direction(bh_center(b).x,bh_center(b).y,pl.x,pl.y);global.bh_was_catch=false;}
        var rec=global.bh_rec,cen=bh_center(b),spd=pl.moveSpeed*60;rec.frames++;rec.dist_sum+=point_distance(cen.x,cen.y,pl.x,pl.y);
        global.bh_kite_a+=spd*dt/560*57.2958*.8;
        bh_move_toward(pl,cen.x+lengthdir_x(560,global.bh_kite_a),cen.y+lengthdir_y(560,global.bh_kite_a),spd,dt);
        // Each catch-up code path must run at least once: from 25 s on, allow it like the F7 test key does.
        if(global.bh_frame==60*25 && rec.catchups==0 && variable_instance_exists(b,"bc_far_time")){b.bc_far_time=99;b.bc_catch_cd=0;rec.forced_catchup=true;}
        var catching=variable_instance_exists(b,"bc_catch") && is_struct(b.bc_catch);
        if(catching && !global.bh_was_catch){rec.catchups++;if(!rec.forced_catchup)rec.natural++;global.bh_world_shot=run[0]+"-catchup";}
        global.bh_was_catch=catching;
        bh_contacts(pl,rec);
        if(global.bh_frame>=60*45) {
            array_push(global.bh_rows,{label:rec.label,hazards:rec.hazards,contacts:rec.contacts,kinds:rec.contact_kinds,reach:rec.reach,reach_abilities:rec.reach_abilities,catchups:rec.catchups,forced_catchup:rec.forced_catchup,frames:rec.frames});
            var avg_dist=rec.dist_sum/max(1,rec.frames);global.bh_metrics[$ run[0]+"_kite_mean_distance"]=avg_dist;
            bh_check(rec.natural>=1 || avg_dist<520,rec.label+": boss closes in by itself (natural catch-ups "+string(rec.natural)+", mean distance "+string(round(avg_dist))+")");
            bh_check(rec.catchups>=1,rec.label+": catch-up move code path ran ("+string(rec.catchups)+")");
            global.bh_metrics[$ run[0]+"_natural_catchups"]=rec.natural;
            bh_check(rec.reach>=3,rec.label+": mechanics still reach the 560 px kiting ring ("+string(rec.reach)+" hazards)");
            global.bh_metrics[$ run[0]+"_kite_contacts"]=rec.contacts;global.bh_metrics[$ run[0]+"_kite_reach"]=rec.reach;global.bh_metrics[$ run[0]+"_catchups"]=rec.catchups;
            bh_next_run();
        }
    }
}
/// One frame of the oracle dodger: move to the nearest point that stays safe for the next 1.3 s; count frames in which
/// no point within reach is safe right now (unsafe_frames) and real hazard contacts.
/// _sticky (the hydra): keep running to the chosen point while it stays safe; the first safe point in angular order
/// otherwise flips between directions near the flood and the oracle stands still in a bite's line.
function bh_oracle_tick(_pl,_rec,_dt,_sticky=false) {
    _rec.frames++;
    var spd=_pl.moveSpeed*60,best=-1,bx=_pl.x,by=_pl.y,any=false,soon=bh_relevant(1.3),now=bh_relevant(.35);
    var nb=0;for(var i=0;i<array_length(soon);i++)if(variable_struct_exists(soon[i],"legacy") && soon[i].legacy=="bullet")nb++;
    _rec.bullets=max(_rec.bullets,nb);if(nb>0)_rec.bullet_frames++; // dragon projectiles seen by the oracle
    if(!bh_point_unsafe_list(soon,_pl.x,_pl.y)){best=0;if(_sticky && variable_struct_exists(_rec,"tx"))variable_struct_remove(_rec,"tx");}
    else if(_sticky && variable_struct_exists(_rec,"tx") && point_distance(_pl.x,_pl.y,_rec.tx,_rec.ty)>2 && !bh_point_unsafe_list(soon,_rec.tx,_rec.ty)){best=1;bx=_rec.tx;by=_rec.ty;}
    else {
        if(global.bh_case_frame<5)_rec.start_unsafe=true;
        for(var r=45;r<=450 && best<0;r+=45)for(var k=0;k<16;k++){var px=_pl.x+lengthdir_x(r,k*22.5),py=_pl.y+lengthdir_y(r,k*22.5);if(px<30 || py<30 || px>room_width-30 || py>room_height-30)continue;if(!bh_point_unsafe_list(soon,px,py)){best=r;bx=px;by=py;break;}}
        if(_sticky && best>0){_rec.tx=bx;_rec.ty=by;}
    }
    if(bh_point_unsafe_list(now,_pl.x,_pl.y)) {
        for(var r=45;r<=315 && !any;r+=45)for(var k=0;k<16;k++)if(!bh_point_unsafe_list(now,_pl.x+lengthdir_x(r,k*22.5),_pl.y+lengthdir_y(r,k*22.5))){any=true;break;}
        if(!any)_rec.unsafe_frames++;
    }
    if(best>0){bh_move_toward(_pl,bx,by,spd,_dt);_rec.moved+=1;}
    bh_contacts(_pl,_rec);
}
/// Choreographed dragon sequences (boss_choreo bc_sequences): every sequence of every phase forced once with the oracle.
function bh_sequence_cases(_b) {
    var out=[];
    for(var ph=1;ph<=4;ph++){var n=array_length(bc_seq_available(_b,"dragon",ph));for(var i=0;i<n;i++)array_push(out,[ph,i]);}
    return out;
}
function bh_sequence_tick(_pl,_b,_dt) {
    if(global.bh_stage==6) { // start a forced sequence case
        global.dult_off=true; // the sequence system itself (the end boss plays its written fight instead, scripts/dragon_ultimate; regression checks that)
        var c=global.bh_cases[global.bh_case],ph=c[0];
        bv2_clear_owner(_b);global.hostile_bullets=[];_b.enc_zones=[];_b.dragon_magma=[];
        var hp_start=[0,.95,.7,.45,.2];_b.hp=_b.max_hp*hp_start[ph];_b.boss_phase=ph;
        if(variable_instance_exists(_b,"bc_catch")){_b.bc_catch=undefined;_b.bc_far_time=0;_b.bc_catch_cd=999;_b.bc_alpha=1;_b.bc_lift=0;}
        bc_seq_init(_b);_b.bc_seq=undefined;_b.bc_seq_done=undefined;_b.bc_seq_log=[];_b.bc_seq_force=c[1];
        global.boss_test.ability=-1;boss_encounter_state(_b,"recovery",0);
        var cen=bh_center(_b);_pl.x=clamp(cen.x+(cen.x>room_width/2 ? -330 : 330),200,room_width-200);_pl.y=clamp(cen.y+60,250,room_height-200);
        var def=bc_seq_available(_b,"dragon",ph)[c[1]];
        global.bh_rec=bh_new_rec("sequence","dragon sequence P"+string(ph)+" "+def.name);global.bh_rec.expect=def.steps;global.bh_rec.activations=0;global.bh_rec.phase=ph;global.bh_rec.log0=array_length(_b.v2_attack_log);
        global.bh_seq_prev="";global.bh_case_frame=0;global.bh_stage=7;return;
    }
    if(global.bh_stage==7) { // run it with the oracle until the sequence is logged and its hazards are over
        var rec=global.bh_rec;global.bh_case_frame++;
        var hp_floor=[0,.8,.55,.3,.05];_b.hp=max(_b.hp,_b.max_hp*hp_floor[rec.phase]); // stay in the case's phase
        bh_oracle_tick(_pl,rec,_dt);
        if(global.bh_seq_prev=="windup" && _b.boss_state=="active")rec.activations++;
        global.bh_seq_prev=_b.boss_state;
        var done=array_length(_b.bc_seq_log)>=1 && _b.boss_state=="recovery" && !bc_owner_busy(_b);
        if(done || global.bh_case_frame>=60*75) { // 75 s: the dragon's attacks run much longer since 01.12.2026
            _b.bc_seq_force=-1;
            var ran=array_length(_b.bc_seq_log)>=1 ? _b.bc_seq_log[0].steps : [],same=array_length(ran)==array_length(rec.expect),defs=boss_v2_definition(_b.boss_id),logged=[];
            for(var i=0;i<array_length(ran) && same;i++)if(ran[i]!=rec.expect[i])same=false;
            for(var i=rec.log0;i<array_length(_b.v2_attack_log);i++)array_push(logged,defs.abilities[_b.v2_attack_log[i].ability-1].key);
            var begun=array_length(logged)>=array_length(rec.expect);
            for(var i=0;i<array_length(rec.expect) && begun;i++)if(logged[i]!=rec.expect[i])begun=false;
            bh_check(done && same,rec.label+": runs completely in order ("+string(ran)+")");
            bh_check(begun,rec.label+": every step starts its ability ("+string(logged)+")");
            bh_check(rec.activations>=array_length(rec.expect),rec.label+": no announced step is cut short ("+string(rec.activations)+" activations)");
            bh_check(rec.unsafe_frames<=6,rec.label+": a safe position stays reachable (unsafe frames "+string(rec.unsafe_frames)+")");
            array_push(global.bh_rows,{label:rec.label,hazards:rec.hazards,contacts:rec.contacts,kinds:rec.contact_kinds,unsafe_frames:rec.unsafe_frames,frames:rec.frames,moved:rec.moved,steps:ran});
            global.bh_metrics[$ "seq_P"+string(_b.boss_phase)+"_"+string(global.bh_case)+"_seconds"]=rec.frames/60;
            global.bh_case++;global.bh_stage=global.bh_case<array_length(global.bh_cases) ? 6 : 8;global.bh_frame=0;
        }
        return;
    }
    if(global.bh_stage==8) { // natural run: sequences complement the dynamic selection instead of replacing it
        if(global.bh_frame==1){global.dult_off=true;bv2_clear_owner(_b);_b.hp=_b.max_hp*.45;_b.boss_phase=3;bc_seq_init(_b);_b.bc_seq_force=-1;_b.bc_seq=undefined;_b.bc_seq_log=[];_b.bc_seq_count=0;global.bh_rec=bh_new_rec("natural","dragon natural P3");global.bh_rec.log0=array_length(_b.v2_attack_log);boss_encounter_state(_b,"recovery",0);}
        _b.hp=max(_b.hp,_b.max_hp*.3);
        global.bh_case_frame=global.bh_frame;bh_oracle_tick(_pl,global.bh_rec,_dt);
        if(global.bh_frame>=60*40) {
            var seqs=array_length(_b.bc_seq_log),steps=0,attacks=array_length(_b.v2_attack_log)-global.bh_rec.log0;
            for(var i=0;i<seqs;i++)steps+=array_length(_b.bc_seq_log[i].steps);
            bh_check(seqs>=1,"dragon natural run: at least one choreographed sequence ("+string(seqs)+")");
            bh_check(attacks>steps,"dragon natural run: regular attacks remain between sequences ("+string(attacks-steps)+" regular, "+string(steps)+" sequence steps)");
            global.bh_metrics[$ "seq_natural_sequences"]=seqs;global.bh_metrics[$ "seq_natural_regular"]=attacks-steps;
            global.dult_off=false;bh_next_run();
        }
    }
}
function bh_pattern_checks(_boss) {
    var rows=global.bh_rows,total_unsafe=0,total_frames=0,total_contacts=0,moved_cases=0,n=0,hazard_cases=0;
    for(var i=0;i<array_length(rows);i++) {
        var r=rows[i];if(string_pos(_boss+" A",r.label)!=1)continue;n++;
        total_unsafe+=r.unsafe_frames;total_frames+=r.frames;total_contacts+=r.contacts;if(r.moved>20)moved_cases++;if(r.hazards>0)hazard_cases++;
        bh_check(r.unsafe_frames<=6,r.label+": a safe position stays reachable (unsafe frames "+string(r.unsafe_frames)+")");
    }
    global.bh_metrics[$ _boss+"_oracle_contacts"]=total_contacts;global.bh_metrics[$ _boss+"_cases"]=n;global.bh_metrics[$ _boss+"_cases_with_movement"]=moved_cases;
    var beam=0,line=0;for(var i=0;i<array_length(rows);i++)if(string_pos(_boss+" A",rows[i].label)==1){beam=max(beam,rows[i].max_beam);line=max(line,rows[i].max_line);}
    if(_boss=="storm_warden")bh_check(beam>=2000,"dragon fire beam reaches >= 2000 px ("+string(beam)+")");
    if(_boss=="twins")bh_check(line>=2000,"twins cross beams reach >= 2000 px ("+string(line)+")");
    if(_boss=="behemoth")bh_check(line>=1500,"behemoth mud wave lane reaches 1500 px ("+string(line)+")");
    // Only cases with shared bv2 hazards are visible to the oracle (legacy dragon projectiles/rings are not).
    bh_check(moved_cases*2>=hazard_cases,_boss+": patterns force repositioning in "+string(moved_cases)+" of "+string(hazard_cases)+" hazard cases");
    global.bh_metrics[$ _boss+"_hazard_cases"]=hazard_cases;
}
function bh_next_run() {
    global.bh_run++;global.bh_stage=0;global.bh_frame=0;
    if(global.bh_run>=array_length(global.bh_runs))global.bh_done=true;
    round_end_to_title();
}
/// All five finals enter through the production menu, in their own campaign level.
function bh_court_tick(_b,_pl,_dt){
    var f=global.bh_frame,C=_b.court,tag=_b.boss_id;
    if(global.bh_stage==1){
        if(f<21)return;
        bh_check(boss_v2_pick(BOSS_SLOT_FINAL)==tag && level_def().index==C.def.court_level,tag+" requested level and scheduled finale");
        bh_check(_b.v2_unlocked==9 && dult_enabled(_b),tag+" all nine attacks and written phases");
        if(tag=="silk"){
            var h=court_thread(_b,_pl.x-250,_pl.y-10,_pl.x+250,_pl.y-10,1,6);
            court_tear(_b,_pl.x,_pl.y-10);
            var left_hit=false,right_hit=false,center_hit=false;
            for(var j=0;j<array_length(global.bv2_hazards);j++){
                var cut=global.bv2_hazards[j];if(cut.owner!=_b)continue;
                center_hit=center_hit || bv2_hazard_hit(cut,_pl);
                left_hit=left_hit || bv2_hazard_hit(cut,{x:_pl.x-160,y:_pl.y});
                right_hit=right_hit || bv2_hazard_hit(cut,{x:_pl.x+160,y:_pl.y});
            }
            bh_check(!center_hit && left_hit && right_hit,"silk: the gap is safe and the threads on both sides still hit");
        }
        global.bh_stage=20;global.bh_case=0;global.bh_case_frame=0;
        global.bh_rec=bh_new_rec("patterns",tag);
    }
    var n=global.bh_case+1;
    if(n<=9){
        _b.hp=_b.max_hp;
        if(global.bh_case_frame==0){
            court_test_place(_b,n mod 2 ? 1 : -1);global.hostile_bullets=[];global.bh_seen=false;
            bh_check(boss_v2_force_attack(_b,n) && _b.boss_state=="windup",tag+" enabled cast "+string(n));
        }
        global.bh_case_frame++;
        bh_oracle_tick(_pl,global.bh_rec,_dt,true);
        var age=_b.v2_clock-C.start;
        if(array_length(global.hostile_bullets)>0)global.bh_seen=true;
        for(var j=0;j<array_length(global.bv2_hazards);j++){
            var h=global.bv2_hazards[j];if(h.owner==_b && h.activated && h.damage>0)global.bh_seen=true;
        }
        if(global.bh_case_frame==round(C.warn*60)-14 || global.bh_case_frame==round(C.warn*60)+13)
            global.bh_world_shot="court-"+tag+"-"+string(n)+(age<C.warn ? "-windup" : "-hit");
        else if(n==9 && global.bh_case_frame mod 18==0)
            global.bh_world_shot="court-"+tag+"-final-"+string(1000+global.bh_case_frame);
        if(age>C.warn+_b.v2_active+.18){
            bh_check(global.bh_seen && !w3_blocked(_b.x,_b.y,1),tag+" attack "+string(n)+" releases and stays on walkable ground");
            global.bh_case++;global.bh_case_frame=0;
        }
        return;
    }
    if(n==10){
        bh_check(global.bh_rec.unsafe_frames==0,tag+" oracle always finds an exit");
        bv2_clear_owner(_b);global.hostile_bullets=[];_b.ult=undefined;
        global.bh_case++;global.bh_frame=0;boss_encounter_state(_b,"recovery",0);
        return;
    }
    var phase=1+floor((f-1)/600);
    if(phase<=4){
        var turn_sign=phase mod 2 ? 1 : -1;
        _b.hp=_b.max_hp*(1-(phase-1)*.25-.03);
        bh_move_toward(_pl,_b.x+lengthdir_x(510,turn_sign*f*.8),_b.y+lengthdir_y(400,turn_sign*f*.8),_pl.moveSpeed*60,_dt);
        if(f mod 600==0)bh_check(dult_state(_b).phase==phase && _b.boss_phase==phase,tag+" timeline at phase "+string(phase));
        return;
    }
    var before=global.run_boss_kills;
    _b.hp=0;boss_v2_die(_b);
    bh_check(_b.boss_completed && !boss_reward_once(_b) && global.run_boss_kills==before+1 && instance_exists(_b.reward_chest) && global.boss_victory_name==string_upper(C.def.name),tag+" one victory and chest");
    var clean=true;
    for(var j=0;j<array_length(global.bv2_hazards);j++)if(global.bv2_hazards[j].owner==_b)clean=false;
    for(var j=0;j<array_length(global.hostile_bullets);j++)if(global.hostile_bullets[j].owner==_b)clean=false;
    bh_check(clean && !instance_exists(global.active_boss),tag+" clears hazards, bullets and active boss");
    bh_next_run();
}
function bh_gui_capture_begin() {}
function bh_gui_capture_end() {}
function bh_world_capture() {
    if(!variable_global_exists("bh_world_shot") || global.bh_world_shot=="")return;
    if(surface_exists(application_surface)){
        var file="bhcapture-"+global.bh_world_shot+".png";
        if(w3_on())w3_capture(file);else render_capture(file);
    }
    global.bh_world_shot="";
}
// ---- Unit checks taken over from the deleted classes suite (05.12.2026, user: "Altmodus komplett raus"): warning
// geometry of the telegraph shapes. The suite's fixtures of the old dragon (beam timing, encounter attacks, enrage) ran
// only behind a switch and tested the path before boss v2; they are gone. Run "units" leaves through bh_next_run.
function bh_unit_checks() {bh_u_geometry_tests();}
function bh_u_geometry_tests() {
    var shapes=["circle","sector","line","rectangle","ring"];
    for(var i=0;i<array_length(shapes);i++) {
        var g=telegraph_make(shapes[i],300,300,100,2,30,100,30);
        for(var n=0;n<=4;n++) {
            g.elapsed=n*.5;var actual_progress=telegraph_progress(g),actual_ready=telegraph_ready(g),expected_ready=(n==4);
            // Quarter fractions are exactly representable; a strict '< 1e-5' test
            // is false even for zero error under GameMaker's default epsilon.
            var correct_progress=(actual_progress==n*.25),correct_ready=(actual_ready==expected_ready);
            show_debug_message("COUNTDOWN_SCALAR "+shapes[i]+" elapsed="+string(g.elapsed)+" progress="+string(actual_progress)+" ready="+string(actual_ready)+" expected="+string(n*.25)+"/"+string(expected_ready));
            bh_check(correct_progress && correct_ready,"Countdown "+shapes[i]+" fraction "+string(n*25));
        }
        bh_check(!telegraph_contains(g,600,600),"Countdown "+shapes[i]+" excludes outside hitbox");
    }
    var circle=telegraph_make("circle",0,0,100,1),ring=telegraph_make("ring",0,0,100,1,0,360,20),line=telegraph_make("line",0,0,100,1,90,0,20),sector=telegraph_make("sector",0,0,100,1,0,90);
    bh_check(telegraph_contains(circle,0,0) && !telegraph_contains(circle,101,0),"Circle exact radius and center");
    bh_check(!telegraph_contains(ring,0,0) && telegraph_contains(ring,90,0),"Ring actual hitbox keeps its center safe");
    bh_check(telegraph_contains(line,0,-50) && !telegraph_contains(line,11,-50),"Rotated line actual width matches drawing");
    bh_check(telegraph_contains(sector,50,0) && !telegraph_contains(sector,-50,0),"Sector actual angle matches drawing");
}
// ---------------------------------------------------------------- the hydra (Boss-Design E4, part 3, 08.12.2026)
/// Its own dangers for the oracle: the flood outside the arena (the narrowest radius within the horizon: rising flood,
/// shrinking arena; the wading strip north of the diameter is water) and the line of a heavy bite still to land.
function bh_hydra_unsafe(_b,_px,_py,_h) {
    var H=_b.hyd,A=H.arena,t=H.clock;
    if(A.on && A.rise>.3) {
        var rmin=A.r;
        for(var s=1;s<=4;s++){var tt=t+_h*s/4,base=is_struct(A.shrink) ? lerp(A.shrink.r0,A.shrink.r1,clamp((tt-A.shrink.t0)/max(.01,A.shrink.dur),0,1)) : A.base;rmin=min(rmin,base-hydra_keys_at(A.keys,tt,0));}
        if(_py<A.cy+6 || point_distance(A.cx,A.cy,_px,_py)>rmin-14)return true;
    }
    for(var i=0;i<array_length(H.necks);i++){var k=H.necks[i],a=k.act;
        if(!k.alive || !is_struct(a) || a.type!="bite" || a.landed || a.perfect || t>a.ts+.15 || a.ts-t>_h)continue;
        if(hydra_seg_dist(_px,_py-10,k.rx+lengthdir_x(40,a.dir),k.ry+lengthdir_y(40,a.dir),a.ex,a.ey)<=hydra_abilities()[5].radius+PLAYER_BODY_R+12)return true;}
    return false;
}
/// Hits of the hydra's own dangers on the (invulnerable) oracle hero: a tick in the flood, a bite that lands on it.
function bh_hydra_contacts(_pl,_b,_rec) {
    var H=_b.hyd,A=H.arena,t=H.clock,c=hydra_config();
    if(A.on && A.rise>=.6 && t>=global.bh_hy_flood_next){var dy=_pl.y-A.cy;if(dy<-4 || point_distance(A.cx,A.cy,_pl.x,_pl.y)>A.r+4){_rec.flood++;global.bh_hy_flood_next=t+c.contact_tick;}}
    for(var i=0;i<array_length(H.necks);i++){var k=H.necks[i],a=k.act;
        if(!k.alive || !is_struct(a) || a.type!="bite" || variable_struct_exists(a,"bh_seen") || t<a.ts+.05)continue;
        a.bh_seen=true;
        var sd=hydra_seg_dist(_pl.x,_pl.y-10,k.rx+lengthdir_x(40,a.dir),k.ry+lengthdir_y(40,a.dir),a.ex,a.ey);
        if(!player_protected_from(_pl) && sd<=hydra_abilities()[5].radius+PLAYER_BODY_R*.5){_rec.bites++;
            show_debug_message("BH_HY_BITE "+json_stringify({neck:i,hero:[round(_pl.x-A.cx),round(_pl.y-A.cy)],root:[round(k.rx-A.cx),round(k.ry-A.cy)],tip:[round(a.ex-A.cx),round(a.ey-A.cy)],seg:round(sd),arena_r:A.r,
                lock_hero:variable_struct_exists(a,"bh_lock") ? a.bh_lock : -1,spd:_pl.moveSpeed*60}));}}
    for(var i=0;i<array_length(H.necks);i++){var k=H.necks[i],a=k.act; // where the hero stood when the head locked its aim (diagnosis)
        if(k.alive && is_struct(a) && a.type=="bite" && t>=a.lock && !variable_struct_exists(a,"bh_lock"))a.bh_lock=[round(_pl.x-A.cx),round(_pl.y-A.cy)];}
}
/// Living heads for a case: the first _n necks, at rest at once.
function bh_hydra_set_heads(_b,_n) {
    var H=_b.hyd,c=hydra_config();
    for(var i=0;i<array_length(H.necks);i++){var k=H.necks[i],r=c.rest[i];k.alive=i<_n;k.fall=-1;k.grow=-1;k.act=undefined;
        if(k.alive){k.hx=H.bx+r[0];k.hy=H.by+r[1];k.hh=r[2];k.vx=0;k.vy=0;k.vh=0;k.wet=false;}}
}
function bh_hydra_place(_pl,_x,_y) {_pl.x=_x;_pl.y=_y;_pl.xprevious=_x;_pl.yprevious=_y;}
/// The hydra's run: the hall closes at a hit from outside and the flood carries the hero in; every mechanic forced with
/// the oracle (three heads, and those with heads in front with five); the heavy bite standing and with a real roll; the
/// written fight through its phases, the storm flood and the shrinking arena to the enrage, with the oracle.
function bh_hydra_tick(_pl,_b,_dt) {
    var H=_b.hyd,A=H.arena,c=hydra_config();
    if(global.bh_stage==10) {
        if(global.bh_frame==1) {
            global.dult_off=true;global.boss_test.ability=-1;hydra_attack_clear(_b);global.bh_hy_flood_next=0;global.bh_hy_maxhp=_pl.max_hp;
            // the test mode puts the hero into the arena, which closed the hall at once: open it again, hero outside
            A.on=false;A.rise=0;bh_hydra_place(_pl,A.cx+60,A.cy+A.base+170); // in the hall, south of the arena
            global.bh_hy_spells=global.active_spells;
        }
        if(global.bh_frame<30){_pl.weapon_cooldown=max(_pl.weapon_cooldown,2);_pl.class_pending=0;global.active_spells=[];global.spell_fields=[];global.spell_bursts=[];rx_reset();} // no hit of his own yet: any hit from outside closes the hall (since 15.12.2026 also no waiting reaction: spells set each other off)
        if(global.bh_frame==30) {
            global.active_spells=global.bh_hy_spells;
            bh_check(!A.on && A.rise<.01,"hydra: the hall stays open while the hero stands outside the arena");
            var hp0=_b.hp,hit=apply_attack_damage(_b,50,_pl); // a real hit of the hero (scripts/spell)
            bh_check(!hit && _b.hp==hp0 && A.on,"hydra: a hit from outside the arena does no damage and closes the hall");
        }
        if(global.bh_frame==181) {
            var d=point_distance(A.cx,A.cy,_pl.x,_pl.y);
            bh_check(d<=A.r+c.wade+31 && A.rise>=.9,"hydra: the flood carried the hero into the arena ("+string(round(d-A.r))+" px past its edge)");
            var hp1=_b.hp,hit=apply_attack_damage(_b,50,_pl);
            bh_check(hit && _b.hp<hp1,"hydra: inside the arena the hero hurts the hydra");_b.hp=hp1;
            global.bh_cases=[];for(var a=1;a<=8;a++)array_push(global.bh_cases,[a,3]);
            var five=[1,2,4,6];for(var i=0;i<4;i++)array_push(global.bh_cases,[five[i],5]);
            global.bh_case=0;global.bh_stage=11;
        }
        return;
    }
    if(global.bh_stage==11) { // a forced case
        var cs=global.bh_cases[global.bh_case],ab=cs[0];
        bh_hydra_set_heads(_b,cs[1]);var M=hydra_mid(H);bh_hydra_place(_pl,M[0],M[1]);
        global.boss_test.ability=ab;var ok=boss_v2_force_attack(_b,ab);
        global.bh_rec=bh_new_rec("patterns","hydra A"+string(ab)+" "+string(cs[1])+" heads");global.bh_rec.flood=0;global.bh_rec.bites=0;
        bh_check(ok && is_struct(H.atk),global.bh_rec.label+" can be forced");
        global.bh_case_frame=0;global.bh_stage=12;return;
    }
    if(global.bh_stage==12) { // the oracle dodges it for 9 s (the mechanic repeats)
        var rec=global.bh_rec;global.bh_case_frame++;
        bh_oracle_tick(_pl,rec,_dt,true);bh_hydra_contacts(_pl,_b,rec);
        if(global.bh_case_frame>=540) {
            bh_check(rec.unsafe_frames<=6,rec.label+": a safe position stays reachable (unsafe frames "+string(rec.unsafe_frames)+")");
            bh_check(rec.contacts+rec.flood+rec.bites==0,rec.label+": the oracle dodges every hit (hazards "+string(rec.contacts)+", flood "+string(rec.flood)+", bites "+string(rec.bites)+")");
            array_push(global.bh_rows,{label:rec.label,hazards:rec.hazards,contacts:rec.contacts,kinds:rec.contact_kinds,unsafe_frames:rec.unsafe_frames,frames:rec.frames,moved:rec.moved,flood:rec.flood,bites:rec.bites});
            global.bh_case++;if(global.bh_case>=array_length(global.bh_cases)){global.bh_stage=13;global.bh_frame=0;global.boss_test.ability=-1;}else global.bh_stage=11;
        }
        return;
    }
    if(global.bh_stage==13) { // the heavy bite: it lands on a hero who stays; a real roll just before it is perfect
        global.boss_test.invulnerable=false;_pl.max_hp=max(global.bh_hy_maxhp,99999);_pl.hp=_pl.max_hp;
        if(global.bh_frame==1 || global.bh_frame==301) {
            bh_hydra_set_heads(_b,3);hydra_attack_clear(_b);var M=hydra_mid(H);bh_hydra_place(_pl,M[0],M[1]+40);_pl.dodge_timer=0;_pl.dodge_cooldown=0;
            hydra_attack_begin(_b,6);global.bh_hy_n=-1;for(var i=0;i<array_length(H.necks);i++)if(is_struct(H.necks[i].act) && H.necks[i].act.type=="bite")global.bh_hy_n=i;
            global.bh_hy_p0=H.perfect_n;
        }
        if(global.bh_frame>301 && global.bh_hy_n>=0){var a=H.necks[global.bh_hy_n].act;if(is_struct(a) && a.type=="bite" && !variable_struct_exists(a,"bh_rolled") && H.clock>=a.ts-.08){a.bh_rolled=true;global.bh_roll=true;global.bh_roll_at=global.bh_frame;}}
        if(global.bh_frame==121 || global.bh_frame==421) {
            var a=global.bh_hy_n>=0 ? H.necks[global.bh_hy_n].act : undefined,rolled=global.bh_frame==421;
            if(!rolled)bh_check(is_struct(a) && a.landed && H.perfect_n==global.bh_hy_p0,"hydra: the heavy bite lands on a hero who stays in its line");
            else bh_check(is_struct(a) && !a.landed && H.perfect_n>global.bh_hy_p0,"hydra: a real roll just before the bite is a perfect dodge (the head lies stunned)");
        }
        if(global.bh_frame==480){global.boss_test.invulnerable=true;_pl.max_hp=global.bh_hy_maxhp;_pl.hp=_pl.max_hp;global.bh_stage=14;global.bh_frame=0;}
        return;
    }
    if(global.bh_stage==14) { // the written fight
        var Y=undefined;
        if(global.bh_frame==1) {
            global.dult_off=false;global.boss_test.ability=-1;hydra_reset(_b);bh_hydra_set_heads(_b,3);_b.ult=undefined;_b.hp=_b.max_hp*.95;_b.boss_phase=1;boss_encounter_state(_b,"recovery",.2);
            global.dult_phase_banner=undefined;global.dult_banner=undefined;
            var M=hydra_mid(H);bh_hydra_place(_pl,M[0],M[1]);
            global.bh_rec=bh_new_rec("fight","hydra written fight");global.bh_rec.flood=0;global.bh_rec.bites=0;
            global.bh_hy={titles:[],says:[],overlap:0,last:undefined,air_seen:false,shield_air:false,dive_max:0,p2:-1,p3:-1,shrink_at:-1,enrage_set:-1,heads2:"",heads3:"",unsafe_pre:0,hits_pre:0,hp_air:-1,hp_air_ok:true};
        }
        Y=global.bh_hy;var U=dult_state(_b),f=global.bh_frame;
        // life: phase 1, then 2 at 26 s, then 3 at 60 s; held inside the phase against the hero's own hits
        if(f==60*26){_b.hp=_b.max_hp*.69;Y.p2=f;}
        if(f==60*60){_b.hp=_b.max_hp*.34;Y.p3=f;}
        _b.hp=max(_b.hp,_b.max_hp*(Y.p3>=0 ? .05 : (Y.p2>=0 ? .40 : .75)));
        global.bh_case_frame=f;bh_oracle_tick(_pl,global.bh_rec,_dt,true);bh_hydra_contacts(_pl,_b,global.bh_rec);
        if(variable_global_exists("dult_phase_banner") && is_struct(global.dult_phase_banner) && !array_contains(Y.titles,global.dult_phase_banner.text)) {
            var tt=global.dult_phase_banner.text,hs="";array_push(Y.titles,tt);for(var i=0;i<5;i++)hs+=H.necks[i].alive ? "1" : "0";
            if(tt=="Phase 2 - Brodelnde Tiefe")Y.heads2=hs;if(tt=="Phase 3 - Hydra der Tiefe")Y.heads3=hs; // the heads when the phase begins
        }
        if(variable_global_exists("dult_banner") && is_struct(global.dult_banner) && !array_contains(Y.says,global.dult_banner.text))array_push(Y.says,global.dult_banner.text);
        // combinations: an attack begins while the one before still runs
        if(is_struct(H.atk) && H.atk!=Y.last){if(is_struct(Y.last) && Y.last.te>H.clock+.1)Y.overlap++;Y.last=H.atk;}
        if(U.air){Y.air_seen=true;Y.dive_max=max(Y.dive_max,H.dive);if(dult_untargetable(_b))Y.shield_air=true;if(Y.hp_air<0)Y.hp_air=_b.hp;}
        if(Y.shrink_at<0 && is_struct(A.shrink)){Y.shrink_at=f;Y.unsafe_pre=global.bh_rec.unsafe_frames;}
        if(Y.shrink_at>=0 && f==Y.shrink_at+60*20){U.p4_t=DULT_ENRAGE-1;Y.enrage_set=f;Y.unsafe_pre=global.bh_rec.unsafe_frames;Y.hits_pre=global.bh_rec.contacts+global.bh_rec.flood+global.bh_rec.bites;}
        if((Y.enrage_set>=0 && f==Y.enrage_set+60*12) || f>=60*170) {
            var R=global.bh_rec;
            bh_check(array_contains(Y.titles,"Phase 1 - Drei Haeupter") && array_contains(Y.titles,"Phase 2 - Brodelnde Tiefe") && array_contains(Y.titles,"Sturmflut") && array_contains(Y.titles,"Phase 3 - Hydra der Tiefe"),"hydra fight: phases and storm flood announced in order ("+string(Y.titles)+")");
            bh_check(Y.heads2=="10111","hydra fight: at 70 % a head falls and two grow (alive "+Y.heads2+")");
            bh_check(Y.air_seen && Y.shield_air && Y.dive_max>=.99,"hydra fight: in the storm flood it dives and is out of reach");
            bh_check(Y.heads3=="11111","hydra fight: it comes up with five heads (alive "+Y.heads3+")");
            bh_check(Y.shrink_at>=0,"hydra fight: the arena shrinks in the last phase");
            bh_check(Y.overlap>=3,"hydra fight: combinations, the next attack begins while one still runs ("+string(Y.overlap)+")");
            bh_check(Y.enrage_set>=0 && A.drown && A.base<=1 && array_contains(Y.titles,"Ertrinkender Saal"),"hydra fight: the enrage drowns the arena (radius "+string(round(A.base))+")");
            bh_check(Y.unsafe_pre<=12,"hydra fight: a safe position stays reachable until the enrage (unsafe frames "+string(Y.unsafe_pre)+")");
            global.bh_metrics[$ "hydra_fight_hits_before_enrage"]=Y.hits_pre;global.bh_metrics[$ "hydra_fight_overlaps"]=Y.overlap;global.bh_metrics[$ "hydra_fight_says"]=Y.says;
            array_push(global.bh_rows,{label:R.label,hazards:R.hazards,contacts:R.contacts,kinds:R.contact_kinds,unsafe_frames:R.unsafe_frames,frames:R.frames,moved:R.moved,flood:R.flood,bites:R.bites});
            global.dult_off=false;bh_next_run();
        }
    }
}
