/// Six new active abilities (user order 02.12.2026: "simpel, aber trotzdem viel Kontext ... viel machen, aber simpel
/// bleiben"), ids 119-124, catalog in tests/tools/build_spell_v2_catalog.py, design and choice ranks in
/// docs/Design/Progression & Builds.md. Each one answers something the game does anyway: Klingenwirbel the combo finish,
/// Bebenschritt the roll, Seelenernte the kills, Glutspur the walking, Frostlanze the strongest enemy and the cold of
/// other abilities, Sturmtotem the place where the hero stands. Pictures with height like the dragon's attacks
/// (shadow on the ground, a body with height, a lit top). Rank 6 brings +40 % damage against normal enemies besides its
/// change (bosses take the damage without it, spell_variant_boss_factor). First values, untested.
#macro AB3_WHIRL 119
#macro AB3_QUAKE 120
#macro AB3_SOULS 121
#macro AB3_TRAIL 122
#macro AB3_LANCE 123
#macro AB3_TOTEM 124
global.ab3_goal_on=false; // enemies look for another goal than the hero (after-image, golem, flight; enemy_pursue)
global.ab3={souls:0,combos:0,throw_t:0,trail:[],trail_x:0,trail_y:0,trail_on:false,walk_t:0,still_t:0,feather_t:0,circle_t:0,rolls:0,totems:[],motes:[],whirl_t:0,whirl_ang:0,roll_x:0,roll_y:0,roll_pending:false,veil_pending:false,tick:0};
function ab3_reset() {global.ab3={souls:0,combos:0,throw_t:0,trail:[],trail_x:0,trail_y:0,trail_on:false,walk_t:0,still_t:0,feather_t:0,circle_t:0,rolls:0,totems:[],motes:[],whirl_t:0,whirl_ang:0,roll_x:0,roll_y:0,roll_pending:false,veil_pending:false,tick:0};}
function ab3_is(_sid) {return _sid>=119 && _sid<=124;}
/// Damage of a cast against normal enemies: rank 6 adds 40 % (the big step of the new abilities).
function ab3_dmg(_sid,_v) {return max(1,round(_v.damage*(spell_level(_sid)>=6 ? 1.7 : 1)));} // 1.4 until 03.12.2026: the new actives fell behind the old ones from rank 6 on (K33)
function ab3_values(_sid) {var lv=spell_level(_sid);return lv>0 ? spell_values(_sid,lv) : undefined;}
function ab3_entry(_sid) {return spell_entry(_sid);}
/// Abilities that never wait for a target in auto_spells_step: true when the slot is handled here.
function ab3_auto(_s,_sid,_v,_pl) {
    if(!ab3_is(_sid))return false;
    switch(_sid) {
        case AB3_WHIRL:cast_spell(_s,noone);return true; // the blades turn all the time; each cast renews them
        case AB3_QUAKE:case AB3_SOULS:case AB3_TRAIL:return true; // roll, kills and walking
        case AB3_LANCE:var t=spell_strongest(_pl,_v.range);if(!instance_exists(t))t=combat_nearest(_pl,_v.range);if(instance_exists(t))cast_spell(_s,t);return true;
        case AB3_TOTEM:if(instance_exists(combat_nearest(_pl,300)))cast_spell(_s,noone);return true;
    }
    return true;
}
/// Cast of a new ability (from cast_spell). Returns true when it was cast.
function ab3_cast(_spell,_target,_v) {
    var sid=_spell.id,pl=ObjectPlayer,A=global.ab3,d=GetSpellData(sid),ok=true;
    switch(sid) {
        case AB3_WHIRL:A.whirl_t=_v.cooldown/60+.2;break;
        case AB3_LANCE:{
            if(!instance_exists(_target))return false;
            var aim=point_direction(pl.x,pl.y-10,_target.x,_target.y-10),n=spell_var(sid,"trident") ? 3 : 1;
            for(var k=0;k<n;k++)spell_field_add(sid,"flance",pl.x,pl.y-10,14,ab3_dmg(sid,_v),2.2,2,{angle:aim+(k-(n-1)*.5)*15,dist:0,len:440,back:false,drop:0});
            fg_sfx("ice");break;}
        case AB3_TOTEM:{
            var two=spell_var(sid,"two"),n=two ? 2 : 1;
            // each pole where the hero stands, it never moves (user 04.12.2026); Zwei Pfaehle plants the second one where he
            // stands 48 px further on or after 1.2 s (wait); until then both stood 42 px left and right of him
            for(var k=0;k<n;k++){array_push(A.totems,{x:pl.x,y:pl.y+4,t:8,zap:0,arc:0,ids:[],dmg:ab3_dmg(sid,_v),wait:k==0 ? 0 : 1.2});if(k==0)tech_summon(pl.x,pl.y+4,3,tech_row(spell_level(AB3_TOTEM)));}
            while(array_length(A.totems)>4)array_delete(A.totems,0,1);
            fg_sfx("lightning");break;}
        default:ok=false;
    }
    if(!ok)return false;
    run_stats_cast(sid);fg_sfx(d.cue);_spell.cooldown=_v.cooldown;_spell.cooldown_timer=_v.cooldown;
    return true;
}
/// Every simulation step (from spell_v2_step).
function ab3_step(_dt) {
    var pl=ObjectPlayer,A=global.ab3;A.tick++;combo_step(_dt);rx_step(_dt);
    ab3_whirl_step(pl,A,_dt);ab3_trail_step(pl,A,_dt);ab3_totem_step(pl,A,_dt);ab3_roll_end(pl,A);
    for(var i=array_length(A.motes)-1;i>=0;i--){var m=A.motes[i];m.t+=_dt*2.2;if(m.t>=1)array_delete(A.motes,i,1);}
}

// ---------------- Klingenwirbel (119): three wind blades turn around the hero; a combo finish flings them out ----------------
function ab3_whirl_radius(_A) {
    var r=spell_var(AB3_WHIRL,"wide") ? 90 : (spell_var(AB3_WHIRL,"tight") ? 42 : 62);
    if(_A.throw_t>0){var p=1-_A.throw_t/(spell_var(AB3_WHIRL,"boomerang") ? .7 : .4),out=sin(p*pi);r+=out*(spell_var(AB3_WHIRL,"boomerang") ? 230 : r*1.4);}
    return r;
}
function ab3_whirl_step(_pl,_A,_dt) {
    if(_A.whirl_t<=0 || spell_level(AB3_WHIRL)<=0)return;
    _A.whirl_t-=_dt;_A.throw_t=max(0,_A.throw_t-_dt);
    var v=ab3_values(AB3_WHIRL),spd=spell_var(AB3_WHIRL,"tight") ? 420 : (spell_var(AB3_WHIRL,"wide") ? 160 : 260),r=ab3_whirl_radius(_A),dmg=ab3_dmg(AB3_WHIRL,v),now=global.round_seconds;
    _A.whirl_ang+=spd*_dt;
    var catcher=spell_var(AB3_WHIRL,"catcher");
    for(var k=0;k<3;k++) {
        var a=_A.whirl_ang+k*120,bx=_pl.x+lengthdir_x(r,a),by=_pl.y-10+lengthdir_y(r*.75,a),T=spell_targets(bx,by,16);
        for(var i=0;i<array_length(T);i++){var e=T[i];if(variable_instance_exists(e,"whirl_next") && e.whirl_next>now)continue;e.whirl_next=now+.35;spell_v2_hit(e,dmg,AB3_WHIRL,spell_level(AB3_WHIRL));}
        if(catcher)for(var b=array_length(global.hostile_bullets)-1;b>=0;b--){var hb=global.hostile_bullets[b];if(instance_exists(hb.owner) && hb.owner.object_index!=ObjectBossMonster && point_distance(hb.x,hb.y,bx,by)<16+hb.radius){spell_fx_burst(hb.x,hb.y,14,0,.2,0);array_delete(global.hostile_bullets,b,1);}}
    }
}
/// A combo finish flings the blades; every third one makes a tornado of them (choice rank 9).
function ab3_on_combo(_pl) {
    var A=global.ab3;
    if(A.whirl_t>0 && spell_level(AB3_WHIRL)>0) {
        A.throw_t=spell_var(AB3_WHIRL,"boomerang") ? .7 : .4;A.combos++;
        if(spell_var(AB3_WHIRL,"twister") && A.combos mod 3==0) {
            var v=ab3_values(AB3_WHIRL),t=combat_nearest(_pl,360),ang=instance_exists(t) ? point_direction(_pl.x,_pl.y,t.x,t.y) : 0;
            spell_field_add(AB3_WHIRL,"twister",_pl.x,_pl.y,46,ab3_dmg(AB3_WHIRL,v),3,0,{angle:ang});
        }
    }
}
function ab3_whirl_draw(_pl,_A) {
    if(_A.whirl_t<=0 || spell_level(AB3_WHIRL)<=0)return;
    var r=ab3_whirl_radius(_A),pal=hzd_palette("wind");
    // HD-2D probe: the blade orbit of Codex at full resolution while the blades circle (thrown blades stay as they are)
    if(_A.throw_t<=0 && hd2d_on() && tech_sprite("klingenwirbel","n")>=0 && hd2d_defer(hd2d_whirl_draw,[_pl.x,_pl.y,r,_A.whirl_ang,spell_level(AB3_WHIRL)]))return;
    for(var k=0;k<3;k++) {
        var a=_A.whirl_ang+k*120,bx=_pl.x+lengthdir_x(r,a),by=_pl.y-10+lengthdir_y(r*.75,a),hy=by-8-4*sin(degtorad(a));
        // finer since 04.12.2026 (user: "zu fett"): blades two thirds as long, a trail of one pixel, a smaller shadow
        draw_set_alpha(.25);draw_set_color(make_color_rgb(10,20,24));draw_ellipse(bx-5,by+9,bx+5,by+12,false); // shadow on the ground
        for(var s=0;s<3;s++){var aa=a-s*9;vfx_pixel_line(_pl.x+lengthdir_x(r,aa),_pl.y-18+lengthdir_y(r*.75,aa),_pl.x+lengthdir_x(r,aa-9),_pl.y-18+lengthdir_y(r*.75,aa-9),1,pal[1],.45-s*.12);}
        var ta=a+90;draw_set_alpha(.95);draw_set_color(pal[2]);draw_triangle(bx+lengthdir_x(7,ta),hy+lengthdir_y(4,ta),bx-lengthdir_x(7,ta),hy-lengthdir_y(4,ta),bx+lengthdir_x(3,a),hy-4,false);
        draw_set_color(pal[1]);draw_triangle(bx+lengthdir_x(7,ta),hy+lengthdir_y(4,ta),bx-lengthdir_x(7,ta),hy-lengthdir_y(4,ta),bx-lengthdir_x(2,a),hy+2,false);
    }
    draw_set_alpha(1);
}

// ---------------- Bebenschritt (120): the ground breaks along the roll ----------------
/// Start of a roll (spell_event_roll): Bebenschritt, the blade veil and the double roll remember where it began.
function ab3_on_roll(_pl) {
    var A=global.ab3;A.roll_x=_pl.x;A.roll_y=_pl.y;
    var e=ab3_entry(AB3_QUAKE);if(is_struct(e) && e.cooldown_timer<=0)A.roll_pending=true;
    if(spell_var(AB3_WHIRL,"veil") && A.whirl_t>0)A.veil_pending=true;
}
/// End of the roll: the quake line, the trench or crater, the golem's fist, every third roll the big quake.
function ab3_roll_end(_pl,_A) {
    if(!(_A.roll_pending || _A.veil_pending) || (variable_instance_exists(_pl,"dodge_timer") && _pl.dodge_timer>0))return;
    if(_A.veil_pending){_A.veil_pending=false;var vw=ab3_values(AB3_WHIRL);if(is_struct(vw)){spell_v2_line(_A.roll_x,_A.roll_y-10,_pl.x,_pl.y-10,22,ab3_dmg(AB3_WHIRL,vw),AB3_WHIRL,spell_level(AB3_WHIRL));spell_link(_A.roll_x,_A.roll_y-10,_pl.x,_pl.y-10,0);}}
    if(!_A.roll_pending)return;
    _A.roll_pending=false;
    var e=ab3_entry(AB3_QUAKE),v=ab3_values(AB3_QUAKE);if(!is_struct(e) || !is_struct(v))return;
    var dmg=ab3_dmg(AB3_QUAKE,v),lv=spell_level(AB3_QUAKE),sx=_A.roll_x,sy=_A.roll_y,ex=_pl.x,ey=_pl.y;
    if(point_distance(sx,sy,ex,ey)<20){var fd=variable_instance_exists(_pl,"facing_direction") ? _pl.facing_direction : 0;ex=sx+lengthdir_x(90,fd);ey=sy+lengthdir_y(90,fd);}
    spell_field_add(AB3_QUAKE,"quake",sx,sy,24,dmg,spell_var(AB3_QUAKE,"trench") ? 3 : .9,5,{ex:ex,ey:ey,after:spell_var(AB3_QUAKE,"after"),trench:spell_var(AB3_QUAKE,"trench")});
    if(spell_var(AB3_QUAKE,"stone"))_pl.stone_until=global.round_seconds+2;
    if(spell_var(AB3_QUAKE,"crater")){spell_v2_area(ex,ey-10,110,round(dmg*1.5),AB3_QUAKE,lv);var cv=spell_targets(ex,ey-10,110);for(var i=0;i<array_length(cv);i++)if(!boss_is_actor(cv[i]))cv[i].hit_stun=max(cv[i].hit_stun,.6);spell_fx_burst(ex,ey-10,110,5,.45,2);fxp_impact(ex,ey-10,5,.6);}
    if(spell_var(AB3_QUAKE,"fist"))spell_field_add(AB3_QUAKE,"fist",sx,sy-10,70,dmg*2,.9,5);
    _A.rolls++;
    if(spell_var(AB3_QUAKE,"quake") && _A.rolls mod 3==0) {
        var r=combat_view_rect(0),q=round(dmg*.5),pl0=_pl;
        with(ObjectMonster)if(hp>0 && point_in_rectangle(x,y,r.left,r.top,r.right,r.bottom)){hit_stun=max(hit_stun,1);apply_attack_damage(id,q,pl0,AB3_QUAKE);}
        fx_shock(_pl.x,_pl.y,220,3);
    }
    run_stats_cast(AB3_QUAKE);fg_sfx("explosion");e.cooldown_timer=e.cooldown;
}

// ---------------- Seelenernte (121): kills give souls; a swarm hunts the strongest enemy ----------------
/// A normal enemy or an elite died (ObjectMonster Step): souls, poison that jumps on, the risen elite.
function spell_event_kill(_e) {
    if(spell_legacy())return;
    rx_on_death(_e); // soul burn, soul frost (scripts/reactions)
    var A=global.ab3;
    if(spell_level(AB3_SOULS)>0) {
        A.souls++;array_push(A.motes,{x:_e.x,y:_e.y-12,t:0});if(array_length(A.motes)>24)array_delete(A.motes,0,1);
        if(spell_var(AB3_SOULS,"thread") && instance_exists(ObjectPlayer)){var pl=ObjectPlayer,b=pl.hp;pl.hp=min(pl.max_hp,pl.hp+.5);run_stats_heal(AB3_SOULS,pl.hp-b);}
        if(spell_var(AB3_SOULS,"shield") && instance_exists(ObjectPlayer)){var st=pv3_state(ObjectPlayer);if(!variable_struct_exists(st,"soul"))st.soul=0;st.soul=min(30,st.soul+1);}
        if(A.souls>=(spell_var(AB3_SOULS,"hunger") ? 8 : 12)){A.souls=0;ab3_swarm(ObjectPlayer);}
        if(spell_var(AB3_SOULS,"raise") && elite_is(_e)){var v=ab3_values(AB3_SOULS);spell_field_add(AB3_SOULS,"summon",_e.x,_e.y-20,300,max(1,round(ab3_dmg(AB3_SOULS,v)*.25)),8,4,{servant:true});}
    }
    if(variable_instance_exists(_e,"poison_t") && _e.poison_t>global.round_seconds) { // Dornenwall: the poison jumps on
        var n=spell_targets(_e.x,_e.y-10,70);for(var i=0;i<min(3,array_length(n));i++)if(n[i]!=_e && !boss_is_actor(n[i])){n[i].poison_t=global.round_seconds+4;n[i].burn_time=max(n[i].burn_time,240);n[i].burn_dps=max(n[i].burn_dps,_e.burn_dps);n[i].burn_spell_id=308;}
    }
}
function ab3_swarm(_pl) {
    if(!instance_exists(_pl))return;
    var v=ab3_values(AB3_SOULS);if(!is_struct(v))return;
    var targets=[],n=spell_var(AB3_SOULS,"three") ? 3 : 1,list=[];
    with(ObjectBossMonster)if(hp>0)array_push(list,{e:id,w:1000000000});
    with(ObjectMonster)if(hp>0 && point_distance(x,y,_pl.x,_pl.y)<520)array_push(list,{e:id,w:max_hp*(elite_is(id) ? 10 : 1)});
    array_sort(list,function(_a,_b){return _b.w-_a.w;});
    for(var i=0;i<min(n,array_length(list));i++)spell_field_add(AB3_SOULS,"souls",_pl.x,_pl.y-20,50,max(1,round(ab3_dmg(AB3_SOULS,v)*(n>1 ? .5 : 1))),3,4,{target:list[i].e,arrived:false});
    run_stats_cast(AB3_SOULS);fg_sfx("magic_hit");
}

// ---------------- Glutspur (122): while the hero walks the ground burns behind him ----------------
function ab3_trail_step(_pl,_A,_dt) {
    var lv=spell_level(AB3_TRAIL);if(lv<=0){_A.trail=[];return;}
    var v=spell_values(AB3_TRAIL,lv),dmg=ab3_dmg(AB3_TRAIL,v),life=spell_var(AB3_TRAIL,"wall") ? 3 : 2;
    if(!_A.trail_on){_A.trail_on=true;_A.trail_x=_pl.x;_A.trail_y=_pl.y;}
    var moved=point_distance(_A.trail_x,_A.trail_y,_pl.x,_pl.y);
    if(moved>=18) {
        _A.trail_x=_pl.x;_A.trail_y=_pl.y;_A.still_t=0;
        array_push(_A.trail,{x:_pl.x,y:_pl.y,t:0,life:life});if(array_length(_A.trail)>40)array_delete(_A.trail,0,1);
        // Feuerkreis (choice rank 6): crossing the own trail lights the ground inside the loop
        if(spell_var(AB3_TRAIL,"circle") && _A.circle_t<=0)for(var i=0;i<array_length(_A.trail)-8;i++){var p=_A.trail[i];if(p.t>=1 && point_distance(p.x,p.y,_pl.x,_pl.y)<30){
            var cx=0,cy=0,n=0;for(var j=i;j<array_length(_A.trail);j++){cx+=_A.trail[j].x;cy+=_A.trail[j].y;n++;}cx/=n;cy/=n;
            var rr=0;for(var j=i;j<array_length(_A.trail);j++)rr+=point_distance(cx,cy,_A.trail[j].x,_A.trail[j].y);rr=max(40,rr/n);
            spell_field_add(AB3_TRAIL,"field",cx,cy-6,rr,max(1,round(dmg*.8)),2,1);_A.circle_t=3;fg_sfx("explosion");break;}}
    } else _A.still_t+=_dt;
    _A.circle_t=max(0,_A.circle_t-_dt);
    if(_A.still_t<.3)_A.walk_t+=_dt;else _A.walk_t=0;
    // Inferno (choice rank 9): after 4 s of walking the whole trail goes up at once
    var inferno=spell_var(AB3_TRAIL,"inferno") && _A.walk_t>=4;if(inferno)_A.walk_t=0;
    var tick=(_A.tick mod 15)==0; // four times a second
    for(var i=array_length(_A.trail)-1;i>=0;i--) {
        var p=_A.trail[i];p.t+=_dt;
        if(tick){var T=spell_targets(p.x,p.y-6,24);for(var k=0;k<array_length(T);k++){spell_v2_hit(T[k],dmg,AB3_TRAIL,lv);if(spell_var(AB3_TRAIL,"wall") && !boss_is_actor(T[k])){T[k].slow_time=max(T[k].slow_time,20);T[k].slow_factor=min(T[k].slow_factor,.5);}}}
        if(p.t>=p.life || inferno) {
            if(spell_var(AB3_TRAIL,"fuse") || inferno){spell_v2_area(p.x,p.y-6,40,round(dmg*1.5),AB3_TRAIL,lv);spell_fx_burst(p.x,p.y-6,40,1,.3,1);}
            array_delete(_A.trail,i,1);
        }
    }
    // Phoenixfedern (choice rank 9): fire birds rise from the trail to nearby enemies
    if(spell_var(AB3_TRAIL,"feathers") && array_length(_A.trail)>0){_A.feather_t-=_dt;if(_A.feather_t<=0){_A.feather_t=.6;var p=_A.trail[(_A.tick div 7) mod array_length(_A.trail)],t=combat_nearest(_pl,300);if(instance_exists(t)){spell_v2_hit(t,dmg*2,AB3_TRAIL,lv);spell_link(p.x,p.y-12,t.x,t.y-12,1);spell_fx_burst(t.x,t.y-12,26,1,.3,1);}}}
}
/// Heat veil: on the own trail the hero walks 15 % faster (spell_move_factor).
function ab3_on_trail(_pl) {
    if(!spell_var(AB3_TRAIL,"veil"))return false;
    var T=global.ab3.trail;for(var i=0;i<array_length(T);i++)if(point_distance(T[i].x,T[i].y,_pl.x,_pl.y)<20)return true;
    return false;
}
function ab3_trail_draw(_A) {
    var T=_A.trail,wall=spell_var(AB3_TRAIL,"wall"),pal=vfx_palette(1),ts=current_time/1000;
    for(var i=0;i<array_length(T);i++) {
        var p=T[i],k=clamp(min(p.t/.15,(p.life-p.t)/.4),0,1),h=wall ? 26 : 12;
        draw_set_alpha(.28*k);draw_set_color(make_color_rgb(40,12,4));draw_ellipse(p.x-14,p.y-6,p.x+14,p.y+4,false); // scorched ground
        for(var f=0;f<3;f++){var fx=p.x-8+f*8,fl=h*(.6+.4*sin(ts*9+i+f*2));draw_set_alpha(.75*k);draw_set_color(pal[1]);draw_triangle(fx-4,p.y,fx+4,p.y,fx,p.y-fl,false);draw_set_alpha(.9*k);draw_set_color(pal[2]);draw_triangle(fx-2,p.y,fx+2,p.y,fx,p.y-fl*.55,false);}
    }
    draw_set_alpha(1);
}

// ---------------- Sturmtotem (124): a thunder pole where the hero stood ----------------
function ab3_totem_step(_pl,_A,_dt) {
    var T=_A.totems;if(array_length(T)==0)return;
    var lv=max(1,spell_level(AB3_TOTEM)),fence=spell_var(AB3_TOTEM,"fence"),dome=spell_var(AB3_TOTEM,"dome"),magnet=spell_var(AB3_TOTEM,"magnet");
    for(var i=array_length(T)-1;i>=0;i--) {
        var o=T[i];
        if(variable_struct_exists(o,"wait") && o.wait>0){o.wait-=_dt;if(o.wait<=0 || (i>0 && point_distance(T[i-1].x,T[i-1].y,_pl.x,_pl.y+4)>=48)){o.wait=0;o.x=_pl.x;o.y=_pl.y+4;tech_summon(o.x,o.y,3,tech_row(lv));}continue;}
        o.t-=_dt;o.zap-=_dt;o.arc-=_dt;
        if(o.zap<=0){o.zap=.4;var t=noone,bd=160,ox=o.x,oy=o.y;with(ObjectMonster)if(hp>0){var dd=point_distance(x,y,ox,oy);if(dd<bd){bd=dd;t=id;}}
            if(instance_exists(t)){spell_v2_hit(t,o.dmg,AB3_TOTEM,lv);o.zap_t=o.t;chain_segment_add(o.x,o.y-50,t.x,t.y-12,1);light_own(o.x,o.y-50,90,style_ramp(3)[2],.4,.15);}}
        if(dome){var ox=o.x,oy=o.y,ids=o.ids;with(ObjectMonster)if(hp>0 && !boss_is_actor(id) && !array_contains(ids,id) && point_distance(x,y,ox,oy)<90){array_push(ids,id);hit_stun=max(hit_stun,1);}}
        if(magnet){var ox=o.x,oy=o.y;with(ObjectMonster)if(hp>0 && !boss_is_actor(id)){var dd=point_distance(x,y,ox,oy);if(dd<220 && dd>30){var a=point_direction(x,y,ox,oy);x+=lengthdir_x(60*_dt,a);y+=lengthdir_y(60*_dt,a);}}
            with(ObjectElementParticle){var dd=point_distance(x,y,ox,oy);if(dd<260 && dd>8){var a=point_direction(x,y,ox,oy);x+=lengthdir_x(min(dd,120*_dt),a);y+=lengthdir_y(min(dd,120*_dt),a);}}}
        if(o.arc<=0) {
            o.arc=.3;
            if(spell_var(AB3_TOTEM,"two") || fence)for(var j=0;j<array_length(T);j++)if(j>i && !(variable_struct_exists(T[j],"wait") && T[j].wait>0)){spell_v2_line(o.x,o.y-30,T[j].x,T[j].y-30,12,max(1,round(o.dmg*.5)),AB3_TOTEM,lv);chain_segment_add(o.x,o.y-48,T[j].x,T[j].y-48,1);}
            if(fence){spell_v2_line(o.x,o.y-30,_pl.x,_pl.y-14,12,max(1,round(o.dmg*.5)),AB3_TOTEM,lv);chain_segment_add(o.x,o.y-48,_pl.x,_pl.y-20,1);}
        }
        if(o.t<=0) {
            tech_summon(o.x,o.y,3,tech_row(lv),true); // the totem vanishes (K46 Vergehen)
            if(spell_var(AB3_TOTEM,"column")){spell_v2_area(o.x,o.y-10,140,o.dmg*3,AB3_TOTEM,lv);chain_segment_add(o.x-30,o.y-280,o.x,o.y-10,2,true);chain_segment_add(o.x+20,o.y-260,o.x,o.y-10,2,true);spell_fx_burst(o.x,o.y-10,140,3,.45,2);spell_impact_light(o.x,o.y-10,140,3,2,true);fg_sfx("lightning");}
            array_delete(T,i,1);
        }
    }
}
/// Überladung (choice rank 3): auto hits near a totem jump to a second enemy (apply_attack_damage, weapon hits).
function ab3_overload(_target,_damage) {
    if(!spell_var(AB3_TOTEM,"overload") || array_length(global.ab3.totems)==0 || !instance_exists(ObjectPlayer))return;
    var pl=ObjectPlayer,near=false;for(var i=0;i<array_length(global.ab3.totems);i++)if(point_distance(global.ab3.totems[i].x,global.ab3.totems[i].y,pl.x,pl.y)<160)near=true;
    if(!near)return;
    var n=spell_targets(_target.x,_target.y-10,120);
    for(var i=0;i<array_length(n);i++)if(n[i]!=_target){apply_attack_damage(n[i],_damage*.5,pl,AB3_TOTEM);chain_segment_add(_target.x,_target.y-12,n[i].x,n[i].y-12,1);break;}
}
function ab3_totem_draw(_A) {
    var T=_A.totems,t=current_time/1000;
    for(var i=0;i<array_length(T);i++) {
        var o=T[i];if(variable_struct_exists(o,"wait") && o.wait>0)continue; // not planted yet
        var k=clamp(min((8-o.t)/.2,o.t/.4),0,1);
        draw_set_alpha(.35*k);draw_set_color(make_color_rgb(10,14,24));draw_ellipse(o.x-12,o.y-4,o.x+12,o.y+4,false);
        // figure of the technique book (K46, Codex formen/sturmtotem): stands, the strike pose while it zaps
        var ze=variable_struct_exists(o,"zap_t") ? o.zap_t-o.t : 9,zp=ze<.25;
        if(tech_form_draw("sturmtotem",zp ? "angriff" : "stehen",o.x,o.y,270,8-o.t,k,1,zp ? (ze<.12 ? 0 : 1) : -1)){
            if(spell_var(AB3_TOTEM,"dome")){draw_set_alpha(.18*k);draw_set_color(style_ramp(3)[2]);draw_ellipse(o.x-90,o.y-60,o.x+90,o.y+60,true);}
            continue;}
        draw_set_alpha(k);draw_set_color(make_color_rgb(70,50,34));draw_rectangle(o.x-3,o.y-46,o.x+3,o.y,false);
        draw_set_color(make_color_rgb(120,90,60));draw_rectangle(o.x-3,o.y-46,o.x-1,o.y,false);
        draw_set_color(make_color_rgb(60,90,140));draw_rectangle(o.x-6,o.y-40,o.x+6,o.y-36,false);
        var gl=.6+.4*sin(t*14+i);vfx_glow_disc(o.x,o.y-52,10,make_color_rgb(130,190,255),.35*gl*k);
        draw_set_color(make_color_rgb(225,245,255));draw_circle(o.x,o.y-52,4,false);
        if(spell_var(AB3_TOTEM,"dome")){draw_set_alpha(.18*k);draw_set_color(style_ramp(3)[1]);draw_ellipse(o.x-90,o.y-60,o.x+90,o.y+60,true);}
    }
    draw_set_alpha(1);draw_set_color(c_white);
}

// ---------------- Field kinds of the new abilities (from spell_variant_field_step / _draw) ----------------
function ab3_field_step(_f,_dt) {
    var pl=ObjectPlayer;
    switch(_f.kind) {
        case "flance": { // Frostlanze: flies fast along its line, hits each enemy once, slowed and frozen ones twice as hard
            var sp=950*_dt,ox=_f.x,oy=_f.y;
            if(!_f.back){_f.dist+=sp;_f.x=_f.sx+lengthdir_x(_f.dist,_f.angle);_f.y=_f.sy+lengthdir_y(_f.dist,_f.angle);
                if(spell_var(AB3_LANCE,"glacier") && _f.dist-_f.drop>=70){_f.drop=_f.dist;spell_field_add(AB3_LANCE,"frost",_f.x,_f.y,30,0,3,2);}
                if(_f.dist>=_f.len){if(spell_var(AB3_LANCE,"return")){_f.back=true;_f.hit_ids=[];}else{if(spell_var(AB3_LANCE,"wall"))ab3_ice_wall(_f.x,_f.y+10,_f.angle);_f.age=_f.duration;}}}
            else {var a=point_direction(_f.x,_f.y,pl.x,pl.y-10),dd=point_distance(_f.x,_f.y,pl.x,pl.y-10);_f.x+=lengthdir_x(min(dd,sp),a);_f.y+=lengthdir_y(min(dd,sp),a);if(dd<=sp)_f.age=_f.duration;}
            var T=spell_targets((ox+_f.x)*.5,(oy+_f.y)*.5,point_distance(ox,oy,_f.x,_f.y)*.5+_f.radius+20);
            for(var i=0;i<array_length(T);i++){var e=T[i];if(array_contains(_f.hit_ids,e.id) || boss_point_segment_distance(e.x,e.y-10,ox,oy,_f.x,_f.y)>_f.radius+e.contact_radius)continue;array_push(_f.hit_ids,e.id);
                var cold=e.slow_time>0 || (variable_instance_exists(e,"hit_stun") && e.hit_stun>0);
                if(spell_v2_hit(e,_f.damage*(cold ? 2 : 1),AB3_LANCE,_f.level)){
                    if(spell_var(AB3_LANCE,"tip") && !boss_is_actor(e)){e.slow_time=max(e.slow_time,120);e.slow_factor=min(e.slow_factor,.5);}
                    if(spell_var(AB3_LANCE,"shatter")){e.shatter_until=global.round_seconds+.5;e.shatter_dmg=max(1,round(_f.damage*.6));e.shatter_sid=AB3_LANCE;}
                    impact_add(e.x,e.y-12,"ice");}}
            break;}
        case "quake": { // Bebenschritt: the line breaks open (once; the trench keeps hurting; an aftershock 0.6 s later)
            var hit=(_f.ticks==0 && _f.age>=.05) || (_f.after && _f.ticks==1 && _f.age>=.65) || (_f.trench && _f.age>=_f.next+.5 && _f.ticks>=1);
            if(hit){_f.next=_f.age;_f.ticks++;var dm=_f.ticks==1 ? _f.damage : round(_f.damage*.4);
                spell_v2_line(_f.x,_f.y-6,_f.ex,_f.ey-6,_f.radius,dm,AB3_QUAKE,_f.level);
                var T=spell_targets((_f.x+_f.ex)*.5,(_f.y+_f.ey)*.5,point_distance(_f.x,_f.y,_f.ex,_f.ey)*.5+30);
                for(var i=0;i<array_length(T);i++)if(!boss_is_actor(T[i]) && boss_point_segment_distance(T[i].x,T[i].y,_f.x,_f.y,_f.ex,_f.ey)<_f.radius+12)T[i].hit_stun=max(T[i].hit_stun,.4);
                fxp_impact(_f.ex,_f.ey-6,5,.3);}
            break;}
        case "fist": // the stone fist falls where the roll began
            if(_f.ticks==0 && _f.age>=.5-tech_fx_lead(.6) && !variable_struct_exists(_f,"pre")){_f.pre=true;tech_fx_add("fall",_f.x,_f.y,5,tech_row(_f.level),.6,0,1);} // K46 Fall, damage column on the hit
            if(_f.ticks==0 && _f.age>=.5){_f.ticks=1;spell_v2_area(_f.x,_f.y,_f.radius,_f.damage,AB3_QUAKE,_f.level);spell_fx_burst(_f.x,_f.y,_f.radius,5,.4,2,"einschlag",tech_row(_f.level));
                tech_fx_add("staubkranz",_f.x,_f.y,5,0,.6,2,1);fxp_impact(_f.x,_f.y,5,.6);fg_sfx("explosion");}
            break;
        case "souls": { // the swarm flies to its target and strikes
            var t=_f.target;if(!instance_exists(t) || t.hp<=0){var n=combat_nearest(pl,520);if(instance_exists(n))_f.target=n;else{_f.age=_f.duration;break;}t=_f.target;}
            var tx=t.x,ty=t.y-14,dd=point_distance(_f.x,_f.y,tx,ty),a=point_direction(_f.x,_f.y,tx,ty),sp=420*_dt;
            _f.x+=lengthdir_x(min(dd,sp),a);_f.y+=lengthdir_y(min(dd,sp),a);
            if(dd<=sp+4){spell_v2_area(tx,ty,_f.radius,_f.damage,AB3_SOULS,_f.level);spell_fx_burst(tx,ty,_f.radius+10,4,.45,2,"einschlag",tech_row(_f.level),1);light_own(tx,ty,140,style_ramp(4)[2],.6,.25);
                if(spell_var(AB3_SOULS,"curse")){var C=spell_targets(tx,ty,90);for(var i=0;i<array_length(C);i++)C[i].curse_until=global.round_seconds+5;spell_field_add(AB3_SOULS,"cursering",tx,ty+10,90,0,5,4);}
                _f.age=_f.duration;}
            break;}
        case "twister": { // the blade tornado wanders through the enemies
            var t=combat_nearest(pl,420);if(instance_exists(t))_f.angle=point_direction(_f.x,_f.y,t.x,t.y);
            _f.x+=lengthdir_x(90*_dt,_f.angle);_f.y+=lengthdir_y(90*_dt,_f.angle);
            if(_f.age>=_f.next){_f.next=_f.age+.25;var T=spell_targets(_f.x,_f.y-10,_f.radius);for(var i=0;i<array_length(T);i++){spell_v2_hit(T[i],_f.damage,AB3_WHIRL,_f.level);if(!boss_is_actor(T[i])){var a=point_direction(_f.x,_f.y,T[i].x,T[i].y)+90;T[i].x+=lengthdir_x(6,a);T[i].y+=lengthdir_y(6,a);}}}
            break;}
        case "cursering":break;
        default:combo_field_step(_f,_dt); // discharges (scripts/combo_charges)
    }
}
function ab3_field_draw(_f,_k) {
    switch(_f.kind) {
        case "flance": { // an ice spear above its shadow
            var a=_f.back ? point_direction(_f.x,_f.y,ObjectPlayer.x,ObjectPlayer.y-10) : _f.angle,tx=_f.x-lengthdir_x(36,a),ty=_f.y-lengthdir_y(36,a);
            draw_set_alpha(.3*_k);draw_set_color(make_color_rgb(10,20,40));draw_line_width(tx,ty+18,_f.x,_f.y+18,4);
            if(tech_flug_draw(_f.x-lengthdir_x(14,a),_f.y-6-lengthdir_y(14,a),2,tech_row(_f.level),a,_f.age,_k,0)){draw_set_alpha(1);return true;} // K46 Flug
            var ir=style_ramp(2);vfx_glow_line(tx,ty-6,_f.x,_f.y-6,8,ir[2],.35*_k);
            vfx_pixel_line(tx,ty-6,_f.x,_f.y-6,3,ir[1],_k);vfx_pixel_line(tx,ty-7,_f.x,_f.y-7,1,ir[0],_k);
            draw_set_alpha(_k);draw_set_color(ir[0]);draw_triangle(_f.x+lengthdir_x(8,a),_f.y-6+lengthdir_y(8,a),_f.x+lengthdir_x(3,a+90),_f.y-6+lengthdir_y(3,a+90),_f.x+lengthdir_x(3,a-90),_f.y-6+lengthdir_y(3,a-90),false);
            return true;}
        case "quake": { // the crack with rocks rising out of it (spikes stand while the trench lasts)
            // K46 second delivery: crests of earth break out along the line as the crack runs (and again with the aftershock);
            // the trench keeps its standing rocks after them
            // full opacity like every one-shot technique (the rank picks the row; the field's rank alpha made them read as dust)
            if(tech_sprite("welle_erde","k")>=0){var qr=tech_row(_f.level);tech_crest_line("welle_erde",_f.x,_f.y,_f.ex,_f.ey,5,qr,_f.age,.5,1,0);
                if(_f.after)tech_crest_line("welle_erde",_f.x,_f.y,_f.ex,_f.ey,5,0,_f.age-.62,.45,.85,0);
                if(!_f.trench || _f.age<.5)return true;}
            var len=point_distance(_f.x,_f.y,_f.ex,_f.ey),a=point_direction(_f.x,_f.y,_f.ex,_f.ey),n=max(3,round(len/16)),pal=hzd_palette("earth");
            for(var i=0;i<=n;i++){var u=i/n,px=lerp(_f.x,_f.ex,u),py=lerp(_f.y,_f.ey,u),up=clamp((_f.age-u*.12)/.12,0,1)*(_f.trench ? 1 : clamp((_f.duration-_f.age)/.4,0,1)),h=round((_f.trench ? 16 : 10)*up*(.7+.3*sin(i*2.3)));
                draw_set_alpha(.5*_k);draw_set_color(make_color_rgb(30,22,14));draw_line_width(px-lengthdir_x(6,a),py-lengthdir_y(6,a),px+lengthdir_x(6,a),py+lengthdir_y(6,a),3);
                if(h>0){draw_set_alpha(_k);draw_set_color(pal[1]);draw_triangle(px-5,py,px+5,py,px+(i mod 2==0 ? -1 : 1),py-h,false);draw_set_color(pal[2]);draw_triangle(px-2,py,px+1,py,px,py-h,false);}}
            return true;}
        case "fist": { // a stone fist falls from above, its shadow grows
            var p=clamp(_f.age/.5,0,1),fy=lerp(_f.y-260,_f.y-10,p*p),pal=hzd_palette("earth");
            draw_set_alpha(.25+.35*p);draw_set_color(make_color_rgb(20,14,8));draw_ellipse(_f.x-_f.radius*p,_f.y+6-_f.radius*.35*p,_f.x+_f.radius*p,_f.y+6+_f.radius*.35*p,false);
            if(_f.ticks==0 && tech_sprite("fall","k")<0){draw_set_alpha(1);draw_set_color(pal[0]);draw_rectangle(_f.x-16,fy-24,_f.x+16,fy+6,false);draw_set_color(pal[1]);draw_rectangle(_f.x-14,fy-22,_f.x+6,fy+4,false);draw_set_color(pal[2]);draw_rectangle(_f.x-14,fy-22,_f.x-8,fy-14,false);}
            return true;}
        case "souls": { // a swarm of dark souls with pale cores
            if(tech_flug_draw(_f.x,_f.y,4,tech_row(_f.level),tech_form_dir(_f,0),_f.age,_k,0))return true; // K46 Flug along its flight
            for(var i=0;i<7;i++){var a=_f.age*500+i*51,sx=_f.x+lengthdir_x(8+i,a),sy=_f.y+lengthdir_y(6+i*.6,a);var ar=style_ramp(4);draw_set_alpha(.8*_k);draw_set_color(ar[3]);draw_circle(sx,sy,3,false);draw_set_color(ar[0]);draw_rectangle(sx,sy,sx+1,sy+1,false);}
            return true;}
        case "twister":hzd_tornado(_f.x,_f.y,_f.radius*.8,68,_f.age,0,_k,_f.x*.3,hzd_palette("wind"),hzd_quality(),false);return true; // lower and slimmer since 04.12.2026 (the hit radius stays)
        case "cursering":draw_set_alpha(.25*_k);draw_set_color(style_ramp(4)[3]);draw_ellipse(_f.x-_f.radius,_f.y-_f.radius*.6,_f.x+_f.radius,_f.y+_f.radius*.6,false);return true; // no turning ring on own areas (user 04.12.2026)
    }
    return combo_field_draw(_f,_k); // discharges (scripts/combo_charges)
}
/// An ice wall across the end of the frost lance: four pillars for four seconds.
function ab3_ice_wall(_x,_y,_a) {for(var i=0;i<4;i++){var o=(i-1.5)*26;array_push(global.spell_pillars,{x:_x+lengthdir_x(o,_a+90),y:_y+lengthdir_y(o,_a+90),t:4});}}
/// World pictures of the new abilities that are no field (blades, trail, totems, soul motes).
function ab3_draw() {
    if(!instance_exists(ObjectPlayer))return;
    var A=global.ab3,pl=ObjectPlayer;
    ab3_trail_draw(A);ab3_totem_draw(A);ab3_whirl_draw(pl,A);combo_glow_draw();rx_draw();
    for(var i=0;i<array_length(A.motes);i++){var m=A.motes[i],mx=lerp(m.x,pl.x,m.t),my=lerp(m.y,pl.y-20,m.t)-sin(m.t*pi)*30;draw_set_alpha(.8);draw_set_color(style_ramp(4)[2]);draw_circle(mx,my,2,false);}
    draw_set_alpha(1);draw_set_color(c_white);
}

// ---------------- Six new passives (survival), ids 307-312 ----------------
#macro AB3_GHOST 307
#macro AB3_THORN 308
#macro AB3_BREATH 309
#macro AB3_BULWARK 310
#macro AB3_GOLEM 311
#macro AB3_DESPAIR 312
/// Values of the new passives per level (with Haki levels: pv3_values passes them on).
function ab3_pv_values(_sid,_lv) {
    var lv=max(1,_lv),pw=instance_exists(ObjectPlayer) ? ObjectPlayer.player_power : 0;
    switch(_sid) {
        case 307:return {heal:2+lv,window:.5};                                          // perfect dodge: roll ready, heal
        case 308:return {damage:round(6+4*lv+pw*.8),push:160,every:1};                  // thorns on touch
        case 309:return {per_enemy:.6+.15*lv,cap:6};                                      // heal per enemy hit by a combo finish
        case 310:return {still:.8,reduce:.18+.015*lv};                                    // standing still: less damage
        case 311:return {hp:50+18*lv,respawn:12,slam:round(8+4*lv+pw),radius:160};         // moss golem
        case 312:return {below:.35,speed:.2,haste:1};                                     // low life: faster, quicker cooldowns
    }
    return undefined;
}
function ab3_pv_values_text(_sid,_lv) {
    var v=ab3_pv_values(_sid,_lv);if(!is_struct(v))return "";
    switch(_sid) {
        case 307:return "Perfektes Ausweichen: Rolle sofort bereit, Heilung "+string(v.heal);
        case 308:return "Dornen: "+string(v.damage)+" Schaden und Rueckstoss bei Beruehrung (je Gegner 1 s)";
        case 309:return "Kombo-Abschluss: "+string_format(v.per_enemy,0,2)+" Leben je getroffenem Gegner (hoechstens "+string(v.cap)+" Gegner)";
        case 310:return "Nach "+string_format(v.still,0,1)+" s Stillstand "+string(round(v.reduce*100))+" % weniger Schaden";
        case 311:return "Golem: "+string(v.hp)+" Leben, zieht nahe Gegner auf sich, steht nach "+string(v.respawn)+" s wieder auf";
        case 312:return "Unter "+string(round(v.below*100))+" % Leben: +"+string(round(v.speed*100))+" % Tempo, Abklingzeiten doppelt so schnell";
    }
    return "";
}
function ab3_pv_state() {
    if(!instance_exists(ObjectPlayer))return undefined;
    var st=pv3_state(ObjectPlayer);
    if(!variable_struct_exists(st,"ab3")){st.ab3={dodge_t:0,counter_until:0,decoy:{t:0,x:0,y:0},rift:0,roll_charge:1,roll_t:0,reset_pending:false,
        still:0,moved_x:ObjectPlayer.x,moved_y:ObjectPlayer.y,rock_done:false,ground_t:0,wave_t:8,low:false,adren_t:0,air_t:0,flee_until:0,
        golems:[],wind_until:0};}
    return st.ab3;
}
/// Under the low-life line of Notwehr.
function ab3_desperate(_pl) {
    var lv=spell_level(AB3_DESPAIR);if(lv<=0)return false;
    return _pl.hp<_pl.max_hp*(spell_var(AB3_DESPAIR,"early") ? .5 : ab3_pv_values(AB3_DESPAIR,lv).below);
}
/// Speed of the hero after the abilities (talent_equipment_apply multiplies moveSpeed by it).
function spell_move_factor(_pl) {
    if(spell_legacy())return 1;
    var k=1,S=ab3_pv_state();
    if(ab3_on_trail(_pl))k*=1.15;                                         // Glutspur: heat veil
    if(is_struct(S) && S.wind_until>global.round_seconds)k*=1.15;          // Kriegeratem: second wind
    if(ab3_desperate(_pl))k*=1.2;                                          // Notwehr
    return k;
}
/// Damage the hero deals after the abilities (apply_attack_damage).
function spell_player_damage_factor() {
    if(spell_legacy() || !instance_exists(ObjectPlayer))return 1;
    var k=1,S=ab3_pv_state();
    if(is_struct(S) && S.counter_until>global.round_seconds)k*=1.3;        // Geisterschritt: counter
    if(spell_var(AB3_DESPAIR,"frenzy") && ab3_desperate(ObjectPlayer))k*=1.3;
    return k;
}
/// Damage the hero takes after the new abilities (spell_variant_damage_taken).
function ab3_damage_taken(_pl) {
    var k=1,S=ab3_pv_state();
    if(variable_instance_exists(_pl,"stone_until") && _pl.stone_until>global.round_seconds)k*=.75; // Bebenschritt: stone skin
    var lb=spell_level(AB3_BULWARK);
    if(lb>0 && is_struct(S)){var v=ab3_pv_values(AB3_BULWARK,lb),need=spell_var(AB3_BULWARK,"quick") ? .3 : v.still;
        if(S.still>=need)k*=1-v.reduce;else if(spell_var(AB3_BULWARK,"wander"))k*=1-v.reduce*.5;}
    return k;
}
/// A hit met the roll's protection (player_receive_damage, player_contact): a perfect dodge.
function spell_event_perfect_dodge(_pl) {
    var lv=spell_level(AB3_GHOST);if(spell_legacy() || lv<=0)return;
    var S=ab3_pv_state();if(global.round_seconds<S.dodge_t)return;S.dodge_t=global.round_seconds+.5;
    var v=ab3_pv_values(AB3_GHOST,lv);
    _pl.dodge_cooldown=0;var b=_pl.hp;_pl.hp=min(_pl.max_hp,_pl.hp+v.heal);run_stats_heal(AB3_GHOST,_pl.hp-b);run_stats_cast(AB3_GHOST);
    spell_fx_burst(_pl.x,_pl.y-14,30,7,.3,1);fg_sfx("spell_upgrade");
    if(spell_var(AB3_GHOST,"counter"))S.counter_until=global.round_seconds+2;
    if(spell_var(AB3_GHOST,"image")){S.decoy.t=2;S.decoy.x=_pl.x;S.decoy.y=_pl.y;}
    if(spell_var(AB3_GHOST,"rift"))with(ObjectMonster)if(hp>0 && !boss_is_actor(id)){slow_time=max(slow_time,60);slow_factor=min(slow_factor,.3);}
    if(spell_var(AB3_GHOST,"strike"))combo_charge_add(_pl,1);
    if(spell_var(AB3_GHOST,"phantom"))_pl.guard_time=max(variable_instance_exists(_pl,"guard_time") ? _pl.guard_time : 0,1.5);
}
/// An enemy touches the hero (player_contact, before the hit): Dornenwall.
function spell_event_touch(_pl,_e) {
    var lv=spell_level(AB3_THORN);if(spell_legacy() || lv<=0 || boss_is_actor(_e))return;
    if(variable_instance_exists(_e,"thorn_next") && _e.thorn_next>global.round_seconds)return;
    var v=ab3_pv_values(AB3_THORN,lv);_e.thorn_next=global.round_seconds+v.every;
    apply_attack_damage(_e,v.damage*(spell_var(AB3_THORN,"sharp") ? 2 : 1),_pl,AB3_THORN);
    var a=point_direction(_pl.x,_pl.y,_e.x,_e.y),far=spell_var(AB3_THORN,"far");_e.knock_vx=lengthdir_x(v.push*(far ? 2 : 1),a);_e.knock_vy=lengthdir_y(v.push*(far ? 2 : 1),a);
    if(far)_e.hit_stun=max(_e.hit_stun,.5);
    if(spell_var(AB3_THORN,"vines"))_e.hit_stun=max(_e.hit_stun,1.5);
    if(spell_var(AB3_THORN,"poison")){_e.poison_t=global.round_seconds+4;_e.burn_time=max(_e.burn_time,240);_e.burn_dps=max(_e.burn_dps,v.damage*.25);_e.burn_spell_id=AB3_THORN;}
    spell_fx_burst(_e.x,_e.y-10,18,6,.2,0);
}
/// A shot of a normal enemy reaches the hero (boss_hazards_step): stopped by the bulwark, thrown back by mirror thorns.
function spell_bullet_intercept(_b,_pl) {
    if(spell_legacy() || !instance_exists(_b.owner) || _b.owner.object_index==ObjectBossMonster)return false;
    var S=ab3_pv_state();
    if(spell_var(AB3_BULWARK,"wall") && is_struct(S) && S.still>=.3){spell_fx_burst(_b.x,_b.y,16,5,.2,0);return true;}
    if(spell_var(AB3_THORN,"mirror")){var t=combat_nearest(_pl,260);if(instance_exists(t) && !boss_is_actor(t)){apply_attack_damage(t,_b.damage*3,_pl,AB3_THORN);spell_link(_pl.x,_pl.y-14,t.x,t.y-12,6);}return false;}
    return false;
}
/// Where an enemy walks to (enemy_pursue): the hero, his after-image, a taunting golem, or away (Notwehr's last spark).
function spell_enemy_goal(_e) {
    var S=ab3_pv_state();if(!is_struct(S))return undefined;
    if(S.flee_until>global.round_seconds && !boss_is_actor(_e) && point_distance(_e.x,_e.y,ObjectPlayer.x,ObjectPlayer.y)<260)return {x:_e.x*2-ObjectPlayer.x,y:_e.y*2-ObjectPlayer.y};
    if(S.decoy.t>0 && !elite_is(_e) && point_distance(_e.x,_e.y,S.decoy.x,S.decoy.y)<250)return {x:S.decoy.x,y:S.decoy.y};
    for(var i=0;i<array_length(S.golems);i++){var g=S.golems[i];if(g.hp>0 && !elite_is(_e) && point_distance(_e.x,_e.y,g.x,g.y)<160)return {x:g.x,y:g.y};}
    return undefined;
}
/// Kriegeratem on a combo finish: heal per enemy in reach, second wind, calm breath, war cry.
function ab3_breath_combo(_pl) {
    var lv=spell_level(AB3_BREATH);if(lv<=0)return;
    var v=ab3_pv_values(AB3_BREATH,lv),cap=spell_var(AB3_BREATH,"deep") ? 12 : v.cap,n=min(cap,array_length(spell_targets(_pl.x,_pl.y-10,120)));
    if(n>0){var h=n*v.per_enemy*((spell_var(AB3_BREATH,"blood") && _pl.hp<_pl.max_hp*.5) ? 2 : 1)*((spell_var(AB3_BREATH,"flawless") && combo_flawless(_pl)>0) ? 2 : 1);
        var b=_pl.hp;_pl.hp=min(_pl.max_hp,_pl.hp+h);run_stats_heal(AB3_BREATH,_pl.hp-b);if(_pl.hp>b)fx_heal_motes(_pl,_pl.hp-b);}
    var S=ab3_pv_state();
    if(spell_var(AB3_BREATH,"wind"))S.wind_until=global.round_seconds+2;
    if(spell_var(AB3_BREATH,"calm"))_pl.dodge_cooldown=max(0,_pl.dodge_cooldown-.5);
    if(spell_var(AB3_BREATH,"cry")){var px=_pl.x,py=_pl.y;with(ObjectMonster)if(hp>0 && !boss_is_actor(id) && point_distance(x,y,px,py)<110){var a=point_direction(px,py,x,y);knock_vx=lengthdir_x(260,a);knock_vy=lengthdir_y(260,a);}spell_fx_burst(_pl.x,_pl.y-10,110,0,.25,1);}
    run_stats_cast(AB3_BREATH);
}
/// Steps of the new passives (end of pv3_step).
function ab3_pv_step(_pl,_dt) {
    var S=ab3_pv_state();if(!is_struct(S))return;
    var moved=point_distance(S.moved_x,S.moved_y,_pl.x,_pl.y)>.5;S.moved_x=_pl.x;S.moved_y=_pl.y;
    // Bollwerk: standing still
    var lb=spell_level(AB3_BULWARK),was=S.still;
    if(moved){
        if(lb>0 && spell_var(AB3_BULWARK,"burst") && was>=1){var fd=point_direction(0,0,_pl.x-_pl.xprevious,_pl.y-_pl.yprevious);spell_field_add(AB3_BULWARK,"quake",_pl.x,_pl.y,26,round(12+6*lb+_pl.player_power),.9,5,{ex:_pl.x+lengthdir_x(160,fd),ey:_pl.y+lengthdir_y(160,fd),after:false,trench:false});}
        S.still=0;S.rock_done=false;}
    else S.still+=_dt;
    if(lb>0) {
        if(spell_var(AB3_BULWARK,"ground") && S.still>=.8 && _pl.hp<_pl.max_hp){S.ground_t+=_dt;if(S.ground_t>=1){S.ground_t=0;var b=_pl.hp;_pl.hp=min(_pl.max_hp,_pl.hp+1);run_stats_heal(AB3_BULWARK,_pl.hp-b);}}
        if(spell_var(AB3_BULWARK,"rock") && S.still>=3 && !S.rock_done){S.rock_done=true;var px=_pl.x,py=_pl.y;with(ObjectMonster)if(hp>0 && !boss_is_actor(id) && point_distance(x,y,px,py)<140){var a=point_direction(px,py,x,y);knock_vx=lengthdir_x(300,a);knock_vy=lengthdir_y(300,a);hit_stun=max(hit_stun,.5);}fx_shock(_pl.x,_pl.y,140,3);}
    }
    // Geisterschritt: after-image, double roll
    if(S.decoy.t>0)S.decoy.t-=_dt;
    if(spell_var(AB3_GHOST,"double")){S.roll_t=max(0,S.roll_t-_dt);if(S.roll_t<=0)S.roll_charge=1;if(S.reset_pending && _pl.dodge_timer<=0){S.reset_pending=false;_pl.dodge_cooldown=0;}}
    // Dornenwall: thorn wave
    if(spell_var(AB3_THORN,"wave")){S.wave_t-=_dt;if(S.wave_t<=0){S.wave_t=8;var v8=ab3_pv_values(AB3_THORN,spell_level(AB3_THORN));spell_v2_area(_pl.x,_pl.y-10,120,v8.damage*2,AB3_THORN,spell_level(AB3_THORN));spell_fx_burst(_pl.x,_pl.y-10,120,6,.35,1);}}
    // Notwehr: entering the low-life state
    var low=ab3_desperate(_pl);S.adren_t=max(0,S.adren_t-_dt);S.air_t=max(0,S.air_t-_dt);
    if(low && !S.low) {
        if(spell_var(AB3_DESPAIR,"adrenaline") && S.adren_t<=0){S.adren_t=30;_pl.guard_time=max(variable_instance_exists(_pl,"guard_time") ? _pl.guard_time : 0,1.5);}
        if(spell_var(AB3_DESPAIR,"air") && S.air_t<=0){S.air_t=60;var b=_pl.hp;_pl.hp=min(_pl.max_hp,_pl.hp+_pl.max_hp*.15);run_stats_heal(AB3_DESPAIR,_pl.hp-b);fx_heal_motes(_pl,_pl.hp-b);}
        if(spell_var(AB3_DESPAIR,"spark")){spell_v2_area(_pl.x,_pl.y-10,140,round(20+8*spell_level(AB3_DESPAIR)+_pl.player_power*2),AB3_DESPAIR,spell_level(AB3_DESPAIR));spell_fx_burst(_pl.x,_pl.y-10,140,1,.45,2);S.flee_until=global.round_seconds+2;
            var nr=tech_row(spell_level(AB3_DESPAIR));tech_fx_add("ring_nova",_pl.x,_pl.y,1,nr,.6,2,tech_fit("ring_nova",nr,140),1,0,0);} // the blast runs out as the nova ring (K46)
        run_stats_cast(AB3_DESPAIR);
    }
    S.low=low;
    ab3_golem_step(_pl,S,_dt);
    global.ab3_goal_on=S.flee_until>global.round_seconds || S.decoy.t>0 || array_length(S.golems)>0;
}
/// Notwehr: cooldowns run twice as fast (spell_cooldowns_step asks for the extra frames).
function ab3_cooldown_haste() {return (!spell_legacy() && instance_exists(ObjectPlayer) && ab3_desperate(ObjectPlayer)) ? 1 : 0;}
/// Moosgolem: one (or two) golems that draw normal enemies, stand up again, slam, root or throw rocks.
function ab3_golem_step(_pl,_S,_dt) {
    var lv=spell_level(AB3_GOLEM);if(lv<=0){_S.golems=[];return;}
    var v=ab3_pv_values(AB3_GOLEM,lv),n=spell_var(AB3_GOLEM,"second") ? 2 : 1,maxhp=v.hp*(spell_var(AB3_GOLEM,"bark") ? 2 : 1);
    while(array_length(_S.golems)<n){array_push(_S.golems,{x:_pl.x+30,y:_pl.y,hp:maxhp,down:0,slam:2,root:2,rock:5,side:array_length(_S.golems),age:0});tech_summon(_pl.x+30,_pl.y,6,tech_row(lv));}
    while(array_length(_S.golems)>n)array_pop(_S.golems);
    for(var i=0;i<array_length(_S.golems);i++) {
        var g=_S.golems[i];g.age+=_dt;
        // falls (Vergehen) and stands up again (Beschwoerung) through the technique book (K46)
        if(g.hp<=0){if(!variable_struct_exists(g,"gone") || !g.gone){g.gone=true;tech_summon(g.x,g.y,6,tech_row(lv),true);}
            g.down-=_dt;if(g.down<=0){g.hp=maxhp;g.gone=false;g.x=_pl.x+(g.side==0 ? 60 : -60);g.y=_pl.y;tech_summon(g.x,g.y,6,tech_row(lv));}continue;}
        // a spot of its own 50-90 px away, heavy and slow (user 04.12.2026: companions need more distance)
        var gsp=companion_spot(g,_pl.x,_pl.y+6,_dt,61+g.side*7,50,90),gx=gsp[0],gy=gsp[1],k=1-exp(-(point_distance(g.x,g.y,gx,gy)>170 ? 3 : 1.5)*_dt);g.x=lerp(g.x,gx,k);g.y=lerp(g.y,gy,k);
        // enemies at the golem hurt it (their own damage per second); thorn bark answers
        var hurt=0,gx0=g.x,gy0=g.y,thorns=spell_var(AB3_GOLEM,"thornbark"),td=round(4+2*lv);
        with(ObjectMonster)if(hp>0 && !boss_is_actor(id) && point_distance(x,y,gx0,gy0)<28){hurt+=damage*_dt;if(thorns && (variable_instance_exists(id,"thorn_next") ? thorn_next : 0)<=global.round_seconds){thorn_next=global.round_seconds+1;apply_attack_damage(id,td,_pl,AB3_GOLEM);}}
        g.hp-=hurt;
        g.slam-=_dt;if(g.slam<=0){g.slam=2;spell_v2_area(g.x,g.y-10,50,v.slam,AB3_GOLEM,lv);}
        if(spell_var(AB3_GOLEM,"ancient")){g.root-=_dt;if(g.root<=0){g.root=2;with(ObjectMonster)if(hp>0 && !boss_is_actor(id) && point_distance(x,y,gx0,gy0)<80)hit_stun=max(hit_stun,.5);spell_fx_burst(g.x,g.y,80,6,.3,0);}}
        if(spell_var(AB3_GOLEM,"throw")){g.rock-=_dt;if(g.rock<=0){g.rock=5;var t=combat_nearest(_pl,360);if(instance_exists(t)){spell_field_add(AB3_GOLEM,"fist",t.x,t.y-10,60,v.slam*2,.9,5);}}}
        if(g.hp<=0) {
            g.down=v.respawn;spell_fx_burst(g.x,g.y-14,40,5,.4,1);
            if(spell_var(AB3_GOLEM,"stones"))for(var s=0;s<6;s++){var a=s*60;spell_v2_area(g.x+lengthdir_x(70,a),g.y+lengthdir_y(50,a),36,v.slam*1.5,AB3_GOLEM,lv);spell_fx_burst(g.x+lengthdir_x(70,a),g.y+lengthdir_y(50,a),36,5,.3,1);}
        }
    }
}
/// The golems: shadow, a blocky stone body with moss, eyes; the after-image of the ghost step.
function ab3_pv_draw(_pl) {
    var S=ab3_pv_state();if(!is_struct(S))return;
    var big=spell_var(AB3_GOLEM,"ancient") ? 1.5 : 1,pal=hzd_palette("earth");
    for(var i=0;i<array_length(S.golems);i++) {
        var g=S.golems[i];if(g.hp<=0)continue;
        // figure of the technique book (K46, Codex formen/moosgolem)
        var gd=tech_form_dir(g,270);
        if(tech_form_draw("moosgolem",g.fmove>0 ? "laufen" : "stehen",g.x,g.y,gd,g.age,1,big))continue;
        var w=round(13*big),h=round(26*big),bob=round(sin(g.age*3)*1);
        draw_set_alpha(.35);draw_set_color(make_color_rgb(10,14,8));draw_ellipse(g.x-w-3,g.y-4,g.x+w+3,g.y+4,false);
        draw_set_alpha(1);draw_set_color(pal[0]);draw_rectangle(g.x-w,g.y-h+bob,g.x+w,g.y,false);
        draw_set_color(pal[1]);draw_rectangle(g.x-w,g.y-h+bob,g.x+w-4,g.y-4,false);
        draw_set_color(make_color_rgb(86,140,62));draw_rectangle(g.x-w,g.y-h+bob,g.x+w,g.y-h+4+bob,false);draw_rectangle(g.x-w,g.y-h+bob,g.x-w+4,g.y-h+12+bob,false);
        draw_set_color(make_color_rgb(255,230,150));draw_rectangle(g.x-5,g.y-h+8+bob,g.x-3,g.y-h+9+bob,false);draw_rectangle(g.x+3,g.y-h+8+bob,g.x+5,g.y-h+9+bob,false);
    }
    if(S.decoy.t>0){draw_set_alpha(.35*clamp(S.decoy.t/.4,0,1));draw_sprite_ext(_pl.sprite_index,_pl.image_index,S.decoy.x,S.decoy.y,_pl.image_xscale,_pl.image_yscale,0,make_color_rgb(170,200,255),.35*clamp(S.decoy.t/.4,0,1));}
    draw_set_alpha(1);draw_set_color(c_white);
}

