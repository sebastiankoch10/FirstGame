/// K62, package Wall (docs/Design/Formen & Elemente.md 4 and 7): the passive form Wall (505) and its abilities of
/// their own: what answers when an enemy touches or strikes the hero. Without an element the Vergeltung (505 itself);
/// fire Stichflamme (740), ice Eisigel (741), lightning Racheblitz (742), wind Hebewind (743), light Suehne (745),
/// darkness Seelenpfand (746). Earth stays the Dornenwall (308). Frame of the form (fm_pv_values(505)): its damage D
/// and `every`, the seconds before the same enemy sets it off again. First values, untested. A touch is fm_touch
/// (every moment of contact), a blow is fm_absorb with its sender (fm_hitter). Bosses are never lifted or slowed.
/// The state lives in fm_state().wl.
function fm_wall_cfg() {
    static c={
        ring:40,                                                                          // the ring round the feet (picture)
        ven_n:5,ven_r:74,ven_part:2.5,ven_s:.5,                                           // Vergeltung
        stich_len:170,stich_w:14,stich_part:1.2,stich_burn_s:2,stich_burn_part:.15,stich_every:.5,stich_reach:420, // Stichflamme
        igel_n:10,igel_range:120,igel_speed:300,igel_part:.5,igel_slow:.6,igel_slow_s:1.5,igel_every:.8,igel_w:5, // Eisigel
        rache_part:1.5,rache_shock:.6,rache_stun:.25,                                     // Racheblitz
        hebe_part:.5,hebe_s:2,hebe_h:30,hebe_lock:4,                                      // Hebewind
        suehne_part:.6,suehne_s:12,                                                       // Suehne
        pfand_part:.8,pfand_max:2,pfand_every:3                                           // Seelenpfand
    };
    return c;
}
function fm_wl_state() {
    var S=fm_state();
    if(!variable_struct_exists(S,"wl"))S.wl={mode:-9,blades:0,whirl:0,lock:0,needles:[],jets:[],bolts:[],lifted:[],motes:[],souls:0,soul_t:0,flash:0,heal:0,heal_sid:0};
    return S.wl;
}
/// An enemy touches the hero (fm_touch, spell_event_touch: every moment of contact).
function fm_wall_touch(_pl,_e) {
    var A=fm_pv_on(505);if(is_undefined(A) || !instance_exists(_e) || _e.hp<=0)return;
    var m=A[0];if(m==0 || m==2 || m==5)return; // these answer blows (fm_wall_hurt)
    var U=fm_wl_state(),C=fm_wall_cfg(),v=fm_pv_values(505,A[2]),D=v.damage,now=global.round_seconds;
    if(m==1) { // Eisigel: needles of ice in all directions, whoever touched
        if(now<U.lock)return;
        U.lock=now+C.igel_every;run_stats_cast(A[1]);fg_sfx("e_ice_hit");
        for(var i=0;i<C.igel_n;i++)array_push(U.needles,{x:_pl.x,y:_pl.y,dir:i*360/C.igel_n,way:0,dmg:D*C.igel_part,sid:A[1],lv:A[2]});
        return;}
    if(variable_instance_exists(_e,"fm_wall_next") && _e.fm_wall_next>now)return;
    _e.fm_wall_next=now+v.every;
    switch(m) {
        case 3: // Hebewind: lifted and hanging helpless in the air
            _e.fm_wall_next=now+C.hebe_lock;run_stats_cast(A[1]);fg_sfx("e_wind_big");
            if(spell_v2_hit(_e,max(1,D*C.hebe_part),A[1],A[2]) && instance_exists(_e) && _e.hp>0 && !boss_is_actor(_e) && _e.object_index==ObjectMonster){
                _e.hit_stun=max(_e.hit_stun,C.hebe_s);array_push(U.lifted,{e:_e,t:0});}
            break;
        case 6: // Seelenpfand: a piece of its soul stays with the hero
            run_stats_cast(A[1]);
            if(spell_v2_hit(_e,max(1,D*C.pfand_part),A[1],A[2]) && U.souls<C.pfand_max && now>=U.soul_t){U.souls++;U.soul_t=now+C.pfand_every;U.flash=.3;fg_sfx("e_dark_hit");}
            break;
        default: // Vergeltung: every touch loads a blade; the fifth lets them all whirl once
            U.blades++;fg_sfx("e_steel_hit");
            if(U.blades>=C.ven_n){U.blades=0;U.whirl=C.ven_s;spell_v2_area(_pl.x,_pl.y-10,C.ven_r,max(1,D*C.ven_part),A[1],A[2]);run_stats_cast(A[1]);fg_sfx("e_steel_big");}
    }
}
/// The hero is struck (fm_absorb, after the shell): _left is what the blow still takes. Returns what is left of it.
function fm_wall_hurt(_pl,_left) {
    var A=fm_pv_on(505);if(is_undefined(A))return _left;
    var U=fm_wl_state(),C=fm_wall_cfg(),v=fm_pv_values(505,A[2]),D=v.damage,now=global.round_seconds,by=fm_hitter(),ok=instance_exists(by) && by.hp>0;
    switch(A[0]) {
        case 0: // Stichflamme: a jet of fire back at who struck; it goes through him and strikes all behind him
            if(!ok || now<U.lock || point_distance(by.x,by.y,_pl.x,_pl.y)>C.stich_reach)break;
            U.lock=now+C.stich_every;var dir=point_direction(_pl.x,_pl.y,by.x,by.y),len=max(C.stich_len,point_distance(_pl.x,_pl.y,by.x,by.y)+40),bx=_pl.x+lengthdir_x(len,dir),by2=_pl.y+lengthdir_y(len,dir),T=fm_st_seg(_pl.x,_pl.y,bx,by2,C.stich_w); // always through who struck
            for(var i=0;i<array_length(T);i++){var e=T[i];
                if(spell_v2_hit(e,max(1,D*C.stich_part),A[1],A[2]) && instance_exists(e) && e.hp>0){e.burn_time=max(e.burn_time,round(C.stich_burn_s*room_speed));e.burn_dps=max(e.burn_dps,D*C.stich_burn_part);e.burn_spell_id=A[1];e.burn_quiet=true;}}
            array_push(U.jets,{x:_pl.x,y:_pl.y,dir:dir,len:len,age:0,seed:floor(now*100) mod 997});run_stats_cast(A[1]);fg_sfx("e_fire_cast");
            break;
        case 2: // Racheblitz: a bolt from the sky on who struck, however far away
            if(!ok || (variable_instance_exists(by,"fm_wall_next") && by.fm_wall_next>now))break;
            by.fm_wall_next=now+v.every;array_push(U.bolts,{x:by.x,y:by.y,age:0,seed:floor(now*100) mod 997});run_stats_cast(A[1]);fg_sfx("e_bolt_big");light_own(by.x,by.y,70,fm_col(2,1),.8,.15);
            if(spell_v2_hit(by,max(1,D*C.rache_part),A[1],A[2]) && instance_exists(by) && by.hp>0){by.shock_time=max(by.shock_time,round(C.rache_shock*room_speed));if(!boss_is_actor(by))by.hit_stun=max(by.hit_stun,C.rache_stun);}
            break;
        case 5: // Suehne: who struck carries a mark that remembers the life he took
            if(!ok)break;
            if(!variable_instance_exists(by,"fm_suehne_until") || by.fm_suehne_until<now)by.fm_suehne=0;
            by.fm_suehne+=max(0,_left);by.fm_suehne_until=now+C.suehne_s;by.fm_suehne_sid=A[1];
            if(!(variable_instance_exists(by,"fm_wall_next") && by.fm_wall_next>now)){by.fm_wall_next=now+v.every;spell_v2_hit(by,max(1,D*C.suehne_part),A[1],A[2]);run_stats_cast(A[1]);fg_sfx("e_light_hit");}
            break;
        case 6: // Seelenpfand: a soul catches the blow
            if(_left<=0 || U.souls<=0)break;
            U.souls--;U.flash=.3;run_stats_get(A[1]).blocked+=_left;fg_sfx("e_dark_hit");
            return 0;
    }
    return _left;
}
/// An enemy dies (fm_on_death). Suehne: the hero gets back the life the marked enemy took from him; it arrives in
/// the next step (fm_wall_step), after the blow that may have set this off has landed.
function fm_wall_death(_e) {
    if(!variable_instance_exists(_e,"fm_suehne_until") || _e.fm_suehne_until<global.round_seconds || _e.fm_suehne<=0 || !instance_exists(ObjectPlayer))return;
    var U=fm_wl_state();U.heal+=_e.fm_suehne;U.heal_sid=_e.fm_suehne_sid;_e.fm_suehne=0;
    if(array_length(U.motes)<12)array_push(U.motes,{x:_e.x,y:_e.y,age:0});fg_sfx("e_dark_cast");
}
/// Every step (fm_pv_step): needles fly, the lifted hang, what flashed fades.
function fm_wall_step(_pl,_dt) {
    var U=fm_wl_state(),A=fm_pv_on(505),C=fm_wall_cfg(),now=global.round_seconds;
    U.whirl=max(0,U.whirl-_dt);U.flash=max(0,U.flash-_dt);
    if(U.heal>0){if(_pl.hp>0){var b0=_pl.hp;_pl.hp=min(_pl.max_hp,_pl.hp+U.heal);run_stats_heal(U.heal_sid,_pl.hp-b0);}U.heal=0;} // Suehne: the life of a dead marked enemy
    for(var i=array_length(U.jets)-1;i>=0;i--){U.jets[i].age+=_dt;if(U.jets[i].age>=.3)array_delete(U.jets,i,1);}
    for(var i=array_length(U.bolts)-1;i>=0;i--){U.bolts[i].age+=_dt;if(U.bolts[i].age>=.25)array_delete(U.bolts,i,1);}
    for(var i=array_length(U.motes)-1;i>=0;i--){U.motes[i].age+=_dt;if(U.motes[i].age>=.6)array_delete(U.motes,i,1);}
    for(var i=array_length(U.needles)-1;i>=0;i--){var n=U.needles[i],stp=min(C.igel_speed*_dt,C.igel_range-n.way),nx=n.x+lengthdir_x(stp,n.dir),ny=n.y+lengthdir_y(stp,n.dir),T=fm_st_seg(n.x,n.y,nx,ny,C.igel_w);
        n.x=nx;n.y=ny;n.way+=stp;
        if(array_length(T)>0){var e=T[0];array_delete(U.needles,i,1); // a needle stops in the first enemy it meets
            if(spell_v2_hit(e,max(1,n.dmg),n.sid,n.lv) && instance_exists(e) && e.hp>0 && !boss_is_actor(e)){e.slow_factor=min(e.slow_time>0 ? e.slow_factor : 1,C.igel_slow);e.slow_time=max(e.slow_time,round(C.igel_slow_s*room_speed));}
            continue;}
        if(n.way>=C.igel_range-.01)array_delete(U.needles,i,1);}
    for(var i=array_length(U.lifted)-1;i>=0;i--){var L=U.lifted[i],e=L.e;L.t+=_dt;
        if(!instance_exists(e) || e.hp<=0 || L.t>=C.hebe_s){if(instance_exists(e))e.fm_lift=0;array_delete(U.lifted,i,1);continue;}
        var u=L.t/C.hebe_s;e.fm_lift=C.hebe_h*min(1,L.t/.25)*(u>.85 ? (1-u)/.15 : 1);e.fm_lift_until=now+.2;e.hit_stun=max(e.hit_stun,.15);}
    if(is_undefined(A)){U.mode=-9;U.blades=0;U.souls=0;return;}
    if(U.mode!=A[0]){U.mode=A[0];U.blades=0;U.souls=0;U.lock=0;U.soul_t=0;}
}
/// Lines of the card (fm_pv_key_text).
function fm_wall_text(_sid,_lv) {
    var C=fm_wall_cfg(),v=fm_pv_values(505,_lv),D=v.damage,el=fm_own(_sid) ? GetSpellData(_sid).form_el : -1;
    switch(el) {
        case 0:return "Wer dich trifft: Stichflamme mit "+string(max(1,round(D*C.stich_part)))+" Schaden und Brand\nSie reicht bis hinter den Angreifer und trifft alle auf ihrer Bahn";
        case 1:return "Beruehrung: "+string(C.igel_n)+" Eisnadeln nach allen Seiten, je "+string(max(1,round(D*C.igel_part)))+" Schaden\nGetroffene werden langsamer";
        case 2:return "Wer dich trifft: Blitz mit "+string(max(1,round(D*C.rache_part)))+" Schaden, egal wie weit weg\nJe Gegner hoechstens alle "+string(v.every)+" s";
        case 3:return "Beruehrung: "+string(max(1,round(D*C.hebe_part)))+" Schaden\nDer Gegner haengt "+string(C.hebe_s)+" Sekunden in der Luft";
        case 5:return "Wer dich trifft: "+string(max(1,round(D*C.suehne_part)))+" Schaden und ein Mal\nStirbt er, bekommst du das Leben zurueck, das er dir nahm";
        case 6:return "Beruehrung: "+string(max(1,round(D*C.pfand_part)))+" Schaden\nBis zu "+string(C.pfand_max)+" Seelen kreisen um dich; jede faengt einen Treffer ab";
    }
    return "Jede Beruehrung laedt eine Klinge\nDie fuenfte: "+string(max(1,round(D*C.ven_part)))+" Schaden an allen in der Naehe (Radius "+string(C.ven_r)+")";
}

// ---------------- pictures ----------------
/// The wall round the hero (fm_pv_draw). _back: the far half behind the figure, drawn before it; _L: 0 the ground
/// parts, 1 the upright parts, 2 both. A solid ring at the feet; on it stand the pieces of the ability: blades, small
/// flames, needles of ice, sparks, bands of wind, lights, shadows.
function fm_wall_draw(_pl,_t,_w3,_back,_L) {
    var U=fm_wl_state();if(U.mode==-9)return;
    s3d_passive(505,U.mode,U,_pl,_t,_w3,_back,_L);
    var C=fm_wall_cfg(),el=U.mode,R=fm_ramp(el),k=fm_hero_k(),hx=_pl.x,hy=_pl.y,g=_L!=1,up=_L!=0,rr=C.ring*k,n=el<0 ? C.ven_n : (el==6 ? C.pfand_max : (el==1 ? 12 : 8));
    if(!_back && g){if(_w3)w3_ground();fm_pb();fm_ring(hx,hy,rr,R[2],.45+.4*clamp(U.flash/.3,0,1));fm_ring(hx,hy,rr+1,R[3],.3);
        if(U.whirl>0){var wu=1-U.whirl/C.ven_s;fm_ring(hx,hy,rr+(C.ven_r-rr)*wu,R[0],.9*(1-wu));fm_ring(hx,hy,rr+(C.ven_r-rr)*wu+1,R[2],.6*(1-wu));}
        fm_pe();}
    // the pieces on the ring; the far ones behind the figure
    for(var s=0;s<n && up;s++){var ang=s/n*360+12+(el==3 || el==6 ? _t*(el==3 ? 160 : 70) : 0),sx=hx+lengthdir_x(rr,ang),sy=hy+lengthdir_y(rr,ang);if((sy<hy)!=_back)continue;
        var al=_back ? .6 : 1;if(_w3)w3_up(sx,sy);fm_pb();
        switch(el) {
            case 0:fm_fl_flame(sx,sy,8+fm_h(s,91)*4,R,_t,91+s,.9*al);break;
            case 1:fm_fl_shard(sx,sy,9+(s mod 3)*3,R,91+s,al);break;
            case 2:{var P=[];for(var i=0;i<4;i++)array_push(P,sx+(fm_h(i+s*4,91)-.5)*6,sy-fm_h(i+s*4+2,91)*12);fm_swarm(P,sx,sy-6,2,_t,.9*al,91+s);break;}
            case 3:for(var i=0;i<5;i++)fm_q(sx-lengthdir_x(i*2,ang+90),sy-5-i-lengthdir_y(i*2,ang+90)*.3,i<2 ? R[0] : R[1],(1-i*.18)*al);break;
            case 5:fm_dot(sx,sy-8-sin(_t*3+s)*2,R,1,al);break;
            case 6:if(s<U.souls){fm_dot(sx,sy-16,R,2,al);fm_q(sx-1,sy-16,R[3],al);fm_q(sx+1,sy-16,R[3],al);for(var i=1;i<5;i++)fm_q(sx-lengthdir_x(i*2,ang+90),sy-16+i-lengthdir_y(i*2,ang+90)*.3,R[2],(1-i*.2)*al);}break;
            default:{var on=s<U.blades,h=on ? 15 : 4;for(var yy=0;yy<h;yy++){var w=on ? max(0,floor(2.2*(1-yy/h))) : 0;for(var o=-w;o<=w;o++)fm_q(sx+o,sy-yy,(o==0 && on) ? R[0] : (on ? R[1] : R[3]),(on ? 1 : .5)*al);}}
        }
        fm_pe();}
    if(_back){if(_w3)w3_ground();return;}
    if(up) {
        if(U.whirl>0){var wu=1-U.whirl/C.ven_s,wr=rr+(C.ven_r-rr)*wu; // Vergeltung: the five blades whirl once round the hero
            for(var s=0;s<C.ven_n;s++){var ang=s*72+wu*400,sx=hx+lengthdir_x(wr,ang),sy=hy+lengthdir_y(wr,ang);if(_w3)w3_up(sx,sy);fm_pb();fm_nv_blade(sx,sy-10,ang+90,R,1-wu*.5);fm_pe();}}
        for(var i=0;i<array_length(U.jets);i++){var J=U.jets[i],a=1-J.age/.3,ex=J.x+lengthdir_x(J.len,J.dir),ey=J.y+lengthdir_y(J.len,J.dir); // Stichflamme
            for(var q=0;q<9;q++){var px=lerp(J.x,ex,(q+.5)/9),py=lerp(J.y,ey,(q+.5)/9);if(_w3)w3_up(px,py);fm_pb();fm_fl_flame(px,py-6,(16-q)*a,R,_t,J.seed+q,a);fm_pe();}
            fm_glow(lerp(J.x,ex,.4),lerp(J.y,ey,.4)-10,40,R[2],.4*a);}
        for(var i=0;i<array_length(U.needles);i++){var N=U.needles[i],tx=N.x-lengthdir_x(8,N.dir),ty=N.y-lengthdir_y(8,N.dir);if(_w3)w3_up(N.x,N.y);fm_pb();fm_bold(tx,ty-10,N.x,N.y-10,R,0,1);fm_pe();} // Eisigel
        for(var i=0;i<array_length(U.bolts);i++){var Bo=U.bolts[i],a=1-Bo.age/.25;fm_rg_bolt(Bo.x,Bo.y,170,Bo.x,Bo.y,10,R,Bo.seed+floor(Bo.age*30),a,_w3); // Racheblitz
            if(_w3)w3_up(Bo.x,Bo.y);fm_pb();fm_gs_star(Bo.x,Bo.y-10,R,Bo.age/.25);fm_pe();}
        for(var i=0;i<array_length(U.lifted);i++){var L=U.lifted[i];if(!instance_exists(L.e))continue; // Hebewind: a small whirl under who hangs
            if(_w3)w3_up(L.e.x,L.e.y);fm_pb();for(var q=0;q<3;q++)fm_ring(L.e.x,L.e.y-4-q*7,9-q*2,q==0 ? R[0] : R[1],.8,_t*400+q*120,_t*400+q*120+200);fm_pe();}
        for(var i=0;i<array_length(U.motes);i++){var M=U.motes[i],u=M.age/.6,mx=lerp(M.x,hx,u),my=lerp(M.y,hy,u)-14-sin(u*pi)*20;if(_w3)w3_up(mx,my+14);fm_pb();fm_dot(mx,my,R,2,1-u*.3);fm_pe();fm_glow(mx,my,10,R[1],.4);} // Suehne: the life comes back
        if(el==5)with(ObjectMonster)if(variable_instance_exists(id,"fm_suehne_until") && fm_suehne_until>global.round_seconds && hp>0){ // the mark over who struck
            if(_w3)w3_up(x,y);fm_pb();fm_dot(x,y-44,R,1,1);fm_ring(x,y-44,4,R[1],.8);fm_pe();}
    }
    if(_w3)w3_ground();
}
