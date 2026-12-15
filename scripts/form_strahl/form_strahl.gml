/// K62, form Strahl (user 12.12.2026, docs/Design/Formen & Elemente.md 3 "Strahl", concept board 03_strahl.png): a
/// straight line strikes everything that stands on it. Seven abilities of their own share the budget of the form
/// (catalog: damage D once to everyone on the line, twice as wide and longer from rank 6) and spend it differently:
///   Stahllanze (403, steel)       a lance of steel thrusts through the whole line in an instant
///   Flammenpeitsche (620, fire)   a whip of fire lashes along the line; where it struck, a burning strip stays
///   Blitzschneise (622, bolt)     first a thin line far across the picture, a second later a mighty strike along it
///   Schnittwind (623, wind)       ten thin cuts race along the line one behind the other: many small hits, each pushes
///   Erdspalte (624, earth)        the ground tears open along the line, normal enemies fall in and are held; then it closes with a heavy blow
///   Spiegelstrahl (625, light)    the beam is mirrored at the edge of the picture and comes back at a new angle, twice
///   Schnitter (626, dark)         a scythe runs along the line: weak normal enemies die at once, the others are cursed; every soul heals the hero
/// Eis is the Frostlanze (scripts/spell). First values, untested (fm_strahl_cfg). Bosses are never pushed, stunned,
/// held or reaped. Each hit marks the element (rx_mark through apply_attack_damage); the shared element extras of the
/// forms (fm_el_hit) are not added. Look: technique "Kern mit Schwarm" (scripts/forms): tracks, strips and the rift flat
/// on the ground under the figures; lances, bolts, flames and the scythe upright, in pieces that each stand at their
/// own place.
function fm_strahl_cfg() {
    static c={
        lance_out:.1,
        whip_lash:.22,whip_part:.6,whip_s:3,whip_tick:.5,whip_tick_part:.1,whip_w:6,whip_burn_s:2,whip_burn_part:.08,
        gash_wait:1,gash_part:1.8,gash_w:2,gash_len:1.5,gash_stun:.6,
        cut_n:10,cut_gap:.07,cut_fly:.18,cut_part:.12,cut_push:40,
        rift_open:.25,rift_s:1.2,rift_w:8,rift_first:.2,rift_part:1.2,rift_pull:60,
        mir_n:3,mir_more:1,mir_part:.6,mir_gap:.1,mir_s:.35,mir_w:300,mir_h:165,
        reap_sweep:.2,reap_part:.8,reap_weak:2,reap_curse_s:4,reap_heal:.3,reap_souls:8,soul_speed:240};
    return c;
}
/// The enemies on the segment (_ax,_ay)-(_bx,_by) on the ground, _w wide to each side (their bodies count).
function fm_st_seg(_ax,_ay,_bx,_by,_w) {
    var out=[],T=spell_targets((_ax+_bx)*.5,(_ay+_by)*.5-10,point_distance(_ax,_ay,_bx,_by)*.5+_w);
    for(var i=0;i<array_length(T);i++){var e=T[i];if(boss_point_segment_distance(e.x,e.y-10,_ax,_ay-10,_bx,_by-10)<=_w+e.contact_radius)array_push(out,e);}
    return out;
}
/// How far along the line of beam _f enemy _e stands.
function fm_st_way(_f,_e) {return dot_product(_e.x-_f.x,_e.y-_f.y,lengthdir_x(1,_f.aim),lengthdir_y(1,_f.aim));}
/// Casts the Strahl of ability _sid from the hero (_x,_y) (fm_cast). _el: element of the entry (-1 steel), _aim:
/// direction to the target, _len and _w: length and half width of the line of the form. Returns the sound cue.
function fm_strahl_cast(_sid,_el,_x,_y,_aim,_v,_lv,_len,_w) {
    var C=fm_strahl_cfg(),mode=fm_own(_sid) ? _el : -1,D=_v.damage,cue="magic_hit",len=mode==2 ? _len*C.gash_len : _len; // the form with a foreign element (tests, older states) stays the Stahllanze in that colour
    var f=fm_fx_add({kind:"strahl",mode:mode,x:_x,y:_y,bx:_x+lengthdir_x(len,_aim),by:_y+lengthdir_y(len,_aim),aim:_aim,len:len,w:_w,dmg:D,sid:_sid,lv:_lv,dur:.4,el:_el,t:0,st:0,pulse:9,hit:[],wide:_w>12});
    switch(mode) {
        case 0:f.dur=C.whip_lash+C.whip_s+.3;f.next=0;cue="fireball";break;
        case 2:f.dur=C.gash_wait+.45;cue="magic_projectile";break;
        case 3:f.fr=array_create(C.cut_n,0);f.dur=C.cut_n*C.cut_gap+C.cut_fly+.25;cue="nova_cast";break;
        case 4:f.held=[];f.dur=C.rift_s+.45;cue="heavy_ring";break;
        case 5:{f.segs=[];f.done=0;var n=C.mir_n+(f.wide ? C.mir_more : 0),px=_x,py=_y,dx=lengthdir_x(1,_aim),dy=lengthdir_y(1,_aim),L=_x-C.mir_w,Rr=_x+C.mir_w,Tp=_y-C.mir_h,Bt=_y+C.mir_h;
            for(var k=0;k<n;k++){var tx=dx>.0001 ? (Rr-px)/dx : (dx<-.0001 ? (L-px)/dx : 1000000),ty=dy>.0001 ? (Bt-py)/dy : (dy<-.0001 ? (Tp-py)/dy : 1000000),tt=max(1,min(tx,ty)),qx=px+dx*tt,qy=py+dy*tt;
                array_push(f.segs,[px,py,qx,qy]);
                if(tx<ty)dx=-dx;else dy=-dy;
                if(abs(dx)<.14 || abs(dy)<.14){var na=point_direction(0,0,dx,dy)+25;dx=lengthdir_x(1,na);dy=lengthdir_y(1,na);} // straight back along itself would be no zigzag
                px=clamp(qx,L+1,Rr-1);py=clamp(qy,Tp+1,Bt-1);}
            f.dur=n*C.mir_gap+C.mir_s;cue="skill_113";break;}
        case 6:f.cursed=[];f.dur=C.reap_curse_s+.3;cue="skill_114";break;
        default:spell_v2_line(_x,_y-10,f.bx,f.by-10,_w,D,_sid,_lv);f.dur=.4;break;
    }
    return cue;
}
/// One simulation step of a beam (fm_fx_step). t: its own time, pulse: the time since its last event, for the pictures.
function fm_strahl_step(_f,_dt) {
    var C=fm_strahl_cfg(),pl=ObjectPlayer;if(!instance_exists(pl))return;
    _f.pulse+=_dt;_f.t+=_dt;
    switch(_f.mode) {
        case 0:fm_st_whip(_f,_dt,C);break;
        case 2:fm_st_gash(_f,_dt,C);break;
        case 3:fm_st_cuts(_f,_dt,C);break;
        case 4:fm_st_rift(_f,_dt,C);break;
        case 5:fm_st_mirror(_f,_dt,C);break;
        case 6:fm_st_reap(_f,_dt,C);break;
        case 60:fm_st_soul(_f,_dt,C,pl);break;
    }
}
/// Flammenpeitsche: the lash runs along the line and strikes whom it reaches, once. Then the strip burns: every tick
/// all who stand on it are hit and set on fire.
function fm_st_whip(_f,_dt,_C) {
    if(_f.st==0){var front=_f.len*min(1,_f.t/_C.whip_lash),T=fm_st_seg(_f.x,_f.y,_f.bx,_f.by,_f.w);
        for(var i=0;i<array_length(T);i++){var e=T[i];if(array_contains(_f.hit,e.id) || fm_st_way(_f,e)>front+e.contact_radius)continue;
            array_push(_f.hit,e.id);spell_v2_hit(e,max(1,_f.dmg*_C.whip_part),_f.sid,_f.lv);}
        if(_f.t>=_C.whip_lash){_f.st=1;_f.next=_C.whip_tick;_f.pulse=0;}
        return;}
    if(_f.t>_C.whip_lash+_C.whip_s)return;
    _f.next-=_dt;if(_f.next>0)return;
    _f.next+=_C.whip_tick;
    var T=fm_st_seg(_f.x,_f.y,_f.bx,_f.by,_f.w+_C.whip_w);
    for(var i=0;i<array_length(T);i++){var e=T[i];
        if(spell_v2_hit(e,max(1,_f.dmg*_C.whip_tick_part),_f.sid,_f.lv) && instance_exists(e)){e.burn_time=max(e.burn_time,round(_C.whip_burn_s*room_speed));e.burn_dps=max(e.burn_dps,_f.dmg*_C.whip_burn_part);e.burn_spell_id=_f.sid;e.burn_quiet=true;}}
}
/// Blitzschneise: the thin line stands for a second (st 0), then the strike falls along it (st 1): everyone on the
/// wide line is hit hard, normal enemies are stunned.
function fm_st_gash(_f,_dt,_C) {
    if(_f.st!=0 || _f.t<_C.gash_wait)return;
    _f.st=1;_f.pulse=0;fg_sfx("e_bolt_big");light_own((_f.x+_f.bx)*.5,(_f.y+_f.by)*.5,_f.len*.6,fm_col(2,1),1,.25);
    var T=fm_st_seg(_f.x,_f.y,_f.bx,_f.by,_f.w*_C.gash_w);
    for(var i=0;i<array_length(T);i++){var e=T[i];
        if(spell_v2_hit(e,max(1,_f.dmg*_C.gash_part),_f.sid,_f.lv) && instance_exists(e) && e.hp>0 && !boss_is_actor(e)){e.hit_stun=max(e.hit_stun,_C.gash_stun);e.shock_time=max(e.shock_time,round(_C.gash_stun*room_speed));}}
}
/// Schnittwind: cut k starts k gaps after the cast and races along the line. It strikes whom it passes, once, and
/// pushes a normal enemy along. fr: how far each cut had come the step before.
function fm_st_cuts(_f,_dt,_C) {
    var T=undefined,dx=lengthdir_x(_C.cut_push,_f.aim),dy=lengthdir_y(_C.cut_push,_f.aim);
    for(var k=0;k<_C.cut_n;k++){var tk=_f.t-k*_C.cut_gap;if(tk<=0 || _f.fr[k]>=_f.len)continue;
        var cur=min(_f.len,tk/_C.cut_fly*_f.len),was=_f.fr[k];_f.fr[k]=cur;
        if(is_undefined(T))T=fm_st_seg(_f.x,_f.y,_f.bx,_f.by,_f.w);
        for(var i=0;i<array_length(T);i++){var e=T[i];if(!instance_exists(e) || e.hp<=0)continue;
            var way=fm_st_way(_f,e);if(way<=was || way>cur)continue;
            if(spell_v2_hit(e,max(1,_f.dmg*_C.cut_part),_f.sid,_f.lv) && instance_exists(e) && !boss_is_actor(e) && !(variable_instance_exists(e,"troom_dummy") && e.troom_dummy)){e.knock_vx=dx;e.knock_vy=dy;}}}
}
/// Erdspalte: the rift runs along the line (rift_open), then stands open. Who is on it takes a first small hit; a
/// normal enemy falls in: it is held and drawn to the middle of the rift. At the end the rift closes: a heavy blow for
/// everyone on it and everyone it holds (st 1).
function fm_st_rift(_f,_dt,_C) {
    if(_f.st!=0)return;
    var front=_f.len*min(1,_f.t/_C.rift_open),ww=_f.w+_C.rift_w,T=fm_st_seg(_f.x,_f.y,_f.bx,_f.by,ww),dx=lengthdir_x(1,_f.aim),dy=lengthdir_y(1,_f.aim);
    if(_f.t>=_C.rift_s){_f.st=1;_f.pulse=0;fg_sfx("e_earth_big");light_own((_f.x+_f.bx)*.5,(_f.y+_f.by)*.5,_f.len*.5,fm_col(4,1),.7,.2);
        var done=[];
        for(var i=0;i<array_length(T);i++){array_push(done,T[i].id);spell_v2_hit(T[i],max(1,_f.dmg*_C.rift_part),_f.sid,_f.lv);}
        for(var i=0;i<array_length(_f.held);i++){var e=_f.held[i];if(instance_exists(e) && e.hp>0 && !array_contains(done,e.id))spell_v2_hit(e,max(1,_f.dmg*_C.rift_part),_f.sid,_f.lv);}
        _f.held=[];return;}
    for(var i=0;i<array_length(T);i++){var e=T[i];if(array_contains(_f.hit,e.id) || fm_st_way(_f,e)>front+e.contact_radius)continue;
        array_push(_f.hit,e.id);
        if(spell_v2_hit(e,max(1,_f.dmg*_C.rift_first),_f.sid,_f.lv) && instance_exists(e) && e.hp>0 && !boss_is_actor(e))array_push(_f.held,e);}
    for(var i=array_length(_f.held)-1;i>=0;i--){var e=_f.held[i];if(!instance_exists(e) || e.hp<=0){array_delete(_f.held,i,1);continue;}
        e.hit_stun=max(e.hit_stun,.2);
        if(variable_instance_exists(e,"troom_dummy") && e.troom_dummy)continue;
        var way=clamp(fm_st_way(_f,e),0,_f.len),gx=_f.x+dx*way,gy=_f.y+dy*way,dd=point_distance(e.x,e.y,gx,gy),stp=min(dd,_C.rift_pull*_dt);
        if(dd>.5){e.x+=(gx-e.x)/dd*stp;e.y+=(gy-e.y)/dd*stp;}}
}
/// Spiegelstrahl: its pieces light up one after the other; each strikes everyone on it as it appears.
function fm_st_mirror(_f,_dt,_C) {
    while(_f.done<array_length(_f.segs) && _f.t>=_f.done*_C.mir_gap){var s=_f.segs[_f.done];_f.done++;_f.pulse=0;
        var T=fm_st_seg(s[0],s[1],s[2],s[3],_f.w);for(var i=0;i<array_length(T);i++)spell_v2_hit(T[i],max(1,_f.dmg*_C.mir_part),_f.sid,_f.lv);
        light_own(s[2],s[3],90,fm_col(5,1),.6,.15);}
}
/// Schnitter: the scythe runs along the line (reap_sweep). Whom it reaches it curses; a weak normal enemy dies at
/// once, the others are struck. Who dies under the curse gives up a soul (fm_strahl_death).
function fm_st_reap(_f,_dt,_C) {
    var now=global.round_seconds;
    for(var i=array_length(_f.cursed)-1;i>=0;i--){var e=_f.cursed[i];if(!instance_exists(e) || e.hp<=0 || e.fm_reap_until<=now)array_delete(_f.cursed,i,1);}
    if(_f.st!=0)return;
    var front=_f.len*min(1,_f.t/_C.reap_sweep),T=fm_st_seg(_f.x,_f.y,_f.bx,_f.by,_f.w);
    for(var i=0;i<array_length(T);i++){var e=T[i];if(array_contains(_f.hit,e.id) || fm_st_way(_f,e)>front+e.contact_radius)continue;
        array_push(_f.hit,e.id);
        var weak=!boss_is_actor(e) && !elite_is(e) && e.hp<=_f.dmg*_C.reap_weak;
        e.fm_reap_until=now+_C.reap_curse_s;e.fm_reap_sid=_f.sid;
        spell_v2_hit(e,max(1,weak ? max(_f.dmg*_C.reap_part,e.hp) : _f.dmg*_C.reap_part),_f.sid,_f.lv);
        if(instance_exists(e) && e.hp>0)array_push(_f.cursed,e);}
    if(_f.t>=_C.reap_sweep)_f.st=1;
}
/// Schnitter: an enemy that dies under the curse gives up its soul: a light that flies to the hero and heals him
/// (fm_on_death; never from inside a step of the effects).
function fm_strahl_death(_e) {
    if(!variable_instance_exists(_e,"fm_reap_until") || _e.fm_reap_until<global.round_seconds)return;
    var S=fm_state(),C=fm_strahl_cfg(),n=0;
    for(var i=0;i<array_length(S.fx);i++)if(S.fx[i].kind=="strahl" && S.fx[i].mode==60)n++;
    if(n>=C.reap_souls)return;
    fm_fx_add({kind:"strahl",mode:60,x:_e.x,y:_e.y,sid:_e.fm_reap_sid,dur:1.8,el:6,t:0,st:0,pulse:9});
}
/// A soul of the Schnitter flies to the hero, faster and faster; as it arrives it heals him.
function fm_st_soul(_f,_dt,_C,_pl) {
    if(_f.st!=0)return;
    var dd=point_distance(_f.x,_f.y,_pl.x,_pl.y),stp=_C.soul_speed*(.5+_f.t*2)*_dt;
    if(dd>stp+8 && _f.t<1.5){_f.x+=(_pl.x-_f.x)/dd*stp;_f.y+=(_pl.y-_f.y)/dd*stp;return;}
    _f.st=1;_f.dur=_f.age+.2;
    if(_pl.hp>0){var b=_pl.hp;_pl.hp=min(_pl.max_hp,_pl.hp+_C.reap_heal);run_stats_heal(_f.sid,_pl.hp-b);if(_pl.hp>b)fx_heal_motes(_pl,_pl.hp-b);}
}
/// Lines for cards and tooltips (fm_values_text): the numbers of each ability, counted from the damage of the form.
function fm_strahl_text(_sid,_v) {
    var C=fm_strahl_cfg(),d=GetSpellData(_sid),el=fm_own(_sid) ? d.form_el : -1,D=_v.damage,out="";
    switch(el) {
        case 0:out+="\nHieb: "+string(max(1,round(D*C.whip_part)))+" | Der Streifen brennt "+string(C.whip_s)+" Sekunden, je halbe Sekunde "+string(max(1,round(D*C.whip_tick_part)));break;
        case 2:out+="\nSchlag nach "+string(C.gash_wait)+" Sekunde: "+string(max(1,round(D*C.gash_part)))+" | Betaeubung "+string_format(C.gash_stun,0,1)+" Sekunden";break;
        case 3:out+="\n"+string(C.cut_n)+" Schnitte, je "+string(max(1,round(D*C.cut_part)))+" | Jeder schiebt zurueck";break;
        case 4:out+="\nSturz: "+string(max(1,round(D*C.rift_first)))+" | Die Spalte schliesst sich nach "+string_format(C.rift_s,0,1)+" Sekunden: "+string(max(1,round(D*C.rift_part)));break;
        case 5:out+="\nJedes Stueck: "+string(max(1,round(D*C.mir_part)))+" | Zweimal gespiegelt";break;
        case 6:out+="\nSchnitt: "+string(max(1,round(D*C.reap_part)))+" | Toetet normale Gegner bis "+string(round(D*C.reap_weak))+" Leben | Jede Seele heilt "+string_format(C.reap_heal,0,1);break;
        default:out+="\nStoss: "+string(round(D))+" an jeden auf der Linie";break;
    }
    return out;
}

// ---------------- pictures ----------------
/// A straight core line in the air over the ground line (_x0,_y0)-(_x1,_y1), _h px up, _w px to each side. Every piece
/// stands at its own place (3D), so it sets its own batches: call it outside fm_pb/fm_pe.
function fm_st_beam(_x0,_y0,_x1,_y1,_R,_w,_h,_a,_w3) {
    var len=point_distance(_x0,_y0,_x1,_y1),n=max(1,ceil(len/28));
    for(var i=0;i<n;i++){var ax=lerp(_x0,_x1,i/n),ay=lerp(_y0,_y1,i/n),bx=lerp(_x0,_x1,(i+1)/n),by=lerp(_y0,_y1,(i+1)/n);
        if(_w3)w3_up((ax+bx)*.5,(ay+by)*.5);fm_pb();fm_bold(ax,ay-_h,bx,by-_h,_R,_w,_a);fm_pe();}
}
/// A jagged bolt in the air over a ground line, as fm_st_beam; its kinks jump with _tk.
function fm_st_zag(_x0,_y0,_x1,_y1,_R,_w,_h,_sd,_tk,_a,_w3) {
    var len=point_distance(_x0,_y0,_x1,_y1),n=max(2,round(len/18)),dir=point_direction(_x0,_y0,_x1,_y1),px=_x0,py=_y0;
    for(var i=1;i<=n;i++){var u=i/n,off=i<n ? (fm_h(i+_tk*7,_sd)-.5)*12 : 0,qx=lerp(_x0,_x1,u)+lengthdir_x(off,dir+90),qy=lerp(_y0,_y1,u)+lengthdir_y(off,dir+90);
        if(_w3)w3_up((px+qx)*.5,(py+qy)*.5);fm_pb();fm_bold(px,py-_h,qx,qy-_h,_R,_w,_a);fm_pe();px=qx;py=qy;}
}
/// A crescent standing at (_x,_y), open to the back of direction _dir, _r wide: bright at its edge, thick in the middle
/// (inside fm_pb/fm_pe).
function fm_st_crescent(_x,_y,_dir,_r,_R,_a) {
    var n=max(6,ceil(_r*2.2));
    for(var j=0;j<=n;j++){var u=j/n,aa=_dir-70+u*140,th=sin(u*pi),px=_x+lengthdir_x(_r,aa)-lengthdir_x(_r*.75,_dir),py=_y+lengthdir_y(_r,aa)-lengthdir_y(_r*.75,_dir);
        fm_q(px,py,_R[0],_a);
        if(th>.35){fm_q(px-lengthdir_x(1,_dir),py-lengthdir_y(1,_dir),_R[1],_a);}
        if(th>.7){fm_q(px-lengthdir_x(2,_dir),py-lengthdir_y(2,_dir),_R[2],.8*_a);fm_q(px-lengthdir_x(3,_dir),py-lengthdir_y(3,_dir),_R[3],.5*_a);}}
}
/// Draws one beam (fm_fx_draw). _L: 0 the ground parts (3D: under the figures), 1 the upright parts, 2 both (2D).
function fm_strahl_draw(_f,_t,_w3,_L) {
    if(s3d_form(_f,_w3,_L))return;
    var g=_L!=1,up=_L!=0;
    switch(_f.mode) {
        case 0:fm_st_draw_whip(_f,_t,_w3,g,up);break;
        case 2:fm_st_draw_gash(_f,_t,_w3,g,up);break;
        case 3:fm_st_draw_cuts(_f,_t,_w3,g,up);break;
        case 4:fm_st_draw_rift(_f,_t,_w3,g,up);break;
        case 5:fm_st_draw_mirror(_f,_t,_w3,g,up);break;
        case 6:fm_st_draw_reap(_f,_t,_w3,g,up);break;
        case 60:if(up && _f.st==0){if(_w3)w3_up(_f.x,_f.y);fm_shot_draw(_f.x,_f.y-12,point_direction(_f.x,_f.y,ObjectPlayer.x,ObjectPlayer.y),12,6,1,_t,_f.seed);}break;
        default:fm_st_draw_lance(_f,_t,_w3,g,up);break;
    }
    if(_w3)w3_ground();
}
/// Stahllanze: its shadow as a dark line on the ground; the lance itself shoots out, stands for a blink and fades: a
/// steel shaft with a bright head; sparks where its head is.
function fm_st_draw_lance(_f,_t,_w3,_g,_up) {
    var C=fm_strahl_cfg(),R=fm_ramp(_f.el),a=fm_fade(_f,.01,.2),out=min(1,_f.age/C.lance_out),ex=lerp(_f.x,_f.bx,out),ey=lerp(_f.y,_f.by,out),w=_f.wide ? 2 : 1;
    if(_g){fm_pb();fm_line(_f.x,_f.y+2,ex,ey+2,c_black,.35*a);fm_line(_f.x,_f.y,ex,ey,R[3],.5*a);
        for(var i=0;i<round(_f.len*.12*out);i++){var u=fm_h(i,_f.seed),px=lerp(_f.x,ex,u)+(fm_h(i+30,_f.seed)-.5)*(_f.w*2+6),py=lerp(_f.y,ey,u)+(fm_h(i+60,_f.seed)-.5)*(_f.w*2+6);fm_q(px,py,R[2],.6*a);}
        fm_pe();}
    if(!_up)return;
    fm_st_beam(_f.x+lengthdir_x(12,_f.aim),_f.y+lengthdir_y(12,_f.aim),ex,ey,R,w,11,a,_w3);
    if(_w3)w3_up(ex,ey);fm_glow(ex,ey-11,12,R[1],.5*a);fm_pb();
    for(var k=0;k<9;k++){var hw=round((1-k/9)*(w+3));for(var o=-hw;o<=hw;o++)fm_q(ex+lengthdir_x(k,_f.aim)+lengthdir_x(o,_f.aim+90),ey-11+lengthdir_y(k,_f.aim)+lengthdir_y(o,_f.aim+90),R[abs(o)<=1 ? 0 : 1],a);}
    fm_pe();
}
/// Flammenpeitsche: the lash as a bright cord that runs out with a hump behind its tip; then the strip: a scorched
/// line with embers on the ground and a row of flames standing on it.
function fm_st_draw_whip(_f,_t,_w3,_g,_up) {
    var C=fm_strahl_cfg(),R=fm_ramp(0),sd=_f.seed,lash=min(1,_f.t/C.whip_lash),left=clamp((_f.dur-_f.age)/.4,0,1),ex=lerp(_f.x,_f.bx,lash),ey=lerp(_f.y,_f.by,lash),nx=lengthdir_x(1,_f.aim+90),ny=lengthdir_y(1,_f.aim+90);
    if(_g){fm_glow((_f.x+ex)*.5,(_f.y+ey)*.5,_f.len*.3*lash,R[2],.14*left);fm_pb();
        fm_line(_f.x,_f.y,ex,ey,c_black,.45*left);fm_line(_f.x+nx,_f.y+ny,ex+nx,ey+ny,R[3],.5*left);
        for(var i=0;i<round(_f.len*.35*lash);i++){var u=fm_h(i,sd),fl=fm_h(i+9,sd+floor(_t*9)*.01),px=lerp(_f.x,ex,u)+nx*(fm_h(i+40,sd)-.5)*(_f.w*2+8),py=lerp(_f.y,ey,u)+ny*(fm_h(i+40,sd)-.5)*(_f.w*2+8);
            fm_q(px,py,R[fl<.25 ? 0 : (fl<.6 ? 1 : 2)],(.5+.5*fl)*left);}
        fm_pe();}
    if(!_up)return;
    if(_f.st==0){var n=max(2,ceil(_f.len*lash/20)),px=_f.x,py=_f.y,ph=0;
        for(var i=1;i<=n;i++){var u=i/n,hump=sin(clamp((u-.55)/.45,0,1)*pi)*16,qx=lerp(_f.x,ex,u),qy=lerp(_f.y,ey,u);
            if(_w3)w3_up((px+qx)*.5,(py+qy)*.5);fm_pb();fm_bold(px,py-10-ph,qx,qy-10-hump,R,1,1);fm_pe();px=qx;py=qy;ph=hump;}
        if(_w3)w3_up(ex,ey);fm_glow(ex,ey-10,14,R[1],.6);fm_pb();fm_dot(ex,ey-10,R,3,1);fm_pe();return;}
    var m=clamp(round(_f.len/15),4,40);
    for(var i=0;i<m;i++){var u=(i+.5)/m,px=lerp(_f.x,_f.bx,u)+nx*(fm_h(i,sd)-.5)*6,py=lerp(_f.y,_f.by,u)+ny*(fm_h(i,sd)-.5)*6,h=(9+fm_h(i+20,sd)*9)*left*(_f.pulse<.2 ? 1.3-_f.pulse*1.5 : 1);
        if(_w3)w3_up(px,py);fm_pb();fm_fl_flame(px,py,h,R,_t,i+sd,left);fm_pe();}
}
/// Blitzschneise: while it waits, a thin bright line on the ground that grows clearer, with a spark running along it;
/// the strike: a wide lit band on the ground, a thick jagged bolt over it and bolts standing on the line.
function fm_st_draw_gash(_f,_t,_w3,_g,_up) {
    var C=fm_strahl_cfg(),R=fm_ramp(2),sd=_f.seed,tk=floor(_t*20);
    if(_f.st==0){var u=clamp(_f.t/C.gash_wait,0,1);
        if(_g){fm_pb();fm_line(_f.x,_f.y,_f.bx,_f.by,R[2],lerp(.35,.9,u));if(u>.6)fm_line(_f.x,_f.y+1,_f.bx,_f.by+1,R[1],(u-.6)/.4*.8);
            var run=frac(_t*1.6);for(var k=0;k<10;k++)fm_q(lerp(_f.x,_f.bx,run)-lengthdir_x(k*2,_f.aim),lerp(_f.y,_f.by,run)-lengthdir_y(k*2,_f.aim),R[k<3 ? 0 : 1],1-k/10);
            fm_pe();}
        return;}
    var fl=clamp(1-_f.pulse/.4,0,1),ww=_f.w*C.gash_w;
    if(_g){fm_glow((_f.x+_f.bx)*.5,(_f.y+_f.by)*.5,_f.len*.5,R[1],.3*fl);fm_pb();
        var nx=lengthdir_x(1,_f.aim+90),ny=lengthdir_y(1,_f.aim+90);
        for(var o=-ww;o<=ww;o+=2)fm_line(_f.x+nx*o,_f.y+ny*o,_f.bx+nx*o,_f.by+ny*o,R[abs(o)<ww*.4 ? 0 : (abs(o)<ww*.8 ? 1 : 2)],(abs(o)<ww*.4 ? .31 : .16)*fl);
        fm_pe();}
    if(!_up || fl<=0)return;
    fm_st_zag(_f.x,_f.y,_f.bx,_f.by,R,2,14,sd,tk,fl,_w3);
    var m=clamp(round(_f.len/60),3,12);
    for(var i=0;i<m;i++){var u=(i+.5)/m,px=lerp(_f.x,_f.bx,u),py=lerp(_f.y,_f.by,u);if(_w3)w3_up(px,py);fm_glow(px,py-20,18,R[1],.4*fl);fm_pb();fm_nv_bolt(px,py,60+fm_h(i,sd)*50,R,sd+i+tk,fl);fm_pe();}
}
/// Schnittwind: faint streaks on the ground along the line; every cut a bright crescent that races along it.
function fm_st_draw_cuts(_f,_t,_w3,_g,_up) {
    var C=fm_strahl_cfg(),R=fm_ramp(3),sd=_f.seed,a=fm_fade(_f,.02,.2),nx=lengthdir_x(1,_f.aim+90),ny=lengthdir_y(1,_f.aim+90);
    if(_g){fm_pb();
        for(var k=0;k<C.cut_n;k++){var cur=_f.fr[k];if(cur<=0)continue;var off=(fm_h(k,sd)-.5)*_f.w*1.6,x0=_f.x+nx*off,y0=_f.y+ny*off,fade=cur>=_f.len ? max(0,1-(_f.t-k*C.cut_gap-C.cut_fly)/.2) : 1,tl=min(cur,70);
            fm_line(x0+lengthdir_x(cur-tl,_f.aim),y0+lengthdir_y(cur-tl,_f.aim),x0+lengthdir_x(cur,_f.aim),y0+lengthdir_y(cur,_f.aim),R[2],.5*a*fade);}
        fm_pe();}
    if(!_up)return;
    for(var k=0;k<C.cut_n;k++){var cur=_f.fr[k];if(cur<=0 || cur>=_f.len)continue;var off=(fm_h(k,sd)-.5)*_f.w*1.6,px=_f.x+nx*off+lengthdir_x(cur,_f.aim),py=_f.y+ny*off+lengthdir_y(cur,_f.aim);
        if(_w3)w3_up(px,py);fm_pb();fm_st_crescent(px,py-11,_f.aim,9+_f.w*.5,R,a);fm_pe();}
}
/// Erdspalte: a black tear with ragged bright edges that runs along the line and gapes; rubble at its rims; as it
/// closes the tear shuts, a row of rock teeth stands up along it for a moment and dust flies.
function fm_st_draw_rift(_f,_t,_w3,_g,_up) {
    var C=fm_strahl_cfg(),R=fm_ramp(4),sd=_f.seed,front=min(1,_f.t/C.rift_open),shut=_f.st==1 ? clamp(_f.pulse/.12,0,1) : 0,a=fm_fade(_f,.01,.3),nx=lengthdir_x(1,_f.aim+90),ny=lengthdir_y(1,_f.aim+90),ww=_f.w+C.rift_w;
    if(_g){fm_pb();
        var n=ceil(_f.len*front/3);
        for(var i=0;i<=n;i++){var u=i/max(1,n)*front,cx=lerp(_f.x,_f.bx,u),cy=lerp(_f.y,_f.by,u),bulge=sin(clamp(u/max(.01,front),0,1)*pi)*.6+.4;
            var hw=max(0,(ww*.55*bulge+(fm_h(i,sd)-.5)*4)*(1-shut)),wb=(fm_h(i+500,sd)-.5)*3;
            if(hw>=1)fm_line(cx+nx*(wb-hw),cy+ny*(wb-hw),cx+nx*(wb+hw),cy+ny*(wb+hw),c_black,.35*a);
            fm_q(cx+nx*(wb-hw-1),cy+ny*(wb-hw-1),R[1],.35*a);fm_q(cx+nx*(wb+hw+1),cy+ny*(wb+hw+1),R[3],.35*a);
            if((i mod 3)==0){var rr=hw+3+fm_h(i+900,sd)*7,sg=fm_h(i+70,sd)<.5 ? -1 : 1;fm_q(cx+nx*sg*rr,cy+ny*sg*rr,R[2],.7*a);}}
        if(_f.st==1 && _f.pulse<.35){var u2=_f.pulse/.35;for(var o=-1;o<=1;o+=2)fm_line(_f.x+nx*o*u2*(ww+14),_f.y+ny*o*u2*(ww+14),_f.bx+nx*o*u2*(ww+14),_f.by+ny*o*u2*(ww+14),R[1],(1-u2)*.8);}
        fm_pe();}
    if(!_up)return;
    if(_f.st==1 && _f.pulse<.4){var p=_f.pulse,th=p<.08 ? p/.08 : max(0,1-(p-.08)/.32),m=clamp(round(_f.len/16),4,34),L=[];
        for(var i=0;i<m;i++){var u=(i+.5)/m;array_push(L,[lerp(_f.x,_f.bx,u)+nx*(fm_h(i,sd)-.5)*8,lerp(_f.y,_f.by,u)+ny*(fm_h(i,sd)-.5)*8,fm_h(i+33,sd)]);}
        array_sort(L,function(_p,_q){return _p[1]-_q[1];});
        for(var i=0;i<m;i++){var q=L[i];if(_w3)w3_up(q[0],q[1]);fm_pb();fm_nv_rock(q[0],q[1],(10+q[2]*12)*th,R,a);
            for(var k=0;k<2;k++){var hh=fm_h(k+i*3,sd);fm_q(q[0]+(hh-.5)*14,q[1]-6-p*(60+hh*50)+p*p*150,R[k==0 ? 1 : 2],(1-p/.4)*a);}
            fm_pe();}
        return;}
    if(_f.st!=0)return;
    var m2=clamp(round(_f.len*front/26),2,22);
    for(var i=0;i<m2;i++){var u=(i+.5)/m2*front,sg=(i mod 2)==0 ? -1 : 1,px=lerp(_f.x,_f.bx,u)+nx*sg*(ww*.6+3),py=lerp(_f.y,_f.by,u)+ny*sg*(ww*.6+3);
        if(_w3)w3_up(px,py);fm_pb();fm_nv_rock(px,py,4+fm_h(i,sd)*5,R,a);fm_pe();}
}
/// Spiegelstrahl: every piece a bright beam with its glow on the ground; where it meets the edge of the picture a
/// star flashes.
function fm_st_draw_mirror(_f,_t,_w3,_g,_up) {
    var C=fm_strahl_cfg(),R=fm_ramp(5),w=_f.wide ? 2 : 1;
    for(var k=0;k<_f.done;k++){var s=_f.segs[k],age=_f.t-k*C.mir_gap,a=clamp(1-(age-.12)/(C.mir_s-.12),0,1);if(a<=0)continue;
        if(_g){fm_pb();fm_line(s[0],s[1],s[2],s[3],R[2],.6*a);fm_line(s[0],s[1]+1,s[2],s[3]+1,R[3],.4*a);fm_ring(s[2],s[3],4+age*40,R[1],a);fm_pe();}
        if(!_up)continue;
        fm_st_beam(s[0],s[1],s[2],s[3],R,w,12,a,_w3);
        if(_w3)w3_up(s[2],s[3]);fm_glow(s[2],s[3]-12,16,R[1],.6*a);fm_pb();fm_gs_star(s[2],s[3]-12,R,clamp(age/C.mir_s,0,1));fm_pe();}
}
/// Schnitter: a dark track on the ground behind the scythe; the scythe itself a wide dark crescent with a bright
/// edge that runs along the line; a small dark sign hovers over everyone it has cursed.
function fm_st_draw_reap(_f,_t,_w3,_g,_up) {
    var C=fm_strahl_cfg(),R=fm_ramp(6),run=min(1,_f.t/C.reap_sweep),ex=lerp(_f.x,_f.bx,run),ey=lerp(_f.y,_f.by,run),fade=clamp(1-(_f.t-C.reap_sweep)/.35,0,1);
    if(_g && fade>0){fm_pb();fm_line(_f.x,_f.y,ex,ey,c_black,.5*fade);fm_line(_f.x,_f.y+1,ex,ey+1,R[3],.5*fade);
        for(var i=0;i<round(_f.len*.15*run);i++){var u=fm_h(i,_f.seed),px=lerp(_f.x,ex,u)+(fm_h(i+30,_f.seed)-.5)*(_f.w*2+10),py=lerp(_f.y,ey,u)+(fm_h(i+60,_f.seed)-.5)*(_f.w*2+10);fm_q(px,py-_f.t*14*fm_h(i+90,_f.seed),R[2],.7*fade);}
        fm_pe();}
    if(!_up)return;
    if(_f.st==0){if(_w3)w3_up(ex,ey);fm_glow(ex,ey-14,22,R[2],.4);fm_pb();fm_st_crescent(ex,ey-14,_f.aim,20+_f.w,R,1);fm_st_crescent(ex-lengthdir_x(3,_f.aim),ey-14-lengthdir_y(3,_f.aim),_f.aim,17+_f.w,[R[3],R[3],c_black,c_black],.8);fm_pe();}
    for(var i=0;i<array_length(_f.cursed);i++){var e=_f.cursed[i];if(!instance_exists(e))continue;
        if(_w3)w3_up(e.x,e.y);fm_pb();fm_ws_diamond(e.x,fm_head_y(e)+round(sin(_t*4+i)*2),R,clamp((e.fm_reap_until-global.round_seconds)/.4,0,1));fm_pe();}
}
