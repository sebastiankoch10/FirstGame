/// hotbar_assign.gml
/// Six automatic spell slots; no keyboard casting.

function hotbar_init()
{
    if (!variable_global_exists("hotbar")) {
        global.hotbar = array_create(6, undefined);
    }

}

function hotbar_assign_for_spell(_name)
{
    hotbar_init();
    var nm = string(_name);

    // Schon irgendwo belegt?
    for (var i = 0; i < 6; i++) {
        if (!is_undefined(global.hotbar[i]) && string(global.hotbar[i]) == nm) return;
    }
    // Freien Slot suchen
    for (var j = 0; j < 6; j++) {
        if (is_undefined(global.hotbar[j])) {
            global.hotbar[j] = nm;
            return;
        }
    }
}

/// @return Spell-Struct aus global.active_spells oder undefined
function hotbar_find_active_by_name(_name)
{
    if (is_undefined(global.active_spells)) return undefined;
    var nm = string(_name);
    for (var i = 0; i < array_length(global.active_spells); i++) {
        var s = global.active_spells[i];
        if (is_struct(s) && variable_struct_exists(s, "name")) {
            if (string(s.name) == nm) return s;
        }
    }
    return undefined;
}

/// Jede Step: cooldown_timer runterzählen
function hotbar_tick_cooldowns()
{
    if (is_undefined(global.active_spells)) return;
    for (var i = 0; i < array_length(global.active_spells); i++) {
        var s = global.active_spells[i];
        if (!is_struct(s)) continue;
        if(!variable_struct_exists(s,"ready_flash")) s.ready_flash=0;
        s.ready_flash=max(0,s.ready_flash-1);
        if (variable_struct_exists(s, "cooldown_timer") && s.cooldown_timer > 0) {
            s.cooldown_timer = max(0, s.cooldown_timer - 1);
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
/// Since 28.11.2026 the three active abilities are cast by key: Q / E / F or 1 / 2 / 3, also while held. Bots and the
/// automated suites keep the automatic caster (they "press" as soon as an ability is ready): renamed test builds and
/// legacy mode cast automatically, global.spell_autocast_override forces either way.
function spell_autocast() {
    if(variable_global_exists("spell_autocast_override"))return global.spell_autocast_override;
    return spell_legacy() || game_project_name!="FirstGame";
}
function spell_key_label(_slot) {static labels=["Q","E","F"];return labels[clamp(_slot,0,2)];}
function spell_key_down(_slot) {
    switch(_slot) {
        case 0:return keyboard_check(ord("Q")) || keyboard_check(ord("1"));
        case 1:return keyboard_check(ord("E")) || keyboard_check(ord("2"));
        case 2:return keyboard_check(ord("F")) || keyboard_check(ord("3"));
    }
    return false;
}
/// Target of a cast by key: the enemy nearest to the mouse pointer (within 150 px of it) inside the ability's range;
/// without one, the same choice the automatic caster makes (nearest enemy, fireball: densest group).
function spell_manual_target(_sid,_values,_pl) {
    var range_value=(_sid==SPELL.FROST_NOVA || _sid==SPELL.ORBIT_BLADES) ? _values.radius+20 : (_sid==SPELL.WISP ? _values.radius : (_sid==SPELL.STONE_SPIKES ? 265 : _values.range));
    var best=noone,bd=150,mx=mouse_x,my=mouse_y;
    with(ObjectMonster)if(hp>0 && point_distance(x,y,_pl.x,_pl.y)<=range_value && combat_target_visible(id)){var dm=point_distance(x,y-10,mx,my);if(dm<bd){bd=dm;best=id;}}
    with(ObjectBossMonster)if(hp>0 && point_distance(x,y,_pl.x,_pl.y)<=range_value+body_radius && combat_target_visible(id)){var db=max(0,point_distance(x,y-40,mx,my)-body_radius);if(db<bd){bd=db;best=id;}}
    if(instance_exists(best))return best;
    return auto_spell_target(_sid,_values,_pl);
}
function spells_input_step() {
    var pl=ObjectPlayer,n=min(spell_slot_limit(true),array_length(global.active_spells));
    for(var i=0;i<n;i++) {
        var s=global.active_spells[i];
        if(!is_struct(s))continue;
        if(!variable_struct_exists(s,"deny_flash"))s.deny_flash=0;
        s.deny_flash=max(0,s.deny_flash-1);
        if(!spell_key_down(i) || s.cooldown_timer>0)continue;
        var sid=name_to_spell_id(s.name),v=spell_values(sid,s.level);
        if(!is_struct(v))continue;
        if(sid==SPELL.FROST_NOVA){cast_spell(s,noone);continue;} // around the hero: needs no target
        if(sid==SPELL.HEAL){if(pl.hp<pl.max_hp)cast_spell(s,noone);else s.deny_flash=14;continue;}
        var target=spell_manual_target(sid,v,pl);
        if(instance_exists(target))cast_spell(s,target);else s.deny_flash=14; // nothing in range: the slot flashes, no cooldown is spent
    }
}
function auto_spells_step() {
    if(global.game_paused || global.game_over || !global.round_active || !instance_exists(ObjectPlayer)) return;
    if(!spell_autocast()){spells_input_step();return;}
    var pl=ObjectPlayer;
    for(var i=0;i<array_length(global.active_spells);i++) {
        var s=global.active_spells[i];
        if(!is_struct(s) || s.cooldown_timer>0) continue;
        var sid=name_to_spell_id(s.name),v=spell_values(sid,s.level);
        if(!is_struct(v)) continue;
        if(sid==SPELL.HEAL) {
            var missing=pl.max_hp-pl.hp;
            if(missing<=0 || (missing<v.damage*0.5 && pl.hp/pl.max_hp>0.45)) continue;
            cast_spell(s,noone);
        } else {
            var target=auto_spell_target(sid,v,pl);
            if(instance_exists(target)) cast_spell(s,target);
        }
    }
}
