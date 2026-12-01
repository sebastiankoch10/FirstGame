/// Passive abilities since 28.11.2026 (user order and decisions): healing, shields, control and companions instead of
/// plain stat boosts. Six passives (catalog ids 301-306), three slots, levels 1-9. Design: docs/Design/Progression & Builds.md.
/// They must not trivialise the game: limited amounts, cooldowns, conditions; nothing here skips a boss mechanic.
/// All numbers are new, untested design values.
function pv3_values(_sid,_lv) {
    var lv=clamp(_lv,1,9),pw=instance_exists(ObjectPlayer) ? ObjectPlayer.player_power : 0;
    if(lv>=9 && spell_awake(_sid))lv=9+SPELL_AWAKE_LEVELS; // power stage of a complete build (scripts/spell): the formulas run on
    switch(_sid) {
        case 301:return {regen:.2+.2*lv,calm_seconds:4,calm_factor:3};                               // life per second; x3 after 4 s without damage
        case 302:return {capacity:10+6*lv,recharge:7,radius:110,damage:round(18+10*lv+pw*1.5)};      // absorb, seconds without a hit until it refills, burst on break
        case 303:return {capacity:6+4*lv,recharge:10,heal:8+3*lv};                                   // absorb, refill, heal on break
        case 304:return {radius:86+6*lv,slow:.82-.03*lv,boss_slow:.92-.01*lv,pulse_every:8.3-.3*lv,push:110+8*lv};
        case 305:return {every:7.3-.3*lv,damage:round(12+7*lv+pw*1.2),range:380,length:260,width:30,slow_seconds:1.5,slow:.55};
        case 306:return {every:9.4-.4*lv,heal:4+2*lv,damage:round(6+3*lv+pw*.8),range:330};
    }
    return {};
}
/// Readable values for cards and tooltips.
function pv3_values_text(_sid,_lv) {
    var v=pv3_values(_sid,_lv);
    switch(_sid) {
        case 301:return "Heilung: "+string_format(v.regen,0,1)+" Leben / Sekunde\nNach "+string(v.calm_seconds)+" s ohne Schaden: x"+string(v.calm_factor);
        case 302:return "Schild: "+string(v.capacity)+" Schaden\nAufladung nach "+string(v.recharge)+" s ohne Treffer\nExplosion beim Zerbrechen: "+string(v.damage)+" (Radius "+string(v.radius)+")";
        case 303:return "Schild: "+string(v.capacity)+" Schaden\nAufladung nach "+string(v.recharge)+" s ohne Treffer\nHeilung beim Zerbrechen: "+string(v.heal)+" Leben";
        case 304:return "Radius: "+string(v.radius)+"\nVerlangsamung: "+string(round((1-v.slow)*100))+" % (Bosse "+string(round((1-v.boss_slow)*100))+" %)\nFrostpuls alle "+string_format(v.pulse_every,0,1)+" s";
        case 305:return "Sturmlauf alle "+string_format(v.every,0,1)+" s\nSchaden: "+string(v.damage)+"\nVerlangsamt Getroffene "+string_format(v.slow_seconds,0,1)+" s";
        case 306:return "Alle "+string_format(v.every,0,1)+" s: heilt "+string(v.heal)+" Leben\nBei vollem Leben: Lichtschuss "+string(v.damage)+" Schaden";
    }
    return "";
}
function pv3_state(_pl) {
    var token=variable_global_exists("run_token") ? global.run_token : 0;
    if(!variable_instance_exists(_pl,"pv3") || !is_struct(_pl.pv3) || _pl.pv3.token!=token) {
        _pl.pv3={token:token,calm:99,regen_acc:0,motes:0,flash:0,pending_heal:0,aura_tick:0,pulse_t:0,pulse_fx:0,
            burst:{cur:0,max:0},life:{cur:0,max:0},
            stag:{active:false,x:_pl.x,y:_pl.y,t:0,state:0,dir:0,left:0,hit:[],face:1,age:0},
            fairy:{active:false,x:_pl.x,y:_pl.y-38,t:0,age:0}};
    }
    return _pl.pv3;
}
/// Called from apply_passives: shield capacities follow the levels; a new level fills what it adds.
function pv3_apply(_pl) {
    var st=pv3_state(_pl),ids=[302,303],sh=[st.burst,st.life];
    for(var i=0;i<2;i++) {
        var lv=spell_level(ids[i]),mx=lv>0 ? pv3_values(ids[i],lv).capacity : 0;
        if(mx>sh[i].max)sh[i].cur+=mx-sh[i].max;
        sh[i].max=mx;sh[i].cur=min(sh[i].cur,mx);
    }
}
/// Shields take the damage that armour and reduction let through. Returns what is left for the life points.
function pv3_absorb(_pl,_dmg) {
    var st=pv3_state(_pl);st.calm=0;
    if(_dmg<=0)return 0;
    var ids=[302,303],sh=[st.burst,st.life];
    for(var i=0;i<2 && _dmg>0;i++) {
        var s=sh[i];if(s.cur<=0)continue;
        var take=min(s.cur,_dmg);s.cur-=take;_dmg-=take;st.flash=.25;
        run_stats_get(ids[i]).blocked+=take;
        if(s.cur<=0)pv3_shield_break(_pl,ids[i]);
    }
    return _dmg;
}
function pv3_shield_break(_pl,_sid) {
    var lv=spell_level(_sid);if(lv<=0)return;
    var v=pv3_values(_sid,lv),st=pv3_state(_pl);
    if(_sid==302) {
        // the shield bursts against everything close by
        var victims=spell_targets(_pl.x,_pl.y-10,v.radius);
        for(var i=0;i<array_length(victims);i++)if(instance_exists(victims[i]))apply_attack_damage(victims[i],v.damage,_pl,302);
        spell_fx_burst(_pl.x,_pl.y-10,v.radius,4,.4,1);fg_sfx("explosion");run_stats_cast(302);
    } else {
        st.pending_heal+=v.heal;run_stats_cast(303); // applied after the hit, so the heal is not lost at full life
        spell_fx_burst(_pl.x,_pl.y-10,56,6,.35,0);
    }
}
/// After the life points were reduced: the heal of a broken life shield.
function pv3_after_damage(_pl) {
    var st=pv3_state(_pl);
    if(st.pending_heal>0 && _pl.hp>0){var before=_pl.hp;_pl.hp=min(_pl.max_hp,_pl.hp+st.pending_heal);run_stats_heal(303,_pl.hp-before);fx_heal_motes(_pl,_pl.hp-before);}
    st.pending_heal=0;
}
/// Every simulation step (from spell_v2_step): regeneration, shield refill, frost aura, companions.
function pv3_step(_dt) {
    if(!instance_exists(ObjectPlayer) || _dt<=0)return;
    var pl=ObjectPlayer,st=pv3_state(pl);
    st.calm+=_dt;st.flash=max(0,st.flash-_dt);st.pulse_fx=max(0,st.pulse_fx-_dt);
    if(pl.hp<=0)return;
    // 301 Erneuerung
    var l1=spell_level(301);
    if(l1>0 && pl.hp<pl.max_hp) {
        var v1=pv3_values(301,l1),calm=st.calm>=v1.calm_seconds;
        st.regen_acc+=v1.regen*(calm ? v1.calm_factor : 1)*_dt;
        if(st.regen_acc>=1){var add=floor(st.regen_acc),before=pl.hp;st.regen_acc-=add;pl.hp=min(pl.max_hp,pl.hp+add);run_stats_heal(301,pl.hp-before);run_stats_cast(301);
            st.motes++;if(calm || st.motes mod 3==0)fx_heal_motes(pl,pl.hp-before);}
    }
    // 302 / 303 shields refill after a pause without hits
    var ids=[302,303],sh=[st.burst,st.life];
    for(var i=0;i<2;i++) {
        var ls=spell_level(ids[i]);if(ls<=0 || sh[i].cur>=sh[i].max)continue;
        if(st.calm>=pv3_values(ids[i],ls).recharge){sh[i].cur=sh[i].max;st.flash=.3;spell_fx_burst(pl.x,pl.y-10,26,ids[i]==302 ? 4 : 6,.3,0);}
    }
    // 304 Frosthauch: slow aura, refreshed four times a second; a pulse pushes ordinary enemies back
    var l4=spell_level(304);
    if(l4>0) {
        var v4=pv3_values(304,l4);
        st.aura_tick-=_dt;st.pulse_t+=_dt;
        if(st.aura_tick<=0) {
            st.aura_tick=.25;
            var near=0,push=st.pulse_t>=v4.pulse_every;
            with(ObjectMonster)if(hp>0) {
                var dd=point_distance(x,y,pl.x,pl.y);if(dd>v4.radius)continue;
                near++;slow_time=max(slow_time,room_speed*.5);slow_factor=min(slow_factor,v4.slow);
                if(push && dd>0 && !boss_is_actor(id)){var pa=point_direction(pl.x,pl.y,x,y);knock_vx=clamp(knock_vx+lengthdir_x(v4.push,pa),-190,190);knock_vy=clamp(knock_vy+lengthdir_y(v4.push,pa),-190,190);}
            }
            with(ObjectBossMonster)if(hp>0 && point_distance(x,y,pl.x,pl.y)<=v4.radius+body_radius){slow_time=max(slow_time,room_speed*.5);slow_factor=min(slow_factor,v4.boss_slow);}
            if(push && near>0){st.pulse_t=0;st.pulse_fx=.35;spell_fx_burst(pl.x,pl.y-10,v4.radius,2,.35,0);run_stats_cast(304);}
            if(near>0 && vfx_random(1)<.5*fxp_rate()){var fa=vfx_random(360),fr=vfx_random(v4.radius);fxp_add(pl.x+lengthdir_x(fr,fa),pl.y-8+lengthdir_y(fr*.7,fa),0,-10,vfx_random_range(.4,.7),2,1,FXP_SHARD,FXP_EMIT,0,.5,0,.8);}
        }
    }
    // 305 Hirschgeist: follows the hero, charges through the nearest enemies in intervals
    var l5=spell_level(305),sg=st.stag;
    if(l5>0) {
        var v5=pv3_values(305,l5);
        if(!sg.active){sg.active=true;sg.x=pl.x-30;sg.y=pl.y;sg.t=v5.every*.5;sg.state=0;}
        sg.age+=_dt;
        if(sg.state==0) {
            var fd=variable_instance_exists(pl,"facing_direction") ? pl.facing_direction : 0,k5=1-exp(-5*_dt);
            var gx=pl.x-lengthdir_x(34,fd),gy=pl.y-lengthdir_y(22,fd)+4;
            if(abs(gx-sg.x)>2)sg.face=gx>sg.x ? 1 : -1;
            sg.x=lerp(sg.x,gx,k5);sg.y=lerp(sg.y,gy,k5);
            sg.t-=_dt;
            if(sg.t<=0) {
                var tg=combat_nearest(pl,v5.range);
                if(instance_exists(tg)){sg.state=1;sg.dir=point_direction(sg.x,sg.y,tg.x,tg.y);sg.left=v5.length;sg.hit=[];sg.t=v5.every;sg.face=tg.x>=sg.x ? 1 : -1;run_stats_cast(305);}
                else sg.t=.5;
            }
        } else {
            var run=min(sg.left,v5.length/.35*_dt);
            sg.x+=lengthdir_x(run,sg.dir);sg.y+=lengthdir_y(run,sg.dir);sg.left-=run;
            with(ObjectMonster)if(hp>0 && !array_contains(sg.hit,id) && point_distance(x,y,sg.x,sg.y)<=v5.width+contact_radius) {
                array_push(sg.hit,id);slow_time=max(slow_time,v5.slow_seconds*room_speed);slow_factor=min(slow_factor,v5.slow);
                apply_attack_damage(id,v5.damage,pl,305);
            }
            with(ObjectBossMonster)if(hp>0 && !array_contains(sg.hit,id) && point_distance(x,y-20,sg.x,sg.y)<=v5.width+body_radius*.7){array_push(sg.hit,id);apply_attack_damage(id,v5.damage,pl,305);}
            if(vfx_random(1)<.8*fxp_rate())fxp_add(sg.x+vfx_random_range(-4,4),sg.y-8+vfx_random_range(-6,6),-lengthdir_x(30,sg.dir),-lengthdir_y(30,sg.dir),vfx_random_range(.2,.4),6,1,FXP_EMBER,FXP_EMIT,0,2,0,.85);
            if(sg.left<=0)sg.state=0;
        }
    } else sg.active=false;
    // 306 Lichtfee: circles above the hero, heals when he is hurt, otherwise shoots
    var l6=spell_level(306),fy=st.fairy;
    if(l6>0) {
        var v6=pv3_values(306,l6),k6=1-exp(-6*_dt);
        if(!fy.active){fy.active=true;fy.x=pl.x+20;fy.y=pl.y-40;fy.t=v6.every*.5;}
        fy.age+=_dt;
        fy.x=lerp(fy.x,pl.x+lengthdir_x(26,fy.age*70),k6);fy.y=lerp(fy.y,pl.y-38+lengthdir_y(8,fy.age*110),k6);
        fy.t-=_dt;
        if(fy.t<=0) {
            if(pl.hp<pl.max_hp*.9) {
                var hb=pl.hp;pl.hp=min(pl.max_hp,pl.hp+v6.heal);run_stats_heal(306,pl.hp-hb);run_stats_cast(306);fx_heal_motes(pl,pl.hp-hb);
                spell_link(fy.x,fy.y,pl.x,pl.y-14,6);fy.t=v6.every;
            } else {
                var ft=combat_nearest(pl,v6.range);
                if(instance_exists(ft)){spell_link(fy.x,fy.y,ft.x,ft.y-12,7);apply_attack_damage(ft,v6.damage,pl,306);run_stats_cast(306);fy.t=v6.every*.5;}
                else fy.t=.5;
            }
        }
    } else fy.active=false;
}
/// World drawing (with the spell effects): shield rings around the hero, the frost aura, the companions.
function pv3_draw() {
    if(!instance_exists(ObjectPlayer) || !variable_instance_exists(ObjectPlayer,"pv3") || !is_struct(ObjectPlayer.pv3))return;
    var pl=ObjectPlayer,st=pl.pv3,t=current_time/1000,cx=round(pl.x),cy=round(pl.y-12);
    // frost aura: thin ring at the edge of the effect, brighter while the pulse goes out
    var l4=spell_level(304);
    if(l4>0){var v4=pv3_values(304,l4),pa=vfx_palette(2);
        for(var a=0;a<360;a+=12){var on=((a div 12)+floor(t*3)) mod 3!=0;if(on)vfx_px(cx+lengthdir_x(v4.radius,a),cy+10+lengthdir_y(v4.radius*.7,a),1,pa[1],.35+st.pulse_fx*1.5);}
    }
    // shields: no dotted rings since 29.11.2026 (review picture 5); the thin hit outline of the player shows what is left
    // of them (player_hit_outline_draw). Splitterschild since 01.12.2026 (user: "wie so eine Barriere um sich, wie die
    // Frostruestung"): a clear crystal shell around the figure while it holds, plates of crystal turning on its rim,
    // glints running over it and shards circling at the feet; it fades with the charge that is left.
    var sb=st.burst;
    if(sb.max>0 && sb.cur>0) {
        var fill=clamp(sb.cur/sb.max,0,1),pz=vfx_palette(2),fade=.4+.6*fill,bx=cx,by=round(pl.y-26),rx=19,ry=30;
        draw_set_alpha(.09*fade);draw_set_color(pz[1]);draw_ellipse(bx-rx,by-ry,bx+rx,by+ry,false);
        draw_set_alpha(.22*fade);draw_set_color(pz[2]);draw_ellipse(bx-rx,by-ry,bx+rx,by+ry,true);
        for(var i=0;i<12;i++) {
            var a=i*30+t*26,ex=bx+lengthdir_x(rx,a),ey=by+lengthdir_y(ry,a),front=lengthdir_y(1,a)>0,al=(front ? .55 : .22)*fade;
            draw_set_alpha(al);draw_set_color(front ? pz[2] : pz[1]);
            draw_triangle(ex,ey-4,ex-2,ey,ex+2,ey,false);draw_triangle(ex-2,ey,ex+2,ey,ex,ey+3,false);
        }
        var gl=frac(t*.7);vfx_px(round(bx-rx*.55+gl*rx*1.1),round(by-ry*.6+gl*ry*.4),1,c_white,.8*fade*sin(gl*pi)); // a glint runs across the shell
        for(var i=0;i<4;i++) {
            var a=i*90+t*70,sx=bx+lengthdir_x(rx+5,a),sy=round(pl.y-3+lengthdir_y(7,a)),front=lengthdir_y(1,a)>0;
            draw_set_alpha((front ? .9 : .45)*fade);draw_set_color(front ? c_white : pz[2]);
            draw_triangle(sx,sy-7,sx-2,sy-2,sx+2,sy-2,false);draw_triangle(sx-2,sy-2,sx+2,sy-2,sx,sy+1,false);
        }
        draw_set_alpha(1);
    }
    // Hirschgeist
    var sg=st.stag;
    if(sg.active) {
        var spr=asset_get_index("spr_comp_stag"),pg=vfx_palette(6),bob=sg.state==0 ? round(sin(sg.age*4)*1.5) : 0;
        vfx_glow_disc(sg.x,sg.y-10,sg.state==1 ? 18 : 13,pg[1],sg.state==1 ? .28 : .16);
        if(spr>=0)draw_sprite_ext(spr,floor(sg.age*(sg.state==1 ? 14 : 7)) mod 4,round(sg.x),round(sg.y)+bob,sg.face,1,0,c_white,sg.state==1 ? .95 : .8);
        else {vfx_px(sg.x-4,sg.y-12,8,pg[1],.8);vfx_px(sg.x+sg.face*5,sg.y-17,4,pg[2],.9);}
    }
    // Lichtfee
    var fy=st.fairy;
    if(fy.active) {
        var pf=vfx_palette(7),wing=(floor(fy.age*14) mod 2)==0 ? 3 : 2;
        vfx_glow_disc(fy.x,fy.y,8,pf[1],.22);
        vfx_px(fy.x-1,fy.y-1,3,pf[2],1);vfx_px(fy.x-1-wing,fy.y-2,2,pf[1],.85);vfx_px(fy.x+2+wing-1,fy.y-2,2,pf[1],.85);
        vfx_px(fy.x,fy.y+3,1,pf[1],.7);
    }
}
