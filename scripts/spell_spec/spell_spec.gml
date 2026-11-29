/// Elemental specialisation of spells (user order 29.11.2026, spell tab of Codex). A spell the player has learned can take
/// an element: bought once with particles of that element, owned for ever (like a version of a large talent node), one
/// version active per spell, switching is free. An element is only offered once it was found; undiscovered elements stay a
/// grey crystal with a question mark. The specialised spell adds the element's effect to every hit it lands.
/// Cost and effects are new, untested placeholder values (docs/Design/Progression & Builds.md, "Elementarsystem").
#macro SPELL_SPEC_COST 300
function spell_spec_effects() {
    static e=[
        {el:0,burn_seconds:3,burn_part:.15,desc:"Treffer entzuenden den Gegner: 3 s lang 15% des Treffers pro Sekunde."},
        {el:1,chill_seconds:2,chill_factor:.6,chill_boss:.85,desc:"Treffer unterkuehlen den Gegner: 2 s lang 40% langsamer (Bosse 15%)."},
        {el:2,arc_range:140,arc_part:.4,shock_seconds:1.2,desc:"Treffer springen auf einen weiteren Gegner ueber (40% Schaden)."}];
    return e;
}
function spell_spec_effect(_el) {var e=spell_spec_effects();for(var i=0;i<array_length(e);i++)if(e[i].el==_el)return e[i];return undefined;}
function spell_spec_key(_sid,_el) {return "spell."+string(_sid)+"."+element_definitions()[clamp(_el,0,ELEMENT_COUNT-1)].id;}
function spell_spec_owned(_sid,_el) {return _el>=0 && variable_struct_exists(element_state().owned,spell_spec_key(_sid,_el));}
function spell_spec_active(_sid) {
    var s=element_state(),k="spell."+string(_sid);if(!variable_struct_exists(s.active,k))return -1;
    var el=element_index(s.active[$ k]);
    return (el>=0 && spell_spec_owned(_sid,el)) ? el : -1;
}
/// Learned = in one of the six slots of this run.
function spell_learned(_sid) {
    var lists=[global.active_spells,global.passive_spells];
    for(var g=0;g<2;g++)for(var i=0;i<array_length(lists[g]);i++)if(lists[g][i].id==_sid)return true;
    return false;
}
function spell_spec_block_reason(_sid,_el) {
    if(!spell_learned(_sid))return "Nur gelernte Zauber lassen sich spezialisieren";
    if(_el<0 || _el>=ELEMENT_COUNT)return "Unbekanntes Element";
    if(!element_state().seen[_el])return "Element noch nicht gefunden";
    if(!element_definitions()[_el].ready || !is_struct(spell_spec_effect(_el)))return "Fuer dieses Element gibt es noch keine Wirkung";
    if(spell_spec_owned(_sid,_el))return "Bereits erlernt";
    if(element_stock(_el)<SPELL_SPEC_COST)return "Zu wenig "+element_name(_el)+"-Partikel";
    return "";
}
function spell_spec_buy(_sid,_el) {
    if(spell_spec_block_reason(_sid,_el)!="")return false;
    if(!element_spend(_el,SPELL_SPEC_COST))return false;
    var s=element_state();s.owned[$ spell_spec_key(_sid,_el)]=true;s.active[$ "spell."+string(_sid)]=element_definitions()[_el].id;
    element_save();fg_sfx("spell_upgrade");
    return true;
}
/// Switch the active element of a spell (free); _el -1 switches the specialisation off.
function spell_spec_set_active(_sid,_el) {
    var s=element_state(),k="spell."+string(_sid);
    if(_el<0){if(variable_struct_exists(s.active,k))variable_struct_remove(s.active,k);}
    else {if(!spell_spec_owned(_sid,_el))return false;s.active[$ k]=element_definitions()[_el].id;}
    element_save();fg_sfx("ui_click");
    return true;
}
/// On-hit effect of a specialised spell; called from apply_attack_damage for spell hits (the guard keeps arcs from
/// starting further arcs).
function spell_spec_hit(_t,_dmg,_sid) {
    if(_sid<=0 || (variable_global_exists("spell_spec_proc") && global.spell_spec_proc))return;
    var el=spell_spec_active(_sid);if(el<0 || !instance_exists(_t) || !instance_exists(ObjectPlayer))return;
    var e=spell_spec_effect(el);if(!is_struct(e))return;
    global.spell_spec_proc=true;
    switch(el) {
        case 0:_t.burn_time=max(_t.burn_time,e.burn_seconds*room_speed);if(_t.burn_dps<=_dmg*e.burn_part){_t.burn_dps=_dmg*e.burn_part;_t.burn_spell_id=_sid;}break;
        case 1:_t.slow_time=max(_t.slow_time,e.chill_seconds*room_speed);_t.slow_factor=min(_t.slow_factor,boss_is_actor(_t) ? e.chill_boss : e.chill_factor);break;
        case 2:
            _t.shock_time=max(_t.shock_time,e.shock_seconds*room_speed);
            var best=noone,bd=e.arc_range,fx=_t.x,fy=_t.y;
            with(ObjectMonster)if(hp>0 && id!=_t.id){var dd=point_distance(x,y,fx,fy);if(dd<bd){bd=dd;best=id;}}
            if(instance_exists(best)){spell_link(fx,fy-12,best.x,best.y-12,3);apply_attack_damage(best,_dmg*e.arc_part,ObjectPlayer,_sid);}
            break;
    }
    global.spell_spec_proc=false;
}
