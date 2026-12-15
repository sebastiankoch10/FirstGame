/// K62, package Aura (docs/Design/Formen & Elemente.md 4 and 7): the passive form Aura (501) and its abilities of their
/// own. Without an element the Stahlkreis (501 itself); fire Funkenflug (700), lightning Elmsfeuer (702), wind Windspiel
/// (703), earth Grenzsteine (704), light Himmelsauge (705), darkness Totenkranz (706). Ice stays the Frosthauch (304,
/// scripts/passives_v3). Frame of the form (fm_pv_values(501)): its radius and its damage D, which the Stahlkreis deals
/// once a second to everyone in the circle; the others spend about as much in their own way. First values, untested.
/// Bosses are never carried, pushed or staggered. Pictures: technique "Kern mit Schwarm" after the chosen concept images
/// (board 11_aura.png); rims are solid.
function fm_aura_cfg() {
    static c={
        spark_every:.5,spark_fly:.4,spark_near:.45,spark_h:26,fire_r:20,fire_s:2.5,fire_tick:.5,fire_part:.5,fire_burn_s:2,fire_burn_part:.15,fire_max:8, // Funkenflug
        elm_n:3,elm_more:4,elm_part:1.2,elm_jump:110,elm_gap:.08,elm_shock:.6,                                              // Elmsfeuer
        wind_n:3,wind_orbit:.75,wind_spin:110,wind_r:16,wind_part:2,wind_carry:.7,wind_lock:2.5,wind_h:14,wind_stun:.25,   // Windspiel
        stone_n:4,stone_orbit:.8,stone_r:13,stone_part:1.5,stone_every:1,stone_stun:.4,                                     // Grenzsteine
        eye_tick:.25,eye_part:.75,eye_h:62,                                                                                  // Himmelsauge
        soul_base:.6,soul_part:.15,soul_max:8,soul_s:12                                                                      // Totenkranz
    };
    return c;
}
/// The aura the hero carries: [mode, id, rank] with mode -1 Stahlkreis or the element of an own ability; undefined when
/// he has none or carries a Fassung of before (the Frosthauch runs in scripts/passives_v3).
function fm_aura_on() {return fm_pv_on(501);}
function fm_au_state() {
    var S=fm_state();
    if(!variable_struct_exists(S,"au"))S.au={mode:-9,t:0,n:0,pulse:0,r:0,ang:0,sparks:[],fires:[],zaps:[],whirls:[],souls:[],eye:noone,ex:0,ey:0};
    return S.au;
}
/// The aura changed or is gone: what it carried is let go.
function fm_au_clear(_U) {
    for(var i=0;i<array_length(_U.whirls);i++){var w=_U.whirls[i];if(instance_exists(w.e))w.e.fm_lift=0;}
    _U.mode=-9;_U.t=0;_U.n=0;_U.pulse=0;_U.r=0;_U.sparks=[];_U.fires=[];_U.zaps=[];_U.whirls=[];_U.souls=[];_U.eye=noone;
}
/// Every step of the forms (fm_pv_step).
function fm_aura_step(_pl,_dt) {
    var A=fm_aura_on(),U=fm_au_state();
    if(is_undefined(A)){if(U.mode!=-9)fm_au_clear(U);return;}
    if(U.mode!=A[0]){fm_au_clear(U);U.mode=A[0];}
    var C=fm_aura_cfg(),v=fm_pv_values(501,A[2]),D=v.damage,R=v.radius;
    U.r=R;U.t+=_dt;U.pulse=max(0,U.pulse-_dt);
    switch(A[0]) {
        case 0:fm_au_sparks(_pl,U,C,A,D,R,_dt);break;
        case 2:fm_au_elm(_pl,U,C,A,D,R,v.every,_dt);break;
        case 3:fm_au_whirls(_pl,U,C,A,D,R,_dt);break;
        case 4:fm_au_stones(_pl,U,C,A,D,R);break;
        case 5:fm_au_eye(_pl,U,C,A,D,R);break;
        case 6:fm_au_wreath(_pl,U,C,A,D,R,v.every,_dt);break;
        default: // Stahlkreis: once a second everyone in the ring
            if(U.t>=v.every){U.t=0;U.pulse=.25;if(spell_v2_area(_pl.x,_pl.y-10,R,D,A[1],A[2])>0)run_stats_cast(A[1]);}
    }
}
/// Funkenflug: a spark jumps off the hero twice a second, every second one toward an enemy near the circle. Where it
/// lands the ground burns for a while: who stands there is struck again and again and catches fire.
function fm_au_sparks(_pl,_U,_C,_A,_D,_R,_dt) {
    var hx=_pl.x,hy=_pl.y;
    if(_U.t>=_C.spark_every){_U.t=0;
        var ang=fm_h(_U.n,7)*360,dist=_R*lerp(_C.spark_near,1,fm_h(_U.n,19)),T=spell_targets(hx,hy-10,_R*1.2),m=array_length(T);
        if(m>0 && (_U.n mod 2)==0){var e=T[(_U.n div 2) mod m];ang=point_direction(hx,hy,e.x,e.y);dist=min(_R*1.2,point_distance(hx,hy,e.x,e.y));}
        var x1=hx+lengthdir_x(dist,ang),y1=hy+lengthdir_y(dist,ang),tries=0;
        while(scenery_point_blocked(x1,y1-6,4) && tries<3){dist*=.5;x1=hx+lengthdir_x(dist,ang);y1=hy+lengthdir_y(dist,ang);tries++;}
        array_push(_U.sparks,{x0:hx,y0:hy,x1:x1,y1:y1,age:0,seed:_U.n});_U.n++;}
    for(var i=array_length(_U.sparks)-1;i>=0;i--){var s=_U.sparks[i];s.age+=_dt;
        if(s.age<_C.spark_fly)continue;
        array_delete(_U.sparks,i,1);if(array_length(_U.fires)>=_C.fire_max)array_delete(_U.fires,0,1);
        array_push(_U.fires,{x:s.x1,y:s.y1,age:0,next:0,seed:s.seed*7+3});run_stats_cast(_A[1]);}
    for(var i=array_length(_U.fires)-1;i>=0;i--){var f=_U.fires[i];
        if(f.age>=f.next){f.next+=_C.fire_tick;var T=spell_targets(f.x,f.y-10,_C.fire_r);
            for(var k=0;k<array_length(T);k++){var e=T[k];
                if(spell_v2_hit(e,max(1,_D*_C.fire_part),_A[1],_A[2]) && instance_exists(e)){e.burn_time=max(e.burn_time,round(_C.fire_burn_s*room_speed));e.burn_dps=max(e.burn_dps,_D*_C.fire_burn_part);e.burn_spell_id=_A[1];e.burn_quiet=true;}}}
        f.age+=_dt;if(f.age>=_C.fire_s){array_delete(_U.fires,i,1);continue;}
        light_own(f.x,f.y,_C.fire_r*2,fm_col(0,1),.45,.12);}
}
/// Elmsfeuer: once a second a spark jumps from the hero to an enemy in the circle and on from enemy to enemy; with
/// nobody in the circle it waits. Every one struck twitches (shock).
function fm_au_elm(_pl,_U,_C,_A,_D,_R,_every,_dt) {
    var hx=_pl.x,hy=_pl.y;
    for(var i=array_length(_U.zaps)-1;i>=0;i--){var z=_U.zaps[i];z.age+=_dt;if(z.age>=.22)array_delete(_U.zaps,i,1);}
    if(_U.t<_every)return;
    var T=spell_targets(hx,hy-10,_R),m=array_length(T);if(m<=0)return;
    _U.t=0;_U.pulse=.25;
    var n=_C.elm_n+floor(_A[2]/_C.elm_more),e=T[_U.n mod m],taken=[],px=hx,py=hy,ph=30*fm_hero_k(),k=0;
    while(k<n && instance_exists(e)){array_push(taken,e.id);var ex=e.x,ey=e.y;
        array_push(_U.zaps,{x0:px,y0:py,h0:ph,x1:ex,y1:ey,h1:14,age:-k*_C.elm_gap,seed:_U.n*13+k});
        if(spell_v2_hit(e,max(1,_D*_C.elm_part),_A[1],_A[2]) && instance_exists(e) && e.hp>0)e.shock_time=max(e.shock_time,round(_C.elm_shock*room_speed));
        px=ex;py=ey;ph=14;k++;e=fm_kt_next(px,py,_C.elm_jump,taken);}
    _U.n++;run_stats_cast(_A[1]);
}
/// Windspiel: three small whirls circle the hero. An enemy that gets into one is struck; a normal one rides it along
/// the circle for a moment and is dropped elsewhere, dazed. One whirl carries one enemy; nobody twice in a row.
function fm_au_whirls(_pl,_U,_C,_A,_D,_R,_dt) {
    var hx=_pl.x,hy=_pl.y,now=global.round_seconds,orb=_R*_C.wind_orbit;
    _U.ang=(_U.ang+_C.wind_spin*_dt) mod 360;
    if(array_length(_U.whirls)!=_C.wind_n){_U.whirls=[];for(var i=0;i<_C.wind_n;i++)array_push(_U.whirls,{e:noone,left:0,x:hx,y:hy});}
    for(var i=0;i<_C.wind_n;i++){var w=_U.whirls[i],a=_U.ang+i*360/_C.wind_n;w.x=hx+lengthdir_x(orb,a);w.y=hy+lengthdir_y(orb,a);
        if(instance_exists(w.e) && w.e.hp>0 && w.left>0){var c=w.e;w.left-=_dt;
            if(!scenery_point_blocked(w.x,w.y-6,8)){c.x=w.x;c.y=w.y;}
            c.fm_lift=_C.wind_h;c.fm_lift_until=now+.2;c.hit_stun=max(c.hit_stun,.15);
            if(w.left<=0){c.fm_lift=0;c.hit_stun=max(c.hit_stun,_C.wind_stun);c.fm_au_next=now+_C.wind_lock;w.e=noone;}
            continue;}
        w.e=noone;
        var T=spell_targets(w.x,w.y-10,_C.wind_r);
        for(var k=0;k<array_length(T);k++){var e=T[k];
            if(variable_instance_exists(e,"fm_au_next") && e.fm_au_next>now)continue;
            e.fm_au_next=now+_C.wind_lock;
            if(!spell_v2_hit(e,max(1,_D*_C.wind_part),_A[1],_A[2]))continue;
            run_stats_cast(_A[1]);_U.pulse=.25;
            if(instance_exists(e) && e.hp>0 && !boss_is_actor(e) && e.object_index==ObjectMonster && w.e==noone){w.e=e;w.left=_C.wind_carry;}}}
}
/// Grenzsteine: four stones stand on a circle round the hero and walk with him. A normal enemy cannot stand in one: it
/// is pushed out. Who touches one is struck and staggers, each enemy once a second.
function fm_au_stones(_pl,_U,_C,_A,_D,_R) {
    var hx=_pl.x,hy=_pl.y,now=global.round_seconds,orb=_R*_C.stone_orbit,rr=_C.stone_r;
    for(var i=0;i<_C.stone_n;i++){var a=45+i*360/_C.stone_n,sx=hx+lengthdir_x(orb,a),sy=hy+lengthdir_y(orb,a),T=spell_targets(sx,sy-10,rr+4);
        for(var k=0;k<array_length(T);k++){var e=T[k],boss=boss_is_actor(e);
            if(!boss){var da=point_direction(sx,sy,e.x,e.y),nx=sx+lengthdir_x(rr+8,da),ny=sy+lengthdir_y(rr+8,da);
                if(point_distance(sx,sy,e.x,e.y)<rr+8 && !scenery_point_blocked(nx,ny-6,6)){e.x=nx;e.y=ny;}}
            if(variable_instance_exists(e,"fm_au_next") && e.fm_au_next>now)continue;
            e.fm_au_next=now+_C.stone_every;
            if(!spell_v2_hit(e,max(1,_D*_C.stone_part),_A[1],_A[2]))continue;
            run_stats_cast(_A[1]);_U.pulse=.25;
            if(instance_exists(e) && e.hp>0 && !boss)e.hit_stun=max(e.hit_stun,_C.stone_stun);}}
}
/// Himmelsauge: the eye over the hero looks at the strongest enemy in the circle; its gaze burns it four times a
/// second for as long as it stays in the circle.
function fm_au_eye(_pl,_U,_C,_A,_D,_R) {
    var L=fm_strong(_pl.x,_pl.y,_R),e=array_length(L)>0 ? L[0][1] : noone;
    if(!instance_exists(e)){_U.eye=noone;_U.t=min(_U.t,_C.eye_tick);return;}
    _U.eye=e;_U.ex=e.x;_U.ey=e.y;
    if(_U.t>=_C.eye_tick){_U.t=0;if(spell_v2_hit(e,max(1,_D*_C.eye_part),_A[1],_A[2])){_U.n++;if((_U.n mod 4)==1)run_stats_cast(_A[1]);}}
    light_own(_U.ex,_U.ey,40,fm_col(5,1),.5,.12);
}
/// Totenkranz: once a second everyone in the circle is struck, weakly at first; every soul that circles the hero
/// makes the strike stronger. A soul stays for some seconds (fm_aura_death brings new ones).
function fm_au_wreath(_pl,_U,_C,_A,_D,_R,_every,_dt) {
    var now=global.round_seconds;
    for(var i=array_length(_U.souls)-1;i>=0;i--){var s=_U.souls[i];s.age+=_dt;if(s.until<=now)array_delete(_U.souls,i,1);}
    if(_U.t<_every)return;
    _U.t=0;_U.pulse=.25;
    if(spell_v2_area(_pl.x,_pl.y-10,_R,max(1,_D*(_C.soul_base+_C.soul_part*array_length(_U.souls))),_A[1],_A[2])>0)run_stats_cast(_A[1]);
}
/// An enemy died (fm_on_death): inside the circle of the Totenkranz it leaves its soul with the hero.
function fm_aura_death(_e) {
    if(!instance_exists(ObjectPlayer) || !instance_exists(_e))return;
    var U=fm_au_state();if(U.mode!=6)return;
    var pl=ObjectPlayer,C=fm_aura_cfg();
    if(point_distance(_e.x,_e.y,pl.x,pl.y)>U.r+12)return;
    if(array_length(U.souls)>=C.soul_max)array_delete(U.souls,0,1);
    array_push(U.souls,{until:global.round_seconds+C.soul_s,x:_e.x,y:_e.y,age:0});
}
/// Lines of the card (fm_pv_key_text).
function fm_aura_text(_sid,_lv) {
    var C=fm_aura_cfg(),v=fm_pv_values(501,_lv),D=v.damage,el=fm_own(_sid) ? GetSpellData(_sid).form_el : -1,out="Radius: "+string(v.radius);
    switch(el) {
        case 0:out+="\nZwei Funken je Sekunde | Brandherd: "+string(max(1,round(D*C.fire_part)))+" je halbe Sekunde, "+string_format(C.fire_s,0,1)+" Sekunden";break;
        case 2:out+="\nJede Sekunde ein Funke: "+string(max(1,round(D*C.elm_part)))+" an "+string(C.elm_n+floor(clamp(_lv,1,9)/C.elm_more))+" Gegner nacheinander";break;
        case 3:out+="\nDrei Wirbel: "+string(max(1,round(D*C.wind_part)))+" und ein Stueck mitgetragen (je Gegner alle "+string_format(C.wind_lock,0,1)+" Sekunden)";break;
        case 4:out+="\nVier Steine: "+string(max(1,round(D*C.stone_part)))+" und Taumeln (je Gegner einmal je Sekunde)";break;
        case 5:out+="\nBlick auf den Staerksten im Kreis: "+string(max(1,round(D*C.eye_part)))+" viermal je Sekunde";break;
        case 6:out+="\nJede Sekunde "+string(max(1,round(D*C.soul_base)))+" an alle im Kreis | Je Seele mehr, mit "+string(C.soul_max)+" Seelen "+string(max(1,round(D*(C.soul_base+C.soul_part*C.soul_max))));break;
        default:out+="\nJede Sekunde "+string(D)+" Schaden an allen Gegnern darin";
    }
    return out;
}

// ---------------- pictures ----------------
/// A straight ray through the air from the height _h0 over (_x0,_y0) to the height _h1 over (_x1,_y1). Every piece
/// stands at its own place (3D), so it sets its own batches: call it outside fm_pb/fm_pe.
function fm_au_beam(_x0,_y0,_h0,_x1,_y1,_h1,_R,_a,_w3) {
    var n=5;
    for(var i=0;i<n;i++){var u0=i/n,u1=(i+1)/n,ax=lerp(_x0,_x1,u0),ay=lerp(_y0,_y1,u0),ah=lerp(_h0,_h1,u0),bx=lerp(_x0,_x1,u1),by=lerp(_y0,_y1,u1),bh=lerp(_h0,_h1,u1);
        if(_w3)w3_up((ax+bx)*.5,(ay+by)*.5);fm_pb();fm_bold(ax,ay-ah,bx,by-bh,_R,1,_a);fm_pe();}
}
/// The aura round the hero (fm_pv_draw). _back: the far half behind the figure, drawn before it; _L: 0 the ground
/// parts (3D: under the figures), 1 the upright parts, 2 both (2D).
function fm_aura_draw(_pl,_t,_w3,_back,_L) {
    var U=fm_au_state();if(U.mode==-9 || U.r<=0)return;
    s3d_passive(501,U.mode,U,_pl,_t,_w3,_back,_L);
    var C=fm_aura_cfg(),el=U.mode,R=fm_ramp(el),k=fm_hero_k(),hx=_pl.x,hy=_pl.y,g=_L!=1 && !_back,up=_L!=0,rad=U.r,pu=clamp(U.pulse/.25,0,1);
    if(g) { // the circle on the ground: a solid rim on the real radius; a pulse runs out to it when the aura strikes
        if(_w3)w3_ground();fm_pb();
        fm_ring(hx,hy,rad,R[0],((el<0 || el==6) ? .7 : .45)+.3*pu);fm_ring(hx,hy,rad+1,R[2],.45);
        if(pu>0)fm_ring(hx,hy,rad*(1-.4*pu),R[1],.6*pu);
        fm_pe();
    }
    switch(U.mode) {
        case 0:fm_au_draw_sparks(U,C,R,hy,_t,_w3,g,up,_back);break;
        case 2:fm_au_draw_elm(U,R,hx,hy,k,_t,_w3,up,_back);break;
        case 3:fm_au_draw_whirls(U,C,R,hy,_t,_w3,g,up,_back);break;
        case 4:fm_au_draw_stones(U,C,R,hx,hy,rad,_w3,g,up,_back);break;
        case 5:fm_au_draw_eye(U,C,R,hx,hy,k,_t,_w3,g,up,_back);break;
        case 6:fm_au_draw_wreath(U,R,hx,hy,k,rad,_t,_w3,g,up,_back);break;
        default: // Stahlkreis: the swarm turns slowly inside the ring
            if(g){var P=[];for(var i=0;i<60;i++){var ang=fm_h(i,77)*360+_t*20,rr=rad*(.35+.65*fm_h(i+70,77));array_push(P,hx+lengthdir_x(rr,ang),hy+lengthdir_y(rr,ang)-fm_h(i+140,77)*8);}
                fm_pb();fm_swarm(P,hx,hy,-1,_t,.8,77);fm_pe();}
    }
    if(_w3)w3_ground();
}
/// Funkenflug: every spark flies in a high arc with a short tail; a fire is a scorched spot with a rim and three
/// tongues of flame that sink at its end.
function fm_au_draw_sparks(_U,_C,_R,_hy,_t,_w3,_g,_up,_back) {
    for(var i=0;i<array_length(_U.fires);i++){var f=_U.fires[i],a=clamp(min(f.age/.15,(_C.fire_s-f.age)/.5),0,1);
        if(_g){if(_w3)w3_ground();fm_pb();fm_disc(f.x,f.y,_C.fire_r*.55,_R[3],.3*a);fm_ring(f.x,f.y,_C.fire_r,_R[2],.5*a);fm_pe();}
        if(!_up || ((f.y<_hy)!=_back))continue;
        if(_w3)w3_up(f.x,f.y);fm_pb();
        for(var j=0;j<3;j++)fm_fl_flame(f.x+(j-1)*7+(fm_h(j,f.seed)-.5)*4,f.y+(fm_h(j+3,f.seed)-.5)*8,(8+fm_h(j+6,f.seed)*6)*a,_R,_t,f.seed+j,a);
        fm_pe();fm_glow(f.x,f.y-6,_C.fire_r,_R[1],.22*a);}
    if(!_up || _back)return;
    for(var i=0;i<array_length(_U.sparks);i++){var s=_U.sparks[i];
        for(var j=4;j>=0;j--){var u=clamp(s.age/_C.spark_fly-j*.06,0,1),px=lerp(s.x0,s.x1,u),py=lerp(s.y0,s.y1,u),h=lerp(24,0,u)+_C.spark_h*sin(pi*u);
            if(_w3)w3_up(px,py);fm_pb();if(j==0)fm_dot(px,py-h,_R,1);else fm_q(px,py-h,_R[min(3,j)],1-j*.2);fm_pe();}}
}
/// Elmsfeuer: short strokes crackle round the body; a jagged spark runs from the hero to the first enemy and on, a
/// small star where it strikes.
function fm_au_draw_elm(_U,_R,_hx,_hy,_k,_t,_w3,_up,_back) {
    if(!_up || _back)return;
    var tk=floor(_t*12);
    if(_w3)w3_up(_hx,_hy);fm_pb();
    for(var i=0;i<5;i++){var a=fm_h(i,tk)*360,rr=(14+fm_h(i+5,tk)*8)*_k,px=_hx+lengthdir_x(rr,a),py=_hy-(10+fm_h(i+10,tk)*44)*_k,dx=(fm_h(i+15,tk)-.5)*8,dy=(fm_h(i+20,tk)-.5)*8;
        fm_line(px,py,px+dx,py+dy,_R[0],.9);fm_line(px+dx,py+dy,px+dx*1.5+2,py+dy*1.7,_R[1],.7);}
    fm_pe();
    for(var i=0;i<array_length(_U.zaps);i++){var z=_U.zaps[i];if(z.age<0)continue;
        var a=1-z.age/.22;
        fm_rg_bolt(z.x0,z.y0,z.h0,z.x1,z.y1,z.h1,_R,z.seed+floor(z.age*30),a,_w3);
        if(_w3)w3_up(z.x1,z.y1);fm_pb();fm_gs_star(z.x1,z.y1-z.h1,_R,z.age/.22);fm_pe();fm_glow(z.x1,z.y1-z.h1,14,_R[1],.35*a);}
}
/// Windspiel: every whirl is a small funnel of thin bands that sway, with bright pixels running round it, over a
/// small ring on the ground.
function fm_au_draw_whirls(_U,_C,_R,_hy,_t,_w3,_g,_up,_back) {
    for(var i=0;i<array_length(_U.whirls);i++){var w=_U.whirls[i];
        if(_g){if(_w3)w3_ground();fm_pb();fm_ring(w.x,w.y,_C.wind_r,_R[2],.45);fm_ring(w.x,w.y,_C.wind_r*.5,_R[3],.35);fm_pe();}
        if(!_up || ((w.y<_hy)!=_back))continue;
        if(_w3)w3_up(w.x,w.y);fm_pb();
        for(var j=0;j<9;j++){var yy=w.y-2-j*3.5,hw=3+j*1.5,sw=sin(_t*7+j*.7+i*2)*(1+j*.35),ph=_t*14+j*1.1+i;
            fm_run(w.x+sw-hw,w.x+sw+hw,yy,_R[2],.28);
            fm_q(w.x+sw+cos(ph)*hw,yy,_R[0],.95);fm_q(w.x+sw+cos(ph+2.1)*hw,yy,_R[1],.8);fm_q(w.x+sw-hw,yy,_R[1],.5);fm_q(w.x+sw+hw,yy,_R[1],.5);}
        fm_pe();}
}
/// Grenzsteine: four boulders on their shadows; they light up when one of them strikes.
function fm_au_draw_stones(_U,_C,_R,_hx,_hy,_rad,_w3,_g,_up,_back) {
    var orb=_rad*_C.stone_orbit,rr=_C.stone_r,pu=clamp(_U.pulse/.25,0,1);
    for(var i=0;i<_C.stone_n;i++){var a=45+i*360/_C.stone_n,sx=_hx+lengthdir_x(orb,a),sy=_hy+lengthdir_y(orb,a);
        if(_g){if(_w3)w3_ground();fm_pb();fm_disc(sx+2,sy+1,rr*.9,_R[3],.4);fm_pe();}
        if(!_up || ((sy<_hy)!=_back))continue;
        if(_w3)w3_up(sx,sy);fm_pb();fm_gs_boulder(sx,sy-rr+3,rr,_R,i*1.7,1);fm_pe();
        if(pu>0)fm_glow(sx,sy-rr,rr*1.6,_R[1],.3*pu);}
}
/// Himmelsauge: an eye with two lids hovers over the hero, its iris turns to the one it looks at; a thin ray runs from
/// it to that enemy, who stands in a small ring of light.
function fm_au_draw_eye(_U,_C,_R,_hx,_hy,_k,_t,_w3,_g,_up,_back) {
    var seen=instance_exists(_U.eye),eh=_C.eye_h*_k+sin(_t*2)*2,cy=_hy-eh;
    if(_g && seen){if(_w3)w3_ground();fm_pb();fm_ring(_U.ex,_U.ey,10,_R[0],.8);fm_ring(_U.ex,_U.ey,11,_R[2],.5);fm_pe();}
    if(!_up || _back)return;
    if(seen)fm_au_beam(_hx,_hy,eh,_U.ex,_U.ey,14,_R,.85,_w3);
    var lx=seen ? clamp((_U.ex-_hx)/30,-4,4) : 0,ly=seen ? clamp((_U.ey-_hy)/40,-1,2) : 0;
    if(_w3)w3_up(_hx,_hy);fm_pb();
    for(var xx=-10;xx<=10;xx++){var hh=round(5*sqrt(max(0,1-sqr(xx/10))));
        for(var yy=-hh+1;yy<hh;yy++)fm_q(_hx+xx,cy+yy,_R[2],.55);
        fm_q(_hx+xx,cy-hh,_R[0],1);fm_q(_hx+xx,cy+hh,_R[1],1);}
    fm_disc(_hx+lx,cy+ly,3,_R[0],1);fm_q(_hx+lx,cy+ly,_R[3],1);fm_q(_hx+lx+1,cy+ly,_R[3],1);
    fm_pe();fm_glow(_hx,cy,16,_R[1],.35);
}
/// Totenkranz: a second rim inside the circle grows brighter with every soul; the souls circle the body as small
/// lights with dark eyes and a tail, the far ones behind the figure. A new soul flies in from where its enemy died.
function fm_au_draw_wreath(_U,_R,_hx,_hy,_k,_rad,_t,_w3,_g,_up,_back) {
    var n=array_length(_U.souls);
    if(_g && n>0){if(_w3)w3_ground();fm_pb();fm_ring(_hx,_hy,_rad-2,_R[1],min(.8,.2+.08*n));fm_pe();}
    if(!_up)return;
    for(var i=0;i<n;i++){var s=_U.souls[i],a=_t*90+i*360/n,u=clamp(s.age/.4,0,1),ph=lerp(10,(22+sin(_t*3+i)*3)*_k,u);
        if((lengthdir_y(1,a)<0)!=_back)continue;
        var px=lerp(s.x,_hx+lengthdir_x(26*_k,a),u),py=lerp(s.y,_hy+lengthdir_y(9*_k,a),u);
        if(_w3)w3_up(px,py);fm_pb();
        for(var j=5;j>=1;j--){var a2=a-j*7;fm_q(lerp(s.x,_hx+lengthdir_x(26*_k,a2),u),lerp(s.y,_hy+lengthdir_y(9*_k,a2),u)-ph+j*.6,_R[min(3,1+(j div 2))],1-j*.16);}
        fm_dot(px,py-ph,_R,2);fm_q(px-1,py-ph,_R[3],1);fm_q(px+1,py-ph,_R[3],1);
        fm_pe();}
}
