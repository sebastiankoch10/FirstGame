/// K62, package Schild (docs/Design/Formen & Elemente.md 4 and 7): the passive form Schild (502) and its abilities of
/// their own. Without an element the Eisenhuelle (502 itself); fire Flammenschild (710), lightning Blitzableiter (712),
/// wind Gegenwind (713), darkness Schattenzwilling (716). Ice stays the Splitterschild (302), earth the Bollwerk (310),
/// light the Lebensschild (303). Frame of the form (fm_pv_values(502)): how much the shell absorbs, when it fills again,
/// and the damage D it deals in its radius when it breaks. First values, untested. Bosses are never pushed or lured.
/// The state lives in fm_state().shield (cur, max, calm, flash; el for the colour, twin, zaps).
function fm_schild_cfg() {
    static c={
        fire_part:.2,fire_burn_s:3,fire_burn_part:.15,fire_reach:420,               // Flammenschild
        rod_part:.6,rod_n:3,rod_jump:110,rod_reach:420,rod_near:150,rod_shock:.6,rod_break:.5, // Blitzableiter
        wind_arc:100,wind_back:.8,wind_gust:.5,wind_push:160,                        // Gegenwind
        twin_s:4,twin_lure:220,twin_part:.5                                          // Schattenzwilling
    };
    return c;
}
/// Every step (fm_pv_step): the shell fills again after some seconds without a hit; the shadow twin lures while it stands.
function fm_schild_step(_pl,_dt) {
    var S=fm_state(),sh=S.shield,A=fm_pv_on(502);sh.flash=max(0,sh.flash-_dt);
    for(var i=array_length(sh.zaps)-1;i>=0;i--){var z=sh.zaps[i];z.age+=_dt;if(z.age>=.22)array_delete(sh.zaps,i,1);}
    if(is_struct(sh.twin)){sh.twin.left-=_dt;if(sh.twin.left<=0)sh.twin=undefined;else array_push(S.lures,{x:sh.twin.x,y:sh.twin.y,r:fm_schild_cfg().twin_lure});}
    if(is_undefined(A)){sh.cur=0;sh.max=0;sh.el=-1;return;}
    var v=fm_pv_values(502,A[2]);sh.el=A[0];
    if(v.capacity>sh.max)sh.cur+=v.capacity-sh.max;
    sh.max=v.capacity;sh.calm+=_dt;if(sh.calm>=v.recharge)sh.cur=min(sh.max,sh.cur+sh.max*_dt);sh.cur=min(sh.cur,sh.max);
}
/// The shell takes a hit (fm_absorb, after the shields of the Fassungen). Returns what is left of it.
function fm_schild_absorb(_pl,_dmg) {
    var S=fm_state(),sh=S.shield;sh.calm=0;if(_dmg<=0 || sh.cur<=0)return _dmg;
    var A=fm_pv_on(502);if(is_undefined(A))return _dmg;
    var C=fm_schild_cfg(),v=fm_pv_values(502,A[2]),D=v.damage,by=fm_hitter();
    // Gegenwind: the wall of wind stands in front of the hero only; a blow from behind passes
    if(A[0]==3 && instance_exists(by) && abs(angle_difference(point_direction(_pl.x,_pl.y,by.x,by.y),_pl.facing_direction))>C.wind_arc)return _dmg;
    var take=min(sh.cur,_dmg);sh.cur-=take;_dmg-=take;sh.flash=.25;run_stats_get(A[1]).blocked+=take;
    if(A[0]==0 && instance_exists(by) && by.hp>0 && point_distance(by.x,by.y,_pl.x,_pl.y)<=C.fire_reach)fm_sc_burn(by,D*C.fire_part,D,A,C); // who strikes the shell catches fire
    if(A[0]==2)fm_sc_rod(_pl,by,D,A,C); // every hit it takes jumps back as a bolt
    if(sh.cur<=0)fm_sc_break(_pl,A,C,v);
    return _dmg;
}
function fm_sc_burn(_e,_dmg,_D,_A,_C) {
    if(spell_v2_hit(_e,max(1,_dmg),_A[1],_A[2]) && instance_exists(_e)){_e.burn_time=max(_e.burn_time,round(_C.fire_burn_s*room_speed));_e.burn_dps=max(_e.burn_dps,_D*_C.fire_burn_part);_e.burn_spell_id=_A[1];_e.burn_quiet=true;}
}
/// Blitzableiter: a bolt from the hero to the attacker (without one: to the nearest enemy) and on to the next ones.
function fm_sc_rod(_pl,_by,_D,_A,_C) {
    var e=_by,Z=fm_state().shield.zaps;
    if(!instance_exists(e) || e.hp<=0 || point_distance(e.x,e.y,_pl.x,_pl.y)>_C.rod_reach)e=fm_kt_next(_pl.x,_pl.y,_C.rod_near,[]);
    var taken=[],px=_pl.x,py=_pl.y,ph=30*fm_hero_k(),k=0;
    while(k<_C.rod_n && instance_exists(e)){array_push(taken,e.id);var ex=e.x,ey=e.y;
        array_push(Z,{x0:px,y0:py,h0:ph,x1:ex,y1:ey,h1:14,age:-k*.08,seed:k+array_length(Z)*5});
        if(spell_v2_hit(e,max(1,_D*_C.rod_part),_A[1],_A[2]) && instance_exists(e) && e.hp>0)e.shock_time=max(e.shock_time,round(_C.rod_shock*room_speed));
        px=ex;py=ey;ph=14;k++;e=fm_kt_next(px,py,_C.rod_jump,taken);}
    if(k>0)run_stats_cast(_A[1]);
}
/// The shell breaks: it strikes everyone in its radius, each ability in its own way.
function fm_sc_break(_pl,_A,_C,_v) {
    var D=_v.damage,r=_v.radius,x0=_pl.x,y0=_pl.y-10,part=1,sh=fm_state().shield;
    if(_A[0]==2)part=_C.rod_break;else if(_A[0]==3)part=_C.wind_gust;else if(_A[0]==6)part=_C.twin_part;
    var T=spell_targets(x0,y0,r);
    for(var i=0;i<array_length(T);i++){var e=T[i];
        if(_A[0]==0){fm_sc_burn(e,D,D,_A,_C);continue;}
        if(!spell_v2_hit(e,max(1,D*part),_A[1],_A[2]) || !instance_exists(e) || e.hp<=0)continue;
        if(_A[0]==2)e.shock_time=max(e.shock_time,round(_C.rod_shock*room_speed));
        if(_A[0]==3 && !boss_is_actor(e)){var a=point_direction(_pl.x,_pl.y,e.x,e.y);e.knock_vx=lengthdir_x(_C.wind_push,a);e.knock_vy=lengthdir_y(_C.wind_push,a);}}
    if(_A[0]==6) { // the shadow steps out of the hero and stays where the shell broke
        var Dr=(variable_instance_exists(_pl,"fx_draw") && is_struct(_pl.fx_draw)) ? _pl.fx_draw : undefined;
        sh.twin={x:_pl.x,y:_pl.y,left:_C.twin_s,spr:is_struct(Dr) ? {spr:Dr.spr,frame:Dr.frame,xs:Dr.xs,ys:Dr.ys} : undefined};}
    fm_fx_add({kind:"burst",x:x0,y:y0,r:r,dur:.4,el:_A[0]});fg_sfx("f_schild+"+fg_el_slot(_A[0],"big"));run_stats_cast(_A[1]);
}
/// A shot of a normal enemy reaches the hero (spell_bullet_intercept): the Gegenwind sends it back to its owner when
/// it comes from the front and the wall still stands. True: the shot is gone.
function fm_schild_bullet(_b,_pl) {
    var A=fm_pv_on(502);if(is_undefined(A) || A[0]!=3)return false;
    var sh=fm_state().shield;if(sh.cur<=0 || !instance_exists(_b.owner))return false;
    var C=fm_schild_cfg(),from=point_direction(0,0,-_b.vx,-_b.vy);
    if(abs(angle_difference(from,_pl.facing_direction))>C.wind_arc)return false;
    var o=_b.owner,D=fm_pv_values(502,A[2]).damage;
    fm_shot(A[1],_pl.x,_pl.y-10,point_direction(_pl.x,_pl.y-10,o.x,o.y-10),point_distance(_pl.x,_pl.y,o.x,o.y)+60,max(1,D*C.wind_back),false,A[2],1);
    sh.flash=.25;run_stats_cast(A[1]);
    return true;
}
/// Lines of the card (fm_pv_key_text).
function fm_schild_text(_sid,_lv) {
    var C=fm_schild_cfg(),v=fm_pv_values(502,_lv),D=v.damage,el=fm_own(_sid) ? GetSpellData(_sid).form_el : -1;
    var out="Schild: "+string(v.capacity)+" Schaden\nAufladung nach "+string(v.recharge)+" s ohne Treffer",rad=" (Radius "+string(v.radius)+")";
    switch(el) {
        case 0:out+="\nWer ihn trifft, brennt "+string(C.fire_burn_s)+" Sekunden\nZerbricht er: "+string(D)+" Schaden und Brand"+rad;break;
        case 2:out+="\nJeder abgefangene Treffer: Blitz mit "+string(max(1,round(D*C.rod_part)))+" auf den Angreifer und zwei weitere\nZerbricht er: "+string(max(1,round(D*C.rod_break)))+" Schaden"+rad;break;
        case 3:out+="\nSteht nur vor dir. Geschosse von vorn fliegen zurueck: "+string(max(1,round(D*C.wind_back)))+"\nZerbricht er: "+string(max(1,round(D*C.wind_gust)))+" Schaden und Rueckstoss"+rad;break;
        case 6:out+="\nZerbricht er: "+string(max(1,round(D*C.twin_part)))+" Schaden"+rad+", und dein Schatten lockt die Gegner "+string(C.twin_s)+" Sekunden";break;
        default:out+="\nZerbricht er: "+string(D)+" Schaden"+rad;
    }
    return out;
}

// ---------------- pictures ----------------
/// The shell round the hero (fm_pv_draw). _back: the far half behind the figure, drawn before it; _L: 0 the ground
/// parts, 1 the upright parts, 2 both. An upright shell with a bright front; the Gegenwind is three swaying bands of
/// wind in front of the hero instead; the Flammenschild carries small flames at its foot; the bolts of the
/// Blitzableiter; the shadow twin as a dark figure with drifting pixels.
function fm_schild_draw(_pl,_t,_w3,_back,_L) {
    var S=fm_state(),sh=S.shield,k=fm_hero_k(),hx=_pl.x,hy=_pl.y,up=_L!=0,el=sh.el,R=fm_ramp(el);
    s3d_passive(502,sh.el,sh,_pl,_t,_w3,_back,_L);
    if(_L!=1 && !_back && is_struct(sh.twin)){
        if(_w3)w3_ground();fm_pb();
        fm_wash(sh.twin.x,sh.twin.y,19*k,c_black,.54*clamp(sh.twin.left/.5,0,1),.59);fm_pe();
    }
    if(!up)return;
    if(is_struct(sh.twin) && ((sh.twin.y<hy)==_back)){var tw=sh.twin,al=.75*clamp(tw.left/.5,0,1),P=[];
        if(_w3)w3_up(tw.x,tw.y);
        if(is_struct(tw.spr) && sprite_exists(tw.spr.spr)){gpu_set_fog(true,R[3],0,0);draw_sprite_ext(tw.spr.spr,tw.spr.frame,tw.x,tw.y,tw.spr.xs,tw.spr.ys,0,c_white,al);gpu_set_fog(false,c_white,0,0);}
        for(var i=0;i<26;i++)array_push(P,tw.x+(fm_h(i,61)-.5)*22*k,tw.y-fm_h(i+26,61)*52*k);
        fm_pb();fm_swarm(P,tw.x,tw.y-26*k,el,_t,al,61);fm_pe();}
    if(!_back)for(var i=0;i<array_length(sh.zaps);i++){var z=sh.zaps[i];if(z.age<0)continue;
        var a=1-z.age/.22;fm_rg_bolt(z.x0,z.y0,z.h0,z.x1,z.y1,z.h1,R,z.seed+floor(z.age*30),a,_w3);
        if(_w3)w3_up(z.x1,z.y1);fm_pb();fm_gs_star(z.x1,z.y1-z.h1,R,z.age/.22);fm_pe();}
    if(S3D_BODIES || sh.max<=0 || sh.cur<=0){if(_w3)w3_ground();return;}
    // the shell of pixels (back since K78: no bodies)
    var q=.45+.55*clamp(sh.cur/sh.max,0,1)+sh.flash;
    if(el==3) { // Gegenwind: bands of wind standing in front of the hero
        var fd=_pl.facing_direction;
        for(var j=-1;j<=1;j++){var px=hx+lengthdir_x(24*k,fd+j*42),py=hy+lengthdir_y(24*k,fd+j*42);if((py<hy)!=_back)continue;
            if(_w3)w3_up(px,py);fm_pb();
            for(var yy=0;yy<46*k;yy+=2){var sw=sin(_t*8+yy*.3+j)*2;fm_q(px+sw,py-yy,R[yy mod 3==0 ? 0 : 1],.8*q);fm_q(px+sw+1,py-yy,R[2],.5*q);fm_q(px+sw-2,py-yy-1,R[2],.35*q);}
            fm_pe();}
        if(_w3)w3_ground();return;}
    var rx=26*k,ry=42*k,cy=hy-34*k,n=ceil(2*pi*ry);
    if(_w3)w3_up(hx,hy);fm_pb();
    for(var i=0;i<n;i++){var ang=i/n*360,front=lengthdir_y(1,ang)<.2;if(front==_back)continue;var px=hx+lengthdir_x(rx,ang),py=cy-lengthdir_y(ry,ang);
        fm_q(px,py,front ? R[0] : R[2],(front ? .9 : .45)*q);fm_q(px+sign(px-hx),py,front ? R[1] : R[3],(front ? .7 : .35)*q);}
    if(!_back){var P=[];for(var i=0;i<60;i++){var ang=fm_h(i,55)*360,rr=1+(fm_h(i+60,55)-.5)*.08;array_push(P,hx+lengthdir_x(rx*rr,ang),cy-lengthdir_y(ry*rr,ang));}fm_swarm(P,hx,cy,el,_t,.85*q,55,0);
        if(el==0)for(var i=0;i<4;i++)fm_fl_flame(hx+(i-1.5)*13*k,hy+2,(7+fm_h(i,9)*5)*q,R,_t,i*3,q);}
    fm_pe();if(_w3)w3_ground();
}
