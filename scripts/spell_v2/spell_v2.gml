/// Distinct automatic mechanics, bounded effects and shared upgrades. Times in frames unless noted.
function spell_level(_sid) {
    var d=GetSpellData(_sid);if(!is_struct(d))return 0;
    var list=d.type==SPELL_TYPE.ACTIVE ? global.active_spells : global.passive_spells;
    for(var i=0;i<array_length(list);i++)if(list[i].id==_sid)return list[i].level;
    if(variable_global_exists("rx")){var F=global.rx.fused;for(var i=0;i<array_length(F);i++)if(F[i].id==_sid)return F[i].level;} // fused partner (scripts/reactions)
    return 0;
}
function spell_bonus(_sid) {return spell_level(_sid)*GetSpellData(_sid).bonus_per_level;}
function spell_cold_duration_factor() {return 1+spell_level(SPELL.WINTER)*GetSpellData(SPELL.WINTER).status_duration_per_level;}
function spell_build_complete() {
    if(array_length(global.active_spells)<spell_slot_limit(true) || array_length(global.passive_spells)<spell_slot_limit(false))return false;
    for(var g=0;g<2;g++){var list=g==0 ? global.active_spells : global.passive_spells;for(var i=0;i<array_length(list);i++)if(list[i].level<9)return false;}
    return true;
}
function progression_try_level() {
    // A complete build (every ability on rank 9, in its Haki stage) levels on without a choice and brings the growth
    // of the levels (level_growth; K4 1.12.2026: level 60-90 by minute 30 in act 1 level 1). The legacy suites keep the
    // old stop.
    var nothing=spell_build_complete();
    if(global.game_paused || global.game_over || global.round_seconds<global.next_levelup_time || (nothing && spell_legacy()) || global.xp<global.xp_needed)return false;
    global.xp-=global.xp_needed;global.current_level++;global.xp_needed=progression_cost(global.current_level);
    talent_on_level(global.current_level);
    fg_sfx("level_up");fx_levelup();
    if(nothing){global.next_levelup_time=global.round_seconds+progression_config().min_gap;if(instance_exists(ObjectPlayer))apply_passives(ObjectPlayer);}
    else handle_chest_selection("levelup");
    return true;
}
function spell_v2_init() {global.spell_fields=[];global.spell_bursts=[];global.spell_links=[];global.spell_trace_id=0;global.tech_fx=[];}
function spell_link(_ax,_ay,_bx,_by,_element) {
    if(array_length(global.spell_links)>=48)array_delete(global.spell_links,0,1);
    array_push(global.spell_links,{ax:_ax,ay:_ay,bx:_bx,by:_by,element:_element,life:.18});
    fx_spell_link(_ax,_ay,_bx,_by,_element);
}
function spell_v2_values(_sid,_level) {
    var d=GetSpellData(_sid);if(!is_struct(d))return undefined;
    var lv=clamp(floor(_level),1,9),pl=instance_exists(ObjectPlayer) ? ObjectPlayer : noone;
    if(d.type==SPELL_TYPE.PASSIVE) {
        var bonus=d.bonus_per_level*lv;
        if(_sid==SPELL.SHIELD)bonus=min(d.max_reduction,lv*d.bonus_per_level)*100;
        if(_sid==SPELL.MULTISHOT)bonus=ceil(lv/d.projectile_interval);
        return {damage:bonus,cooldown:0,level:lv,orbit_damage:d.shield_damage+lv*d.shield_damage_per_level,projectile_bonus:lv*d.bonus_per_level};
    }
    var power_value=instance_exists(pl) ? pl.player_power : 0;
    var area=instance_exists(pl) && variable_instance_exists(pl,"spell_area") ? pl.spell_area : 1;
    var cdr=instance_exists(pl) && variable_instance_exists(pl,"spell_cdr") ? pl.spell_cdr : 1;
    var extra=instance_exists(pl) ? pl.extra_projectiles : 0;
    var count=d.projectile_count;
    if(_sid==SPELL.FIREBALL || _sid==SPELL.ICEBALL || _sid==SPELL.ARC_BARRAGE)count+=extra;
    if(_sid==SPELL.ARC_BARRAGE)count+=floor((lv-1)/4);
    var damage=round((d.base_damage*(1+(lv-1)*d.scaling.level)+power_value*d.scaling.power)*spell_balance_factor(_sid));
    if(instance_exists(pl) && variable_instance_exists(pl,"split_bonus") && array_contains([101,102,105],_sid))damage+=pl.split_bonus;
    var conductor=instance_exists(pl) ? spell_level(SPELL.CONDUCTOR) : 0;
    // Big step of the pool spells at rank 6 (user order 01.12.2026, before 29.11.: ranks 7-9): the values of `final` in
    // the catalog (wider area, more hits, longer chains, splash, the whole screen), so a spell clears groups of enemies.
    var hi=spell_final_share(d,lv),fa=1,fr=1,fd=1,fchain=0,fhits=0,pierce=false,splash=0,spread=false;
    if(hi>0){var fin=d.final;fa=1+(fin.area-1)*hi;fr=1+(fin.range-1)*hi;fd=1+(fin.damage-1)*hi;fchain=round(fin.chain*hi);fhits=round(fin.hits*hi);pierce=fin.pierce>0;
        if(variable_struct_exists(fin,"splash"))splash=fin.splash*hi;if(variable_struct_exists(fin,"spread"))spread=fin.spread>0;}
    return {damage:round(damage*fd),cooldown:max(18,round(d.cooldown*(1-(lv-1)*d.cooldown_per_level)*cdr)),
        duration:d.duration+(lv-1)*.10,range:array_contains([101,102,105],_sid) ? d.projectile_speed*d.projectile_lifetime : d.target_range,
        radius:(d.explosion_radius+d.radius_per_level*(lv-1))*area*fa,count:count,level:lv,pierce:pierce,splash:splash,spread:spread,
        chain_targets:_sid==SPELL.LIGHTNING ? d.chain_base+floor((lv-1)/3)+(conductor>=5 ? 1 : 0)+(conductor>=9 ? 1 : 0)+fchain : 0,
        chain_range:(d.chain_range+(lv-1)*4)*fr,stages:d.base_count+floor((lv-1)/d.count_every)+fhits,element:d.element};
}
/// Share (0 or 1) of the big step a pool spell has at level _lv: none up to rank 5, all of it from rank 6 on (user order
/// 01.12.2026; before: a third each at ranks 7, 8, 9).
/// Damage factor of one ability after the bot measurement of 03.12.2026 (K33, QA/data/balance-2026-12-03): the four
/// strongest old abilities 30-50 % above the field, Glutspur and Bebenschritt far below it. 1 = catalog value; the
/// legacy mode keeps the catalog.
function spell_balance_factor(_sid) {
    if(spell_legacy())return 1;
    switch(_sid){case 101:case 113:case 114:case 118:return .8;case 122:return 2.5;case 120:return 2;}
    return 1;
}
function spell_final_share(_d,_lv) {
    // the second change of rank 6 (choice ranks, 02.12.2026) replaces the big step by its own form
    return (!spell_legacy() && is_struct(_d) && variable_struct_exists(_d,"final") && spell_variant_pick(_d.id,6)!="b") ? clamp(_lv-5,0,1) : 0;
}
/// Share of a spell's damage that a boss takes (user order 29.11.2026, confirmed 01.12.): the big step is meant for groups
/// of normal enemies and must not turn into boss damage. The damage factor and the extra hits of the big step are divided
/// out again, so one cast harms a boss as much as it did before that growth. A wider area hits a boss once anyway.
function spell_boss_factor(_sid) {
    if(_sid<=0)return 1;
    var d=GetSpellData(_sid);if(!is_struct(d))return 1;
    var lv=spell_level(_sid),hi=spell_final_share(d,lv);if(hi<=0)return 1;
    var base_hits=d.base_count+floor((lv-1)/d.count_every);
    return 1/((1+(d.final.damage-1)*hi)*((base_hits+round(d.final.hits*hi))/base_hits));
}
/// _band: visual band 0-2 (vfx_band of the spell level). Radius stays the hit radius; band only sets intensity.
/// _tech (K46): the sheet of Codex that shows this burst (scripts/technique_fx) instead of the pixel ring and the
/// painted sprite, row _row (tech_row), size _k (0 = fitted to the radius); "none" when another technique already shows
/// it. Light and particles stay.
function spell_fx_burst(_x,_y,_radius,_element,_duration=.4,_band=2,_tech="",_row=0,_k=0) {
    if(_tech!=""){if(_tech!="none")tech_fx_add(_tech,_x,_y,_element,_row,max(.45,_duration+.15),2,_k>0 ? _k : tech_fit(_tech,_row,_radius));}
    else {
        if(array_length(global.spell_bursts)>=64)array_delete(global.spell_bursts,0,1);
        array_push(global.spell_bursts,{x:_x,y:_y,radius:_radius,element:_element,age:0,duration:_duration,band:_band});
    }
    light_pulse(_x,_y,min(280,_radius*1.7),spell_element_color(_element),(_element==3 ? .25 : .5)*vfx_band_alpha(_band),min(.3,_duration)); // lightning: half (user 04.12.2026, "weniger leuchten")
    spell_vfx_burst(_x,_y,_radius,_element,_band);
    fx_spell_burst(_x,_y,_radius,_element,_band); // pixel particles (scripts/fx_spells)
}
function spell_element_color(_element) {
    return style_pal3(_element,0)[1]; // central colour table (style_colors, K46)
}
function spell_targets(_x,_y,_radius) {
    var out=[],types=[ObjectMonster,ObjectBossMonster];
    for(var t=0;t<2;t++)for(var i=0;i<instance_number(types[t]);i++) {
        var e=instance_find(types[t],i);
        if(e.hp>0 && combat_body_distance(e,_x,_y)<=_radius)array_push(out,e);
    }
    return out;
}
function spell_v2_hit(_target,_damage,_sid,_level=1) {
    if(!instance_exists(_target) || _target.hp<=0)return false;
    var d=GetSpellData(_sid),pl=ObjectPlayer;
    if(!apply_attack_damage(_target,_damage,pl,_sid))return false;
    var status=variable_instance_exists(pl,"status_factor") ? pl.status_factor : 1;
    if(d.element==2) {_target.slow_factor=min(_target.slow_time>0 ? _target.slow_factor : 1,d.slow_factor);_target.slow_time=max(_target.slow_time,round((d.slow_time+_level*d.slow_per_level)*status*spell_cold_duration_factor()));}
    if(d.element==3)_target.shock_time=max(_target.shock_time,round(d.shock_time*status));
    if(d.element==1) {
        var dot=(d.ignite_dps+_level*d.ignite_per_level)*(1+pl.fire_bonus);
        if(_target.burn_time<=0 || dot>=_target.burn_dps){_target.burn_dps=dot;_target.burn_spell_id=_sid;_target.burn_quiet=false;}
        _target.burn_time=max(_target.burn_time,round(d.ignite_time*status));
    }
    return true;
}
function spell_v2_area(_x,_y,_radius,_damage,_sid,_level=1) {
    var hits=spell_targets(_x,_y,_radius),count=0;
    for(var i=0;i<array_length(hits);i++)if(spell_v2_hit(hits[i],_damage,_sid,_level))count++;
    return count;
}
function spell_v2_line(_ax,_ay,_bx,_by,_width,_damage,_sid,_level=1) {
    var hits=spell_targets((_ax+_bx)*.5,(_ay+_by)*.5,point_distance(_ax,_ay,_bx,_by)*.5+_width),count=0;
    for(var i=0;i<array_length(hits);i++) {
        var e=hits[i];
        if(boss_point_segment_distance(e.x,e.y-10,_ax,_ay,_bx,_by)<=_width+e.contact_radius)if(spell_v2_hit(e,_damage,_sid,_level))count++;
    }
    return count;
}
function spell_v2_cast(_spell,_target,_v) {
    var sid=_spell.id,d=GetSpellData(sid),pl=ObjectPlayer;
    if(!instance_exists(_target) || array_length(global.spell_fields)>=96)return false;
    var aim=point_direction(pl.x,pl.y-10,_target.x,_target.y-10),tx=_target.x,ty=_target.y-10;
    var f={sid:sid,level:_spell.level,kind:d.mechanic,element:d.element,x:tx,y:ty,sx:pl.x,sy:pl.y-10,
        ex:pl.x+lengthdir_x(_v.range,aim),ey:pl.y-10+lengthdir_y(_v.range,aim),age:0,next:0,ticks:0,
        radius:_v.radius,damage:_v.damage,duration:_v.duration,count:_v.stages,angle:aim,hit_ids:[],return_done:false};
    if(sid==SPELL.LANCE) {
        spell_v2_line(f.sx,f.sy,f.ex,f.ey,f.radius,f.damage,sid,f.level);
        spell_fx_burst(tx,ty,64,4,.4,vfx_band(f.level));f.duration=.28;
    }
    if(sid==SPELL.ORBIT_BLADES || sid==SPELL.WISP){f.x=pl.x;f.y=pl.y-10;}
    f.gap=.35;
    if(sid==SPELL.STONE_SPIKES || sid==SPELL.STARFALL)f.duration=.4+f.count*.35;
    // Sternenfall from rank 6 (user order 01.12.2026, "kann die ganze Map treffen"): the stars strike the enemies seen all
    // over the screen at the moment of the cast, quicker one after the other
    if(sid==SPELL.STARFALL && _v.spread) {
        var pts=[],vr=combat_view_rect(24);
        with(ObjectMonster)if(hp>0 && point_in_rectangle(x,y-10,vr.left,vr.top,vr.right,vr.bottom))array_push(pts,{x:x,y:y-10});
        var n=array_length(pts);f.points=[];
        for(var k=0;k<min(n,f.count);k++)array_push(f.points,pts[floor(frac(k*.6180339887)*n)]); // spread over the list, deterministic
        f.gap=.16;f.duration=.4+f.count*f.gap;
    }
    if(sid==SPELL.THUNDER_SEAL)f.duration=1.35;
    if(sid==SPELL.VERDICT)f.duration=1.5; // the vortex column stays visible 0.75 s after the damage (01.12.2026)
    if(sid==SPELL.PRISM){f.x=pl.x;f.y=pl.y-10;f.ex=tx;f.ey=ty;f.duration=2.5;}
    if(sid==SPELL.GLAIVE){f.x=pl.x;f.y=pl.y-10;f.ex=pl.x+lengthdir_x(min(380,point_distance(pl.x,pl.y,tx,ty)+80),aim);f.ey=pl.y-10+lengthdir_y(min(380,point_distance(pl.x,pl.y,tx,ty)+80),aim);}
    if(!spell_legacy())spell_variant_cast(f,_target,_v); // choice ranks (scripts/spell_variants)
    array_push(global.spell_fields,f);
    run_stats_cast(sid);fg_sfx(d.cue);_spell.cooldown=_v.cooldown;_spell.cooldown_timer=_v.cooldown;
    return true;
}
function spell_v2_step(_dt) {
    if(global.game_paused || !instance_exists(ObjectPlayer))return;
    var dt=min(.05,max(0,_dt)),pl=ObjectPlayer;
    for(var i=array_length(global.spell_links)-1;i>=0;i--){global.spell_links[i].life-=dt;if(global.spell_links[i].life<=0)array_delete(global.spell_links,i,1);}
    for(var i=array_length(global.spell_bursts)-1;i>=0;i--){global.spell_bursts[i].age+=dt;if(global.spell_bursts[i].age>=global.spell_bursts[i].duration)array_delete(global.spell_bursts,i,1);}
    for(var i=array_length(global.spell_fields)-1;i>=0;i--) {
        var f=global.spell_fields[i];f.age+=dt;
        switch(f.kind) {
            case "field":case "gravity":case "prison":
                if(f.kind=="gravity") {
                    var victims=spell_targets(f.x,f.y,f.radius);
                    for(var n=0;n<array_length(victims);n++){var e=victims[n];if(boss_is_actor(e))continue;var oldx=e.x,oldy=e.y,a=point_direction(e.x,e.y-10,f.x,f.y),pull=min(100*dt,point_distance(e.x,e.y-10,f.x,f.y));e.x+=lengthdir_x(pull,a);e.y+=lengthdir_y(pull,a);scenery_resolve(e,oldx,oldy);}
                    // choice ranks: the curse marks what the well holds, twin wells share a beam, the end implodes, swallows or repels
                    if(f.sid==114 && spell_var(114,"curse"))for(var n=0;n<array_length(victims);n++)if(!boss_is_actor(victims[n]))victims[n].curse_until=global.round_seconds+.6;
                    if(variable_struct_exists(f,"beam_to")){if(!variable_struct_exists(f,"beam_t"))f.beam_t=0;f.beam_t-=dt;if(f.beam_t<=0){var bt=f.beam_to;f.beam_t=.3;spell_v2_line(f.x,f.y,bt.x,bt.y,16,max(1,round(f.damage*.5)),f.sid,f.level);spell_link(f.x,f.y,bt.x,bt.y,4);}}
                    if(f.age>=f.duration && !variable_struct_exists(f,"ended")){f.ended=true;spell_gravity_end(f);}
                }
                if(f.age>=f.next) {
                    spell_v2_area(f.x,f.y,f.radius,f.damage,f.sid,f.level);f.next=f.age+.5;f.ticks++;
                    if(f.kind=="prison"){var victims=spell_targets(f.x,f.y,f.radius);for(var n=0;n<array_length(victims);n++)if(!boss_is_actor(victims[n]))victims[n].hit_stun=max(victims[n].hit_stun,.18);}
                    spell_fx_burst(f.x,f.y,f.radius,f.element,.34,vfx_band(f.level));
                }break;
            case "orbit":
                f.x=pl.x;f.y=pl.y-10;
                if(f.age>=f.next){
                    for(var n=0;n<f.count;n++){var a=f.age*190+n*360/f.count;spell_v2_area(f.x+lengthdir_x(f.radius,a),f.y+lengthdir_y(f.radius,a),24,f.damage,f.sid,f.level);}
                    f.next=f.age+.42;
                }break;
            case "summon":
                f.x=pl.x+lengthdir_x(54,f.age*80);f.y=pl.y-45+lengthdir_y(20,f.age*80);
                if(f.age>=f.next){var target=variable_struct_exists(f,"strongest") ? spell_strongest(pl,f.radius) : combat_nearest(pl,f.radius); /* polar star: the strongest */ if(instance_exists(target)){spell_v2_hit(target,f.damage,f.sid,f.level);spell_link(f.x,f.y,target.x,target.y-12,6);spell_fx_burst(target.x,target.y-12,42,6,.4,vfx_band(f.level));f.angle=point_direction(f.x,f.y,target.x,target.y);f.ticks++;}f.next=f.age+max(.25,.65-f.level*.025);}
                break;
            case "spikes":case "meteor":
                // star rain (choice rank 9 of Sternenfall): the pattern starts again until the field ends
                var cy0=variable_struct_exists(f,"cycle") ? f.cycle : 0;
                if(variable_struct_exists(f,"rain") && f.ticks>=f.count && f.age-cy0>.5 && f.age<f.duration-.6){f.cycle=f.age;f.ticks=0;cy0=f.age;f.pre=0;}
                // K46 Block 2: the falling star of the technique book starts tech_fx_lead before its hit (fall sheet, columns 1-2
                // the fall, column 3 the impact in the damage frame)
                if(f.kind=="meteor"){if(!variable_struct_exists(f,"pre"))f.pre=0;var fgap=variable_struct_exists(f,"gap") ? f.gap : .35,fd=.6;
                    if(f.pre<f.count && f.pre>=f.ticks && f.age-cy0>=.28+f.pre*fgap-tech_fx_lead(fd)){var fp=spell_meteor_point(f,f.pre);tech_fx_add("fall",fp[0],fp[1],f.element,tech_row(f.level),fd,0,tech_fit("fall",tech_row(f.level),f.radius));f.pre++;}}
                if(f.ticks<f.count && f.age-cy0>=.28+f.ticks*(variable_struct_exists(f,"gap") ? f.gap : .35)){
                    var mp=spell_meteor_point(f,f.ticks),xx=mp[0],yy=mp[1];
                    spell_v2_area(xx,yy,f.radius,f.damage,f.sid,f.level);spell_fx_burst(xx,yy,f.radius,f.element,.45,vfx_band(f.level),f.kind=="meteor" ? "none" : "");f.ticks++;
                    if(variable_struct_exists(f,"stun")){var sv=spell_targets(xx,yy,f.radius);for(var q=0;q<array_length(sv);q++)if(!boss_is_actor(sv[q]))sv[q].hit_stun=max(sv[q].hit_stun,f.stun);} // the meteor: normal enemies stagger
                    if(variable_struct_exists(f,"rock")){fxp_impact(xx,yy,1,.7);spell_fireball_variants(xx,yy,f.radius/2.6,f.damage/1.5);}
                    spell_impact_light(xx,yy,f.radius,f.element,vfx_band(f.level)); // release phase: light on the damage event
                }break;
            case "seal":case "verdict":
                // K46 Block 2: the column of light of the technique book reaches the ground in the damage frame
                if(f.kind=="verdict" && f.ticks==0 && !variable_struct_exists(f,"col_on") && f.age>=.72-tech_fx_lead(.8)){f.col_on=true;tech_fx_add("lichtsaeule",f.x,f.y-160,f.element,0,.8,0,2);}
                if(f.ticks==0 && f.age>=(f.kind=="seal" ? .9 : .72)) {
                    spell_v2_area(f.x,f.y,f.radius,f.damage,f.sid,f.level);spell_fx_burst(f.x,f.y,f.radius,f.element,.45,vfx_band(f.level),f.kind=="verdict" ? "einschlag" : "",tech_row(f.level),1);f.ticks++; // the column carries the size, the impact stays compact
                    // release phase: light on the damage event, growing with the band (basis: a pulse, endgame: a real flash)
                    spell_impact_light(f.x,f.y,f.radius,f.element,vfx_band(f.level),f.kind=="seal");
                    if(f.kind=="verdict")spell_verdict_variants(f); // choice ranks: marks, little columns, holy ground
                }
                // Sonnenurteil choice ranks: the echo strikes again after 1 s, the wandering column cuts a line
                if(f.kind=="verdict" && f.sid==118 && f.ticks==1 && !variable_struct_exists(f,"child") && spell_var(118,"echo") && f.age>=1.72){spell_v2_area(f.x,f.y,f.radius,f.damage,f.sid,f.level);spell_fx_burst(f.x,f.y,f.radius,f.element,.45,vfx_band(f.level));spell_impact_light(f.x,f.y,f.radius,f.element,vfx_band(f.level));f.ticks++;}
                if(f.kind=="verdict" && variable_struct_exists(f,"wander") && f.ticks>0){f.x+=lengthdir_x(120*dt,f.wander);f.y+=lengthdir_y(120*dt,f.wander);if(f.age>=f.next){f.next=f.age+.3;spell_v2_area(f.x,f.y,f.radius*.7,max(1,round(f.damage*.4)),f.sid,f.level);spell_fx_burst(f.x,f.y,f.radius*.7,f.element,.3,2);}}
                // Sonnenurteil: light streams down the vortex column like the fire of the dragon's beam (visual only)
                if(f.kind=="verdict" && f.ticks>0 && (f.age<.72+.75 || variable_struct_exists(f,"wander")))fxp_flame_line(f.x,f.y-280,270,280,10+f.radius*.03,.8*clamp(1-(f.age-.72)/.75,0,1),FXP_EMIT,f.element);
                break;
            case "glaive":
                var ox=f.x,oy=f.y,p=clamp(f.age/.55,0,1);
                if(f.age<.55){f.x=lerp(f.sx,f.ex,p);f.y=lerp(f.sy,f.ey,p);}
                else {if(!f.return_done){f.hit_ids=[];f.return_done=true;}p=clamp((f.age-.55)/.55,0,1);f.x=lerp(f.ex,pl.x,p);f.y=lerp(f.ey,pl.y-10,p);}
                var victims=spell_targets(f.x,f.y,f.radius+point_distance(ox,oy,f.x,f.y));
                for(var n=0;n<array_length(victims);n++){var e=victims[n];if(array_contains(f.hit_ids,e.id))continue;if(boss_point_segment_distance(e.x,e.y-10,ox,oy,f.x,f.y)<=f.radius+e.contact_radius){spell_v2_hit(e,f.damage,f.sid,f.level);array_push(f.hit_ids,e.id);}}
                break;
            case "seed":
                var a=point_direction(f.x,f.y,f.ex,f.ey),speed_value=430*dt*pl.projectile_factor,dist=point_distance(f.x,f.y,f.ex,f.ey);
                f.x+=lengthdir_x(min(dist,speed_value),a);f.y+=lengthdir_y(min(dist,speed_value),a);
                if(dist<=speed_value || f.age>2){
                    spell_v2_area(f.x,f.y,f.radius,f.damage,f.sid,f.level);
                    var victims=spell_targets(f.x,f.y,f.radius+130);for(var n=0;n<min(f.count,array_length(victims));n++){spell_v2_hit(victims[n],f.damage*.65,f.sid,f.level);spell_link(f.x,f.y,victims[n].x,victims[n].y-12,4);spell_fx_burst(victims[n].x,victims[n].y-12,44,4,.4,vfx_band(f.level));}
                    spell_fx_burst(f.x,f.y,f.radius,4,.4,vfx_band(f.level));f.age=f.duration;
                    spell_impact_light(f.x,f.y,f.radius,4,vfx_band(f.level));
                }break;
            case "cell":case "orb":case "frost":case "holy":case "vines":case "lightcircle":case "flance":case "quake":case "fist":case "souls":case "twister":case "cursering":spell_variant_field_step(f,dt);break;
            default:if(string_pos("cx_",f.kind)==1)spell_variant_field_step(f,dt);break; // discharges (scripts/combo_charges) // choice ranks (scripts/spell_variants)
        }
        if(f.age>=f.duration)array_delete(global.spell_fields,i,1);
    }
    spell_pillars_step(dt); // ice pillars of the frost nova (choice rank 9)
    ab3_step(dt); // the six new active abilities (scripts/abilities_v3)
    spell_passive_step(dt);
    pv3_step(dt); // passives since 28.11.: regeneration, shields, frost aura, companions
}
function spell_v2_draw() {
    for(var i=0;i<array_length(global.spell_links);i++){var link=global.spell_links[i],lk=link.life/.18,lp=vfx_palette(link.element);vfx_glow_line(link.ax,link.ay,link.bx,link.by,6,lp[1],.3*lk);vfx_pixel_line(link.ax,link.ay,link.bx,link.by,2,lp[1],lk);vfx_pixel_line(link.ax,link.ay,link.bx,link.by,1,lp[2],lk);}
    for(var i=0;i<array_length(global.spell_fields);i++) {
        var f=global.spell_fields[i],col=spell_element_color(f.element),fa=vfx_band_alpha(vfx_band(f.level));draw_set_color(col);draw_set_alpha(.5*fa);
        var fb=vfx_field_band(f);
        if(spell_variant_field_draw(f,fa)){} // storm cell, ball lightning, frost and holy ground (scripts/spell_variants)
        else if(f.kind=="lance")vfx_lance_draw(f,fb,fa);
        else if(f.kind=="orbit")vfx_orbit_draw(f,fb,fa);
        else if(f.kind=="glaive")vfx_glaive_draw(f,fb,fa);
        else if(f.kind=="summon")vfx_wisp_draw(f,fb,fa);
        else if(f.kind=="seed")vfx_seed_draw(f,fb,fa);
        else if(f.kind=="gravity")vfx_gravity_draw(f,fb,fa);
        else if(f.kind=="seal" || f.kind=="verdict")vfx_pillar_draw(f,fb,fa);
        else if(f.kind=="field")vfx_ember_field_draw(f,fb,fa);
        else if(f.kind=="prison") {
            var b=vfx_band(f.level);vfx_pixel_ring(f.x,f.y,f.radius,col,.75*fa,f.age*20,0,2);
            for(var n=0;n<(b==0 ? 6 : (b==1 ? 8 : 12));n++){var a=n*360/(b==0 ? 6 : (b==1 ? 8 : 12)),xx=f.x+lengthdir_x(f.radius,a),yy=f.y+lengthdir_y(f.radius,a);vfx_pixel_shard(xx,yy,b==2 ? 22 : 16,make_color_rgb(190,236,255),fa);}
        } else if(f.kind=="spikes" || f.kind=="meteor") {
            for(var n=f.ticks;n<f.count;n++){
                var xx=f.kind=="spikes" ? f.sx+lengthdir_x(65+n*70,f.angle) : f.x+lengthdir_x(n*32,f.angle+n*137);
                var yy=f.kind=="spikes" ? f.sy+lengthdir_y(65+n*70,f.angle) : f.y+lengthdir_y(n*32,f.angle+n*137);
                if(variable_struct_exists(f,"points") && array_length(f.points)>0){var pt=f.points[n mod array_length(f.points)];xx=pt.x;yy=pt.y;} // the places it really strikes
                if(variable_struct_exists(f,"rock") && n==f.ticks){var rp=clamp((f.age-.28)/max(.01,f.gap),0,1),rx=lerp(xx-140,xx,rp),ry=lerp(yy-320,yy,rp);draw_set_alpha(.35+.3*rp);draw_set_color(make_color_rgb(10,8,6));draw_ellipse(xx-f.radius*.3*rp,yy-f.radius*.12*rp,xx+f.radius*.3*rp,yy+f.radius*.12*rp,false);draw_set_alpha(1);draw_set_color(make_color_rgb(90,50,30));draw_circle(rx,ry,16,false);draw_set_color(make_color_rgb(255,150,60));draw_circle(rx-4,ry-4,9,false);vfx_pixel_streak(rx-60,ry-130,rx,ry,make_color_rgb(255,140,50),.9);} // the meteor falls (3D)
                vfx_pixel_ring(xx,yy,f.radius,col,.6*fa,f.age*40+n*30,3,2);if(f.kind=="meteor")vfx_pixel_streak(xx-40,yy-160,xx,yy-18,col,fa);
                // gathering phase (multi-phase ability): energy collects at the next impact point during its existing delay
                if(n==f.ticks){var gp=clamp(1-(.28+n*.35-f.age)/.35,0,1);vfx_charge(xx,yy-(f.kind=="meteor" ? 18 : 0),gp*(.5+.2*vfx_band(f.level))*fa,f.element,f.radius*.8,n*7);}
            }
        } else {
            var b=vfx_band(f.level),rot=f.age*(30+b*20);
            vfx_pixel_ring(f.x,f.y,f.radius,col,.7*fa,rot,b==0 ? 3 : (b==1 ? 4 : 0),b==2 ? 3 : 2);
            if(b>=1)vfx_pixel_ring(f.x,f.y,f.radius*.62,merge_color(col,c_white,.4),.45*fa,-rot*1.5,5,1);
            for(var n=0;n<(b==2 ? 8 : 6);n++){var a=n*360/(b==2 ? 8 : 6)+rot*2,px=round(f.x+lengthdir_x(f.radius*.85,a)),py=round(f.y+lengthdir_y(f.radius*.85,a));draw_set_alpha(.9*fa);draw_set_color(merge_color(col,c_white,.5));draw_rectangle(px-1,py-1,px+1,py+1,false);}
        }
    }
    spell_pillars_draw();ab3_draw();
    for(var i=0;i<array_length(global.spell_bursts);i++){var e=global.spell_bursts[i];spell_fx_draw(e.x,e.y,e.radius,e.element,e.age/e.duration,vfx_band_alpha(variable_struct_exists(e,"band") ? e.band : 2));}
    draw_set_alpha(1);draw_set_color(c_white);
    spell_vfx_draw();
}
function spell_fx_draw(_x,_y,_radius,_element,_progress,_alpha) {
    // Pixel shock ring + core flash on the world grid; the 4-frame sprite only in the endgame band and capped in size,
    // so spells no longer show a large stretched block (Fähigkeiten, VFX & Audio 2/4).
    var col=spell_element_color(_element),k=clamp(1-_progress,0,1);
    vfx_pixel_ring(_x,_y,_radius*(.3+.7*_progress),col,.85*k*_alpha,_progress*90,0,_alpha>=1 ? 3 : 2);
    if(_progress<.25){var s=round(3+_radius*.06);draw_set_color(c_white);draw_set_alpha(_alpha);draw_rectangle(round(_x)-s,round(_y),round(_x)+s,round(_y),false);draw_rectangle(round(_x),round(_y)-s,round(_x),round(_y)+s,false);}
    // Middle band: a second, inner pixel ring instead of a sprite.
    if(_alpha<1){if(_alpha>=.8)vfx_pixel_ring(_x,_y,_radius*(.15+.5*_progress),merge_color(col,c_white,.45),.7*k,-_progress*140,4,1);return;}
    // Endgame band: the painted burst sprite as a core, capped in size (large areas are carried by the pixel rings).
    var row=_element==0 || _element==7 ? 4 : clamp(_element-1,0,5),spr=asset_get_index("spr_v2_fx_"+string(row));
    // since 04.12.2026 (user: "kompakter, mehr Animation"): the burst grows out of its core and turns a little while it
    // plays; lightning at a little more than half the opacity ("weniger leuchten")
    var frame=clamp(floor(sqrt(_progress)*4),0,3),grow=.8+.25*(1-power(1-_progress,3)),size=min(_radius,110)*2/208*grow,turn=(vfx_hash(round(_x),round(_y))>0 ? 1 : -1)*_progress*40,ak=_element==3 ? .4 : 1;
    // lightning and arcane change with the version of the colour table (style_colors, K46 8.2), so their painted sprite
    // is recoloured through the ramp; the other elements keep their painted gradient until the technique sheets replace it
    var rs=(_element==3 || _element==4) && style_ramp_begin(_element,style_side());draw_sprite_ext(spr,frame,_x,_y,size,size,turn,c_white,.85*ak*clamp((1-_progress)*2,0,1));style_ramp_end(rs);
}
/// Small persistent spell core (summon, seed, gravity): the painted 4-frame sprite at a fixed small radius.
function spell_fx_core_draw(_x,_y,_radius,_element,_progress,_alpha) {
    var row=_element==0 || _element==7 ? 4 : clamp(_element-1,0,5),spr=asset_get_index("spr_v2_fx_"+string(row));
    var frame=clamp(floor(_progress*4),0,3),size=_radius*2/208;
    draw_sprite_ext(spr,frame,_x,_y,size,size,0,c_white,_alpha*clamp((1-_progress)*2,0,1));
}
/// Light of a spell impact, fired on the damage event and scaled by the visual band: basis a small pulse, middle a
/// flash, endgame a stronger flash (_lift: lightning-type endgame impacts brighten the scene briefly).
/// Place of hit _i of a spikes or meteor field (the same for the fall that starts before it, K46 Block 2).
function spell_meteor_point(_f,_i) {
    if(variable_struct_exists(_f,"points") && array_length(_f.points)>0){var pt=_f.points[_i mod array_length(_f.points)];return [pt.x,pt.y];}
    if(_f.kind=="spikes")return [_f.sx+lengthdir_x(65+_i*70,_f.angle),_f.sy+lengthdir_y(65+_i*70,_f.angle)];
    return [_f.x+lengthdir_x(_i*32,_f.angle+_i*137),_f.y+lengthdir_y(_i*32,_f.angle+_i*137)];
}
function spell_impact_light(_x,_y,_radius,_element,_band,_lift=false) {
    var lc=spell_element_color(_element);
    // own spells: light at most 1.5x the effect and 220 px, half the strength of boss lights (style rule set 8.5; the
    // stacked 2x flashes of the fireball drew the disc around the Behemoth, 03.12.2026)
    var lr=min(220,_radius*1.5);
    if(_band<=0)light_pulse(_x,_y,lr,lc,.45,.2);
    else light_flash(_x,_y,lr,lc,_band==2 ? .6 : .5,.26,(_band==2 && _lift) ? .08 : 0,.15); // own spells below boss dangers (Kampf 8)
}
