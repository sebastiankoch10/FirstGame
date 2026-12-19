function cast_spell(_spell,_target=undefined) {
    if(global.game_paused || global.game_over || !global.round_active) return false;
    if(!is_struct(_spell)) return false;
    if(variable_struct_exists(_spell,"cooldown_timer") && _spell.cooldown_timer>0) return false;
    var sid=variable_struct_exists(_spell,"id") ? _spell.id : name_to_spell_id(_spell.name);
    var d=GetSpellData(sid);
    if(!is_struct(d) || d.type!=SPELL_TYPE.ACTIVE || !instance_exists(ObjectPlayer)) return false;
    var pl=ObjectPlayer;
    var v=spell_values(sid,_spell.level);
    if(is_undefined(_target)) _target=auto_spell_target(sid,v,pl);
    if(fm_is(sid) || fm_own(sid))return fm_cast(_spell,_target,v); // K54 forms and their own abilities of K62 (scripts/forms, scripts/form_<key>)
    if(ab3_is(sid))return ab3_cast(_spell,_target,v); // new abilities of 02.12.2026 (scripts/abilities_v3)
    if(sid!=SPELL.FROST_NOVA && !instance_exists(_target)) return false; // the nova surrounds the hero and may be cast into the open
    if(sid>=107)return spell_v2_cast(_spell,_target,v);
    if(sid==SPELL.LIGHTNING) {
        // choice ranks (scripts/spell_variants): the storm cell replaces the chain; ball lightning and sky column follow it
        if(spell_var(SPELL.LIGHTNING,"cell"))spell_field_add(SPELL.LIGHTNING,"cell",_target.x,_target.y-10,150,max(1,round(v.damage*.6)),4,3);
        else{cast_chain_lightning(_target,v.damage,v.chain_targets,v.chain_range,pl,v.splash,true);spell_lightning_after(global.chain_last_x,global.chain_last_y,_target,v.damage);}
    } else if(sid==SPELL.FROST_NOVA) {
        combat_area_hit(pl.x,pl.y-10,v.radius,v.damage,pl,0,0,round(d.slow_time),d.slow_factor,sid);
        // since 04.12.2026 a crest of ice runs out over the ground (vfx_ice_wave_draw) instead of the flat disc with rings;
        // ice splinters stay (fx_spell_burst), the light is smaller
        effect_add(pl.x,pl.y-10,v.radius,style_ramp(2)[2],45,"icewave");
        fx_spell_burst(pl.x,pl.y-10,v.radius,2,vfx_spell_band(sid));
        // since 28.11.: ordinary enemies are frozen for a moment (bosses only slowed): the defensive button of the three slots
        if(spell_level(sid)>=3)spell_nova_variants(pl,v.radius,v.damage,variable_struct_exists(d,"freeze_time") ? d.freeze_time : .8); // choice ranks
        else if(variable_struct_exists(d,"freeze_time") && d.freeze_time>0){var frozen=spell_targets(pl.x,pl.y-10,v.radius);for(var fz=0;fz<array_length(frozen);fz++)if(instance_exists(frozen[fz]) && !boss_is_actor(frozen[fz]))frozen[fz].hit_stun=max(frozen[fz].hit_stun,d.freeze_time);}
    } else if(sid==SPELL.FIREBALL && spell_var(101,"meteor")) {
        // choice rank 6, second change: the fireball falls from the sky as a meteor (biggest radius, normal enemies stagger)
        var mtx=_target.x,mty=_target.y-10;
        spell_field_add(101,"meteor",mtx,mty,v.radius*2.6,round(v.damage*1.5),1.1,1,{points:[{x:mtx,y:mty}],count:1,gap:.55,stun:.5,rock:true,cycle:.55}); // cycle: the rock falls .55 s before it strikes
    } else {
        // the fireball (the old Iceball and Arcane Barrage are gone since 05.12.2026)
        var aims=[_target],aim_k=1;
        if(spell_var(101,"twins")){aims=[_target,spell_second_target(_target,v.radius,v.range)];aim_k=.75;} // choice rank 3: twins
        for(var ai=0;ai<array_length(aims);ai++) {
        var aim_t=aims[ai],aim=point_direction(pl.x,pl.y-10,aim_t.x,aim_t.y-10);
        for(var i=0;i<v.count;i++) {
            var dir=aim+(i-(v.count-1)*0.5)*9;
            var p=instance_create_layer(pl.x+lengthdir_x(18,dir),pl.y-10+lengthdir_y(18,dir),"Instances",ObjectFireball);
            p.owner=pl; p.direction=dir; p.image_angle=dir; p.damage=v.damage*(aim_k<1 ? .7 : 1); p.spell_id=sid;
            p.projectile_speed=d.projectile_speed; p.lifetime=ceil(v.range/p.projectile_speed);
            p.burn_time=round(d.ignite_time); p.burn_dps=d.ignite_dps*(1+pl.fire_bonus);
            // Auto-aim picks the nearest enemy. Let the shot reach the end of the same row.
            if(v.pierce){
                p.pierce=true;
                var ux=lengthdir_x(1,dir),uy=lengthdir_y(1,dir),sx=p.x,sy=p.y;
                var reach=point_distance(sx,sy,aim_t.x,aim_t.y-10),limit=v.range,half_w=FIREBALL_CONTACT_RADIUS;
                with(ObjectMonster){
                    if(hp<=0)continue;
                    var dx=x-sx,dy=y-10-sy,along=ux*dx+uy*dy;
                    if(along<=reach || along>limit)continue;
                    var span=half_w+.5*(abs(uy)*(bbox_right-bbox_left)+abs(ux)*(bbox_bottom-bbox_top));
                    if(abs(ux*dy-uy*dx)<=span)reach=along;
                }
                p.lifetime=min(p.lifetime,max(4,ceil(reach/p.projectile_speed)));
            }
            p.explosion_radius=v.radius*aim_k; // exact wording: telemetry anchor (QA/tools/telemetry_injections.py)
        }
        }
    }
    fg_sfx(d.cue);
    run_stats_cast(sid);
    _spell.cooldown=v.cooldown;
    _spell.cooldown_timer=v.cooldown;
    return true;
}
