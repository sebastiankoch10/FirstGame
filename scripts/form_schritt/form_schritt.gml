/// K62, package Schritt (docs/Design/Formen & Elemente.md 4 and 7): the passive form Schritt (504) and its abilities
/// of their own, all built on the hero's roll. Without an element the Riposte (504 itself); fire Glutrolle (730), ice
/// Frostbild (731), lightning Kurzschluss (732), wind Luftsprung (733), earth Felskugel (734), light Dreigestirn
/// (735). Darkness stays the Geisterschritt (307). Frame of the form (fm_pv_values(504)): the damage D of one roll.
/// First values, untested. Bosses are never pushed, lured or frozen. The state lives in fm_state().sr.
function fm_schritt_cfg() {
    static c={
        rip_s:4,rip_k:2,rip_k_lv:.15,rip_window:.12,                                     // Riposte
        glut_r:20,glut_part:.6,glut_burn_s:3,glut_burn_part:.15,glut_gap:14,glut_trail_s:1.5,glut_trail_r:14,glut_tick:.5,glut_trail_part:.12, // Glutrolle
        frost_s:3,frost_lure:200,frost_touch:22,frost_break:.8,frost_r:70,frost_part:1,frost_freeze_s:1.5,frost_lock:5, // Frostbild
        kurz_w:26,kurz_part:1.2,kurz_shock:.6,                                            // Kurzschluss
        luft_s:.34,luft_h:46,luft_r:80,luft_part:.8,luft_push:200,                        // Luftsprung
        fels_r:24,fels_part:1,fels_push:150,fels_stun:1,                                 // Felskugel
        stern_s:10,stern_far:420,stern_wait:.5,stern_part:2.5,stern_rim:12                // Dreigestirn
    };
    return c;
}
function fm_sr_state() {
    var S=fm_state();
    if(!variable_struct_exists(S,"sr"))S.sr={mode:-9,on:false,x:0,y:0,lx:0,ly:0,t:0,len:.16,dir:0,hit:[],trail:[],img:undefined,stars:[],tri:undefined,
        rip:0,rip_hit:-1,rip_k:1,rip_sid:504,flash:0,land:0,px:0,py:0,zap:undefined,spin:0};
    return S.sr;
}
/// The roll begins (fm_on_roll, spell_event_roll; the roll's time is set already).
function fm_schritt_roll(_pl) {
    var A=fm_pv_on(504);if(is_undefined(A))return;
    var U=fm_sr_state(),C=fm_schritt_cfg(),v=fm_pv_values(504,A[2]);
    U.mode=A[0];U.on=true;U.x=_pl.x;U.y=_pl.y;U.lx=_pl.x;U.ly=_pl.y;U.t=0;U.hit=[];U.dir=_pl.dodge_direction;U.len=max(.01,_pl.dodge_timer);
    switch(A[0]) {
        case 1:fm_sr_image(_pl,U,C,v,A);break;  // Frostbild: an image of ice stays where the roll begins
        case 2:fm_sr_blink(_pl,U);break;        // Kurzschluss: at once at the end of the roll
        case 3:_pl.dodge_timer=max(_pl.dodge_timer,C.luft_s);U.len=_pl.dodge_timer;fg_sfx("f_schritt+e_wind_cast");break; // Luftsprung: a long, high leap
        case 5:fm_sr_star(_pl,U,C,v,A);break;   // Dreigestirn: a star where the roll begins
    }
}
/// Kurzschluss: the hero is at the end of his roll at once (never into a wall); he stays protected for the roll's time.
function fm_sr_blink(_pl,_U) {
    var spd=510*(1+talent_stat("dodge_pct")),ahead=ceil(spd/room_speed)+1,dist=max(0,spd*_pl.dodge_timer-ahead),dx=lengthdir_x(1,_pl.dodge_direction),dy=lengthdir_y(1,_pl.dodge_direction),way=0;
    // the same test as the roll's own (scenery_resolve: the point 6 px up, 10 px wide), and room for the one roll step that follows the jump
    while(way+6<=dist && !scenery_point_blocked(_pl.x+dx*(way+6),_pl.y+dy*(way+6)-6,10) && !scenery_point_blocked(_pl.x+dx*(way+6+ahead),_pl.y+dy*(way+6+ahead)-6,10))way+=6;
    _pl.x+=dx*way;_pl.y+=dy*way;
    _pl.slide_iframe_time=max(variable_instance_exists(_pl,"slide_iframe_time") ? _pl.slide_iframe_time : 0,_pl.dodge_timer);_pl.dodge_timer=.0001;
    fg_sfx("e_bolt_cast");
}
/// Frostbild: only one image stands; an older one breaks at once.
function fm_sr_image(_pl,_U,_C,_v,_A) {
    if(is_struct(_U.img))fm_sr_shatter(_U,_C);
    _U.img={x:_pl.x,y:_pl.y,left:_C.frost_s,worn:0,dmg:_v.damage,sid:_A[1],lv:_A[2],seed:floor(global.round_seconds*100) mod 997,
        spr:(variable_instance_exists(_pl,"fx_draw") && is_struct(_pl.fx_draw)) ? _pl.fx_draw : undefined};
    fg_sfx("e_ice_cast");
}
/// The image lures normal enemies (fm_lure_goal); who strikes at it wears it down. It breaks when it is worn or its
/// time is over: everyone round it is struck, normal enemies freeze.
function fm_sr_image_step(_U,_dt,_C) {
    var I=_U.img;if(!is_struct(I))return;
    I.left-=_dt;array_push(fm_state().lures,{x:I.x,y:I.y,r:_C.frost_lure});
    var T=spell_targets(I.x,I.y-10,_C.frost_touch),n=0;for(var i=0;i<array_length(T);i++)if(!boss_is_actor(T[i]))n++;
    if(n>0)I.worn+=_dt;
    if(I.left<=0 || I.worn>=_C.frost_break)fm_sr_shatter(_U,_C);
}
function fm_sr_shatter(_U,_C) {
    var I=_U.img,now=global.round_seconds,T=spell_targets(I.x,I.y-10,_C.frost_r);_U.img=undefined;
    for(var i=0;i<array_length(T);i++){var e=T[i];
        if(!spell_v2_hit(e,max(1,I.dmg*_C.frost_part),I.sid,I.lv) || !instance_exists(e) || e.hp<=0 || boss_is_actor(e))continue;
        if(!(variable_instance_exists(e,"elem_freeze_lock") && e.elem_freeze_lock>now)){e.elem_frozen_until=now+_C.frost_freeze_s;e.elem_freeze_lock=now+_C.frost_lock;e.hit_stun=max(e.hit_stun,_C.frost_freeze_s);}}
    fm_fx_add({kind:"burst",x:I.x,y:I.y-10,r:_C.frost_r,dur:.4,el:1});fg_sfx("e_ice_hit");run_stats_cast(I.sid);
}
/// Dreigestirn: every roll leaves a star. Stars far from the new one fade; the third closes the triangle.
function fm_sr_star(_pl,_U,_C,_v,_A) {
    if(is_struct(_U.tri))return; // a triangle is closing: no new star yet
    for(var i=array_length(_U.stars)-1;i>=0;i--)if(point_distance(_U.stars[i].x,_U.stars[i].y,_pl.x,_pl.y)>_C.stern_far)array_delete(_U.stars,i,1);
    array_push(_U.stars,{x:_pl.x,y:_pl.y,left:_C.stern_s});fg_sfx("e_light_cast");
    if(array_length(_U.stars)<3)return;
    var s=_U.stars;_U.tri={ax:s[0].x,ay:s[0].y,bx:s[1].x,by:s[1].y,cx:s[2].x,cy:s[2].y,t:0,done:false,dmg:_v.damage,sid:_A[1],lv:_A[2]};_U.stars=[];
}
/// The stars wait for their time; a closed triangle strikes everything in it from above after a moment.
function fm_sr_stars_step(_U,_dt,_C) {
    for(var i=array_length(_U.stars)-1;i>=0;i--){_U.stars[i].left-=_dt;if(_U.stars[i].left<=0)array_delete(_U.stars,i,1);}
    var Q=_U.tri;if(!is_struct(Q))return;
    Q.t+=_dt;
    if(!Q.done && Q.t>=_C.stern_wait){Q.done=true;
        var mx=(Q.ax+Q.bx+Q.cx)/3,my=(Q.ay+Q.by+Q.cy)/3,rr=max(point_distance(mx,my,Q.ax,Q.ay),point_distance(mx,my,Q.bx,Q.by),point_distance(mx,my,Q.cx,Q.cy))+_C.stern_rim+20;
        var T=spell_targets(mx,my-10,rr);
        for(var i=0;i<array_length(T);i++){var e=T[i],rim=_C.stern_rim+e.contact_radius;
            if(point_in_triangle(e.x,e.y,Q.ax,Q.ay,Q.bx,Q.by,Q.cx,Q.cy) || boss_point_segment_distance(e.x,e.y,Q.ax,Q.ay,Q.bx,Q.by)<=rim
                || boss_point_segment_distance(e.x,e.y,Q.bx,Q.by,Q.cx,Q.cy)<=rim || boss_point_segment_distance(e.x,e.y,Q.cx,Q.cy,Q.ax,Q.ay)<=rim)
                spell_v2_hit(e,max(1,Q.dmg*_C.stern_part),Q.sid,Q.lv);}
        fg_sfx("e_light_hit");light_own(mx,my,rr,fm_col(5,1),.8,.25);run_stats_cast(Q.sid);}
    if(Q.t>=_C.stern_wait+.5)_U.tri=undefined;
}
/// Glutrolle: the flames the roll left burn on for a moment and strike who stands in them.
function fm_sr_trail_step(_U,_dt,_C) {
    for(var i=array_length(_U.trail)-1;i>=0;i--){var p=_U.trail[i];p.left-=_dt;p.tick-=_dt;
        if(p.left<=0){array_delete(_U.trail,i,1);continue;}
        if(p.tick>0)continue;
        p.tick=_C.glut_tick;var T=spell_targets(p.x,p.y-10,_C.glut_trail_r);
        for(var k=0;k<array_length(T);k++)fm_sr_burn(T[k],p.dmg*_C.glut_trail_part,p.dmg,p.sid,p.lv,_C);}
}
function fm_sr_burn(_e,_dmg,_D,_sid,_lv,_C) {
    if(spell_v2_hit(_e,max(1,_dmg),_sid,_lv) && instance_exists(_e) && _e.hp>0){_e.burn_time=max(_e.burn_time,round(_C.glut_burn_s*room_speed));_e.burn_dps=max(_e.burn_dps,_D*_C.glut_burn_part);_e.burn_spell_id=_sid;_e.burn_quiet=true;}
}
/// Every step (fm_pv_step): what lies on the ground lives its time; while the hero rolls, the roll of his ability;
/// when the roll is over, its end.
function fm_schritt_step(_pl,_dt) {
    var U=fm_sr_state(),A=fm_pv_on(504),C=fm_schritt_cfg(),now=global.round_seconds;
    fm_sr_trail_step(U,_dt,C);fm_sr_image_step(U,_dt,C);fm_sr_stars_step(U,_dt,C);
    U.flash=max(0,U.flash-_dt);U.land=max(0,U.land-_dt);if(is_struct(U.zap)){U.zap.age+=_dt;if(U.zap.age>=.25)U.zap=undefined;}
    if(U.rip>0 && (now>U.rip || (U.rip_hit>=0 && now>U.rip_hit+C.rip_window)))U.rip=0; // the Riposte is spent or forgotten
    if(is_undefined(A)){if(U.on && U.mode==3)_pl.jump_height=0;U.mode=-9;U.on=false;U.rip=0;return;}
    U.mode=A[0];if(!U.on)return;
    var v=fm_pv_values(504,A[2]),D=v.damage,rolling=_pl.dodge_timer>0;U.t+=_dt;U.spin+=_dt*14;
    switch(A[0]) {
        case 0:{ // Glutrolle: who the ball of fire rolls through catches fire; flames stay behind it
            var T=spell_targets(_pl.x,_pl.y-10,C.glut_r);
            for(var i=0;i<array_length(T);i++){var e=T[i];if(array_contains(U.hit,e.id))continue;array_push(U.hit,e.id);fm_sr_burn(e,D*C.glut_part,D,A[1],A[2],C);}
            while(point_distance(U.lx,U.ly,_pl.x,_pl.y)>=C.glut_gap){var a=point_direction(U.lx,U.ly,_pl.x,_pl.y);U.lx+=lengthdir_x(C.glut_gap,a);U.ly+=lengthdir_y(C.glut_gap,a);
                if(array_length(U.trail)<40)array_push(U.trail,{x:U.lx,y:U.ly,left:C.glut_trail_s,tick:C.glut_tick*.5,dmg:D,sid:A[1],lv:A[2],seed:array_length(U.trail)*7+floor(now*10)});}
            break;}
        case 3:{var p=clamp(1-_pl.dodge_timer/U.len,0,1);_pl.jump_height=rolling ? 4*C.luft_h*p*(1-p) : 0;break;} // Luftsprung: high over the enemies
        case 4:{ // Felskugel: who the boulder meets is struck, thrown aside and staggers
            var T=spell_targets(_pl.x,_pl.y-10,C.fels_r);
            for(var i=0;i<array_length(T);i++){var e=T[i];if(array_contains(U.hit,e.id))continue;array_push(U.hit,e.id);
                if(!spell_v2_hit(e,max(1,D*C.fels_part),A[1],A[2]) || !instance_exists(e) || e.hp<=0 || boss_is_actor(e))continue;
                var side=angle_difference(point_direction(U.x,U.y,e.x,e.y),U.dir)>=0 ? 90 : -90;
                e.hit_stun=max(e.hit_stun,C.fels_stun);e.knock_vx=lengthdir_x(C.fels_push,U.dir+side*.6);e.knock_vy=lengthdir_y(C.fels_push,U.dir+side*.6);}
            break;}
    }
    if(rolling)return;
    U.on=false; // the roll is over
    switch(A[0]) {
        case 0:case 4:if(array_length(U.hit)>0)run_stats_cast(A[1]);break;
        case 2:{ // Kurzschluss: the way of the jump discharges into everyone who stands at it
            var T=fm_st_seg(U.x,U.y,_pl.x,_pl.y,C.kurz_w);U.zap={x0:U.x,y0:U.y,x1:_pl.x,y1:_pl.y,age:0};
            for(var i=0;i<array_length(T);i++){var e=T[i];if(spell_v2_hit(e,max(1,D*C.kurz_part),A[1],A[2]) && instance_exists(e) && e.hp>0)e.shock_time=max(e.shock_time,round(C.kurz_shock*room_speed));}
            fm_fx_add({kind:"schritt",x:U.x,y:U.y,bx:_pl.x,by:_pl.y,dur:.5,el:2,spr:(variable_instance_exists(_pl,"fx_draw") && is_struct(_pl.fx_draw)) ? _pl.fx_draw : undefined});
            light_own(_pl.x,_pl.y,80,fm_col(2,1),.8,.15);if(array_length(T)>0)run_stats_cast(A[1]);
            break;}
        case 3:{ // Luftsprung: where the hero lands, a gust sweeps everyone away
            _pl.jump_height=0;U.land=.4;U.px=_pl.x;U.py=_pl.y;var T=spell_targets(_pl.x,_pl.y-10,C.luft_r);
            for(var i=0;i<array_length(T);i++){var e=T[i];
                if(!spell_v2_hit(e,max(1,D*C.luft_part),A[1],A[2]) || !instance_exists(e) || e.hp<=0 || boss_is_actor(e))continue;
                var a=point_direction(_pl.x,_pl.y,e.x,e.y);e.knock_vx=lengthdir_x(C.luft_push,a);e.knock_vy=lengthdir_y(C.luft_push,a);}
            fg_sfx("e_wind_big");if(array_length(T)>0)run_stats_cast(A[1]);
            break;}
    }
}
/// The hero rolled through a blow in the last moment (spell_event_perfect_dodge). Riposte: his next weapon blow within
/// some seconds is far stronger.
function fm_schritt_perfect(_pl) {
    var A=fm_pv_on(504);if(is_undefined(A) || A[0]!=-1)return;
    var U=fm_sr_state(),C=fm_schritt_cfg(),now=global.round_seconds;
    if(U.rip<now+C.rip_s-.5){U.flash=.35;fg_sfx("spell_upgrade");}
    U.rip=now+C.rip_s;U.rip_hit=-1;U.rip_k=C.rip_k+C.rip_k_lv*A[2];U.rip_sid=A[1];
}
/// Factor on the hero's damage (apply_attack_damage). Riposte: the weapon blow (_sid 0, dealt by the hero) that comes
/// first after the narrow roll; everyone this one blow strikes takes it.
function fm_schritt_factor(_sid,_source) {
    if(_sid!=0 || !instance_exists(_source) || _source.object_index!=ObjectPlayer)return 1;
    var U=fm_sr_state();if(U.rip<=0)return 1;
    var now=global.round_seconds,C=fm_schritt_cfg();
    if(now>U.rip || (U.rip_hit>=0 && now>U.rip_hit+C.rip_window)){U.rip=0;return 1;}
    if(U.rip_hit<0){U.rip_hit=now;U.flash=.3;run_stats_cast(U.rip_sid);fg_sfx("heavy_ring");}
    return U.rip_k;
}
/// Lines of the card (fm_pv_key_text).
function fm_schritt_text(_sid,_lv) {
    var C=fm_schritt_cfg(),v=fm_pv_values(504,_lv),D=v.damage,el=fm_own(_sid) ? GetSpellData(_sid).form_el : -1;
    switch(el) {
        case 0:return "Rolle: "+string(max(1,round(D*C.glut_part)))+" Schaden und Brand an allen, durch die du rollst\nFlammenspur: "+string_format(C.glut_trail_s,0,1)+" Sekunden";
        case 1:return "Das Abbild lockt Gegner "+string(C.frost_s)+" Sekunden\nZerbricht es: "+string(max(1,round(D*C.frost_part)))+" Schaden, Eis "+string_format(C.frost_freeze_s,0,1)+" Sekunden (Radius "+string(C.frost_r)+")";
        case 2:return "Du bist sofort am Ziel der Rolle\nEntladung: "+string(max(1,round(D*C.kurz_part)))+" Schaden an allen an der Strecke";
        case 3:return "Die Rolle wird ein hoher, weiter Sprung\nLandung: "+string(max(1,round(D*C.luft_part)))+" Schaden und Rueckstoss (Radius "+string(C.luft_r)+")";
        case 4:return "Rolle: "+string(max(1,round(D*C.fels_part)))+" Schaden an allen, die du triffst\nSie werden weggeworfen und taumeln "+string(C.fels_stun)+" Sekunde";
        case 5:return "Jede Rolle hinterlaesst einen Stern ("+string(C.stern_s)+" Sekunden)\nDrei Sterne: "+string(max(1,round(D*C.stern_part)))+" Schaden an allen im Dreieck";
    }
    return "Nach knappem Ausweichen: der naechste Waffenhieb x"+string_format(C.rip_k+C.rip_k_lv*_lv,0,2)+"\nBereit fuer "+string(C.rip_s)+" Sekunden";
}

// ---------------- pictures ----------------
/// What the roll shows (fm_pv_draw). _back: the pass behind the figure (nothing here); _L: 0 the ground parts, 1 the
/// upright parts, 2 both.
function fm_schritt_draw(_pl,_t,_w3,_back,_L) {
    var U=fm_sr_state();if(_back)return;
    s3d_passive(504,U.mode,U,_pl,_t,_w3,_back,_L);
    var C=fm_schritt_cfg(),g=_L!=1,up=_L!=0,k=fm_hero_k(),hx=_pl.x,hy=_pl.y,rolling=U.on && _pl.dodge_timer>0;
    // Glutrolle: the flames of the trail
    if(array_length(U.trail)>0){var R=fm_ramp(0);
        for(var i=0;i<array_length(U.trail);i++){var p=U.trail[i],a=clamp(p.left/.4,0,1);
            if(g){if(_w3)w3_ground();fm_pb();fm_disc(p.x,p.y,5,R[3],.35*a);fm_pe();}
            if(up){if(_w3)w3_up(p.x,p.y);fm_pb();fm_fl_flame(p.x,p.y,(9+fm_h(i,p.seed)*6)*a,R,_t,p.seed,a);fm_pe();}}}
    // Frostbild: the image of the hero in ice, shards at its feet
    if(is_struct(U.img)){var I=U.img,R=fm_ramp(1),a=clamp(I.left/.3,0,1)*(1-.4*clamp(I.worn/C.frost_break,0,1)),D=I.spr;
        if(g){if(_w3)w3_ground();fm_pb();fm_ring(I.x,I.y,9,R[1],.7*a);fm_ring(I.x,I.y,10,R[3],.5*a);fm_pe();}
        if(up){if(_w3)w3_up(I.x,I.y);
            if(is_struct(D) && sprite_exists(D.spr)){gpu_set_fog(true,R[1],0,0);draw_sprite_ext(D.spr,D.frame,I.x,I.y,D.xs,D.ys,0,c_white,.85*a);gpu_set_fog(false,c_white,0,0);}
            var P=[];for(var i=0;i<14;i++)array_push(P,I.x+(fm_h(i,I.seed)-.5)*16,I.y-fm_h(i+14,I.seed)*38*k);
            fm_pb();for(var j=0;j<3;j++)fm_fl_shard(I.x+(j-1)*8,I.y+2,7+fm_h(j,I.seed)*5,R,I.seed+j,a);fm_swarm(P,I.x,I.y-18*k,1,_t,.8*a,I.seed);fm_pe();}}
    // Dreigestirn: the stars on the ground, the lines of the triangle, the light from above
    if(array_length(U.stars)>0 || is_struct(U.tri)){var R=fm_ramp(5),Q=U.tri;
        if(g){if(_w3)w3_ground();fm_pb();
            for(var i=0;i<array_length(U.stars);i++){var s=U.stars[i],a=clamp(s.left/.5,0,1),tw=.7+.3*sin(_t*5+i*2);
                fm_ring(s.x,s.y,7,R[2],.5*a);for(var o=-5;o<=5;o++){fm_q(s.x+o,s.y,abs(o)<3 ? R[0] : R[1],a*tw);fm_q(s.x,s.y+o*.6,abs(o)<3 ? R[0] : R[1],a*tw);}}
            if(is_struct(Q)){var la=Q.done ? clamp(1-(Q.t-C.stern_wait)/.5,0,1) : clamp(Q.t/.2,0,1);
                fm_bold(Q.ax,Q.ay,Q.bx,Q.by,R,1,la);fm_bold(Q.bx,Q.by,Q.cx,Q.cy,R,1,la);fm_bold(Q.cx,Q.cy,Q.ax,Q.ay,R,1,la);}
            fm_pe();}
        if(up && is_struct(Q) && Q.done){var fa=clamp(1-(Q.t-C.stern_wait)/.4,0,1),V=[Q.ax,Q.ay,Q.bx,Q.by,Q.cx,Q.cy,(Q.ax+Q.bx+Q.cx)/3,(Q.ay+Q.by+Q.cy)/3];
            for(var i=0;i<4;i++){var vx=V[i*2],vy=V[i*2+1];if(_w3)w3_up(vx,vy);fm_pb();fm_bold(vx,vy-150,vx,vy,R,i==3 ? 3 : 1,fa);fm_gs_star(vx,vy-2,R,1-fa);fm_pe();fm_glow(vx,vy-10,i==3 ? 30 : 16,R[1],.4*fa);}}}
    // Luftsprung: the ring of the gust where he landed
    if(U.land>0 && g){var R=fm_ramp(3),u=1-U.land/.4;if(_w3)w3_ground();fm_pb();fm_ring(U.px,U.py,C.luft_r*(.3+.7*u),R[0],.9*(1-u));fm_ring(U.px,U.py,C.luft_r*(.3+.7*u)+1,R[2],.6*(1-u));fm_pe();}
    // Kurzschluss: the bolt along the way of the jump
    if(up && is_struct(U.zap)){var Z=U.zap,R=fm_ramp(2);fm_rg_bolt(Z.x0,Z.y0,16,Z.x1,Z.y1,16,R,floor(_t*30),1-Z.age/.25,_w3);}
    if(!up){if(_w3)w3_ground();return;}
    // round the hero while he rolls
    if(rolling && U.mode==0){var R=fm_ramp(0),P=[];for(var i=0;i<26;i++){var ang=fm_h(i,61)*360+_t*500,rr=6+fm_h(i+26,61)*12;array_push(P,hx+lengthdir_x(rr,ang),hy-16*k+lengthdir_y(rr,ang));}
        if(_w3)w3_up(hx,hy);fm_glow(hx,hy-16*k,26,R[2],.5);fm_pb();fm_swarm(P,hx,hy-16*k,0,_t,.95,61);for(var j=0;j<3;j++)fm_fl_flame(hx-lengthdir_x(6+j*5,U.dir),hy-4-lengthdir_y(6+j*5,U.dir),12-j*2,R,_t,61+j,.9);fm_pe();}
    if(rolling && U.mode==4){var R=fm_ramp(4);if(_w3)w3_up(hx,hy);fm_pb();fm_gs_boulder(hx,hy-17*k,17*k,R,U.spin,1);fm_pe();}
    if(rolling && U.mode==3){var R=fm_ramp(3),P=[];for(var i=0;i<16;i++)array_push(P,hx+(fm_h(i,67)-.5)*22,hy-fm_h(i+16,67)*max(4,_pl.jump_height));
        if(_w3)w3_up(hx,hy);fm_pb();fm_swarm(P,hx,hy-_pl.jump_height*.5,3,_t,.8,67);fm_pe();}
    // Riposte: steel glints round the hero while the blow is ready; a flash when it is armed and when it lands
    if(U.mode==-1 && (U.rip>0 || U.flash>0)){var R=fm_ramp(-1),P=[];for(var i=0;i<10;i++){var ang=i*36+_t*260;array_push(P,hx+lengthdir_x(15*k,ang),hy-22*k+lengthdir_y(8*k,ang));}
        if(_w3)w3_up(hx,hy);fm_pb();if(U.rip>0)fm_swarm(P,hx,hy-22*k,-1,_t,.9,71,0);if(U.flash>0)fm_gs_star(hx,hy-24*k,R,1-U.flash/.35);fm_pe();}
    if(_w3)w3_ground();
}
