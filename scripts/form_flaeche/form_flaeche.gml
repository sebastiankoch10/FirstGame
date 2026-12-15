/// K62, form Flaeche (user 12.12.2026, docs/Design/Formen & Elemente.md 3 "Flaeche", concept board 07_flaeche.png): a
/// piece of ground becomes the weapon. Seven abilities of their own share the budget of the form (catalog: damage D
/// every half second for the duration, the radius, area x 1.8 from rank 6) and spend it differently:
///   Dornenfeld (407, steel)     spikes thrust every half second: D to all inside
///   Flaechenbrand (660, fire)   D every half second and a burn; who dies in the fire leaves a new, smaller fire
///   Winterkreis (661, ice)      frost walks from the rim inward, harms and slows; at the end a heavy hit, normal enemies freeze
///   Spannungsfeld (662, bolt)   sparks between all enemies inside: the more stand in it, the more damage for each
///   Windkaefig (663, wind)      a wall of circling wind: normal enemies cannot cross it, who touches it is hit
///   Treibsand (664, earth)      normal enemies sink and hardly move; at the end the sand closes with a heavy blow
///   Abgrund (666, dark)         a pit harms all inside and swallows weak normal enemies; each one makes it larger
/// Licht is Sonnenurteil (118, scripts/spell_v2). First values, untested (fm_flaeche_cfg). Bosses are never held,
/// frozen, swallowed or staggered. Each hit marks the element (rx_mark through apply_attack_damage); the shared element
/// extras of the forms (fm_el_hit) are not added. Look: technique "Kern mit Schwarm" (scripts/forms) in three layers:
/// the ground part flat under the figures, bodies upright (spikes, flames, crystals, the wall), loose pixels above.
function fm_flaeche_cfg() {
    static c={tick:.5,
        fire_burn_s:3,fire_burn_part:.12,fire_child_r:.7,fire_gens:2,fire_children:8,fire_gap:.45,
        ice_part:.5,ice_chill:.6,ice_chill_boss:.85,ice_chill_s:1,ice_final:3,ice_freeze_s:2,ice_lock:4.5,ice_linger:.7,
        bolt_part:.25,bolt_cap:5,bolt_shock_s:.4,
        wind_part:.5,wind_band:10,wind_gap:8,
        sand_slow:.3,sand_final:6,sand_stagger:.5,sand_linger:.5,
        pit_r0:.6,pit_r1:1.2,pit_grow:6,pit_part:.75,pit_weak:1.5,pit_pull:.35};
    return c;
}
/// Casts the Flaeche of ability _sid at (_x,_y) (fm_cast). _el: element of the entry (-1 steel). Returns the sound cue.
function fm_flaeche_cast(_sid,_el,_x,_y,_v,_lv) {
    var C=fm_flaeche_cfg(),mode=fm_own(_sid) ? _el : -1; // the form with a foreign element (tests, older states) stays the Dornenfeld in that colour
    var f=fm_fx_add({kind:"flaeche",mode:mode,x:_x,y:_y,r:_v.radius,r0:_v.radius,dr:_v.radius,dmg:_v.damage,sid:_sid,lv:_lv,tick:C.tick,next:.1,hold:_v.duration,dur:_v.duration,el:_el,ticks:0,pulse:9,done:false});
    switch(mode) {
        case 0:f.gen=0;f.rootf=f;f.kids=0;return "fireball";
        case 1:f.dur=f.hold+C.ice_linger;return "ice";
        case 2:f.arcs=[];return "lightning";
        case 3:return "nova_cast";
        case 4:f.dur=f.hold+C.sand_linger;f.sunk=[];return "heavy_ring";
        case 6:f.r=_v.radius*C.pit_r0;f.dr=f.r;f.eaten=0;f.pull_t=0;f.gulp=9;return "skill_114";
    }
    return "magic_hit";
}
/// Ice slows: the stronger of two slows stays.
function fm_fl_chill(_e,_C) {
    _e.slow_factor=min(_e.slow_time>0 ? _e.slow_factor : 1,boss_is_actor(_e) ? _C.ice_chill_boss : _C.ice_chill);
    _e.slow_time=max(_e.slow_time,round(_C.ice_chill_s*room_speed));
}
/// One simulation step of a Flaeche (fm_fx_step). pulse counts the time since its last hit, for the pictures.
function fm_flaeche_step(_f,_dt) {
    var C=fm_flaeche_cfg(),cx=_f.x,cy=_f.y-10,now=global.round_seconds,pl=ObjectPlayer,fx0=_f.x,fy0=_f.y,rr=_f.r,alive=_f.age<_f.dur-.1;
    _f.pulse+=_dt;_f.next-=_dt;
    switch(_f.mode) {
        case 0: // Flaechenbrand: overlapping fires of one spreading blaze burn as one (an enemy takes one hit per half second)
            if(_f.next<=0 && alive){_f.next+=_f.tick;_f.pulse=0;_f.ticks++;
                var T=spell_targets(cx,cy,rr);
                for(var i=0;i<array_length(T);i++){var e=T[i];
                    if(variable_instance_exists(e,"fm_fire_t") && abs(now-e.fm_fire_t)<C.fire_gap)continue;
                    e.fm_fire_t=now;
                    if(spell_v2_hit(e,_f.dmg,_f.sid,_f.lv) && instance_exists(e)){e.burn_time=max(e.burn_time,round(C.fire_burn_s*room_speed));e.burn_dps=max(e.burn_dps,_f.dmg*C.fire_burn_part);e.burn_spell_id=_f.sid;e.burn_quiet=true;}}}
            light_own(fx0,fy0,rr*1.3,fm_col(0,1),.4,.12);break;
        case 1:{ // Winterkreis: the frost has reached radius fr; the band outside it harms and slows
            if(_f.done)break;
            var fr=rr*clamp(1-_f.age/_f.hold,0,1);
            if(_f.next<=0 && _f.age<_f.hold-.1){_f.next+=_f.tick;_f.ticks++;
                var T=spell_targets(cx,cy,rr);
                for(var i=0;i<array_length(T);i++){var e=T[i];if(point_distance(e.x,e.y,fx0,fy0)<fr-e.contact_radius)continue;
                    if(spell_v2_hit(e,max(1,_f.dmg*C.ice_part),_f.sid,_f.lv) && instance_exists(e))fm_fl_chill(e,C);}}
            if(_f.age>=_f.hold){_f.done=true;_f.pulse=0; // the circle is closed: heavy hit, normal enemies freeze
                var T=spell_targets(cx,cy,rr);
                for(var i=0;i<array_length(T);i++){var e=T[i];
                    if(!spell_v2_hit(e,_f.dmg*C.ice_final,_f.sid,_f.lv) || !instance_exists(e) || e.hp<=0)continue;
                    fm_fl_chill(e,C);
                    if(boss_is_actor(e) || (variable_instance_exists(e,"elem_freeze_lock") && now<e.elem_freeze_lock))continue;
                    e.elem_frozen_until=now+C.ice_freeze_s;e.elem_freeze_lock=now+C.ice_lock;e.hit_stun=max(e.hit_stun,C.ice_freeze_s);}
                fg_sfx("e_ice_hit");light_own(fx0,fy0,rr*1.5,fm_col(1,1),.9,.3);}
            else light_own(fx0,fy0,rr*1.3,fm_col(1,1),.3,.12);
            break;}
        case 2: // Spannungsfeld: one hit for each, as strong as the number of enemies in the field
            if(_f.next<=0 && alive){_f.next+=_f.tick;_f.pulse=0;
                var T=spell_targets(cx,cy,rr),n=array_length(T),hit=max(1,_f.dmg*C.bolt_part*min(n,C.bolt_cap));
                _f.arcs=[];
                for(var i=0;i<min(n,12);i++){var e=T[i]; // the picture: every enemy sparks to another one (a lone one to the ground)
                    if(n>1){var o=T[(i+1+((_f.ticks*3+i*2) mod (n-1))) mod n];array_push(_f.arcs,[e.x,e.y,o.x,o.y]);}
                    else array_push(_f.arcs,[fx0+lengthdir_x(rr*.5,_f.ticks*97),fy0+lengthdir_y(rr*.5,_f.ticks*97)+12,e.x,e.y]);}
                for(var i=0;i<n;i++){var e=T[i];if(spell_v2_hit(e,hit,_f.sid,_f.lv) && instance_exists(e))e.shock_time=max(e.shock_time,round(C.bolt_shock_s*room_speed));}
                _f.ticks++;}
            light_own(fx0,fy0,rr*1.3,fm_col(2,1),_f.pulse<.15 ? .6 : .3,.12);break;
        case 3:{ // Windkaefig: who is inside stays inside, who is outside stays outside (the side an enemy has when the cage first meets it)
            var tick=_f.next<=0 && alive;if(tick){_f.next+=_f.tick;_f.ticks++;}
            var tag=_f.seed+1,gap=C.wind_gap,band=C.wind_band,H=[];
            with(ObjectMonster) {
                if(hp<=0)continue;
                var dd=point_distance(x,y,fx0,fy0);if(dd>rr+70)continue;
                if(!boss_is_actor(id)) { // a boss is never held (the second twin witch is an ObjectMonster), the wall hits it all the same
                    if(!variable_instance_exists(id,"fm_cage") || fm_cage!=tag){fm_cage=tag;fm_cage_in=dd<rr;}
                    var lim=fm_cage_in ? rr-gap : rr+gap;
                    if(alive && (fm_cage_in ? dd>lim : dd<lim)) {
                        var ca=dd>.01 ? point_direction(fx0,fy0,x,y) : 0,nx=fx0+lengthdir_x(lim,ca),ny=fy0+lengthdir_y(lim,ca);
                        if(!scenery_point_blocked(nx,ny,contact_radius)){x=nx;y=ny;}
                        dd=lim;}
                }
                if(tick && abs(dd-rr)<=band+contact_radius)array_push(H,id);
            }
            if(tick)with(ObjectBossMonster)if(hp>0 && abs(point_distance(x,y,fx0,fy0)-rr)<=band+contact_radius)array_push(H,id); // a boss walks through and is hit
            for(var i=0;i<array_length(H);i++)spell_v2_hit(H[i],max(1,_f.dmg*C.wind_part),_f.sid,_f.lv);
            if(array_length(H)>0)_f.pulse=0;
            light_own(fx0,fy0,rr*1.3,fm_col(3,1),.25,.12);break;}
        case 4:{ // Treibsand: who stands in it keeps only a part of every step (not slow_time: that means frost all over the game)
            if(_f.done)break;
            var S=[],k1=C.sand_slow,sn=fm_state().stepn;
            with(ObjectMonster)if(hp>0 && point_distance(x,y,fx0,fy0)<=rr && !boss_is_actor(id)) { // its feet stand in the sand
                if(array_length(S)<40)array_push(S,id);
                if(variable_instance_exists(id,"fm_sand_n")){
                    if(fm_sand_n==sn)continue; // another Treibsand holds it in this step already
                    if(fm_sand_n==sn-1){x=fm_sand_x+(x-fm_sand_x)*k1;y=fm_sand_y+(y-fm_sand_y)*k1;}}
                fm_sand_n=sn;fm_sand_x=x;fm_sand_y=y;
            }
            _f.sunk=S; // for the picture: heaps of sand over their feet
            if(_f.age>=_f.hold){_f.done=true;_f.pulse=0;_f.sunk=[]; // the sand closes
                var T=spell_targets(cx,cy,rr);
                for(var i=0;i<array_length(T);i++){var e=T[i];if(spell_v2_hit(e,_f.dmg*C.sand_final,_f.sid,_f.lv) && instance_exists(e) && !boss_is_actor(e))e.hit_stun=max(e.hit_stun,C.sand_stagger);}
                fg_sfx("e_earth_big");light_own(fx0,fy0,rr*1.4,fm_col(4,1),.8,.25);}
            else light_own(fx0,fy0,rr*1.3,fm_col(4,1),.25,.12);
            break;}
        case 6:{ // Abgrund: no light of its own
            _f.gulp+=_dt;_f.dr+=(_f.r-_f.dr)*min(1,_dt*9);
            if(_f.next<=0 && alive){_f.next+=_f.tick;_f.pulse=0;_f.ticks++;spell_v2_area(cx,cy,rr,max(1,_f.dmg*C.pit_part),_f.sid,_f.lv);}
            var tag=_f.seed+1,weak=_f.dmg*C.pit_weak,G=[],pull=C.pit_pull;
            _f.pull_t-=_dt;
            if(_f.pull_t<=0 && _f.age<_f.dur-pull-.15){_f.pull_t=.12; // weak normal enemies inside lose their footing
                with(ObjectMonster)if(hp>0 && hp<=weak && point_distance(x,y,fx0,fy0)<=rr && !(variable_instance_exists(id,"fm_pit_until") && now<fm_pit_until)
                    && !boss_is_actor(id) && !elite_is(id) && !(variable_instance_exists(id,"troom_dummy") && troom_dummy)){fm_pit=tag;fm_pit_t=0;fm_pit_until=now+pull+.3;}}
            with(ObjectMonster)if(hp>0 && variable_instance_exists(id,"fm_pit") && fm_pit==tag) { // ... slide to the middle and are gone
                fm_pit_t+=_dt;hit_stun=max(hit_stun,.1);
                var dd=point_distance(x,y,fx0,fy0),stp=min(dd,_f.r0/pull*_dt);
                if(dd>.01){var pa=point_direction(x,y,fx0,fy0);x+=lengthdir_x(stp,pa);y+=lengthdir_y(stp,pa);}
                if(dd<=6 || fm_pit_t>=pull+.1)array_push(G,id);
            }
            for(var i=0;i<array_length(G);i++){var e=G[i];e.fm_pit=0;
                if(apply_attack_damage(e,e.hp*4+1,pl,_f.sid) && e.hp<=0){e.fm_swallowed=true;_f.eaten++;_f.r=min(_f.r0*C.pit_r1,_f.r+C.pit_grow);_f.gulp=0;}} // swallowed: no body stays behind (ObjectMonster Step)
            break;}
        default: // Dornenfeld
            if(_f.next<=0 && alive){_f.next+=_f.tick;_f.pulse=0;_f.ticks++;spell_v2_area(cx,cy,rr,_f.dmg,_f.sid,_f.lv);}
            light_own(fx0,fy0,rr*1.3,fm_col(_f.el,1),.35,.12);break;
    }
}
/// An enemy died (fm_on_death): inside a fire of the Flaechenbrand it leaves a new, smaller fire. A blaze has at most
/// fire_gens generations and fire_children new fires per cast; no new fire where a young one of it burns already.
function fm_flaeche_death(_e) {
    if(!variable_global_exists("fm") || !is_struct(global.fm) || boss_is_actor(_e))return;
    var S=global.fm,C=fm_flaeche_cfg(),n=array_length(S.fx),best=undefined;
    for(var i=0;i<n;i++){var f=S.fx[i];
        if(f.kind!="flaeche" || f.mode!=0 || f.gen>=C.fire_gens || f.age>=f.dur-.1)continue;
        if(point_distance(_e.x,_e.y,f.x,f.y)>f.r+_e.contact_radius)continue;
        if(is_undefined(best) || f.gen<best.gen)best=f;}
    if(is_undefined(best))return;
    var root=best.rootf,r=best.r*C.fire_child_r;if(root.kids>=C.fire_children)return;
    for(var i=0;i<n;i++){var f=S.fx[i];if(f.kind=="flaeche" && f.mode==0 && f.gen>0 && f.rootf==root && point_distance(_e.x,_e.y,f.x,f.y)<r*.6)return;}
    root.kids++;
    fm_fx_add({kind:"flaeche",mode:0,x:_e.x,y:_e.y,r:r,r0:r,dr:r,dmg:best.dmg,sid:best.sid,lv:best.lv,tick:C.tick,next:.25,hold:best.hold,dur:best.hold,el:0,ticks:0,pulse:9,done:false,gen:best.gen+1,rootf:root,kids:0});
    light_own(_e.x,_e.y,r*1.6,fm_col(0,1),.7,.2);
}
/// Lines of the abilities for cards and tooltips (fm_values_text): the numbers behind "Schaden pro Treffer".
function fm_flaeche_text(_sid,_v) {
    var C=fm_flaeche_cfg(),d=GetSpellData(_sid),el=fm_own(_sid) ? d.form_el : -1,D=_v.damage,out="\nWirkdauer: "+string_format(_v.duration,0,1)+" Sekunden";
    switch(el) {
        case 0:out+="\nBrand: "+string(max(1,round(D*C.fire_burn_part)))+" je Sekunde, "+string(C.fire_burn_s)+" Sekunden | Neue Feuer: hoechstens "+string(C.fire_children)+" je Wurf";break;
        case 1:out+="\nFrost: "+string(max(1,round(D*C.ice_part)))+" je halbe Sekunde | Am Ende: "+string(round(D*C.ice_final))+", Eis "+string_format(C.ice_freeze_s,0,1)+" Sekunden";break;
        case 2:out+="\nJe Gegner im Feld: "+string(max(1,round(D*C.bolt_part)))+" fuer jeden, hoechstens "+string(round(D*C.bolt_part*C.bolt_cap))+" | Treffer: alle halbe Sekunde";break;
        case 3:out+="\nMauer: "+string(max(1,round(D*C.wind_part)))+" je halbe Sekunde bei Beruehrung";break;
        case 4:out+="\nKein Schaden im Sand | Am Ende: "+string(round(D*C.sand_final))+", Gegner taumeln";break;
        case 6:out+="\nSchaden: "+string(max(1,round(D*C.pit_part)))+" je halbe Sekunde | Verschlingt normale Gegner unter "+string(round(D*C.pit_weak))+" Leben";break;
        default:out+="\nTreffer: alle halbe Sekunde";break;
    }
    return out;
}

// ---------------- pictures ----------------
/// Places in a field from far to near, so that nearer bodies overlap farther ones: [dx, dy, hash, ring].
function fm_fl_sort(_L) {array_sort(_L,function(_p,_q){return _p[1]-_q[1];});return _L;}
/// Scattered places within _r0.._r (flames).
function fm_fl_spots(_n,_r,_seed,_r0=0) {
    var L=[];for(var i=0;i<_n;i++){var ang=fm_h(i+400,_seed)*360,rr=lerp(_r0,_r,sqrt(fm_h(i+500,_seed)));array_push(L,[round(lengthdir_x(rr,ang)),round(lengthdir_y(rr,ang)),fm_h(i+600,_seed),0]);}
    return fm_fl_sort(L);
}
/// Places on rings _gap apart, the middle first (spikes): six more on every ring outward.
function fm_fl_rings(_r,_gap,_seed) {
    var L=[[0,0,fm_h(0,_seed),0]];
    for(var q=1;q*_gap<_r-6;q++){var n=q*6;for(var i=0;i<n;i++){var ang=i*360/n+q*17+fm_h(q,_seed)*40;array_push(L,[round(lengthdir_x(q*_gap,ang)),round(lengthdir_y(q*_gap,ang)),fm_h(i+q*31,_seed),q]);}}
    return fm_fl_sort(L);
}
/// One steel spike standing at (_x,_y), _h pixels high: steel body, a bright edge to the left, a dark one to the right.
/// _glint: the flash of its tip as it thrusts (inside fm_pb/fm_pe).
function fm_fl_spike(_x,_y,_h,_R,_a,_glint) {
    var h=round(_h);if(h<1)return;var w0=clamp(round(h/7),1,4);
    fm_run(_x-w0-1,_x+w0+1,_y+1,_R[3],.55*_a);
    for(var j=0;j<h;j++){var w=round(w0*power(1-j/h,.8)),yy=_y-j;
        if(w<=0){fm_q(_x,yy,_R[j>=h-2 ? 0 : 1],_a);continue;}
        fm_run(_x-w,_x+w,yy,_R[2],_a);fm_q(_x-w,yy,_R[1],_a);if(w>=2)fm_q(_x-w+1,yy,_R[0],_a);fm_q(_x+w,yy,_R[3],_a);}
    if(_glint>0){fm_q(_x-1,_y-h,_R[0],_glint);fm_q(_x+1,_y-h,_R[0],_glint);fm_q(_x,_y-h-1,_R[0],_glint);fm_q(_x,_y-h-2,_R[1],_glint*.7);fm_q(_x-2,_y-h,_R[1],_glint*.6);fm_q(_x+2,_y-h,_R[1],_glint*.6);}
}
/// One tongue of flame standing at (_x,_y): _h pixels high, swaying with time _t (hash _s). Inside fm_pb/fm_pe.
function fm_fl_flame(_x,_y,_h,_R,_t,_s,_a) {
    var h=round(_h);if(h<2)return;
    for(var j=0;j<h;j++){var u=j/h,w=round((1-u)*(1-u*.3)*(2+h*.08)),sx=round(sin(_t*9+_s*37+j*.45)*u*2.2),yy=_y-j;
        if(w<=0){fm_q(_x+sx,yy,_R[2],(1-u*.5)*_a);continue;}
        fm_run(_x+sx-w,_x+sx+w,yy,_R[2],_a);
        if(w>=2)fm_run(_x+sx-w+1,_x+sx+w-1,yy,_R[1],_a);
        if(w>=3 || (w==2 && u<.45))fm_run(_x+sx-max(0,w-2),_x+sx+max(0,w-2),yy,_R[0],_a);}
    for(var i=0;i<3;i++){var life=frac(_s*5.3+i*.37+_t*1.4);fm_q(_x+sin(_s*11+i*2.1+_t*5)*3,_y-h-life*9,_R[life<.5 ? 1 : 2],(1-life)*_a);}
}
/// One ice crystal standing at (_x,_y), _h high: a slanted blade with a bright edge. Inside fm_pb/fm_pe.
function fm_fl_shard(_x,_y,_h,_R,_s,_a) {
    var h=round(_h);if(h<2)return;var lean=_s<.5 ? -1 : 1,w0=h>=15 ? 3 : 2;
    fm_run(_x-w0,_x+w0,_y+1,_R[3],.5*_a);
    for(var j=0;j<h;j++){var u=j/h,w=round(u<.3 ? lerp(1,w0,u/.3) : w0*(1-(u-.3)/.7)),sx=round(lean*u*h*.18),yy=_y-j;
        if(w<=0){fm_q(_x+sx,yy,_R[0],_a);continue;}
        fm_run(_x+sx-w,_x+sx+w,yy,_R[2],_a);fm_q(_x+sx-w,yy,_R[1],_a);fm_q(_x+sx-w+1,yy,_R[0],_a);if(w>=3)fm_q(_x+sx+w,yy,_R[3],.8*_a);}
}
/// A heap of sand over the feet of a sunk enemy at (_x,_y). Inside fm_pb/fm_pe.
function fm_fl_heap(_x,_y,_R,_a) {
    fm_run(_x-17,_x+17,_y+4,_R[3],.6*_a);fm_run(_x-16,_x+16,_y+3,_R[3],_a);
    for(var j=0;j<13;j++){var w=round(16*power(1-j/13,.7));fm_run(_x-w,_x+w,_y+2-j,j>=9 ? _R[1] : _R[2],_a);if(j<9)fm_q(_x+w,_y+2-j,_R[3],_a);if(j<9 && w>3)fm_q(_x-w,_y+2-j,_R[1],_a);}
    fm_q(_x-6,_y-1,_R[3],_a);fm_q(_x+4,_y-3,_R[3],_a);fm_q(_x+9,_y,_R[1],_a);fm_q(_x-10,_y,_R[1],_a);fm_q(_x-2,_y-6,_R[3],_a);fm_q(_x+2,_y-8,_R[0],_a);
}
/// Draws one Flaeche (fm_fx_draw). _L: 0 the ground parts (3D: under the figures), 1 the upright parts, 2 both (2D).
function fm_flaeche_draw(_f,_t,_w3,_L) {
    if(s3d_form(_f,_w3,_L))return;
    var g=_L!=1,up=_L!=0,a=fm_fade(_f,.12,.3);
    switch(_f.mode) {
        case 0:fm_fl_draw_fire(_f,_t,_w3,g,up,a);break;
        case 1:fm_fl_draw_ice(_f,_t,_w3,g,up,a);break;
        case 2:fm_fl_draw_bolt(_f,_t,_w3,g,up,a);break;
        case 3:fm_fl_draw_wind(_f,_t,_w3,g,up,a);break;
        case 4:fm_fl_draw_sand(_f,_t,_w3,g,up,a);break;
        case 6:fm_fl_draw_dark(_f,_t,_w3,g,up,a);break;
        default:fm_fl_draw_steel(_f,_t,_w3,g,up,a);break;
    }
    if(_w3)w3_ground();
}
/// Dornenfeld: a dark sheet with grit and a rim; spikes on rings that thrust with every hit (a wave from the middle
/// outward), sink back to stubs and throw splinters.
function fm_fl_draw_steel(_f,_t,_w3,_g,_up,_a) {
    var R=fm_ramp(_f.el),cx=_f.x,cy=_f.y,r=_f.r,sd=_f.seed;
    if(_g){fm_pb();fm_disc(cx,cy,r,merge_colour(R[3],c_black,.65),.4*_a);
        var st=r>120 ? 5 : 3;for(var yy=-floor(r/st)*st;yy<=r;yy+=st)for(var xx=-floor(r/st)*st;xx<=r;xx+=st)if(((xx+yy) div st) mod 3==0 && xx*xx+yy*yy<r*r*.93)fm_q(cx+xx,cy+yy,R[2],.4*_a);
        fm_ring(cx,cy,r,R[0],_a);fm_ring(cx,cy,r+1,R[2],_a);fm_pe();}
    if(!_up)return;
    if(!variable_struct_exists(_f,"spots"))_f.spots=fm_fl_rings(r,r>120 ? 40 : 30,sd);
    var L=_f.spots;
    for(var i=0;i<array_length(L);i++){var s=L[i],px=cx+s[0],py=cy+s[1],p=_f.pulse-s[3]*.016;
        var th=p<0 ? .25 : (p<.06 ? .25+.75*p/.06 : (p<.22 ? 1 : max(.25,1-(p-.22)/.18*.75))),h=(28+floor(s[2]*3)*6)*th*_a;
        if(_w3)w3_up(px,py);fm_pb();fm_fl_spike(px,py,h,R,_a,(p>=0 && p<.14) ? 1-p/.14 : 0);
        if(p>=0 && p<.3)for(var k=0;k<3;k++){var hh=fm_h(k+i*3,sd+_f.ticks);fm_q(px+(hh-.5)*16,py-h-2-p*(40+hh*40)+p*p*90,R[k==0 ? 0 : 1],(1-p/.3)*_a);}
        if(_f.el>=0 && (i mod 3)==0)fm_swarm([px-3,py-h,px+3,py-h*.5,px,py-2],px,py-h*.5,_f.el,_t,.8*_a,sd+i,0);
        fm_pe();}
}
/// Flaechenbrand: scorched ground with embers, thicker at its edge; tongues of flame stand in it and leap with every hit.
/// A new fire starts with a ring that runs out from the place of the dead enemy.
function fm_fl_draw_fire(_f,_t,_w3,_g,_up,_a) {
    var R=fm_ramp(0),cx=_f.x,cy=_f.y,sd=_f.seed,grow=clamp(_f.age/.25,0,1),r=_f.r*grow;
    if(_g){fm_glow(cx,cy,r*.95,R[2],.24*_a);fm_glow(cx,cy,r*.5,R[1],.14*_a);fm_pb();fm_disc(cx,cy,r,R[3],.3*_a);
        var tk=floor(_t*10);
        for(var i=0;i<round(r*1.8);i++){var ang=fm_h(i,sd)*360,rr=r*sqrt(fm_h(i+200,sd))*.95,fl=fm_h(i,sd+tk*.013);var ex=cx+lengthdir_x(rr,ang),ey=cy+lengthdir_y(rr,ang);fm_q(ex,ey,R[fl<.3 ? 0 : (fl<.7 ? 1 : 2)],(.45+.55*fl)*_a);if(fl<.5)fm_q(ex+1,ey,R[2],.6*_a);}
        for(var i=0;i<round(r*1.1);i++){var ang=fm_h(i+900,sd)*360,fl=fm_h(i,sd+tk*.017);fm_q(cx+lengthdir_x(r-fm_h(i+950,sd)*3,ang),cy+lengthdir_y(r-fm_h(i+950,sd)*3,ang),R[fl<.4 ? 1 : 2],(.4+.5*fl)*_a);} // embers mark the edge
        if(_f.age<.3){var u=_f.age/.3;fm_ring(cx,cy,_f.r*(.3+.7*u),R[0],1-u);fm_ring(cx,cy,_f.r*(.3+.7*u)+1,R[1],1-u);}
        fm_pe();}
    if(!_up)return;
    if(!variable_struct_exists(_f,"spots"))_f.spots=fm_fl_spots(clamp(round(_f.r*_f.r/(_f.gen>0 ? 520 : 380)),6,30),_f.r*.86,sd); // fewer flames in the fires that spread (up to nine burn at once)
    var L=_f.spots,leap=_f.pulse<.2 ? 7*(1-_f.pulse/.2) : 0;
    for(var i=0;i<array_length(L);i++){var s=L[i],px=cx+round(s[0]*grow),py=cy+round(s[1]*grow);
        if(_w3)w3_up(px,py);fm_pb();fm_fl_flame(px,py,(15+s[2]*14+leap)*grow*_a*(.85+.15*sin(_t*6+i*1.7)),R,_t,s[2]+i,_a);fm_pe();}
}
/// Winterkreis: the frosted band from the rim to the front, the front with teeth of ice, crystals that rise where the
/// frost has passed. As it closes the whole circle flashes and the crystals stand tall.
function fm_fl_draw_ice(_f,_t,_w3,_g,_up,_a) {
    var R=fm_ramp(1),cx=_f.x,cy=_f.y,r=_f.r,sd=_f.seed,fr=r*clamp(1-_f.age/_f.hold,0,1),snap=_f.done ? _f.pulse : -1,P=[];
    if(_g){fm_pb();
        for(var yy=-floor(r);yy<=floor(r);yy++){var w=floor(sqrt(max(0,r*r-yy*yy))),wi=abs(yy)<fr ? floor(sqrt(fr*fr-yy*yy)) : -1;
            if(wi<0)fm_run(cx-w,cx+w,cy+yy,R[2],.34*_a);else{fm_run(cx-w,cx-wi-1,cy+yy,R[2],.34*_a);fm_run(cx+wi+1,cx+w,cy+yy,R[2],.34*_a);}}
        for(var i=0;i<round(r*2.2);i++){var ang=fm_h(i,sd)*360,rr=r*sqrt(fm_h(i+300,sd));if(rr<fr)continue; // rime on the pixel grid of ice
            var px=cx+round(lengthdir_x(rr,ang)/2)*2,py=cy+round(lengthdir_y(rr,ang)/2)*2,tw=frac(fm_h(i+77,sd)+_t*.7);
            fm_q(px,py,R[tw<.2 ? 0 : 1],(.45+.5*fm_h(i+9,sd))*_a);if(i<70)array_push(P,px,py);}
        fm_ring(cx,cy,r,R[0],_a);fm_ring(cx,cy,r+1,R[1],.8*_a);
        if(_f.age<.4){var u0=_f.age/.4;for(var i=0;i<round(r*1.2);i++){var ang=fm_h(i+500,sd)*360,rr=r-fm_h(i+560,sd)*r*.12*u0;fm_q(cx+lengthdir_x(rr,ang),cy+lengthdir_y(rr,ang),R[fm_h(i+7,sd)<.4 ? 0 : 1],(1-u0)*_a);}} // the first breath of frost at the rim
        if(fr>2){fm_ring(cx,cy,fr,R[0],_a);fm_ring(cx,cy,fr+1,R[1],.9*_a);
            var n=max(8,round(fr*.5));for(var i=0;i<n;i++){var ang=i*360/n+fm_h(i,sd)*12,len=2+floor(fm_h(i+40,sd)*4);
                for(var s=1;s<=len;s++)fm_q(cx+lengthdir_x(fr-s,ang),cy+lengthdir_y(fr-s,ang),R[s<=1 ? 0 : 1],(1-s/(len+1))*_a);}}
        if(snap>=0 && snap<.35){var u=snap/.35;fm_disc(cx,cy,r,R[0],.6*(1-u));fm_ring(cx,cy,r*(1+.18*u),R[0],1-u);fm_ring(cx,cy,r*(1+.18*u)+1,R[1],1-u);}
        if(array_length(P)>0)fm_swarm(P,cx,cy,1,_t,.7*_a,sd);
        fm_pe();}
    if(!_up)return;
    if(!variable_struct_exists(_f,"spots")){var L0=[],rings=[[.94,max(9,round(r*.2))],[.72,max(7,round(r*.15))],[.48,max(5,round(r*.1))],[.22,5]];
        for(var q=0;q<4;q++)for(var i=0;i<rings[q][1];i++){var ang=i*360/rings[q][1]+q*23+fm_h(q,sd)*30,fq=clamp(rings[q][0]+(fm_h(i+q*57,sd)-.5)*.12,.06,.97);array_push(L0,[round(lengthdir_x(r*fq,ang)),round(lengthdir_y(r*fq,ang)),fm_h(i+q*31,sd),fq]);}
        _f.spots=fm_fl_sort(L0);}
    var L=_f.spots;
    for(var i=0;i<array_length(L);i++){var s=L[i],since=_f.age-_f.hold*(1-s[3]);if(since<=0)continue; // the frost has passed this place
        var px=cx+s[0],py=cy+s[1],h=(13+s[2]*10)*clamp(since/.2,0,1)*(snap>=0 ? 1.4 : 1)*_a;
        if(_w3)w3_up(px,py);fm_pb();fm_fl_shard(px,py,h,R,s[2],_a);
        if(snap>=0 && snap<.3){var u=snap/.3;fm_q(px,py-h-1-u*5,R[0],1-u);fm_q(px-1,py-h-u*5,R[1],1-u);fm_q(px+1,py-h-u*5,R[1],1-u);}
        fm_pe();}
}
/// Spannungsfeld: a dark sheet where current flickers; with every hit the sparks jump between the enemies and flash
/// on each of them.
function fm_fl_draw_bolt(_f,_t,_w3,_g,_up,_a) {
    var R=fm_ramp(2),cx=_f.x,cy=_f.y,r=_f.r,sd=_f.seed,P=[],tk=floor(_t*14),hot=_f.pulse<.34 ? 1-_f.pulse/.34 : 0;
    if(_g){fm_pb();fm_disc(cx,cy,r,R[3],(.22+.14*hot)*_a);
        fm_ring(cx,cy,r,R[1],.9*_a);fm_ring(cx,cy,r+1,R[2],.6*_a);
        for(var i=0;i<round(r*1.1);i++){var ang=fm_h(i,sd)*360,rr=r*sqrt(fm_h(i+300,sd))*.93;array_push(P,cx+lengthdir_x(rr,ang),cy+lengthdir_y(rr,ang));}
        fm_swarm(P,cx,cy,2,_t,(.6+.4*hot)*_a,sd);fm_pe();}
    if(!_up)return;
    // crackles: small sparks stand in the field and change their place
    var tc=floor(_t*9),nc=clamp(round(r/14),5,12);
    for(var i=0;i<nc;i++){var ang=fm_h(i,sd+tc*.37)*360,rr=r*.9*sqrt(fm_h(i+20,sd+tc*.37)),px=round(cx+lengthdir_x(rr,ang)),py=round(cy+lengthdir_y(rr,ang)),h=9+floor(fm_h(i+40,sd+tc)*9),lx=px,ly=py,al=(.55+.45*fm_h(i+60,sd+tc))*_a;
        if(_w3)w3_up(px,py);fm_pb();
        for(var s=1;s<=3;s++){var jx=px+round((fm_h(i*5+s,sd+tc)-.5)*8),jy=py-round(h*s/3);fm_line(lx,ly,jx,jy,R[s==3 ? 1 : 0],al);fm_q(lx+1,ly,R[2],al*.8);lx=jx;ly=jy;}
        fm_q(lx,ly-1,R[0],al);
        fm_pe();}
    if(hot<=0)return;
    var tz=floor(_t*20),A=_f.arcs;
    if(_w3)w3_ground();fm_pb(); // the sparks lie over the figures like the chain of the form Kette
    for(var i=0;i<array_length(A);i++){var q=A[i],m=5,lx=q[0],ly=q[1]-16;
        for(var s=1;s<=m;s++){var jx=lerp(q[0],q[2],s/m)+(s<m ? (fm_h(s+i,sd+tz)-.5)*16 : 0),jy=lerp(q[1],q[3],s/m)-16+(s<m ? (fm_h(s+i+5,sd+tz)-.5)*16 : 0);fm_bold(lx,ly,jx,jy,R,1,min(1,hot*1.5)*_a);lx=jx;ly=jy;}}
    fm_pe();
    for(var i=0;i<array_length(A);i++){var q=A[i],sx=round(q[2]),sy=round(q[3])-16; // the flash on the enemy the spark jumps to
        if(_w3)w3_up(q[2],q[3]);fm_pb();fm_dot(sx,sy,R,2,hot*_a);
        for(var s=3;s<=6;s++){var al=hot*(1-s/7)*_a;fm_q(sx-s,sy,R[1],al);fm_q(sx+s,sy,R[1],al);fm_q(sx,sy-s,R[1],al);fm_q(sx,sy+s,R[1],al);}
        fm_pe();}
}
/// Windkaefig: a rim with dust dragged round, and the wall: a thin curtain of air with streaks of wind circling on
/// seven heights. The far half of the wall lies behind the figures (ground pass), the near half in front of them.
function fm_fl_draw_wind(_f,_t,_w3,_g,_up,_a) {
    var R=fm_ramp(3),cx=_f.x,cy=_f.y,r=_f.r,sd=_f.seed,rot=_f.age*170,sq=_w3 ? dsin(W3_PITCH) : 1,hot=_f.pulse<.25 ? 1-_f.pulse/.25 : 0,top=66,rise=min(1,_f.age/.2);
    if(_g){fm_pb();
        fm_ring(cx,cy,r,R[1],.9*_a,0,360,5,floor(_t*20));fm_ring(cx,cy,r+1,R[2],.85*_a,0,360,3,floor(_t*14));fm_ring(cx,cy,r-1,R[3],.45*_a);
        for(var i=0;i<round(r*1.2);i++){var ang=fm_h(i,sd)*360+rot*(.6+.5*fm_h(i+50,sd)),rr=r+(fm_h(i+90,sd)-.5)*14;fm_q(cx+lengthdir_x(rr,ang),cy+lengthdir_y(rr,ang),R[fm_h(i+7,sd)<.5 ? 1 : 2],(.35+.45*fm_h(i+3,sd))*_a);}
        fm_pe();}
    // the curtain: one column of air per piece of the ring, every second line, swaying
    var nb=clamp(round(r*.32),18,56),seg=pi*r/nb;
    for(var i=0;i<nb;i++){var ang=i*360/nb+rot*.1,far=lengthdir_y(1,ang)<0;if(far ? !_g : !_up)continue;
        var gx=round(cx+lengthdir_x(r,ang)),gy=round(cy+lengthdir_y(r,ang)),hw=max(1,ceil(seg*abs(dsin(ang)))),al=(far ? .14 : .24)*(1+.4*hot)*_a,hh=round(top*rise),ph=floor(_t*14+i) mod 2;
        if(_w3)w3_up(gx,gy);fm_pb();
        for(var j=ph;j<hh;j+=2){var sx=round(sin(_t*5+i*1.3+j*.22)*1.5);fm_run(gx-hw+sx,gx+hw+sx,gy-j,R[j>hh-5 ? 1 : 2],al*(1-.45*j/top));}
        fm_run(gx-hw,gx+hw,gy-hh,R[1],al*1.6);
        fm_pe();}
    // streaks of wind
    var n=clamp(round(r*1.7),64,180);
    for(var i=0;i<n;i++){var k=i mod 7,ang=fm_h(i,sd)*360+rot*(1+.1*k),far=lengthdir_y(1,ang)<0;
        if(far ? !_g : !_up)continue;
        var gx=cx+lengthdir_x(r,ang),gy=cy+lengthdir_y(r,ang),hy=gy-(4+k*9)*rise-sin(_t*3+i)*2,len=16+floor(fm_h(i+60,sd)*14),tx=dsin(ang),ty=dcos(ang)*sq,al0=(.75+.25*hot)*(far ? .5 : 1)*_a;
        if(_w3)w3_up(gx,gy);fm_pb();
        for(var s=0;s<len;s++){var u=s/len,px=gx+tx*s,py=hy+ty*s,al=(1-u*.8)*al0;
            fm_q(px,py,R[u<.35 ? 0 : 1],al);fm_q(px,py+1,R[u<.2 ? 1 : 2],al);if(u<.5)fm_q(px,py-1,R[2],al*.7);}
        fm_pe();}
}
/// Treibsand: a sheet of sand whose grains drift to the middle; heaps cover the feet of those who sink. As it closes
/// the rim rushes inward, cracks stay and dust flies up.
function fm_fl_draw_sand(_f,_t,_w3,_g,_up,_a) {
    var R=fm_ramp(4),cx=_f.x,cy=_f.y,r=_f.r,sd=_f.seed,shut=_f.done ? clamp(_f.pulse/.18,0,1) : 0;
    if(_g){fm_pb();fm_disc(cx,cy,r,R[3],.48*_a);fm_disc(cx,cy,r-3,R[2],.42*_a);
        var rot=_f.age*35,m=round(r*.8);
        for(var arm=0;arm<2;arm++)for(var i=0;i<m*2;i++){var u=i/(m*2),ang=arm*180+u*400-rot,rr=3+u*(r-9),sx=cx+lengthdir_x(rr,ang),sy=cy+lengthdir_y(rr,ang);fm_q(sx,sy,R[1],(.5+.4*u)*_a);fm_q(sx+1,sy,R[u>.3 && (i mod 5)<2 ? 0 : 1],(.45+.4*u)*_a);fm_q(sx,sy+1,R[3],.5*_a);} // the sand turns to the middle
        for(var i=0;i<round(r*.9);i++){var ang=fm_h(i,sd)*360,u=frac(fm_h(i+200,sd)+_t*.22),rr=(r-4)*(1-u),px=cx+round(lengthdir_x(rr,ang)/2)*2,py=cy+round(lengthdir_y(rr,ang)/2)*2;
            fm_q(px,py,R[u<.5 ? 1 : 2],(1-u*.7)*_a);fm_q(px+1,py,R[3],(.8-u*.6)*_a);}
        fm_ring(cx,cy,r,R[1],.9*_a);fm_ring(cx,cy,r+1,R[3],.7*_a);
        if(_f.done){var rr=r*(1-shut);if(shut<1){fm_ring(cx,cy,rr,R[0],1);fm_ring(cx,cy,rr+1,R[1],1);fm_ring(cx,cy,rr+2,R[1],.7);}
            for(var i=0;i<9;i++){var ang=i*40+fm_h(i,sd)*25,len=r*(.45+.5*fm_h(i+20,sd))*shut,lx=cx,ly=cy;
                for(var s=1;s<=4;s++){var ja=ang+(fm_h(i*7+s,sd)-.5)*30,jx=cx+lengthdir_x(len*s/4,ja),jy=cy+lengthdir_y(len*s/4,ja);fm_line(lx,ly,jx,jy,R[3],.9*_a);lx=jx;ly=jy;}}}
        fm_pe();}
    if(!_up)return;
    for(var i=0;i<array_length(_f.sunk);i++){var e=_f.sunk[i];if(!instance_exists(e) || e.hp<=0)continue;
        if(_w3)w3_up(e.x,e.y);fm_pb();fm_fl_heap(round(e.x),round(e.y),R,_a);fm_pe();}
    if(_f.done && _f.pulse<.5){var u=_f.pulse/.5,P=[]; // dust of the blow
        for(var i=0;i<60;i++){var ang=fm_h(i,sd)*360,rr=r*sqrt(fm_h(i+70,sd));array_push(P,cx+lengthdir_x(rr,ang),cy+lengthdir_y(rr,ang)-u*(10+fm_h(i+140,sd)*26));}
        if(_w3)w3_ground();fm_pb();fm_swarm(P,cx,cy,4,_t,1-u,sd,0);fm_pe();}
}
/// Abgrund: a pit with a rim; its far wall shows, the depth is black. Rings and loose pixels are drawn into it, the
/// rim flashes when it swallows, shadows lick up at the near edge. It opens from nothing and closes again.
function fm_fl_draw_dark(_f,_t,_w3,_g,_up,_a) {
    var R=fm_ramp(6),cx=_f.x,cy=_f.y,r=_f.dr*_a,sd=_f.seed,gl=_f.gulp<.3 ? 1-_f.gulp/.3 : 0,P=[];
    if(_g){fm_pb();
        for(var k=0;k<2;k++){var u=frac(_t*.7+k/2);fm_ring(cx,cy,r+3+9*(1-u),R[2],.5*u*_a,0,360,3,k);}
        fm_disc(cx,cy,r+2,R[2],.9*_a);fm_disc(cx,cy,r,R[3],_a);
        if(r>6){fm_disc(cx,cy+3,r-4,merge_colour(R[3],c_black,.8),.97*_a);fm_disc(cx,cy+4,max(1,r*.62),merge_colour(R[3],c_black,.62),.8*_a);fm_disc(cx,cy+5,max(1,r*.3),merge_colour(R[3],c_black,.4),.55*_a);} // deep violet, lighter toward the middle (concept C)
        if(r>16){ // depth: rings and specks sink to the middle
            for(var k=0;k<4;k++){var u=frac(_t*.35+k/4),rr=(r-6)*(1-u);if(rr>3)fm_ring(cx,cy+3+3*u,rr,R[3],.6*(1-u)*min(1,u*5)*_a,0,360,k mod 2==0 ? 0 : 4,floor(_t*10));}
            for(var i=0;i<round(r*.5);i++){var u=frac(fm_h(i,sd)+_t*.3),ang=fm_h(i+40,sd)*360+u*220,rr=(r-5)*(1-u);fm_q(cx+lengthdir_x(rr,ang),cy+3+lengthdir_y(rr,ang),R[u<.4 ? 2 : 3],(1-u)*.8*_a);}}
        if(gl>0){fm_ring(cx,cy,r+1,R[1],gl);fm_ring(cx,cy,r+2,R[0],gl);fm_ring(cx,cy,r+3,R[1],gl*.6);}
        for(var i=0;i<round(r*1.2);i++){var ang=fm_h(i,sd)*360,rr=r+3+fm_h(i+90,sd)*9;array_push(P,cx+lengthdir_x(rr,ang),cy+lengthdir_y(rr,ang));}
        if(array_length(P)>0)fm_swarm(P,cx,cy,6,_t,.9*_a,sd);
        fm_pe();}
    if(!_up || r<10)return;
    var nt=clamp(round(r/9),7,22);
    for(var i=0;i<nt;i++){var ang=196+i*148/(nt-1)+(fm_h(i,sd)-.5)*8,px=round(cx+lengthdir_x(r,ang)),py=round(cy+lengthdir_y(r,ang)),h=14+floor(fm_h(i+9,sd)*10+3*sin(_t*3+i*2));
        if(_w3)w3_up(px,py);fm_pb();
        for(var j=0;j<h;j++){var sx=round(sin(_t*4+i+j*.6)*(j/h)*2);fm_q(px+sx,py-j,R[j<h*.5 ? 1 : 2],(1-.4*j/h)*_a);if(j<h*.75)fm_q(px+sx+1,py-j,R[3],.9*_a);if(j<h*.5)fm_q(px+sx-1,py-j,R[2],.9*_a);if(j<h*.25)fm_q(px+sx+2,py-j,R[3],.7*_a);}
        fm_pe();}
}
