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
    if(ab3_is(sid))return ab3_cast(_spell,_target,v); // new abilities of 02.12.2026 (scripts/abilities_v3)
    if(sid==SPELL.HEAL && pl.hp>=pl.max_hp) return false;
    if(sid!=SPELL.HEAL && sid!=SPELL.FROST_NOVA && !instance_exists(_target)) return false; // the nova surrounds the hero and may be cast into the open
    if(sid>=107)return spell_v2_cast(_spell,_target,v);
    if(sid==SPELL.HEAL) {
        var before_heal=pl.hp;pl.hp=min(pl.max_hp,pl.hp+v.damage);
        run_stats_heal(sid,pl.hp-before_heal);fx_heal_motes(pl,pl.hp-before_heal);
        effect_add(pl.x,pl.y-10,62,make_color_rgb(111,239,151),24,"heal");
        spell_fx_burst(pl.x,pl.y-10,76,6,.4,vfx_spell_band(sid));
    } else if(sid==SPELL.LIGHTNING) {
        // choice ranks (scripts/spell_variants): the storm cell replaces the chain; ball lightning and sky column follow it
        if(spell_var(SPELL.LIGHTNING,"cell"))spell_field_add(SPELL.LIGHTNING,"cell",_target.x,_target.y-10,150,max(1,round(v.damage*.6)),4,3);
        else{cast_chain_lightning(_target,v.damage,v.chain_targets,v.chain_range,pl,v.splash,true);if(!spell_legacy())spell_lightning_after(global.chain_last_x,global.chain_last_y,_target,v.damage);}
    } else if(sid==SPELL.FROST_NOVA) {
        combat_area_hit(pl.x,pl.y-10,v.radius,v.damage,pl,0,0,round(d.slow_time*pl.status_factor*spell_cold_duration_factor()),d.slow_factor,sid);
        // since 04.12.2026 a crest of ice runs out over the ground (vfx_ice_wave_draw) instead of the flat disc with rings;
        // ice splinters stay (fx_spell_burst), the light is smaller
        effect_add(pl.x,pl.y-10,v.radius,style_ramp(2)[2],45,"icewave");
        if(tech_row(spell_level(sid))>=2)tech_fx_add("haki",pl.x,pl.y,102,0,.55,2,clamp(round(v.radius*1.2/tech_width("haki",0)),1,3),1,0,0); // rank 9: one Haki ring for the crests
        fx_spell_burst(pl.x,pl.y-10,v.radius,2,vfx_spell_band(sid));
        // since 28.11.: ordinary enemies are frozen for a moment (bosses only slowed): the defensive button of the three slots
        if(!spell_legacy() && spell_level(sid)>=3)spell_nova_variants(pl,v.radius,v.damage,variable_struct_exists(d,"freeze_time") ? d.freeze_time : .8); // choice ranks
        else if(variable_struct_exists(d,"freeze_time") && d.freeze_time>0){var frozen=spell_targets(pl.x,pl.y-10,v.radius);for(var fz=0;fz<array_length(frozen);fz++)if(instance_exists(frozen[fz]) && !boss_is_actor(frozen[fz]))frozen[fz].hit_stun=max(frozen[fz].hit_stun,d.freeze_time);}
    } else if(sid==SPELL.FIREBALL && spell_var(101,"meteor")) {
        // choice rank 6, second change: the fireball falls from the sky as a meteor (biggest radius, normal enemies stagger)
        var mtx=_target.x,mty=_target.y-10;
        spell_field_add(101,"meteor",mtx,mty,v.radius*2.6,round(v.damage*1.5),1.1,1,{points:[{x:mtx,y:mty}],count:1,gap:.55,stun:.5,rock:true,cycle:.55}); // cycle: the rock falls .55 s before it strikes
    } else {
        var aims=[_target],aim_k=1;
        if(sid==SPELL.FIREBALL && spell_var(101,"twins")){aims=[_target,spell_second_target(_target,v.radius,v.range)];aim_k=.75;} // choice rank 3: twins
        for(var ai=0;ai<array_length(aims);ai++) {
        var aim_t=aims[ai],aim=point_direction(pl.x,pl.y-10,aim_t.x,aim_t.y-10);
        for(var i=0;i<v.count;i++) {
            var dir=aim+(i-(v.count-1)*0.5)*9;
            var obj=sid==SPELL.FIREBALL ? ObjectFireball : (sid==SPELL.ICEBALL ? ObjectIceball : ObjectLightningball);
            var p=instance_create_layer(pl.x+lengthdir_x(18,dir),pl.y-10+lengthdir_y(18,dir),"Instances",obj);
            p.owner=pl; p.direction=dir; p.image_angle=dir; p.damage=v.damage*(aim_k<1 ? .7 : 1); p.spell_id=sid;
            p.projectile_speed=d.projectile_speed*pl.projectile_factor; p.lifetime=ceil(v.range/p.projectile_speed);
            p.explosion_radius=v.radius*aim_k;
            p.projectile_kind=sid==SPELL.ARC_BARRAGE ? "arcane" : "lightning";
            if(sid==SPELL.FIREBALL) {p.burn_time=round(d.ignite_time*pl.status_factor); p.burn_dps=d.ignite_dps*(1+pl.fire_bonus);
                // from rank 6: flies through normal enemies to the place it was aimed at and bursts there
                if(v.pierce){p.pierce=true;p.lifetime=max(4,ceil(point_distance(p.x,p.y,aim_t.x,aim_t.y-10)/p.projectile_speed));}}
            if(sid==SPELL.ICEBALL) {p.slow_on_hit=true; p.slow_factor=d.slow_factor; p.slow_time=round(d.slow_time*pl.status_factor*spell_cold_duration_factor());}
        }
        }
    }
    var cue=sid==SPELL.HEAL ? "heal_cast" : (sid==SPELL.FROST_NOVA ? "nova_cast" : (sid==SPELL.LIGHTNING ? "lightning" : (sid==SPELL.FIREBALL ? "fireball" : (sid==SPELL.ICEBALL ? "ice" : "magic_projectile"))));
    fg_sfx(d.cue);
    run_stats_cast(sid);
    var extra=max(0,v.count-(sid==SPELL.ARC_BARRAGE ? 3 : 1));
    if(extra>0){run_stats_get(SPELL.MULTISHOT).extra_projectiles+=extra;run_stats_cast(SPELL.MULTISHOT);}
    _spell.cooldown=v.cooldown;
    _spell.cooldown_timer=v.cooldown;
    return true;
}
