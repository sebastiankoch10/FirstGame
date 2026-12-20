/// Distinct automatic mechanics, bounded effects and shared upgrades. Times in frames unless noted.
function spell_level(_sid) {
    var d=GetSpellData(_sid);if(!is_struct(d))return 0;
    var list=d.type==SPELL_TYPE.ACTIVE ? global.active_spells : global.passive_spells;
    for(var i=0;i<array_length(list);i++)if(list[i].id==_sid)return list[i].level;
    var fe=spell_fused_entry(_sid);if(is_struct(fe))return fe.level; // fused partner (K58, scripts/reactions)
    return 0;
}
function spell_build_complete() {
    if(array_length(global.active_spells)<spell_slot_limit(true) || array_length(global.passive_spells)<spell_slot_limit(false))return false;
    for(var g=0;g<2;g++){var list=g==0 ? global.active_spells : global.passive_spells;for(var i=0;i<array_length(list);i++)if(list[i].level<9)return false;}
    return true;
}
function progression_try_level() {
    // A complete build (every ability on rank 9) levels on without a choice and brings the growth
    // of the levels (level_growth; K4 1.12.2026: level 60-90 by minute 30 in act 1 level 1).
    var nothing=spell_build_complete();
    if(global.game_paused || global.game_over || global.round_seconds<global.next_levelup_time || global.xp<global.xp_needed)return false;
    global.xp-=global.xp_needed;global.current_level++;global.xp_needed=progression_cost(global.current_level);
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
    if(d.type==SPELL_TYPE.PASSIVE)return {damage:d.bonus_per_level*lv,cooldown:0,level:lv}; // values of the passives: pv3_values
    var power_value=instance_exists(pl) ? pl.player_power : 0;
    var area=instance_exists(pl) && variable_instance_exists(pl,"spell_area") ? pl.spell_area : 1;
    var cdr=instance_exists(pl) && variable_instance_exists(pl,"spell_cdr") ? pl.spell_cdr : 1;
    var count=d.projectile_count;
    var damage=round((d.base_damage*(1+(lv-1)*d.scaling.level)+power_value*d.scaling.power)*spell_balance_factor(_sid));
    // Big step of the pool spells at rank 6 (user order 01.12.2026, before 29.11.: ranks 7-9): the values of `final` in
    // the catalog (wider area, more hits, longer chains, splash, the whole screen), so a spell clears groups of enemies.
    var hi=spell_final_share(d,lv),fa=1,fr=1,fd=1,fchain=0,fhits=0,pierce=false,splash=0,spread=false;
    if(hi>0){var fin=d.final;fa=1+(fin.area-1)*hi;fr=1+(fin.range-1)*hi;fd=1+(fin.damage-1)*hi;fchain=round(fin.chain*hi);fhits=round(fin.hits*hi);pierce=fin.pierce>0;
        if(variable_struct_exists(fin,"splash"))splash=fin.splash*hi;if(variable_struct_exists(fin,"spread"))spread=fin.spread>0;}
    return fmc_values(_sid,{damage:round(damage*fd*spell_hi_k(d,lv)),cooldown:max(18,round(d.cooldown*(1-(lv-1)*d.cooldown_per_level)*cdr)),
        duration:d.duration+(lv-1)*.10,range:_sid==SPELL.FIREBALL ? d.projectile_speed*d.projectile_lifetime : d.target_range,
        radius:(d.explosion_radius+d.radius_per_level*(lv-1))*area*fa,count:count,level:lv,pierce:(_sid==SPELL.FIREBALL || pierce),splash:splash,spread:spread,
        chain_targets:_sid==SPELL.LIGHTNING ? d.chain_base+floor((lv-1)/3)+fchain : 0,
        chain_range:(d.chain_range+(lv-1)*4)*fr,stages:d.base_count+floor((lv-1)/d.count_every)+fhits+equipment_form_extra(_sid),element:d.element}); // +1 of the equipment (K71); the choice ranks of the forms (K72, fmc_values)
}
/// Share (0 or 1) of the big step a pool spell has at level _lv: none up to rank 5, all of it from rank 6 on (user order
/// 01.12.2026; before: a third each at ranks 7, 8, 9).
/// Damage factor of one ability after the bot measurement of 03.12.2026 (K33, QA/data/balance-2026-12-03): the four
/// strongest old abilities 30-50 % above the field, Glutspur and Bebenschritt (both gone since K62) far below it. 1 = catalog value.
function spell_balance_factor(_sid) {
    
    switch(_sid){case 101:case 113:case 114:case 118:return .8;}
    return 1;
}
/// Damage factor of an ability from rank 6 on (`hi_k` in the catalog, bot bench of 16.12.2026: the factor that brings rank 9
/// to the strength of the strongest abilities, independent of the choice of rank 6). Bosses do not take it (spell_boss_factor).
function spell_hi_k(_d,_lv) {return _lv>=6 && variable_struct_exists(_d,"hi_k") ? _d.hi_k : 1;}
function spell_final_share(_d,_lv) {
    // the second change of rank 6 (choice ranks, 02.12.2026) replaces the big step by its own form
    // only the abilities with rows of their own trade it; the forms keep the big step with either choice (K72)
    return (is_struct(_d) && variable_struct_exists(_d,"final") && (spell_variant_pick(_d.id,6)!="b" || !is_array(spell_variant_defs(_d.id,true)))) ? clamp(_lv-5,0,1) : 0;
}
/// Share of a spell's damage that a boss takes (user order 29.11.2026, confirmed 01.12.): the big step is meant for groups
/// of normal enemies and must not turn into boss damage. The damage factor and the extra hits of the big step are divided
/// out again, so one cast harms a boss as much as it did before that growth. A wider area hits a boss once anyway.
function spell_boss_factor(_sid) {
    if(_sid<=0)return 1;
    var d=GetSpellData(_sid);if(!is_struct(d))return 1;
    var b=variable_struct_exists(d,"boss") ? d.boss : 1; // balancing of 15.12.2026 (catalog TUNE): shorter cooldowns and more damage, a boss takes the damage per second of before
    var lv=spell_level(_sid),hi=spell_final_share(d,lv);b/=spell_hi_k(d,lv);if(hi<=0)return b;
    var base_hits=d.base_count+floor((lv-1)/d.count_every);
    return b/((1+(d.final.damage-1)*hi)*((base_hits+round(d.final.hits*hi))/base_hits));
}
/// _band: visual band 0-2 (vfx_band of the spell level). Radius stays the hit radius; band only sets intensity.
/// _tech (K46): the sheet of Codex that shows this burst (scripts/technique_fx) instead of the pixel ring and the
/// painted sprite, row _row (tech_row), size _k (0 = fitted to the radius); "none" when another technique already shows
/// it. Light and particles stay.
function spell_fx_burst(_x,_y,_radius,_element,_duration=.4,_band=2,_tech="",_row=0,_fill=0) {
    if(_tech!=""){if(_tech!="none")tech_fx_add(_tech,_x,_y,_element,_row,max(.45,_duration+.15),2,_fill>0 ? _fill : tech_fill(_tech,_row,_radius));}
    else {
        if(array_length(global.spell_bursts)>=64)array_delete(global.spell_bursts,0,1);
        array_push(global.spell_bursts,{x:_x,y:_y,radius:_radius,element:_element,age:0,duration:_duration,band:_band});
        // endgame band: the impact of the technique book (Stufe 1, one piece in its drawn size) is the body of the burst;
        // the painted burst sprite scaled to the radius is gone (user 05.12.2026)
        if(_band>=2)tech_fx_add("einschlag",_x,_y,_element,0,max(.45,_duration+.15),2,1);
    }
    light_own(_x,_y,min(280,_radius*1.7),spell_element_color(_element),(_element==3 ? .25 : .5)*vfx_band_alpha(_band),min(.3,_duration)); // lightning: half (user 04.12.2026, "weniger leuchten")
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
    if(d.element==2) {_target.slow_factor=min(_target.slow_time>0 ? _target.slow_factor : 1,d.slow_factor);_target.slow_time=max(_target.slow_time,round(d.slow_time+_level*d.slow_per_level));}
    if(d.element==3)_target.shock_time=max(_target.shock_time,round(d.shock_time));
    if(d.element==1) {
        var dot=(d.ignite_dps+_level*d.ignite_per_level)*(1+pl.fire_bonus);
        if(_target.burn_time<=0 || dot>=_target.burn_dps){_target.burn_dps=dot;_target.burn_spell_id=_sid;_target.burn_quiet=false;}
        _target.burn_time=max(_target.burn_time,round(d.ignite_time));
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
        radius:_v.radius,damage:_v.damage,duration:_v.duration,count:_v.stages,angle:aim,hit_ids:[]};
    f.gap=.35;
    if(sid==SPELL.STARFALL)f.duration=.4+f.count*.35;
    // Sternenfall from rank 6 (user order 01.12.2026, "kann die ganze Map treffen"): the stars strike the enemies seen all
    // over the screen at the moment of the cast, quicker one after the other
    if(sid==SPELL.STARFALL && _v.spread) {
        var pts=[],vr=combat_view_rect(24);
        with(ObjectMonster)if(hp>0 && point_in_rectangle(x,y-10,vr.left,vr.top,vr.right,vr.bottom))array_push(pts,{x:x,y:y-10});
        var n=array_length(pts);f.points=[];
        for(var k=0;k<min(n,f.count);k++)array_push(f.points,pts[floor(frac(k*.6180339887)*n)]); // spread over the list, deterministic
        f.gap=.16;f.duration=.4+f.count*f.gap;
    }
    if(sid==SPELL.VERDICT)f.duration=1.5; // the vortex column stays visible 0.75 s after the damage (01.12.2026)
    spell_variant_cast(f,_target,_v); // choice ranks (scripts/spell_variants)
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
            case "field":case "gravity":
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
                    spell_fx_burst(f.x,f.y,f.radius,f.element,.34,vfx_band(f.level));
                }break;
            case "summon":
                f.x=pl.x+lengthdir_x(54,f.age*80);f.y=pl.y-45+lengthdir_y(20,f.age*80);
                if(f.age>=f.next){var target=variable_struct_exists(f,"strongest") ? spell_strongest(pl,f.radius) : combat_nearest(pl,f.radius); /* polar star: the strongest */ if(instance_exists(target)){spell_v2_hit(target,f.damage,f.sid,f.level);spell_link(f.x,f.y,target.x,target.y-12,6);spell_fx_burst(target.x,target.y-12,42,6,.4,vfx_band(f.level));f.angle=point_direction(f.x,f.y,target.x,target.y);f.ticks++;}f.next=f.age+max(.25,.65-f.level*.025);}
                break;
            case "meteor":
                // star rain (choice rank 9 of Sternenfall): the pattern starts again until the field ends
                var cy0=variable_struct_exists(f,"cycle") ? f.cycle : 0;
                if(variable_struct_exists(f,"rain") && f.ticks>=f.count && f.age-cy0>.5 && f.age<f.duration-.6){f.cycle=f.age;f.ticks=0;cy0=f.age;f.pre=0;}
                // K46 Block 2: the falling star of the technique book starts tech_fx_lead before its hit (fall sheet, columns 1-2
                // the fall, column 3 the impact in the damage frame)
                {if(!variable_struct_exists(f,"pre"))f.pre=0;var fgap=variable_struct_exists(f,"gap") ? f.gap : .35,fd=.6;
                    if(f.pre<f.count && f.pre>=f.ticks && f.age-cy0>=.28+f.pre*fgap-tech_fx_lead(fd)){var fp=spell_meteor_point(f,f.pre);tech_fx_add("fall",fp[0],fp[1],f.element,tech_row(f.level),fd,0,tech_fill("fall",tech_row(f.level),f.radius));f.pre++;}}
                if(f.ticks<f.count && f.age-cy0>=.28+f.ticks*(variable_struct_exists(f,"gap") ? f.gap : .35)){
                    var mp=spell_meteor_point(f,f.ticks),xx=mp[0],yy=mp[1];
                    spell_v2_area(xx,yy,f.radius,f.damage,f.sid,f.level);spell_fx_burst(xx,yy,f.radius,f.element,.45,vfx_band(f.level),"none");f.ticks++;
                    if(variable_struct_exists(f,"stun")){var sv=spell_targets(xx,yy,f.radius);for(var q=0;q<array_length(sv);q++)if(!boss_is_actor(sv[q]))sv[q].hit_stun=max(sv[q].hit_stun,f.stun);} // the meteor: normal enemies stagger
                    if(variable_struct_exists(f,"rock")){fxp_impact(xx,yy,1,.7);spell_fireball_variants(xx,yy,f.radius/2.6,f.damage/1.5);}
                    spell_impact_light(xx,yy,f.radius,f.element,vfx_band(f.level)); // release phase: light on the damage event
                }break;
            case "verdict":
                // K46 Block 2: the column of light of the technique book reaches the ground in the damage frame (back since K78: no bodies)
                if(!S3D_BODIES && f.ticks==0 && !variable_struct_exists(f,"col_on") && f.age>=.72-tech_fx_lead(.8)){f.col_on=true;tech_fx_add("lichtsaeule",f.x,f.y-82,f.element,0,.8,0,1);} // size 1 since 04.12.2026 ("Saeulen niedriger"): the foot (85 px under the middle of the cell) on the ground
                if(f.ticks==0 && f.age>=.72) {
                    spell_v2_area(f.x,f.y,f.radius,f.damage,f.sid,f.level);spell_fx_burst(f.x,f.y,f.radius,f.element,.45,vfx_band(f.level),"einschlag",tech_row(f.level),1);f.ticks++; // the column carries the size, the impact stays compact
                    // release phase: light on the damage event, growing with the band (basis: a pulse, endgame: a real flash)
                    spell_impact_light(f.x,f.y,f.radius,f.element,vfx_band(f.level));
                    spell_verdict_variants(f); // choice ranks: marks, little columns, holy ground
                }
                // Sonnenurteil choice ranks: the echo strikes again after 1 s, the wandering column cuts a line
                if(f.sid==118 && f.ticks==1 && !variable_struct_exists(f,"child") && spell_var(118,"echo") && f.age>=1.72){spell_v2_area(f.x,f.y,f.radius,f.damage,f.sid,f.level);spell_fx_burst(f.x,f.y,f.radius,f.element,.45,vfx_band(f.level));spell_impact_light(f.x,f.y,f.radius,f.element,vfx_band(f.level));f.ticks++;}
                if(variable_struct_exists(f,"wander") && f.ticks>0){f.x+=lengthdir_x(120*dt,f.wander);f.y+=lengthdir_y(120*dt,f.wander);if(f.age>=f.next){f.next=f.age+.3;spell_v2_area(f.x,f.y,f.radius*.7,max(1,round(f.damage*.4)),f.sid,f.level);spell_fx_burst(f.x,f.y,f.radius*.7,f.element,.3,2);}}
                // Sonnenurteil: light streams down the column like the fire of the dragon's beam (visual only; back since K78: no bodies)
                if(!S3D_BODIES && f.ticks>0 && (f.age<.72+.75 || variable_struct_exists(f,"wander")))fxp_flame_line(f.x,f.y-280,270,280,10+f.radius*.03,.8*clamp(1-(f.age-.72)/.75,0,1),FXP_EMIT,f.element);
                break;
            case "cell":case "orb":case "frost":case "holy":case "vines":case "lightcircle":case "flance":case "quake":case "fist":case "twister":spell_variant_field_step(f,dt);break;
            default:if(string_pos("cx_",f.kind)==1)spell_variant_field_step(f,dt);break; // discharges (scripts/combo_charges) // choice ranks (scripts/spell_variants)
        }
        if(f.age>=f.duration)array_delete(global.spell_fields,i,1);
    }
    spell_pillars_step(dt); // ice pillars of the frost nova (choice rank 9)
    ab3_step(dt); // the six new active abilities (scripts/abilities_v3)
    spell_passive_step(dt);
    pv3_step(dt); // passives since 28.11.: regeneration, shields, frost aura, companions
    fm_step(dt); // K54 forms: shots, areas, passive forms (scripts/forms)
}
function spell_v2_draw() {
    for(var i=0;i<array_length(global.spell_links);i++){var link=global.spell_links[i],lk=link.life/.18,lp=vfx_palette(link.element);vfx_glow_line(link.ax,link.ay,link.bx,link.by,6,lp[1],.3*lk);vfx_pixel_line(link.ax,link.ay,link.bx,link.by,2,lp[1],lk);vfx_pixel_line(link.ax,link.ay,link.bx,link.by,1,lp[2],lk);}
    for(var i=0;i<array_length(global.spell_fields);i++) {
        var f=global.spell_fields[i],col=spell_element_color(f.element),fa=vfx_band_alpha(vfx_band(f.level));draw_set_color(col);draw_set_alpha(.5*fa);
        var fb=vfx_field_band(f);
        if(spell_variant_field_draw(f,fa)){} // storm cell, ball lightning, frost and holy ground (scripts/spell_variants)
        else if(f.kind=="summon")vfx_wisp_draw(f,fb,fa);
        else if(f.kind=="gravity")vfx_gravity_draw(f,fb,fa);
        else if(f.kind=="verdict"){if(S3D_BODIES)continue;vfx_pillar_draw(f,fb,fa);} // with the bodies of K68 drawn by s3d_classics
        else if(f.kind=="field")vfx_ember_field_draw(f,fb,fa);
        else if(f.kind=="meteor") {
            for(var n=f.ticks;n<f.count;n++){
                var xx=f.x+lengthdir_x(n*32,f.angle+n*137),yy=f.y+lengthdir_y(n*32,f.angle+n*137);
                if(variable_struct_exists(f,"points") && array_length(f.points)>0){var pt=f.points[n mod array_length(f.points)];xx=pt.x;yy=pt.y;} // the places it really strikes
                if(variable_struct_exists(f,"rock") && n==f.ticks){var rp=clamp((f.age-.28)/max(.01,f.gap),0,1),rx=lerp(xx-140,xx,rp),ry=lerp(yy-320,yy,rp);draw_set_alpha(.35+.3*rp);draw_set_color(make_color_rgb(10,8,6));draw_ellipse(xx-f.radius*.3*rp,yy-f.radius*.12*rp,xx+f.radius*.3*rp,yy+f.radius*.12*rp,false);draw_set_alpha(1);draw_set_color(make_color_rgb(90,50,30));draw_circle(rx,ry,16,false);draw_set_color(make_color_rgb(255,150,60));draw_circle(rx-4,ry-4,9,false);vfx_pixel_streak(rx-60,ry-130,rx,ry,make_color_rgb(255,140,50),.9);} // the meteor falls (3D)
                vfx_pixel_streak(xx-40,yy-160,xx,yy-18,col,fa);
                // gathering phase (multi-phase ability): energy collects at the next impact point during its existing delay
                if(n==f.ticks){var gp=clamp(1-(.28+n*.35-f.age)/.35,0,1);vfx_charge(xx,yy-18,gp*(.5+.2*vfx_band(f.level))*fa,f.element,f.radius*.8,n*7);}
            }
        } else {
            var b=vfx_band(f.level),rot=f.age*(30+b*20);
            // no turning ring on own areas (user 04.12.2026)
        }
    }
    s3d_classics();
    spell_pillars_draw();ab3_draw();fm_draw(); // K54 forms in the technique "Kern mit Schwarm" (scripts/forms)
    for(var i=0;i<array_length(global.spell_bursts);i++){var e=global.spell_bursts[i];spell_fx_draw(e.x,e.y,e.radius,e.element,e.age/e.duration,vfx_band_alpha(variable_struct_exists(e,"band") ? e.band : 2));}
    draw_set_alpha(1);draw_set_color(c_white);
    spell_vfx_draw();
}
function spell_fx_draw(_x,_y,_radius,_element,_progress,_alpha) {
    // Core flash on the world grid for the first quarter. The body of a burst is the impact of the technique book
    // (spell_fx_burst); no turning ring on own areas (user 04.12.2026), no painted burst sprite (user 05.12.2026).
    if(_progress<.25){var s=round(3+_radius*.06);draw_set_color(c_white);draw_set_alpha(_alpha);draw_rectangle(round(_x)-s,round(_y),round(_x)+s,round(_y),false);draw_rectangle(round(_x),round(_y)-s,round(_x),round(_y)+s,false);}
}
/// Small persistent spell core (summon, seed, gravity): the painted 4-frame sprite at a fixed small radius.
function spell_fx_core_draw(_x,_y,_radius,_element,_progress,_alpha) {
    var row=_element==0 || _element==7 ? 4 : clamp(_element-1,0,5),spr=asset_get_index("spr_v2_fx_"+string(row));
    var frame=clamp(floor(_progress*4),0,3),size=min(1,_radius*2/208); // never above its drawn pixels (04.12.2026)
    var up=w3_fx_up(_x,_y);
    draw_sprite_ext(spr,frame,_x,_y,size,size,0,c_white,_alpha*clamp((1-_progress)*2,0,1));
    w3_fx_end(up);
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
    if(_band<=0)light_own(_x,_y,lr,lc,.45,.2);
    else light_own_flash(_x,_y,lr,lc,_band==2 ? .6 : .5,.26,(_band==2 && _lift) ? .08 : 0,.15); // own spells below boss dangers (Kampf 8)
}
