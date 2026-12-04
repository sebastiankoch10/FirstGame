/// Passive abilities since 28.11.2026 (user order and decisions): healing, shields, control and companions instead of
/// plain stat boosts. Six passives (catalog ids 301-306), three slots, levels 1-9. Design: docs/Design/Progression & Builds.md.
/// They must not trivialise the game: limited amounts, cooldowns, conditions; nothing here skips a boss mechanic.
/// All numbers are new, untested design values.
/// Values of a passive after its choice ranks (scripts/spell_variants).
function pv3_values(_sid,_lv) {return spell_variant_pv3(_sid,pv3_values_base(_sid,_lv));}
function pv3_values_base(_sid,_lv) {
    if(_sid>=307 && _sid<=312)return ab3_pv_values(_sid,_lv); // new passives of 02.12.2026 (scripts/abilities_v3)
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
    if(_sid>=307 && _sid<=312)return ab3_pv_values_text(_sid,_lv);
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
    _dmg=spell_variant_absorb(_pl,_dmg); // overflow and the fairy's light shield take first (choice ranks)
    var ids=[302,303],sh=[st.burst,st.life];
    for(var i=0;i<2 && _dmg>0;i++) {
        var s=sh[i];if(s.cur<=0)continue;
        var take=min(s.cur,_dmg);s.cur-=take;_dmg-=take;st.flash=.25;
        if(ids[i]==303)spell_variant_thorns(_pl,take); // Dornenschild
        run_stats_get(ids[i]).blocked+=take;
        if(s.cur<=0)pv3_shield_break(_pl,ids[i]);
    }
    return _dmg;
}
/// The shells around the hero from the aura sheet (K46 Block 2, Techniken & Farben 2.9): Splitterschild ice, Lebensschild
/// light, Bollwerk steel while it holds; the stronger the charge left, the clearer the shell. _back: far half (ObjectPlayer
/// Draw, behind the figure), otherwise core and near half (pv3_draw, after the light).
function pv3_aura_draw(_pl,_back) {
    if(tech_sprite("aura","k")<0 || !variable_instance_exists(_pl,"pv3") || !is_struct(_pl.pv3))return;
    var st=_pl.pv3,sb=st.burst,sl=st.life,drawn=false;
    if(sb.max>0 && sb.cur>0){tech_aura_draw("aura",_pl.x,_pl.y,2,tech_row(spell_level(302)),.5+.4*clamp(sb.cur/sb.max,0,1),_back,0,1);drawn=true;}
    if(sl.max>0 && sl.cur>0)tech_aura_draw("aura",_pl.x,_pl.y,7,tech_row(spell_level(303)),(drawn ? .3 : .45)+.35*clamp(sl.cur/sl.max,0,1),_back,0,1);
    var S=ab3_pv_state(),lb=spell_level(AB3_BULWARK);
    if(lb>0 && is_struct(S)){var need=spell_var(AB3_BULWARK,"quick") ? .3 : ab3_pv_values(AB3_BULWARK,lb).still;if(S.still>=need)tech_aura_draw("aura",_pl.x,_pl.y,0,tech_row(lb),.55,_back,0,1);}
}
function pv3_shield_break(_pl,_sid) {
    var lv=spell_level(_sid);if(lv<=0)return;
    var v=pv3_values(_sid,lv),st=pv3_state(_pl);
    spell_variant_shield_break(_pl,_sid,v); // hail, second layer, crystal body, weakening, ring of fire
    if(_sid==302) {
        // the shield bursts against everything close by
        var victims=spell_targets(_pl.x,_pl.y-10,v.radius);
        for(var i=0;i<array_length(victims);i++)if(instance_exists(victims[i]))apply_attack_damage(victims[i],v.damage,_pl,302);
        spell_fx_burst(_pl.x,_pl.y-10,v.radius,2,.4,1,"none");tech_fx_add("aura_bruch",_pl.x,_pl.y,2,0,.5,2,1);fg_sfx("explosion");run_stats_cast(302); // the shell breaks (aura sheet of Codex), ice
    } else {
        st.pending_heal+=v.heal;run_stats_cast(303); // applied after the hit, so the heal is not lost at full life
        spell_fx_burst(_pl.x,_pl.y-10,56,7,.35,0,"none");tech_fx_add("aura_bruch",_pl.x,_pl.y,7,0,.5,2,1); // the life shell breaks, light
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
        st.regen_acc+=v1.regen*(calm ? v1.calm_factor : 1)*_dt; // Zaehigkeit adds the same again under 30 % (spell_variant_pv3_step)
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
            // choice ranks: the pulse freezes, the cold hurts, slowed enemies pass the cold on (wider slow ring)
            var fz=spell_var(304,"freeze"),sto=spell_var(304,"storm"),rr=v4.radius*(spell_var(304,"chain") ? 1.6 : 1);
            if(!variable_struct_exists(st,"aura_n"))st.aura_n=0;st.aura_n++;var sdmg=(sto && st.aura_n mod 4==0) ? max(1,round(4+2*l4+pl.player_power*.5)) : 0;
            with(ObjectMonster)if(hp>0) {
                var dd=point_distance(x,y,pl.x,pl.y);if(dd>rr)continue;
                slow_time=max(slow_time,room_speed*.5);slow_factor=min(slow_factor,v4.slow);if(dd>v4.radius)continue;
                near++;if(sdmg>0)apply_attack_damage(id,sdmg,pl,304);
                if(push && fz && !boss_is_actor(id))hit_stun=max(hit_stun,1);
                if(push && dd>0 && !boss_is_actor(id)){var pa=point_direction(pl.x,pl.y,x,y);knock_vx=clamp(knock_vx+lengthdir_x(v4.push,pa),-190,190);knock_vy=clamp(knock_vy+lengthdir_y(v4.push,pa),-190,190);}
            }
            with(ObjectBossMonster)if(hp>0 && point_distance(x,y,pl.x,pl.y)<=v4.radius+body_radius){slow_time=max(slow_time,room_speed*.5);slow_factor=min(slow_factor,v4.boss_slow);}
            if(push && near>0){st.pulse_t=0;st.pulse_fx=.35;spell_fx_burst(pl.x,pl.y-10,v4.radius,2,.35,0);run_stats_cast(304);}
            if(near>0 && vfx_random(1)<.5*fxp_rate()){var fa=vfx_random(360),fr=vfx_random(v4.radius);fxp_add(pl.x+lengthdir_x(fr,fa),pl.y-8+lengthdir_y(fr*.7,fa),0,-10,vfx_random_range(.4,.7),2,1,FXP_SHARD,FXP_EMIT,0,.5,0,.8);}
        }
    }
    // 305 Hirschgeist and 306 Lichtfee (one of each, a second with the choice ranks Herde / Zweite Fee): scripts/spell_variants
    var l5=spell_level(305);
    if(l5>0){var v5=pv3_values(305,l5);pv3_stag_step(pl,st.stag,v5,_dt,0);
        if(spell_var(305,"herd")){if(!variable_struct_exists(st,"stag2"))st.stag2={active:false,x:pl.x,y:pl.y,t:0,state:0,dir:0,left:0,hit:[],face:1,age:0};pv3_stag_step(pl,st.stag2,v5,_dt,1);}
        else if(variable_struct_exists(st,"stag2"))st.stag2.active=false;}
    else {st.stag.active=false;if(variable_struct_exists(st,"stag2"))st.stag2.active=false;}
    var l6=spell_level(306);
    if(l6>0){var v6=pv3_values(306,l6);pv3_fairy_step(pl,st.fairy,v6,_dt,0);
        if(spell_var(306,"second")){if(!variable_struct_exists(st,"fairy2"))st.fairy2={active:false,x:pl.x,y:pl.y-38,t:0,age:0};pv3_fairy_step(pl,st.fairy2,v6,_dt,1);}
        else if(variable_struct_exists(st,"fairy2"))st.fairy2.active=false;}
    else {st.fairy.active=false;if(variable_struct_exists(st,"fairy2"))st.fairy2.active=false;}
    spell_variant_pv3_step(pl,st,_dt); // choice ranks that run over time
    ab3_pv_step(pl,_dt); // new passives (scripts/abilities_v3)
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
    // since K46 Block 2 (04.12.2026) the shells are the aura sheet of Codex (pv3_aura_draw): far half behind the figure,
    // core and near half in front; the drawn crystal shell below stays only where the sheet is missing
    pv3_aura_draw(pl,false);
    var sb=st.burst;
    if(sb.max>0 && sb.cur>0 && tech_sprite("aura","k")<0) {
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
    // Hirschgeist and Lichtfee (and the second of each)
    pv3_stag_draw(st.stag);if(variable_struct_exists(st,"stag2"))pv3_stag_draw(st.stag2);
    pv3_fairy_draw(st.fairy,pl);if(variable_struct_exists(st,"fairy2"))pv3_fairy_draw(st.fairy2,pl);
    spell_variant_pv3_draw(pl,st);ab3_pv_draw(pl);
}
