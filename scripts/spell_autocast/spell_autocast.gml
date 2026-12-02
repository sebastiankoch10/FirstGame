/// Automatic casting of the active abilities and their cooldown clock (the six-slot hotbar of the first versions is
/// gone: abilities live in global.active_spells / global.passive_spells, scripts/spell).

/// Every step: count the cooldowns down and light the slot for a moment when an ability becomes ready.
function spell_cooldowns_step() {
    if (is_undefined(global.active_spells)) return;
    for (var i = 0; i < array_length(global.active_spells); i++) {
        var s = global.active_spells[i];
        if (!is_struct(s)) continue;
        if(!variable_struct_exists(s,"ready_flash")) s.ready_flash=0;
        s.ready_flash=max(0,s.ready_flash-1);
        if (variable_struct_exists(s, "cooldown_timer") && s.cooldown_timer > 0) {
            s.cooldown_timer = max(0, s.cooldown_timer - 1 - ab3_cooldown_haste()); // Notwehr: twice as fast
            if(s.cooldown_timer==0) s.ready_flash=12;
        }
    }
}

function auto_spell_target(_sid,_values,_pl) {
    if(_sid==SPELL.HEAL) return noone;
    var range_value=(_sid==SPELL.FROST_NOVA || _sid==SPELL.ORBIT_BLADES) ? _values.radius+20 : (_sid==SPELL.WISP ? _values.radius : (_sid==SPELL.STONE_SPIKES ? 265 : _values.range));
    var nearest=combat_nearest(_pl,range_value);
    if(_sid!=SPELL.FIREBALL || !instance_exists(nearest)) return nearest;
    // Rank at most twelve nearby candidates, then candidate_score their explosion neighborhoods.
    var candidates=[],types=[ObjectMonster,ObjectBossMonster];
    for(var t=0;t<2;t++) for(var i=0;i<instance_number(types[t]);i++) {
        var e=instance_find(types[t],i),dist=point_distance(_pl.x,_pl.y,e.x,e.y);
        if(e.hp<=0 || dist>range_value || !combat_target_visible(e)) continue;
        var insert_at=array_length(candidates);
        for(var j=0;j<array_length(candidates);j++) if(dist<candidates[j].distance) {insert_at=j; break;}
        array_insert(candidates,insert_at,{target:e,distance:dist});
        if(array_length(candidates)>12) array_delete(candidates,12,1);
    }
    var best=nearest,best_score=0;
    for(var c=0;c<array_length(candidates);c++) {
        var candidate=candidates[c].target,candidate_score=0;
        for(var t=0;t<2;t++) for(var i=0;i<instance_number(types[t]);i++) {
            var e=instance_find(types[t],i);
            if(e.hp>0 && combat_target_visible(e) && point_distance(candidate.x,candidate.y,e.x,e.y)<=_values.radius) candidate_score++;
        }
        if(candidate_score>best_score) {best_score=candidate_score; best=candidate;}
    }
    return best;
}
/// The three active abilities cast on their own as soon as they are ready and have a target (user decision 28.11.
/// after the first play test; casting by key Q / E / F from the same day is withdrawn).
function auto_spells_step() {
    if(global.game_paused || global.game_over || !global.round_active || !instance_exists(ObjectPlayer)) return;
    var pl=ObjectPlayer;
    for(var i=0;i<array_length(global.active_spells);i++) {
        var s=global.active_spells[i];
        if(!is_struct(s) || s.cooldown_timer>0) continue;
        var sid=name_to_spell_id(s.name),v=spell_values(sid,s.level);
        if(!is_struct(v)) continue;
        if(ab3_auto(s,sid,v,pl)) continue; // the new abilities pick their own moment (scripts/abilities_v3)
        if(sid==SPELL.HEAL) {
            var missing=pl.max_hp-pl.hp;
            if(missing<=0 || (missing<v.damage*0.5 && pl.hp/pl.max_hp>0.45)) continue;
            cast_spell(s,noone);
        } else {
            var target=auto_spell_target(sid,v,pl);
            if(instance_exists(target)) cast_spell(s,target);
        }
    }
    if(variable_global_exists("rx") && array_length(global.rx.fused)>0)rx_fused_step(); // the partners of a fusion cast on their own clock
}
