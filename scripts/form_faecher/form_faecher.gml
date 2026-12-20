/// K62, form Faecher (user 12.12.2026, docs/Design/Formen & Elemente.md 3 "Faecher", concept board 02_faecher.png):
/// many small things spread in an arc in front of the hero. Eight abilities of their own share the budget of the form
/// (catalog: damage D per shot, four shots, one more at rank 5 and at rank 9, "Durchschlag" from rank 6) and spend it
/// differently:
///   Klingenfaecher (402, steel)  knives in a fan, each strikes the first enemy on its way
///   Glutodem (610, fire)         no shot: for a breath a cone of fire stands at the hero's hand; all in it are hit again and again and burn
///   Kristallfaecher (611, ice)   a short, wide salvo of crystals: who stands near takes several and freezes, farther off they only slow
///   Blitzschere (612, bolt)      two bolts stand wide apart and close like scissors: each strikes whom it sweeps over
///   Schwalbenflug (613, wind)    many fast swallows fly through all enemies and push each one back
///   Geroellwurf (614, earth)     three heavy rocks: they land hard and roll on through the horde; who they meet staggers
///   Sternensaat (615, light)     grains of light fall in an arc and lie as stars; an enemy that steps on one makes a pillar of light rise
///   Nachtkrallen (616, dark)     three claws of shadow tear close in front of the hero; each rip takes life and gives some to him
/// First values, untested (fm_faecher_cfg). Bosses are never pushed, stunned, frozen or staggered. Each hit marks the
/// element (rx_mark through apply_attack_damage); the shared element extras of the forms (fm_el_hit) are not added.
/// More shots (rank 5, 9) give each ability what fits it: more knives, crystals, swallows and stars, a wider cone,
/// heavier blades, rocks and rips. "Durchschlag" (rank 6): knives and crystals fly through normal enemies, the cone
/// reaches farther, the scissors open again, the swallows turn round, the rocks roll farther and are bigger, every star
/// rises twice, the claws reach farther. Look: technique "Kern mit Schwarm" (scripts/forms): tracks and rings flat on
/// the ground under the figures, bodies upright.
function fm_faecher_cfg() {
    static c={
        knife_speed:520,knife_spread:60,knife_r:9,
        breath_s:.9,breath_tick:.15,breath_len:.5,breath_half:24,breath_half_more:4,breath_part:.22,breath_pierce:1.35,breath_burn_s:2.5,breath_burn_part:.12,
        cry_more:2,cry_spread:100,cry_range:.4,cry_speed:460,cry_part:.7,cry_r:9,cry_hits:3,cry_freeze_s:1.2,cry_lock:4.5,cry_chill:.6,cry_chill_boss:.85,cry_chill_s:1.5,
        shear_open:50,shear_len:.7,shear_wait:.18,shear_close:.3,shear_part:1.5,shear_w:9,shear_stun:.5,shear_snap:7,shear_back:.5,
        swal_more:3,swal_speed:560,swal_part:.5,swal_r:10,swal_push:110,swal_spread:70,
        rock_n:3,rock_fly:.42,rock_land:.35,rock_r:24,rock_roll_speed:150,rock_roll:.5,rock_roll_r:14,rock_roll_part:.5,rock_stun:.35,rock_spread:44,rock_pierce:1.5,rock_big:1.3,
        star_fall:.35,star_s:6,star_dist:.4,star_spread:80,star_step:14,star_r:28,star_part:1.2,star_again:.6,
        claw_n:3,claw_gap:.12,claw_near:22,claw_reach:78,claw_half:55,claw_part:.8,claw_heal:.08,claw_heal_cap:1.5,claw_pierce:1.35};
    return c;
}
function fm_fc_shot(_x,_y,_dir,_range,_i) {return {x:_x,y:_y,sx:_x,sy:_y,dir:_dir,left:_range,range:_range,hit:[],on:true,off:0,back:0,i:_i};}
/// Casts the Faecher of ability _sid from the hero (_x,_y) (fm_cast). _el: element of the entry (-1 steel), _aim:
/// direction to the target. _v.stages: the number of shots of the form, _v.range: how far the form reaches (the
/// knives and swallows fly that far, the others a part of it). Returns the sound cue.
function fm_faecher_cast(_sid,_el,_x,_y,_aim,_target,_v,_lv) {
    var C=fm_faecher_cfg(),mode=fm_own(_sid) ? _el : -1,n=max(2,_v.stages),D=_v.damage,cue="magic_projectile"; // the form with a foreign element (tests, older states) stays the Klingenfaecher in that colour
    var f=fm_fx_add({kind:"faecher",mode:mode,x:_x,y:_y,aim:_aim,range:_v.range,dmg:D,n:n,sid:_sid,lv:_lv,dur:1.5,el:_el,pierce:_v.pierce,t:0,st:0,pulse:9,pops:[],shots:[]});
    switch(mode) {
        case 0:f.len=_v.range*C.breath_len*(_v.pierce ? C.breath_pierce : 1);f.half=C.breath_half+(n-4)*C.breath_half_more;f.next=0;f.dur=C.breath_s+.3;cue="fireball";break;
        case 1:{var m=n+C.cry_more;f.dmg=D*C.cry_part;f.ids=[];f.num=[];
            for(var i=0;i<m;i++)array_push(f.shots,fm_fc_shot(_x,_y,_aim+(i-(m-1)*.5)*C.cry_spread/(m-1),_v.range*C.cry_range,i));
            f.dur=_v.range*C.cry_range/C.cry_speed+.4;cue="ice";break;}
        case 2:f.len=_v.range*C.shear_len;f.hitA=[];f.hitB=[];f.pa=C.shear_open;f.snapped=false;f.dmg=D*C.shear_part*n/4;f.dur=C.shear_wait+C.shear_close*(_v.pierce ? 2 : 1)+.3;cue="lightning";break;
        case 3:{var m=n+C.swal_more;f.dmg=D*C.swal_part;
            for(var i=0;i<m;i++){var s=fm_fc_shot(_x,_y,_aim+(i-(m-1)*.5)*C.swal_spread/(m-1),_v.range,i);s.back=_v.pierce ? 1 : 0;array_push(f.shots,s);}
            f.dur=_v.range/C.swal_speed*(_v.pierce ? 2 : 1)+.4;cue="nova_cast";break;}
        case 4:{f.rocks=[];f.dmg=D*n/C.rock_n;var roll=_v.range*C.rock_roll*(_v.pierce ? C.rock_pierce : 1),rr=C.rock_roll_r*(_v.pierce ? C.rock_big : 1);
            for(var i=0;i<C.rock_n;i++){var a=_aim+(i-(C.rock_n-1)*.5)*C.rock_spread/max(1,C.rock_n-1),dd=_v.range*C.rock_land*(i==1 ? 1.12 : 1);
                array_push(f.rocks,{sx:_x,sy:_y,x:_x,y:_y,lx:_x+lengthdir_x(dd,a),ly:_y+lengthdir_y(dd,a),dir:a,st:0,t:-i*.07,h:0,left:roll,hit:[],spin:0,r:rr});}
            f.dur=C.rock_n*.07+C.rock_fly+roll/C.rock_roll_speed+.5;cue="heavy_ring";break;}
        case 5:{f.stars=[];
            for(var i=0;i<n;i++){var a=_aim+(i-(n-1)*.5)*C.star_spread/(n-1),dd=_v.range*C.star_dist*(.85+.3*fm_h(i,f.seed));
                array_push(f.stars,{x:_x+lengthdir_x(dd,a),y:_y+lengthdir_y(dd,a),t:-i*.05,st:0,uses:_v.pierce ? 2 : 1,pt:9});}
            f.dur=C.star_fall+n*.05+C.star_s+.6;cue="skill_113";break;}
        case 6:f.reach=C.claw_reach*(_v.pierce ? C.claw_pierce : 1);f.rip=0;f.heal=0;f.dmg=D*n/C.claw_n*C.claw_part;f.motes=[];f.dur=C.claw_n*C.claw_gap+.4;cue="skill_114";break;
        default:for(var i=0;i<n;i++)array_push(f.shots,fm_fc_shot(_x,_y,_aim+(i-(n-1)*.5)*C.knife_spread/(n-1),_v.range,i));f.dur=_v.range/C.knife_speed+.35;break;
    }
    return cue;
}
/// One simulation step of a salvo (fm_fx_step). t: its own time, pulse: the time since its last event, for the pictures.
function fm_faecher_step(_f,_dt) {
    var C=fm_faecher_cfg(),pl=ObjectPlayer;if(!instance_exists(pl))return;
    _f.pulse+=_dt;_f.t+=_dt;
    for(var i=array_length(_f.pops)-1;i>=0;i--){_f.pops[i].age+=_dt;if(_f.pops[i].age>.25)array_delete(_f.pops,i,1);}
    switch(_f.mode) {
        case 0:fm_fc_breath(_f,_dt,C,pl);break;
        case 1:fm_fc_fly(_f,_dt,C.cry_speed,C.cry_r,_f.pierce);break;
        case 2:fm_fc_shear(_f,_dt,C,pl);break;
        case 3:fm_fc_fly(_f,_dt,C.swal_speed,C.swal_r,true);break;
        case 4:fm_fc_rocks(_f,_dt,C);break;
        case 5:fm_fc_stars(_f,_dt,C);break;
        case 6:fm_fc_claws(_f,_dt,C,pl);break;
        default:fm_fc_fly(_f,_dt,C.knife_speed,C.knife_r,_f.pierce);break;
    }
}
/// Moves the small shots of a salvo straight on. An enemy within _r of a shot is struck once by it (fm_fc_strike); a
/// shot that does not pierce ends there, and a boss stops every shot but the swallow. A swallow with a way back turns round at the end.
function fm_fc_fly(_f,_dt,_spd,_r,_pierce) {
    for(var i=0;i<array_length(_f.shots);i++){var s=_f.shots[i];if(!s.on){s.off+=_dt;continue;}
        var stp=min(s.left,_spd*_dt);s.x+=lengthdir_x(stp,s.dir);s.y+=lengthdir_y(stp,s.dir);s.left-=stp;
        var T=spell_targets(s.x,s.y-10,_r);
        for(var j=0;j<array_length(T);j++){var e=T[j];if(array_contains(s.hit,e.id))continue;
            array_push(s.hit,e.id);var boss=boss_is_actor(e);fm_fc_strike(_f,s,e);
            if(!_pierce || (boss && _f.mode!=3)){s.on=false;break;}}
        if(s.on && s.left<=0){if(s.back>0){s.back--;s.dir+=180;s.left=s.range;s.hit=[];}else s.on=false;}}
}
/// What a hit of a small shot does: the knife only strikes; the crystal slows and, as the third one of its salvo in
/// the same normal enemy, freezes it; the swallow pushes a normal enemy along its way.
function fm_fc_strike(_f,_s,_e) {
    var C=fm_faecher_cfg(),now=global.round_seconds,boss=boss_is_actor(_e);
    if(array_length(_f.pops)<24)array_push(_f.pops,{x:_e.x,y:_e.y,age:0});
    _f.pulse=0;
    if(!spell_v2_hit(_e,max(1,_f.dmg),_f.sid,_f.lv) || !instance_exists(_e) || _e.hp<=0)return;
    switch(_f.mode) {
        case 1:{_e.slow_factor=min(_e.slow_time>0 ? _e.slow_factor : 1,boss ? C.cry_chill_boss : C.cry_chill);_e.slow_time=max(_e.slow_time,round(C.cry_chill_s*room_speed));
            var k=array_get_index(_f.ids,_e.id);if(k<0){array_push(_f.ids,_e.id);array_push(_f.num,0);k=array_length(_f.ids)-1;}
            _f.num[k]++;
            if(_f.num[k]==C.cry_hits && !boss && !(variable_instance_exists(_e,"elem_freeze_lock") && now<_e.elem_freeze_lock)){
                _e.elem_frozen_until=now+C.cry_freeze_s;_e.elem_freeze_lock=now+C.cry_lock;_e.hit_stun=max(_e.hit_stun,C.cry_freeze_s);}
            break;}
        case 3:if(!boss && !(variable_instance_exists(_e,"troom_dummy") && _e.troom_dummy)){_e.knock_vx=lengthdir_x(C.swal_push,_s.dir);_e.knock_vy=lengthdir_y(C.swal_push,_s.dir);}break;
    }
}
/// True when enemy _e stands in the cone from (_x,_y) along _aim, _half degrees to each side (its body counts).
function fm_fc_in_cone(_e,_x,_y,_aim,_half) {
    var dd=point_distance(_x,_y,_e.x,_e.y);
    return dd<=12 || abs(angle_difference(point_direction(_x,_y,_e.x,_e.y),_aim))<=_half+radtodeg(arctan2(_e.contact_radius,dd));
}
/// Glutodem: for a breath the cone stands at the hero's hand, pointing where he cast it. Every tick all in it are hit
/// and set on fire.
function fm_fc_breath(_f,_dt,_C,_pl) {
    _f.x=_pl.x;_f.y=_pl.y;
    if(_f.t>_C.breath_s)return;
    _f.next-=_dt;if(_f.next>0)return;
    _f.next+=_C.breath_tick;
    var T=spell_targets(_f.x,_f.y-10,_f.len);
    for(var i=0;i<array_length(T);i++){var e=T[i];if(!fm_fc_in_cone(e,_f.x,_f.y,_f.aim,_f.half))continue;
        if(spell_v2_hit(e,max(1,_f.dmg*_C.breath_part),_f.sid,_f.lv) && instance_exists(e)){e.burn_time=max(e.burn_time,round(_C.breath_burn_s*room_speed));e.burn_dps=max(e.burn_dps,_f.dmg*_C.breath_burn_part);e.burn_spell_id=_f.sid;e.burn_quiet=true;}}
}
/// Blitzschere: the two bolts stand open for a blink, then close on the line of aim. The left blade strikes whom it
/// sweeps over on the left, the right one on the right, each enemy once. Where they meet, normal enemies are stunned.
/// With "Durchschlag" they open again (st 1) and strike a second time, weaker. pa: the opening angle of the step before.
function fm_fc_shear(_f,_dt,_C,_pl) {
    _f.x=_pl.x;_f.y=_pl.y;
    var u=clamp((_f.t-_C.shear_wait)/_C.shear_close,0,2),back=u>1,ang=_C.shear_open*(back ? (_f.pierce ? u-1 : 0) : 1-u);
    if(_f.t<_C.shear_wait){_f.pa=ang;return;}
    var T=spell_targets(_f.x,_f.y-10,_f.len);
    if(!_f.snapped && u>=1){_f.snapped=true;_f.pulse=0;fg_sfx("e_bolt_hit");s3d_hit(_f.sid,_f.x+lengthdir_x(_f.len*.59,_f.aim),_f.y+lengthdir_y(_f.len*.59,_f.aim),_f.len*.32);light_own(_f.x+lengthdir_x(_f.len*.5,_f.aim),_f.y+lengthdir_y(_f.len*.5,_f.aim),_f.len,fm_col(2,1),.9,.2);
        fm_fc_shear_sweep(_f,_C,T,0,_f.pa,1);
        for(var i=0;i<array_length(T);i++){var e=T[i];if(!instance_exists(e) || e.hp<=0 || boss_is_actor(e) || !fm_fc_in_cone(e,_f.x,_f.y,_f.aim,_C.shear_snap))continue;
            e.hit_stun=max(e.hit_stun,_C.shear_stun);e.shock_time=max(e.shock_time,round(_C.shear_stun*room_speed));}
        _f.pa=0;if(!_f.pierce)return;
        _f.st=1;_f.hitA=[];_f.hitB=[];}
    if(back && !_f.pierce){_f.pa=0;return;}
    fm_fc_shear_sweep(_f,_C,T,min(_f.pa,ang),max(_f.pa,ang),back ? _C.shear_back : 1);
    _f.pa=ang;
}
/// The blades strike everyone of _T between the opening angles _lo and _hi who was not struck by his blade yet.
function fm_fc_shear_sweep(_f,_C,_T,_lo,_hi,_part) {
    for(var i=0;i<array_length(_T);i++){var e=_T[i];if(!instance_exists(e) || e.hp<=0)continue;
        var dd=point_distance(_f.x,_f.y,e.x,e.y);if(dd<10)continue;
        var rel=angle_difference(point_direction(_f.x,_f.y,e.x,e.y),_f.aim),pad=radtodeg(arctan2(_C.shear_w+e.contact_radius,dd));
        if(abs(rel)<_lo-pad || abs(rel)>_hi+pad)continue;
        var H=rel>=0 ? _f.hitA : _f.hitB;if(array_contains(H,e.id))continue;
        array_push(H,e.id);if(array_length(_f.pops)<24)array_push(_f.pops,{x:e.x,y:e.y,age:0});
        spell_v2_hit(e,max(1,_f.dmg*_part),_f.sid,_f.lv);}
}
/// A rock strikes _e; a normal enemy staggers.
function fm_fc_stagger(_e,_dmg,_f,_C) {
    if(spell_v2_hit(_e,_dmg,_f.sid,_f.lv) && instance_exists(_e) && _e.hp>0 && !boss_is_actor(_e))_e.hit_stun=max(_e.hit_stun,_C.rock_stun);
}
/// Geroellwurf: every rock flies in a high arc (st 0), lands hard on everyone at its place and rolls on straight
/// through the horde (st 1): who it meets is struck once and staggers. Then it breaks (st 2).
function fm_fc_rocks(_f,_dt,_C) {
    for(var i=0;i<array_length(_f.rocks);i++){var q=_f.rocks[i];q.t+=_dt;
        switch(q.st) {
            case 0:{if(q.t<0)break;var u=min(1,q.t/_C.rock_fly);q.x=lerp(q.sx,q.lx,u);q.y=lerp(q.sy,q.ly,u);q.h=sin(u*pi)*46;
                if(u<1)break;
                q.st=1;q.t=0;q.h=0;_f.pulse=0;fg_sfx("e_earth_hit");light_own(q.x,q.y,80,fm_col(4,1),.5,.15);
                var T=spell_targets(q.x,q.y-10,_C.rock_r);for(var j=0;j<array_length(T);j++){array_push(q.hit,T[j].id);fm_fc_stagger(T[j],max(1,_f.dmg),_f,_C);}
                break;}
            case 1:{var stp=min(q.left,_C.rock_roll_speed*_dt);q.x+=lengthdir_x(stp,q.dir);q.y+=lengthdir_y(stp,q.dir);q.left-=stp;q.spin+=stp/q.r;
                var T=spell_targets(q.x,q.y-10,q.r);for(var j=0;j<array_length(T);j++){var e=T[j];if(array_contains(q.hit,e.id))continue;array_push(q.hit,e.id);fm_fc_stagger(e,max(1,_f.dmg*_C.rock_roll_part),_f,_C);}
                if(q.left<=0 || scenery_point_blocked(q.x,q.y,6)){q.st=2;q.t=0;}
                break;}
        }}
}
/// Sternensaat: every grain falls (st 0) and lies as a star (st 1). An enemy that steps on it makes a pillar of light
/// rise: all round it are struck. Then the star is spent (st 3) or, with "Durchschlag", glows again after a moment
/// (st 2) for a second pillar. pt: the time since its pillar, for the picture.
function fm_fc_stars(_f,_dt,_C) {
    var last=_f.dur-.5;
    for(var i=0;i<array_length(_f.stars);i++){var q=_f.stars[i];q.t+=_dt;q.pt+=_dt;
        switch(q.st) {
            case 0:if(q.t>=_C.star_fall){q.st=1;q.t=0;}break;
            case 1:{if(_f.age>last){q.st=3;q.t=0;break;}
                if(array_length(spell_targets(q.x,q.y-10,_C.star_step))==0)break;
                var T=spell_targets(q.x,q.y-10,_C.star_r);for(var j=0;j<array_length(T);j++)spell_v2_hit(T[j],max(1,_f.dmg*_C.star_part),_f.sid,_f.lv);
                q.pt=0;q.uses--;q.st=q.uses>0 ? 2 : 3;q.t=0;light_own(q.x,q.y,110,fm_col(5,1),.8,.2);
                if(_f.pulse>.08)fg_sfx("e_light_hit");_f.pulse=0;break;}
            case 2:if(q.t>=_C.star_again){q.st=1;q.t=0;}break;
        }}
}
/// Nachtkrallen: three rips, one after the other, through everyone close in front of the hero. Every enemy a rip
/// strikes gives the hero a little life, up to a limit per cast. motes: the sparks that fly to him, for the picture.
function fm_fc_claws(_f,_dt,_C,_pl) {
    _f.x=_pl.x;_f.y=_pl.y;
    for(var i=array_length(_f.motes)-1;i>=0;i--){var m=_f.motes[i];m.age+=_dt;if(m.age>=.35)array_delete(_f.motes,i,1);}
    while(_f.rip<_C.claw_n && _f.t>=_f.rip*_C.claw_gap){_f.rip++;_f.pulse=0;var got=0,T=spell_targets(_f.x,_f.y-10,_f.reach);
        for(var i=0;i<array_length(T);i++){var e=T[i];if(!fm_fc_in_cone(e,_f.x,_f.y,_f.aim,_C.claw_half))continue;
            var ex=e.x,ey=e.y;if(spell_v2_hit(e,max(1,_f.dmg),_f.sid,_f.lv)){got++;if(array_length(_f.motes)<18)array_push(_f.motes,{x:ex,y:ey,age:0});}}
        var h=min(got*_C.claw_heal,_C.claw_heal_cap-_f.heal);
        if(h>0 && _pl.hp>0){_f.heal+=h;var b=_pl.hp;_pl.hp=min(_pl.max_hp,_pl.hp+h);run_stats_heal(_f.sid,_pl.hp-b);if(_pl.hp>b)fx_heal_motes(_pl,_pl.hp-b);}}
}
/// Lines for cards and tooltips (fm_values_text): the numbers of each ability, counted from the damage of the form.
function fm_faecher_text(_sid,_v) {
    var C=fm_faecher_cfg(),d=GetSpellData(_sid),el=fm_own(_sid) ? d.form_el : -1,D=_v.damage,n=max(2,_v.stages),out="";
    switch(el) {
        case 0:out+="\nJe Zug: "+string(max(1,round(D*C.breath_part)))+", "+string(round(C.breath_s/C.breath_tick))+" Zuege | Brand "+string_format(C.breath_burn_s,0,1)+" Sekunden"+(_v.pierce ? " | Reicht weiter" : "");break;
        case 1:out+="\n"+string(n+C.cry_more)+" Kristalle, je "+string(max(1,round(D*C.cry_part)))+" | Drei Treffer: Eis "+string_format(C.cry_freeze_s,0,1)+" Sekunden";break;
        case 2:out+="\nJede Klinge: "+string(max(1,round(D*C.shear_part*n/4)))+" | Wo sie zuschnappt: Betaeubung "+string_format(C.shear_stun,0,1)+" Sekunden"+(_v.pierce ? " | Oeffnet sich noch einmal" : "");break;
        case 3:out+="\n"+string(n+C.swal_more)+" Schwalben, je "+string(max(1,round(D*C.swal_part)))+" | Fliegen durch alle hindurch"+(_v.pierce ? " und kehren um" : "");break;
        case 4:out+="\nDrei Brocken | Aufschlag: "+string(max(1,round(D*n/C.rock_n)))+" | Ueberrollt: "+string(max(1,round(D*n/C.rock_n*C.rock_roll_part)));break;
        case 5:out+="\n"+string(n)+" Sterne, "+string(C.star_s)+" Sekunden | Lichtsaeule: "+string(max(1,round(D*C.star_part)))+(_v.pierce ? " | Jeder Stern zuendet zweimal" : "");break;
        case 6:out+="\nDrei Risse, je "+string(max(1,round(D*n/C.claw_n*C.claw_part)))+" | Je Getroffenem "+string_format(C.claw_heal,0,2)+" Leben, hoechstens "+string_format(C.claw_heal_cap,0,1);break;
        default:out+="\n"+string(n)+" Messer, je "+string(round(D))+(_v.pierce ? " | Fliegen durch normale Gegner" : "");break;
    }
    return out;
}

// ---------------- pictures ----------------
/// A wind swallow at (_x,_y) flying in direction _dir: a bright body, two swept wings that beat (_ph), a forked tail
/// and a short streak (inside fm_pb/fm_pe).
function fm_fc_swallow(_x,_y,_dir,_R,_ph,_a) {
    var dx=lengthdir_x(1,_dir),dy=lengthdir_y(1,_dir),nx=-dy,ny=dx,w=2+round((sin(_ph)*.5+.5)*3);
    for(var k=-3;k<=3;k++)fm_q(_x+dx*k,_y+dy*k,_R[k>=1 ? 0 : 1],_a);
    for(var k=1;k<=w;k++){fm_q(_x+nx*k-dx*k*.7,_y+ny*k-dy*k*.7,_R[k<w ? 1 : 2],_a);fm_q(_x-nx*k-dx*k*.7,_y-ny*k-dy*k*.7,_R[k<w ? 1 : 2],_a);}
    fm_q(_x-dx*4+nx,_y-dy*4+ny,_R[2],.8*_a);fm_q(_x-dx*4-nx,_y-dy*4-ny,_R[2],.8*_a);fm_q(_x-dx*5+nx*2,_y-dy*5+ny*2,_R[2],.6*_a);fm_q(_x-dx*5-nx*2,_y-dy*5-ny*2,_R[2],.6*_a);
    for(var k=6;k<=11;k++)fm_q(_x-dx*k,_y-dy*k,_R[2],(1-(k-6)/6)*.5*_a);
}
/// A jagged bolt in the air over the ground line from (_x0,_y0) to (_x1,_y1), 12 px up; its kinks jump with _tk. Every
/// piece stands at its own place (3D), so it sets its own batches: call it outside fm_pb/fm_pe.
function fm_fc_zag(_x0,_y0,_x1,_y1,_R,_sd,_tk,_a,_w3) {
    var len=point_distance(_x0,_y0,_x1,_y1),n=max(2,round(len/16)),dir=point_direction(_x0,_y0,_x1,_y1),px=_x0,py=_y0;
    for(var i=1;i<=n;i++){var u=i/n,off=i<n ? (fm_h(i+_tk*7,_sd)-.5)*10 : 0,qx=lerp(_x0,_x1,u)+lengthdir_x(off,dir+90),qy=lerp(_y0,_y1,u)+lengthdir_y(off,dir+90);
        if(_w3)w3_up((px+qx)*.5,(py+qy)*.5);fm_pb();fm_bold(px,py-12,qx,qy-12,_R,1,_a);fm_pe();px=qx;py=qy;}
}
/// A column of light standing at (_x,_y) that narrows as it fades (_u 0..1). Sets its own batch.
function fm_fc_pillar(_x,_y,_R,_u) {
    var w=_u<.15 ? 4 : round(4*(1-(_u-.15)/.85));
    fm_glow(_x,_y-24,30,_R[1],.5*(1-_u));fm_pb();
    for(var yy=0;yy<150;yy+=2){var al=(1-_u)*(1-yy/150*.75);fm_run(_x-w-1,_x+w+1,_y-yy,_R[2],.6*al);fm_run(_x-w-1,_x+w+1,_y-yy-1,_R[2],.6*al);
        if(w>0){fm_run(_x-w,_x+w,_y-yy,_R[1],al);fm_run(_x-w,_x+w,_y-yy-1,_R[1],al);}
        if(w>1){fm_run(_x-w+2,_x+w-2,_y-yy,_R[0],al);fm_run(_x-w+2,_x+w-2,_y-yy-1,_R[0],al);}}
    fm_dot(_x,_y-10,_R,3,1-_u);fm_pe();
}
/// The small stars where shots struck (upright).
function fm_fc_pops(_f,_R,_w3) {
    for(var i=0;i<array_length(_f.pops);i++){var p=_f.pops[i];if(_w3)w3_up(p.x,p.y);fm_pb();fm_gs_star(p.x,p.y-14,_R,p.age/.25);fm_pe();}
}
/// Draws one salvo (fm_fx_draw). _L: 0 the ground parts (3D: under the figures), 1 the upright parts, 2 both (2D).
function fm_faecher_draw(_f,_t,_w3,_L) {
    if(s3d_form(_f,_w3,_L))return;
    var g=_L!=1,up=_L!=0;
    switch(_f.mode) {
        case 0:fm_fc_draw_breath(_f,_t,_w3,g,up);break;
        case 2:fm_fc_draw_shear(_f,_t,_w3,g,up);break;
        case 4:fm_fc_draw_rocks(_f,_t,_w3,g,up);break;
        case 5:fm_fc_draw_stars(_f,_t,_w3,g,up);break;
        case 6:fm_fc_draw_claws(_f,_t,_w3,g,up);break;
        default:fm_fc_draw_salvo(_f,_t,_w3,g,up);break;
    }
    if(_w3)w3_ground();
}
/// Klingenfaecher, Kristallfaecher, Schwalbenflug: a thin track on the ground behind every shot and a small ring where
/// one struck; the shot itself in the air (a knife, a crystal with its tail, a swallow that beats its wings and weaves).
function fm_fc_draw_salvo(_f,_t,_w3,_g,_up) {
    var R=fm_ramp(_f.el),n=array_length(_f.shots),a=fm_fade(_f,.02,.2),kind=_f.mode;
    if(_g){fm_pb();
        for(var i=0;i<n;i++){var s=_f.shots[i],al=(s.on ? 1 : max(0,1-s.off/.2))*a;if(al<=0)continue;
            var tl=min(kind==3 ? 34 : 22,s.range-s.left);fm_line(s.x-lengthdir_x(tl,s.dir),s.y-lengthdir_y(tl,s.dir),s.x,s.y,R[2],.45*al);}
        for(var i=0;i<array_length(_f.pops);i++){var p=_f.pops[i],u=p.age/.25;fm_ring(p.x,p.y,5+u*9,R[1],(1-u)*.8);}
        fm_pe();}
    if(!_up)return;
    for(var i=0;i<n;i++){var s=_f.shots[i];if(!s.on)continue;
        var wv=kind==3 ? sin(_t*14+s.i*1.7)*4 : 0,px=s.x+lengthdir_x(wv,s.dir+90),py=s.y+lengthdir_y(wv,s.dir+90);
        if(_w3)w3_up(px,py);
        if(kind==1){fm_shot_draw(px,py-10,s.dir,min(16,s.range-s.left),1,1,_t,_f.seed+s.i);continue;}
        fm_pb();if(kind==3)fm_fc_swallow(px,py-12,s.dir,R,_t*18+s.i*2,a);else fm_nv_blade(px,py-9,s.dir,R,a);fm_pe();}
    fm_fc_pops(_f,R,_w3);
}
/// Glutodem: on the ground the cone as a glow with embers that race outward; in the air tongues of flame that are born
/// at the hand, grow on their way and die at the end of the cone.
function fm_fc_draw_breath(_f,_t,_w3,_g,_up) {
    var R=fm_ramp(0),sd=_f.seed,x0=_f.x,y0=_f.y,a=clamp(_f.t/.12,0,1)*clamp((_f.dur-_f.age)/.3,0,1),len=_f.len*clamp(_f.t/.12,0,1),half=_f.half;
    if(a<=0 || len<20)return;
    if(_g){fm_glow(x0+lengthdir_x(len*.55,_f.aim),y0+lengthdir_y(len*.55,_f.aim),len*.5,R[2],.22*a);fm_pb();
        for(var i=0;i<round(len*.9);i++){var sp=.8+fm_h(i,sd)*.9,u=frac(fm_h(i+50,sd)+_t*sp*1.6),ang=_f.aim+(fm_h(i+90,sd)*2-1)*half*(.35+.65*u),rr=12+u*(len-12);
            fm_q(x0+lengthdir_x(rr,ang),y0+lengthdir_y(rr,ang),R[u<.3 ? 0 : (u<.6 ? 1 : (u<.85 ? 2 : 3))],(1-u*.7)*a);}
        fm_pe();}
    if(!_up)return;
    var L=[],m=clamp(round(len/9),8,26);
    for(var i=0;i<m;i++){var sp=.9+fm_h(i,sd+3)*.6,u=frac(fm_h(i+20,sd+3)+_t*sp*1.3),ang=_f.aim+(fm_h(i+40,sd+3)*2-1)*half*(.3+.6*u),rr=16+u*(len-16);
        array_push(L,[lengthdir_x(rr,ang),lengthdir_y(rr,ang),u,i]);}
    array_sort(L,function(_p,_q){return _p[1]-_q[1];});
    for(var i=0;i<m;i++){var q=L[i],px=x0+q[0],py=y0+q[1];if(_w3)w3_up(px,py);fm_pb();fm_fl_flame(px,py,(7+sin(q[2]*pi)*16)*a,R,_t,q[3]+sd,a*(1-q[2]*.4));fm_pe();}
}
/// Blitzschere: on the ground the open jaws as two thin lines with the arc between their tips and the field between
/// them faintly lit; in the air the two bolts; as they meet, one bright bolt along the middle.
function fm_fc_draw_shear(_f,_t,_w3,_g,_up) {
    if(S3D_BODIES){s3d_draw(_f,_w3,_g,_up);return;}
    var R=fm_ramp(2),sd=_f.seed,x0=_f.x,y0=_f.y,a=fm_fade(_f,.04,.25),ang=_f.pa,len=_f.len,tk=floor(_t*20),fl=_f.snapped ? max(0,1-_f.pulse/.25) : 0;
    var ax=x0+lengthdir_x(len,_f.aim+ang),ay=y0+lengthdir_y(len,_f.aim+ang),bx=x0+lengthdir_x(len,_f.aim-ang),by=y0+lengthdir_y(len,_f.aim-ang);
    var mx=x0+lengthdir_x(len,_f.aim),my=y0+lengthdir_y(len,_f.aim);
    if(_g){fm_pb();
        fm_line(x0,y0,ax,ay,R[2],.6*a);fm_line(x0,y0,bx,by,R[2],.6*a);
        if(ang>1)fm_ring(x0,y0,len,R[2],.5*a,_f.aim-ang,_f.aim+ang);
        for(var i=0;i<round(ang*1.2);i++){var u=fm_h(i,sd+tk*.01),aa=_f.aim+(fm_h(i+30,sd+tk*.01)*2-1)*ang,rr=14+u*(len-14);fm_q(x0+lengthdir_x(rr,aa),y0+lengthdir_y(rr,aa),R[1],.5*a);}
        if(fl>0)fm_bold(x0,y0,mx,my,R,1,fl);
        for(var i=0;i<array_length(_f.pops);i++){var p=_f.pops[i],u=p.age/.25;fm_ring(p.x,p.y,5+u*9,R[1],(1-u)*.8);}
        fm_pe();}
    if(!_up)return;
    if(ang>1 || fl<=0){fm_fc_zag(x0,y0,ax,ay,R,sd+1,tk,a,_w3);fm_fc_zag(x0,y0,bx,by,R,sd+2,tk,a,_w3);}
    if(fl>0){if(_w3)w3_up((x0+mx)*.5,(y0+my)*.5);fm_glow((x0+mx)*.5,(y0+my)*.5-12,len*.4,R[1],.5*fl);fm_fc_zag(x0,y0,mx,my,R,sd+9,tk,fl,_w3);}
    fm_fc_pops(_f,R,_w3);
}
/// Geroellwurf: a flying rock with its shadow and a thin ring where it will land; the landing: a ring that runs out
/// and dust; rolling, it leaves two ruts and turns; at the end it breaks into pieces.
function fm_fc_draw_rocks(_f,_t,_w3,_g,_up) {
    var C=fm_faecher_cfg(),R=fm_ramp(4),sd=_f.seed,a=fm_fade(_f,.02,.25);
    if(_g){fm_pb();
        for(var i=0;i<array_length(_f.rocks);i++){var q=_f.rocks[i];if(q.st==0 && q.t<0)continue;
            if(q.st==0){fm_disc(q.x,q.y,max(2,q.r*.6*(1-q.h/80)),c_black,.3*a);fm_wash(q.lx,q.ly,C.rock_r,c_black,.42*a);continue;}
            var ox=lengthdir_x(q.r*.6,q.dir+90),oy=lengthdir_y(q.r*.6,q.dir+90),fade=q.st==2 ? max(0,1-q.t/.3) : 1;
            fm_line(q.lx+ox,q.ly+oy,q.x+ox,q.y+oy,R[3],.45*a*fade);fm_line(q.lx-ox,q.ly-oy,q.x-ox,q.y-oy,R[3],.45*a*fade);
            if(q.st==1 && q.t<.3)fm_wash(q.lx,q.ly,C.rock_r,R[1],(1-q.t/.3)*.38*a);
            fm_disc(q.x,q.y+2,q.r*.7,c_black,.3*a*fade);}
        fm_pe();}
    if(!_up)return;
    for(var i=0;i<array_length(_f.rocks);i++){var q=_f.rocks[i];if(q.st==0 && q.t<0)continue;
        if(q.st==1 && q.t<.35){var p=q.t;if(_w3)w3_up(q.lx,q.ly);fm_pb();
            for(var k=0;k<10;k++){var hh=fm_h(k,sd+i*7),sx=(hh-.5)*2*(14+p*70),sy=-(p*(90+hh*70)-p*p*260);fm_q(q.lx+sx,q.ly-4+sy,R[k<3 ? 1 : 2],(1-p/.35)*a);fm_q(q.lx+sx,q.ly-3+sy,R[3],(1-p/.35)*a);}
            fm_pe();}
        if(_w3)w3_up(q.x,q.y);fm_pb();
        if(q.st<2)fm_gs_boulder(q.x,q.y-q.r-q.h,q.r,R,q.spin,a);
        else {var u=min(1,q.t/.3);for(var k=0;k<7;k++){var hh=fm_h(k,sd+i),ang=k*51+hh*30,rr=u*(8+hh*14);fm_nv_rock(q.x+lengthdir_x(rr,ang),q.y+lengthdir_y(rr,ang)*.5,(5+hh*5)*(1-u),R,(1-u)*a);}}
        fm_pe();}
}
/// Sternensaat: grains fall as bright strokes; a star lies as a small cross of light inside a thin ring that shows
/// where a step sets it off; the pillar: a column of light that narrows, and a ring that shows how far it strikes.
function fm_fc_draw_stars(_f,_t,_w3,_g,_up) {
    var C=fm_faecher_cfg(),R=fm_ramp(5);
    if(_g){fm_pb();
        for(var i=0;i<array_length(_f.stars);i++){var q=_f.stars[i];
            if(q.st==1 || q.st==2){var al=q.st==2 ? .35 : min(1,q.t/.15)*(.6+.25*sin(_t*5+i));fm_ring(q.x,q.y,C.star_step,R[2],al*.8);fm_ring(q.x,q.y,2,R[1],al);}
            if(q.pt<.4){var u=q.pt/.4;fm_ring(q.x,q.y,6+u*(C.star_r-6),R[0],1-u);fm_ring(q.x,q.y,7+u*(C.star_r-6),R[2],.6*(1-u));}}
        fm_pe();}
    if(!_up)return;
    for(var i=0;i<array_length(_f.stars);i++){var q=_f.stars[i];if(q.st==0 && q.t<0)continue;
        if(_w3)w3_up(q.x,q.y);
        if(q.st==0){var hy=q.y-(1-q.t/C.star_fall)*150;fm_pb();for(var k=0;k<9;k++)fm_q(q.x,hy-k*2,R[k<2 ? 0 : (k<5 ? 1 : 2)],1-k/9);fm_pe();continue;}
        if(q.st==1 || q.st==2){var tw=q.st==2 ? .4 : .75+.25*sin(_t*7+i*2),s=q.st==2 ? 2 : 3+round(sin(_t*7+i*2)*.5+.5);
            fm_glow(q.x,q.y-3,7,R[1],.35*tw);fm_pb();fm_q(q.x,q.y-3,R[0],tw);
            for(var k=1;k<=s;k++){var c=R[k<2 ? 0 : 1],al=tw*(1-k/(s+1)*.5);fm_q(q.x+k,q.y-3,c,al);fm_q(q.x-k,q.y-3,c,al);fm_q(q.x,q.y-3+k,c,al);fm_q(q.x,q.y-3-k,c,al);}
            fm_pe();}
        if(q.pt<.4)fm_fc_pillar(q.x,q.y,R,q.pt/.4);}
}
/// Nachtkrallen: under each rip a dark arc on the ground; the rip itself three slashes side by side that tear across
/// in front of the hero, bright at the leading tip, thick in the middle; sparks fly from the torn to the hero.
function fm_fc_draw_claws(_f,_t,_w3,_g,_up) {
    var C=fm_faecher_cfg(),R=fm_ramp(6),x0=_f.x,y0=_f.y,hf=C.claw_half;
    if(_g){fm_pb();
        for(var k=0;k<_f.rip;k++){var u=(_f.t-k*C.claw_gap)/.3;if(u>=1)continue;
            fm_ring(x0,y0,lerp(C.claw_near+8,_f.reach,.6),c_black,.4*(1-u),_f.aim-hf,_f.aim+hf);fm_ring(x0,y0,_f.reach,R[2],.5*(1-u),_f.aim-hf,_f.aim+hf);}
        fm_pe();}
    if(!_up)return;
    for(var k=0;k<_f.rip;k++){var age=_f.t-k*C.claw_gap;if(age>=.3)continue;
        var sgn=(k mod 2)==0 ? 1 : -1,head=clamp(age/.1,0,1),a=1-max(0,(age-.12)/.18);
        for(var c=0;c<3;c++){var rr=lerp(C.claw_near+6,_f.reach-4,(c+.5+(k-1)*.18)/3);
            for(var sg=0;sg<5;sg++){var u0=sg/5,u1=min((sg+1)/5,head);if(u0>=head)break;
                var am=_f.aim+sgn*lerp(-hf,hf,(u0+u1)*.5),steps=max(2,ceil(rr*degtorad(2*hf*(u1-u0))));
                if(_w3)w3_up(x0+lengthdir_x(rr,am),y0+lengthdir_y(rr,am));
                fm_pb();
                for(var j=0;j<=steps;j++){var uu=lerp(u0,u1,j/steps),aa=_f.aim+sgn*lerp(-hf,hf,uu),th=sin(uu*pi),px=x0+lengthdir_x(rr,aa),py=y0+lengthdir_y(rr,aa)-12,tip=uu>head-.12;
                    fm_q(px,py,tip ? R[0] : R[1],a);
                    if(th>.3){fm_q(px,py+1,R[2],a);fm_q(px,py-1,tip ? R[1] : R[2],a);}
                    if(th>.75)fm_q(px,py+2,R[3],.8*a);}
                fm_pe();}}}
    for(var i=0;i<array_length(_f.motes);i++){var m=_f.motes[i],u=m.age/.35,px=lerp(m.x,x0,u*u),py=lerp(m.y,y0,u*u);if(_w3)w3_up(px,py);fm_pb();
        fm_q(px,py-12,R[0],1-u*.4);fm_q(px+1,py-12,R[1],.8);fm_q(px,py-11,R[1],.8);fm_q(px-1,py-13,R[2],.6);fm_pe();}
}
