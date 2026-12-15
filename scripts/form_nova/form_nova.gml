/// K62, form Nova (user 12.12.2026, docs/Design/Formen & Elemente.md 3 "Nova", concept board 05_nova.png): a ring
/// spreads from the hero to all sides. Seven abilities of their own share the budget of the form (catalog: damage D
/// once for every enemy in the radius, area x 1.6 from rank 6) and spend it differently:
///   Klingenkranz (405, steel)   a wreath of blades runs outward: D once to everyone
///   Feuerrad (640, fire)        eight spokes of flame turn once round the hero; every spoke that sweeps an enemy hits and burns
///   Blitzkaefig (642, bolt)     a ring of lightning runs out, sweeps the enemies along, stays round the hero as a wall and walks with him; who touches it is hit, stunned and thrown back
///   Karussell (643, wind)       the ring grabs normal enemies and carries them round the hero; then they fly away
///   Dreibeben (644, earth)      three rings one after the other, each farther out and heavier; the ground shows the next one
///   Strahlenkranz (645, light)  the ring marks everyone it passes; then the strikes of light fall in turn round the circle
///   Seelensog (646, dark)       the ring takes a piece of life from everyone; soul lights fly back and heal the hero
/// Eis is the Frostnova (104, scripts/spell_v2). First values, untested (fm_nova_cfg). Bosses are never carried, stunned
/// or staggered. Each hit marks the element (rx_mark through apply_attack_damage); the shared element extras of the
/// forms (fm_el_hit) are not added. Look: technique "Kern mit Schwarm" (scripts/forms): ground parts flat under the
/// figures, bodies upright (blades, flames, bolts, rocks, pillars of light), loose pixels above.
function fm_nova_cfg() {
    static c={grow:.32,
        wheel_spokes:8,wheel_turn:1.6,wheel_part:.15,wheel_w:9,wheel_burn_s:3,wheel_burn_part:.1,
        cage_r:.6,cage_s:3,cage_band:10,cage_part:.4,cage_gap:.75,cage_stun:.5,cage_push:150,
        car_grab:.3,car_s:2,car_spin:170,car_ring:.6,car_cap:14,car_part:.7,car_throw:320,
        quake_at:[.3,.8,1.3],quake_r:[.45,.8,1.2],quake_part:[.6,1,1.4],quake_stagger:.4,
        halo_wait:.3,halo_gap:.09,halo_span:1.6,halo_part:1,halo_splash:.3,halo_r:30,halo_cap:40,
        soul_part:.8,soul_heal:.6,soul_cap:10};
    return c;
}
/// Casts the Nova of ability _sid round the hero at (_x,_y) (fm_cast). _el: element of the entry (-1 steel), _aim: the
/// direction to the target. Returns the sound cue.
function fm_nova_cast(_sid,_el,_x,_y,_aim,_v,_lv) {
    var C=fm_nova_cfg(),mode=fm_own(_sid) ? _el : -1; // the form with a foreign element (tests, older states) stays the Klingenkranz in that colour
    var f=fm_fx_add({kind:"nova",mode:mode,x:_x,y:_y,r:_v.radius,dmg:_v.damage,sid:_sid,lv:_lv,hit:[],dur:.5,el:_el,aim:_aim,pulse:9});
    switch(mode) {
        case 0:f.dur=C.wheel_turn+.25;f.rot=_aim;return "fireball";
        case 2:f.dur=C.cage_s;f.cr=_v.radius*C.cage_r;f.zaps=[];f.swept=false;return "lightning";
        case 3:f.dur=C.grow+C.car_s+.4;f.cr=_v.radius*C.car_ring;f.held=[];f.thrown=false;return "nova_cast";
        case 4:f.dur=C.quake_at[2]+.55;f.stage=0;return "heavy_ring";
        case 5:f.dur=C.grow+C.halo_wait+C.halo_span+.5;f.marks=[];f.next_i=0;f.sorted=false;f.strikes=[];f.t0=C.grow+C.halo_wait;f.gap=C.halo_gap;return "skill_113";
        case 6:f.dur=.75;f.souls=[];return "skill_114";
    }
    return "nova_cast";
}
/// One simulation step of a Nova (fm_fx_step). pulse counts the time since its last event, for the pictures.
function fm_nova_step(_f,_dt) {
    var C=fm_nova_cfg(),pl=ObjectPlayer,now=global.round_seconds;
    _f.pulse+=_dt;
    if(_f.mode==0 || _f.mode==2 || _f.mode==3){_f.x=pl.x;_f.y=pl.y;} // wheel, cage and carousel walk with the hero
    var fx0=_f.x,fy0=_f.y;
    switch(_f.mode) {
        case 0:{ // Feuerrad: every spoke that sweeps over an enemy hits it
            var n=C.wheel_spokes,sweep=360/C.wheel_turn*_dt,len=_f.r*min(1,_f.age/.15),gap=C.wheel_turn/n-_dt*.5; // one hit per spoke distance, also for who stands so near that a spoke always covers him
            if(_f.age<=C.wheel_turn+.05){_f.rot+=sweep;
                var T=spell_targets(fx0,fy0-10,len);
                for(var i=0;i<array_length(T);i++){var e=T[i],dd=max(12,point_distance(fx0,fy0,e.x,e.y)),ea=point_direction(fx0,fy0,e.x,e.y),hw=radtodeg((C.wheel_w+e.contact_radius)/dd)+sweep*.5,on=false;
                    for(var s=0;s<n;s++)if(abs(angle_difference(ea,_f.rot-sweep*.5+s*360/n))<=hw){on=true;break;}
                    if(!on || (variable_instance_exists(e,"fm_wheel_t") && abs(now-e.fm_wheel_t)<gap))continue;
                    e.fm_wheel_t=now;
                    if(spell_v2_hit(e,_f.dmg*C.wheel_part,_f.sid,_f.lv) && instance_exists(e)){e.burn_time=max(e.burn_time,round(C.wheel_burn_s*room_speed));e.burn_dps=max(e.burn_dps,_f.dmg*C.wheel_burn_part);e.burn_spell_id=_f.sid;e.burn_quiet=true;}}}
            light_own(fx0,fy0,len*1.1,fm_col(0,1),.4,.12);break;}
        case 2:{ // Blitzkaefig: the ring runs out from the hero to its distance and sweeps normal enemies along, so nobody
            // stays inside; then it stands as a wall for normal enemies: every touch of its band throws them back out, the
            // hit and the stun come once per cage_gap. Bosses only take the hit and walk through.
            var growing=_f.age<C.grow,cr=_f.cr*min(1,_f.age/C.grow),sweep=growing || !_f.swept; // the first standing step sweeps once more, to the full distance
            if(!growing)_f.swept=true;
            if(_f.age<_f.dur-.1){var T=spell_targets(fx0,fy0-10,cr+C.cage_band);
                for(var i=0;i<array_length(T);i++){var e=T[i],dd=point_distance(fx0,fy0,e.x,e.y),boss=boss_is_actor(e);
                    if(!sweep && dd<cr-C.cage_band-e.contact_radius)continue;
                    if(sweep && dd<cr && !boss && !(variable_instance_exists(e,"troom_dummy") && e.troom_dummy)){var pa=dd>1 ? point_direction(fx0,fy0,e.x,e.y) : _f.aim;
                        e.x=clamp(fx0+lengthdir_x(cr,pa),12,room_width-12);e.y=clamp(fy0+lengthdir_y(cr,pa),12,room_height-12);}
                    if(!boss){var ka=point_direction(fx0,fy0,e.x,e.y);e.knock_vx=lengthdir_x(C.cage_push,ka);e.knock_vy=lengthdir_y(C.cage_push,ka);}
                    if(variable_instance_exists(e,"fm_zap_t") && abs(now-e.fm_zap_t)<C.cage_gap)continue;
                    e.fm_zap_t=now;var ex=e.x,ey=e.y;
                    if(!spell_v2_hit(e,_f.dmg*C.cage_part,_f.sid,_f.lv))continue;
                    array_push(_f.zaps,{x:ex,y:ey,age:0});_f.pulse=0;
                    if(!instance_exists(e))continue;
                    if(!boss){e.shock_time=max(e.shock_time,round(C.cage_stun*room_speed));e.hit_stun=max(e.hit_stun,C.cage_stun);}}}
            for(var i=array_length(_f.zaps)-1;i>=0;i--){_f.zaps[i].age+=_dt;if(_f.zaps[i].age>.3)array_delete(_f.zaps,i,1);}
            light_own(fx0,fy0,cr+30,fm_col(2,1),.35,.12);break;}
        case 3:{ // Karussell: the ring runs out, hits and grabs; the grabbed ride round the hero; then all are hit and thrown
            var cr=_f.r*min(1,_f.age/C.grow);
            if(_f.age<C.grow+.05 && !_f.thrown){var T=spell_targets(fx0,fy0-10,cr);
                for(var i=0;i<array_length(T);i++){var e=T[i];if(array_contains(_f.hit,e.id))continue;array_push(_f.hit,e.id);
                    if(spell_v2_hit(e,_f.dmg*C.car_grab,_f.sid,_f.lv) && instance_exists(e) && e.hp>0 && !boss_is_actor(e) && array_length(_f.held)<C.car_cap
                        && !(variable_instance_exists(e,"troom_dummy") && e.troom_dummy))array_push(_f.held,{e:e,a:point_direction(fx0,fy0,e.x,e.y),d:point_distance(fx0,fy0,e.x,e.y)});}}
            if(!_f.thrown){
                for(var i=array_length(_f.held)-1;i>=0;i--){var h=_f.held[i];if(!instance_exists(h.e) || h.e.hp<=0){array_delete(_f.held,i,1);continue;}
                    h.a+=C.car_spin*_dt;h.d=lerp(h.d,_f.cr,min(1,_dt*5));
                    h.e.x=clamp(fx0+lengthdir_x(h.d,h.a),12,room_width-12);h.e.y=clamp(fy0+lengthdir_y(h.d,h.a),12,room_height-12);h.e.hit_stun=max(h.e.hit_stun,.12);}
                if(_f.age>=C.grow+C.car_s){_f.thrown=true;_f.pulse=0;
                    var T=spell_targets(fx0,fy0-10,_f.r);
                    for(var i=0;i<array_length(T);i++)spell_v2_hit(T[i],_f.dmg*C.car_part,_f.sid,_f.lv);
                    for(var i=0;i<array_length(_f.held);i++){var h=_f.held[i];if(!instance_exists(h.e) || h.e.hp<=0)continue;
                        h.e.knock_vx=lengthdir_x(C.car_throw,h.a);h.e.knock_vy=lengthdir_y(C.car_throw,h.a);h.e.hit_stun=max(h.e.hit_stun,.3);}
                    _f.held=[];fg_sfx("e_wind_big");}}
            break;}
        case 4:{ // Dreibeben: three bands break one after the other, from the middle outward
            while(_f.stage<3 && _f.age>=C.quake_at[_f.stage]){var k=_f.stage,r0=k==0 ? 0 : _f.r*C.quake_r[k-1],r1=_f.r*C.quake_r[k];_f.stage++;_f.pulse=0;
                var T=spell_targets(fx0,fy0-10,r1);
                for(var i=0;i<array_length(T);i++){var e=T[i],dd=point_distance(e.x,e.y,fx0,fy0);
                    if(dd<r0 || (k<2 && dd>=r1))continue; // its feet stand in this band (the last band reaches as far as its body)
                    if(spell_v2_hit(e,_f.dmg*C.quake_part[k],_f.sid,_f.lv) && instance_exists(e) && k==2 && !boss_is_actor(e))e.hit_stun=max(e.hit_stun,C.quake_stagger);}
                if(k>0)fg_sfx("e_earth_big");}
            break;}
        case 5:{ // Strahlenkranz: the ring marks, then the strikes fall in turn, beginning in the direction of the aim
            var cr=_f.r*min(1,_f.age/C.grow);
            if(_f.age<C.grow+.05){var T=spell_targets(fx0,fy0-10,cr);
                for(var i=0;i<array_length(T);i++){var e=T[i];if(array_contains(_f.hit,e.id) || array_length(_f.marks)>=C.halo_cap)continue;
                    array_push(_f.hit,e.id);array_push(_f.marks,{e:e,k:(point_direction(fx0,fy0,e.x,e.y)-_f.aim+720) mod 360});}}
            else {
                if(!_f.sorted){_f.sorted=true;var n=array_length(_f.marks);array_sort(_f.marks,function(_p,_q){return _p.k-_q.k;});
                    _f.gap=min(C.halo_gap,C.halo_span/max(1,n));_f.dur=_f.t0+n*_f.gap+.5;}
                while(_f.next_i<array_length(_f.marks) && _f.age>=_f.t0+_f.next_i*_f.gap){var m=_f.marks[_f.next_i];_f.next_i++;
                    if(!instance_exists(m.e) || m.e.hp<=0)continue;
                    var mx=m.e.x,my=m.e.y,me=m.e.id;array_push(_f.strikes,{x:mx,y:my,age:0});_f.pulse=0;
                    spell_v2_hit(m.e,_f.dmg*C.halo_part,_f.sid,_f.lv);
                    var T=spell_targets(mx,my-10,C.halo_r);
                    for(var i=0;i<array_length(T);i++)if(T[i].id!=me)spell_v2_hit(T[i],_f.dmg*C.halo_splash,_f.sid,_f.lv);
                    light_own(mx,my,70,fm_col(5,1),.7,.2);}}
            for(var i=array_length(_f.strikes)-1;i>=0;i--){_f.strikes[i].age+=_dt;if(_f.strikes[i].age>.4)array_delete(_f.strikes,i,1);}
            break;}
        case 6:{ // Seelensog: the ring takes life; the soul lights fly to the hero and heal him
            var cr=_f.r*min(1,_f.age/C.grow);
            if(_f.age<C.grow+.05){var T=spell_targets(fx0,fy0-10,cr);
                for(var i=0;i<array_length(T);i++){var e=T[i];if(array_contains(_f.hit,e.id))continue;array_push(_f.hit,e.id);var ex=e.x,ey=e.y;
                    if(spell_v2_hit(e,_f.dmg*C.soul_part,_f.sid,_f.lv) && array_length(_f.souls)<C.soul_cap)array_push(_f.souls,{x:ex,y:ey,age:0});}}
            for(var i=array_length(_f.souls)-1;i>=0;i--){var o=_f.souls[i];o.age+=_dt;
                var dd=point_distance(o.x,o.y,pl.x,pl.y),stp=min(dd,(2+o.age*12)*_dt*60),a=point_direction(o.x,o.y,pl.x,pl.y);
                if(o.age>.12){o.x+=lengthdir_x(stp,a);o.y+=lengthdir_y(stp,a);}
                if(dd<=10 || o.age>1.6){array_delete(_f.souls,i,1);var b=pl.hp;pl.hp=min(pl.max_hp,pl.hp+C.soul_heal);run_stats_heal(_f.sid,pl.hp-b);if(pl.hp>b)fx_heal_motes(pl,pl.hp-b);}}
            if(array_length(_f.souls)>0)_f.dur=max(_f.dur,_f.age+.2);
            break;}
        default:{ // Klingenkranz: the ring hits everyone once as it passes
            var cr=_f.r*min(1,_f.age/C.grow),T=spell_targets(fx0,fy0-10,cr);
            for(var i=0;i<array_length(T);i++)if(!array_contains(_f.hit,T[i].id)){array_push(_f.hit,T[i].id);spell_v2_hit(T[i],_f.dmg,_f.sid,_f.lv);}
            if(_f.age<C.grow)light_own(fx0,fy0,cr+30,fm_col(_f.el,1),.5,.12);break;}
    }
}
/// Lines for cards and tooltips (fm_values_text): the numbers of each ability, counted from the damage of the form.
function fm_nova_text(_sid,_v) {
    var C=fm_nova_cfg(),d=GetSpellData(_sid),el=fm_own(_sid) ? d.form_el : -1,D=_v.damage,out="";
    switch(el) {
        case 0:out+="\nJede Speiche: "+string(max(1,round(D*C.wheel_part)))+" und Brand "+string(max(1,round(D*C.wheel_burn_part)))+" je Sekunde | "+string(C.wheel_spokes)+" Speichen, eine Umdrehung";break;
        case 2:out+="\nBeruehrung: "+string(max(1,round(D*C.cage_part)))+", Betaeubung "+string_format(C.cage_stun,0,1)+" Sekunden | Dauer: "+string(C.cage_s)+" Sekunden";break;
        case 3:out+="\nGriff: "+string(max(1,round(D*C.car_grab)))+" | Wurf nach "+string(C.car_s)+" Sekunden: "+string(max(1,round(D*C.car_part)));break;
        case 4:out+="\nDrei Ringe: "+string(max(1,round(D*C.quake_part[0])))+", "+string(round(D*C.quake_part[1]))+", "+string(round(D*C.quake_part[2]))+" | Der dritte laesst taumeln";break;
        case 5:out+="\nLichtschlag: "+string(round(D*C.halo_part))+" | Daneben: "+string(max(1,round(D*C.halo_splash)));break;
        case 6:out+="\nTreffer: "+string(max(1,round(D*C.soul_part)))+" | Je Seele "+string_format(C.soul_heal,0,1)+" Leben, hoechstens "+string(C.soul_cap)+" Seelen";break;
        default:out+="\nTrifft jeden Gegner im Kreis einmal";break;
    }
    return out;
}

// ---------------- pictures ----------------
/// A short blade hovering at (_x,_y), pointing in direction _ang (inside fm_pb/fm_pe).
function fm_nv_blade(_x,_y,_ang,_R,_a) {
    var dx=lengthdir_x(1,_ang),dy=lengthdir_y(1,_ang)*.55,y0=_y-6;
    fm_q(_x,_y+1,_R[3],.5*_a);fm_q(_x+dx*4,_y+1,_R[3],.4*_a);
    fm_bold(_x-dx*3,y0-dy*3,_x+dx*9,y0+dy*9,_R,0,_a);
    fm_q(_x+dx*10,y0+dy*10,_R[0],_a);fm_q(_x-dx*3-dy*4,y0-dy*3+dx*2,_R[1],_a);fm_q(_x-dx*3+dy*4,y0-dy*3-dx*2,_R[1],_a); // tip and guard
}
/// A jagged bolt standing at (_x,_y), _h high (inside fm_pb/fm_pe).
function fm_nv_bolt(_x,_y,_h,_R,_s,_a) {
    var m=max(3,round(_h/9)),lx=_x,ly=_y;
    for(var k=1;k<=m;k++){var px=_x+(fm_h(k,_s)-.5)*(k<m ? 11 : 4),py=_y-_h*k/m;fm_bold(lx,ly,px,py,_R,0,_a);lx=px;ly=py;}
}
/// A rock tooth standing at (_x,_y), _h high: broad foot, light to the left, dark to the right (inside fm_pb/fm_pe).
function fm_nv_rock(_x,_y,_h,_R,_a) {
    var h=round(_h);if(h<2)return;var w0=clamp(round(h/3),2,6);
    fm_run(_x-w0-1,_x+w0+1,_y+1,_R[3],.5*_a);
    for(var j=0;j<h;j++){var w=round(w0*(1-j/h)),yy=_y-j;
        if(w<=0){fm_q(_x,yy,_R[1],_a);continue;}
        fm_run(_x-w,_x+w,yy,_R[2],_a);fm_q(_x-w,yy,_R[1],_a);fm_q(_x+w,yy,_R[3],_a);if(w>=3 && (j mod 3)==1)fm_q(_x+1,yy,_R[3],_a);}
}
/// A filled band between the radii _r0 and _r1 as runs (inside fm_pb/fm_pe).
function fm_nv_band(_cx,_cy,_r0,_r1,_c,_a) {
    for(var yy=-floor(_r1);yy<=floor(_r1);yy++){var w1=floor(sqrt(max(0,_r1*_r1-yy*yy)));
        if(abs(yy)>=_r0){fm_run(_cx-w1,_cx+w1,_cy+yy,_c,_a);continue;}
        var w0=floor(sqrt(max(0,_r0*_r0-yy*yy)));fm_run(_cx-w1,_cx-w0,_cy+yy,_c,_a);fm_run(_cx+w0,_cx+w1,_cy+yy,_c,_a);}
}
/// Loose pixels on a ring of radius _r as a point list for fm_swarm.
function fm_nv_ring_pts(_cx,_cy,_r,_n,_sd,_spread=12) {
    var P=[];for(var i=0;i<_n;i++){var ang=fm_h(i,_sd)*360,rr=max(0,_r-abs(fm_h(i+90,_sd)-.5)*_spread-2);array_push(P,_cx+lengthdir_x(rr,ang),_cy+lengthdir_y(rr,ang));}
    return P;
}
/// Draws one Nova (fm_fx_draw). _L: 0 the ground parts (3D: under the figures), 1 the upright parts, 2 both (2D).
function fm_nova_draw(_f,_t,_w3,_L) {
    if(s3d_form(_f,_w3,_L))return;
    var g=_L!=1,up=_L!=0;
    switch(_f.mode) {
        case 0:fm_nv_draw_wheel(_f,_t,_w3,g,up);break;
        case 2:fm_nv_draw_cage(_f,_t,_w3,g,up);break;
        case 3:fm_nv_draw_carousel(_f,_t,_w3,g,up);break;
        case 4:fm_nv_draw_quake(_f,_t,_w3,g,up);break;
        case 5:fm_nv_draw_halo(_f,_t,_w3,g,up);break;
        case 6:fm_nv_draw_souls(_f,_t,_w3,g,up);break;
        default:fm_nv_draw_blades(_f,_t,_w3,g,up);break;
    }
    if(_w3)w3_ground();
}
/// Klingenkranz: a bright ring on the ground, a faint one ahead of it, and blades riding on it that point outward.
function fm_nv_draw_blades(_f,_t,_w3,_g,_up) {
    var C=fm_nova_cfg(),R=fm_ramp(_f.el),cx=_f.x,cy=_f.y,sd=_f.seed,cr=_f.r*min(1,_f.age/C.grow),u=clamp((_f.dur-_f.age)/.2,0,1);
    if(_g){fm_pb();fm_ring(cx,cy,cr-2,R[3],.5*u);fm_ring(cx,cy,cr-1,R[2],u);fm_ring(cx,cy,cr,R[0],u);fm_ring(cx,cy,cr+1,R[1],u);fm_ring(cx,cy,min(_f.r,cr+18),R[2],.25*u);
        fm_swarm(fm_nv_ring_pts(cx,cy,cr,70,sd),cx,cy,_f.el,_t,u,sd);fm_pe();}
    if(!_up)return;
    var n=clamp(round(_f.r/8),10,26),L=[];
    for(var i=0;i<n;i++){var ang=i*360/n+fm_h(1,sd)*40;array_push(L,[lengthdir_x(cr,ang),lengthdir_y(cr,ang),ang]);}
    array_sort(L,function(_p,_q){return _p[1]-_q[1];});
    for(var i=0;i<n;i++){var s=L[i],px=cx+s[0],py=cy+s[1];if(_w3)w3_up(px,py);fm_pb();fm_nv_blade(px,py,s[2],R,u);fm_pe();}
}
/// Feuerrad: eight glowing tracks on the ground with embers trailing behind them, flames standing along every spoke.
function fm_nv_draw_wheel(_f,_t,_w3,_g,_up) {
    var C=fm_nova_cfg(),R=fm_ramp(0),cx=_f.x,cy=_f.y,sd=_f.seed,n=C.wheel_spokes,len=_f.r*min(1,_f.age/.15),a=clamp((_f.dur-_f.age)/.25,0,1),tk=floor(_t*10);
    if(_g){fm_glow(cx,cy,len*.55,R[2],.2*a);fm_pb();var TR=[R[1],R[2],R[3],R[3]];
        for(var s=0;s<n;s++){var ang=_f.rot+s*360/n,dx=lengthdir_x(1,ang),dy=lengthdir_y(1,ang);
            fm_bold(cx+dx*10,cy+dy*10,cx+dx*len,cy+dy*len,TR,1,.6*a);
            for(var i=0;i<round(len/6);i++){var rr=10+fm_h(i+s*40,sd)*(len-10),back=fm_h(i+s*40+7,sd+tk*.01)*16,aa=ang-radtodeg(back/max(12,rr));fm_q(cx+lengthdir_x(rr,aa),cy+lengthdir_y(rr,aa),R[back<5 ? 1 : 2],(1-back/16)*.85*a);}}
        fm_pe();}
    if(!_up)return;
    var L=[],sp=14; // a fixed distance: at high ranks the spokes thinned out; the first flame stands clear of the hero (picture check 13.12.2026)
    for(var s=0;s<n;s++){var ang=_f.rot+s*360/n;for(var d=26;d<=len;d+=sp)array_push(L,[lengthdir_x(d,ang),lengthdir_y(d,ang),fm_h(s*20+round(d/sp),sd),d/max(1,_f.r)]);}
    array_sort(L,function(_p,_q){return _p[1]-_q[1];});
    for(var i=0;i<array_length(L);i++){var q=L[i],px=cx+q[0],py=cy+q[1];if(_w3)w3_up(px,py);fm_pb();fm_fl_flame(px,py,(13+q[2]*8+q[3]*6)*a,R,_t,q[2]+i,a);fm_pe();}
}
/// Blitzkaefig: a jagged ring of lightning on the ground between the two faint rims of its band; bolts stand on it as
/// the bars of the cage and flicker; a tall bolt where an enemy was hit.
function fm_nv_draw_cage(_f,_t,_w3,_g,_up) {
    var C=fm_nova_cfg(),R=fm_ramp(2),cx=_f.x,cy=_f.y,sd=_f.seed,cr=_f.cr*min(1,_f.age/C.grow),a=fm_fade(_f,.05,.3),tz=floor(_t*14),n=max(12,round(cr*2*pi/12));
    if(_g){fm_glow(cx,cy,cr+16,R[2],.1*a);fm_pb();
        fm_ring(cx,cy,cr-C.cage_band,R[3],.35*a);fm_ring(cx,cy,cr+C.cage_band,R[3],.35*a);
        var lx=0,ly=0;for(var i=0;i<=n;i++){var k=i mod n,ang=k*360/n,rr=cr+(fm_h(k,sd+tz)-.5)*9,px=cx+lengthdir_x(rr,ang),py=cy+lengthdir_y(rr,ang);if(i>0)fm_bold(lx,ly,px,py,R,1,a);lx=px;ly=py;}
        fm_swarm(fm_nv_ring_pts(cx,cy,cr+6,40,sd,16),cx,cy,2,_t,.8*a,sd);fm_pe();}
    if(!_up)return;
    var nb=clamp(round(cr/8),8,20);
    for(var i=0;i<nb;i++){if(fm_h(i,sd+tz)<.4)continue;var ang=i*360/nb+fm_h(i+30,sd+tz)*12,px=cx+lengthdir_x(cr,ang),py=cy+lengthdir_y(cr,ang);
        if(_w3)w3_up(px,py);fm_pb();fm_nv_bolt(px,py,20+fm_h(i+5,sd+tz)*16,R,sd+i+tz,.9*a);fm_pe();}
    for(var i=0;i<array_length(_f.zaps);i++){var z=_f.zaps[i],za=1-z.age/.3;if(_w3)w3_up(z.x,z.y);fm_glow(z.x,z.y-22,24,R[1],.5*za);fm_pb();fm_nv_bolt(z.x,z.y,60,R,sd+i*7+tz,za);fm_dot(z.x,z.y-12,R,2,za);fm_pe();}
}
/// Karussell: the ring runs out, closes to the ring that carries, and four bright arcs of wind chase each other round
/// it; streaks of air ride above. As it throws, the ring bursts outward.
function fm_nv_draw_carousel(_f,_t,_w3,_g,_up) {
    var C=fm_nova_cfg(),R=fm_ramp(3),cx=_f.x,cy=_f.y,sd=_f.seed,a=fm_fade(_f,.08,.3),rot=_f.age*C.car_spin;
    var cr=_f.thrown ? lerp(_f.cr,_f.r*1.15,clamp(_f.pulse/.3,0,1)) : (_f.age<C.grow ? _f.r*_f.age/C.grow : lerp(_f.r,_f.cr,clamp((_f.age-C.grow)/.25,0,1)));
    if(_g){fm_pb();
        for(var k=0;k<4;k++){var a0=rot+k*90;
            fm_ring(cx,cy,cr-1,R[1],.75*a,a0,a0+62);fm_ring(cx,cy,cr,R[0],a,a0,a0+62);fm_ring(cx,cy,cr+1,R[1],.75*a,a0,a0+62);
            fm_ring(cx,cy,cr+2,R[2],.5*a,a0+8,a0+50);fm_ring(cx,cy,cr-2,R[2],.5*a,a0+8,a0+50);
            for(var i=0;i<12;i++){var tail=fm_h(i+k*12,sd)*44,rr=cr+(fm_h(i+k*12+3,sd)-.5)*12;fm_q(cx+lengthdir_x(rr,a0-tail),cy+lengthdir_y(rr,a0-tail),R[2],(1-tail/44)*.7*a);}}
        fm_pe();}
    if(!_up)return;
    var ns=clamp(round(cr*.4),20,48);
    for(var i=0;i<ns;i++){var ang=fm_h(i,sd)*360+rot*(1.1+.5*fm_h(i+70,sd)),px=cx+lengthdir_x(cr,ang),py=cy+lengthdir_y(cr,ang),hh=4+fm_h(i+140,sd)*26,wl=max(2,(5+fm_h(i+210,sd)*9)*abs(lengthdir_y(1,ang)));
        if(_w3)w3_up(px,py);fm_pb();fm_run(px-wl*.5,px+wl*.5,py-hh,R[fm_h(i+280,sd)<.4 ? 0 : 1],(.45+.4*fm_h(i+350,sd))*a);fm_pe();}
}
/// Dreibeben: before a band breaks, a thin cracked line shows its outer rim and grows clearer. When it breaks, the band
/// darkens between bright rims, cracks run across it and rock teeth jump out of the ground, taller from band to band.
function fm_nv_draw_quake(_f,_t,_w3,_g,_up) {
    var C=fm_nova_cfg(),R=fm_ramp(4),cx=_f.x,cy=_f.y,sd=_f.seed,a=fm_fade(_f,.08,.3);
    if(_g){fm_pb();
        for(var k=0;k<3;k++){var r0=k==0 ? 0 : _f.r*C.quake_r[k-1],r1=_f.r*C.quake_r[k],p=_f.age-C.quake_at[k];
            if(p<0){var al=lerp(.55,1,clamp(1+p/max(.3,C.quake_at[k]),0,1))*a;fm_ring(cx,cy,r1,R[1],al);fm_ring(cx,cy,r1+1,R[2],al);
                for(var i=0;i<round(r1*.3);i++){var ang=fm_h(i+k*300,sd)*360,rr=r1+(fm_h(i+k*300+9,sd)-.5)*9;fm_q(cx+lengthdir_x(rr,ang),cy+lengthdir_y(rr,ang),R[3],al);}}
            else if(p<.5){var u=p/.5;fm_nv_band(cx,cy,r0,r1,R[3],.34*(1-u)*a);
                fm_ring(cx,cy,r1,R[0],(1-u)*a);fm_ring(cx,cy,r1+1,R[2],(1-u)*a);if(r0>0)fm_ring(cx,cy,r0,R[1],.6*(1-u)*a);
                for(var i=0;i<round(r1*.22);i++){var ang=fm_h(i+k*500,sd)*360,ra=lerp(r0,r1,fm_h(i+k*500+3,sd)*.7),rb=min(r1,ra+6+fm_h(i+k*500+5,sd)*12),a2=ang+(fm_h(i+k*500+7,sd)-.5)*8;
                    fm_line(cx+lengthdir_x(ra,ang),cy+lengthdir_y(ra,ang),cx+lengthdir_x(rb,a2),cy+lengthdir_y(rb,a2),c_black,.6*(1-u)*a);}}}
        fm_pe();}
    if(!_up)return;
    for(var k=0;k<3;k++){var p=_f.age-C.quake_at[k];if(p<0 || p>=.5)continue;
        var r0=k==0 ? 0 : _f.r*C.quake_r[k-1],r1=_f.r*C.quake_r[k],n=clamp(round((r1*r1-r0*r0)/800),6,28),L=[],th=p<.07 ? p/.07 : max(0,1-(p-.07)/.43);
        for(var i=0;i<n;i++){var ang=fm_h(i+k*100,sd)*360,rr=sqrt(lerp(r0*r0,r1*r1,fm_h(i+k*100+50,sd)));array_push(L,[lengthdir_x(rr,ang),lengthdir_y(rr,ang),fm_h(i+k*100+70,sd)]);}
        array_sort(L,function(_p,_q){return _p[1]-_q[1];});
        for(var i=0;i<n;i++){var s=L[i],px=cx+s[0],py=cy+s[1],h=(14+k*5+s[2]*8)*th;if(_w3)w3_up(px,py);fm_pb();fm_nv_rock(px,py,h,R,a);
            for(var q=0;q<3;q++){var hh=fm_h(q+i*3,sd+k);fm_q(px+(hh-.5)*14,py-h-2-p*(50+hh*40)+p*p*110,R[q==0 ? 1 : 2],(1-p/.5)*a);}
            fm_pe();}}
}
/// Strahlenkranz: a golden ring that stays while the strikes fall; a small diamond over everyone it has marked; every
/// strike is a pillar of light from above and a ring at the feet that shows how far it reaches.
function fm_nv_draw_halo(_f,_t,_w3,_g,_up) {
    var C=fm_nova_cfg(),R=fm_ramp(5),cx=_f.x,cy=_f.y,sd=_f.seed,cr=_f.r*min(1,_f.age/C.grow),a=fm_fade(_f,.05,.35);
    if(_g){fm_pb();fm_ring(cx,cy,cr-1,R[2],.8*a);fm_ring(cx,cy,cr,R[0],a);fm_ring(cx,cy,cr+1,R[1],a);fm_swarm(fm_nv_ring_pts(cx,cy,cr,60,sd),cx,cy,5,_t,.8*a,sd);
        for(var i=0;i<array_length(_f.strikes);i++){var z=_f.strikes[i],u=z.age/.4;fm_ring(z.x,z.y,6+u*(C.halo_r-6),R[0],(1-u)*a);fm_ring(z.x,z.y,7+u*(C.halo_r-6),R[2],.6*(1-u)*a);}
        for(var i=_f.next_i;i<array_length(_f.marks);i++){var m=_f.marks[i];if(instance_exists(m.e)){fm_ring(m.e.x,m.e.y,9,R[1],.8*a);}}
        fm_pe();}
    if(!_up)return;
    for(var i=_f.next_i;i<array_length(_f.marks);i++){var m=_f.marks[i];if(!instance_exists(m.e))continue;var px=m.e.x,py=m.e.y,hy=fm_head_y(m.e)+round(sin(_t*6+i)*2);
        if(_w3)w3_up(px,py);fm_pb();for(var q=-3;q<=3;q++)fm_run(px-(3-abs(q)),px+(3-abs(q)),hy+q,abs(q)<=1 ? R[0] : R[1],a);fm_q(px,hy-5,R[1],.7*a);fm_q(px,hy+5,R[1],.7*a);fm_q(px-5,hy,R[1],.7*a);fm_q(px+5,hy,R[1],.7*a);fm_pe();}
    for(var i=0;i<array_length(_f.strikes);i++){var z=_f.strikes[i],u=z.age/.4,w=u<.15 ? 4 : round(4*(1-(u-.15)/.85));
        if(_w3)w3_up(z.x,z.y);fm_glow(z.x,z.y-24,32,R[1],.55*(1-u));fm_pb();
        for(var yy=0;yy<170;yy+=2){var al=(1-u)*(1-yy/170*.75);fm_run(z.x-w-1,z.x+w+1,z.y-yy,R[2],.6*al);fm_run(z.x-w-1,z.x+w+1,z.y-yy-1,R[2],.6*al);
            if(w>0){fm_run(z.x-w,z.x+w,z.y-yy,R[1],al);fm_run(z.x-w,z.x+w,z.y-yy-1,R[1],al);}
            if(w>1){fm_run(z.x-w+2,z.x+w-2,z.y-yy,R[0],al);fm_run(z.x-w+2,z.x+w-2,z.y-yy-1,R[0],al);}}
        fm_dot(z.x,z.y-10,R,3,1-u);fm_pe();}
}
/// Seelensog: a broad violet ring; from everyone it has passed a small bright soul rises and flies to the hero.
function fm_nv_draw_souls(_f,_t,_w3,_g,_up) {
    var C=fm_nova_cfg(),R=fm_ramp(6),cx=_f.x,cy=_f.y,sd=_f.seed,cr=_f.r*min(1,_f.age/C.grow),u=clamp(1-(_f.age-C.grow)/.4,0,1);
    if(_g && u>0){fm_pb();fm_ring(cx,cy,cr-3,R[3],.5*u);fm_ring(cx,cy,cr-2,R[2],.8*u);fm_ring(cx,cy,cr-1,R[1],u);fm_ring(cx,cy,cr,R[0],u);fm_ring(cx,cy,cr+1,R[1],u);fm_ring(cx,cy,cr+2,R[2],.7*u);
        fm_swarm(fm_nv_ring_pts(cx,cy,cr,70,sd),cx,cy,6,_t,u,sd);fm_pe();}
    if(!_up || !instance_exists(ObjectPlayer))return;
    var SR=[c_white,R[0],R[1],R[2]];
    for(var i=0;i<array_length(_f.souls);i++){var o=_f.souls[i],hy=o.y-14-sin(min(1,o.age/.6)*pi)*12,ba=point_direction(ObjectPlayer.x,ObjectPlayer.y,o.x,o.y),bx=lengthdir_x(1,ba),by=lengthdir_y(1,ba)*.5;
        if(_w3)w3_up(o.x,o.y);fm_glow(o.x,hy,10,R[1],.6);fm_pb();
        if(o.age>.12)for(var k=1;k<=7;k++)fm_q(o.x+bx*k*2,hy+by*k*2,R[k<3 ? 0 : (k<5 ? 1 : 2)],1-k/8);
        fm_dot(o.x,hy,SR,2,1);fm_pe();}
}
