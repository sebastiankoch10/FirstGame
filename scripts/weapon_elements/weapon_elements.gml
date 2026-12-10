/// Elemental versions of the large talent nodes (user orders 28. and 29.11.2026; since K54, 10.12.2026, the element comes
/// from an element orb and lasts one run). The first element of the node changes how the automatic weapon attack plays,
/// not only its colour (wind, earth, light and dark play the archetypes of the forms, fm_el_hit):
///   fire      slow and heavy - big single hits, ignites, every fourth hit explodes
///   ice       control - chills, the third hit freezes, a hit on a frozen enemy shatters it
///   lightning chains - every hit arcs on to further enemies
/// Design: docs/Design/Progression & Builds.md ("Elementarsystem"). All numbers are new, untested design values.
/// blast_gap / arc_gap: shortest time between two explosions / two arc chains. Multi-hit attacks (arrow salvos, sword arcs
/// through a crowd) would otherwise trigger them on every single hit and bury the fight under flashes and numbers (G5, G13).
function weapon_element_definitions() {
    static defs=[
        {el:0,title:"Glutkern",haste:-.22,dmg:.5,burn_seconds:3,burn_part:.12,blast_every:4,blast_radius:72,blast_part:.6,blast_gap:.35,
         desc:"Schwer und langsam: +50% Schaden, -22% Angriffstempo. Treffer entzuenden den Gegner, jeder vierte Treffer explodiert."},
        {el:1,title:"Frostkern",haste:0,dmg:-.1,chill_seconds:2.5,chill_factor:.6,chill_boss:.85,freeze_hits:3,freeze_seconds:1.2,freeze_lock:3.5,shatter_part:1,
         desc:"Kontrolle: Treffer unterkuehlen, der dritte friert den Gegner ein. Ein Treffer auf Gefrorene zersplittert sie mit doppeltem Schaden. Bosse werden nur leicht verlangsamt."},
        {el:2,title:"Sturmkern",haste:.08,dmg:-.2,arcs:2,arc_range:150,arc_parts:[.55,.35],shock_seconds:1.5,arc_gap:.12,
         desc:"Ketten: +8% Angriffstempo, -20% Schaden. Jeder Treffer springt auf bis zu zwei weitere Gegner ueber (55% und 35% Schaden)."}
    ];
    return defs;
}
function weapon_element_def(_el) {var d=weapon_element_definitions();for(var i=0;i<array_length(d);i++)if(d[i].el==_el)return d[i];return undefined;}
/// Active element of the auto hit that is playing (-1 = plain): the active version of the large node that owns this hit
/// (hits 1-3 the first node, 4-6 the second). A node whose ranks are not complete has no element (29.11.2026).
function weapon_element() {
    var k=instance_exists(ObjectPlayer) && variable_instance_exists(ObjectPlayer,"weapon_seq") ? max(1,ObjectPlayer.weapon_seq) : 1;
    var node=talent_big_for_hit(k);
    return (node=="" || !talent_big_reached(node)) ? -1 : talent_big_active(node);
}
/// Called from talent_equipment_apply every frame: tempo and damage of the weapon follow the active element.
function weapon_element_apply(_pl) {
    var we=weapon_element();_pl.weapon_element=we;
    if(!variable_instance_exists(_pl,"elem_hit_count"))_pl.elem_hit_count=0;
    if(we<0)return;
    var d=weapon_element_def(we);if(!is_struct(d))return;
    _pl.weapon_haste+=d.haste;_pl.weapon_damage_mult*=1+d.dmg;
}
/// Element colour of the weapon effects (slash edge, projectile trail); -1 keeps the plain look (Leitbild G16).
function weapon_element_vfx() {
    if(!instance_exists(ObjectPlayer) || !variable_instance_exists(ObjectPlayer,"weapon_element") || ObjectPlayer.weapon_element<0)return -1;
    return element_vfx(ObjectPlayer.weapon_element);
}
/// Colour of the weapon effects of the classes with a weapon (user 03.12.2026: hits "grau wie von einer Waffe", the
/// element of the node that owns the hit colours them): steel without an element, otherwise the element's palette.
/// _tone 0 dark, 1 middle, 2 light (like vfx_palette).
function weapon_fx_color(_el,_tone=1) {
    return _el>=0 ? element_color(_el,clamp(_tone,0,2)) : style_pal3(0,0)[clamp(_tone,0,2)]; // steel from the central table (K46)
}
/// On-hit mechanics of the active element. Called from apply_attack_damage for weapon hits (spell id 0); the guard keeps
/// explosions and arcs from triggering themselves.
function weapon_element_hit(_t,_dmg) {
    if(variable_global_exists("weapon_elem_proc") && global.weapon_elem_proc)return;
    if(!instance_exists(ObjectPlayer) || !instance_exists(_t))return;
    var pl=ObjectPlayer;if(!variable_instance_exists(pl,"weapon_element") || pl.weapon_element<0)return;
    var node=talent_big_for_hit(variable_instance_exists(pl,"weapon_seq") ? max(1,pl.weapon_seq) : 1);
    if(node!=""){global.weapon_elem_proc=true;rx_fused_pair(_t,talent_big_els(node),_dmg);global.weapon_elem_proc=false;} // second element on the node: fusion (K54)
    if(!instance_exists(_t))return;
    if(pl.weapon_element>=3){fm_el_hit(_t,_dmg,pl.weapon_element,0);return;} // wind, earth, light, dark: the archetype of the forms (K54, scripts/forms)
    var d=weapon_element_def(pl.weapon_element);if(!is_struct(d))return;
    var actor=boss_is_actor(_t),now=global.round_seconds;
    global.weapon_elem_proc=true;
    switch(pl.weapon_element) {
        case 0: { // fire
            _t.burn_time=max(_t.burn_time,d.burn_seconds*room_speed);_t.burn_dps=max(_t.burn_dps,_dmg*d.burn_part);_t.burn_spell_id=0;_t.burn_quiet=true; // counted for the weapon, no tick numbers
            pl.elem_hit_count++;
            if(pl.elem_hit_count>=d.blast_every && (!variable_instance_exists(pl,"elem_blast_next") || now>=pl.elem_blast_next || now<pl.elem_blast_next-d.blast_gap)) {
                pl.elem_hit_count=0;pl.elem_blast_next=now+d.blast_gap;
                var bx=_t.x,by=_t.y-10,victims=spell_targets(bx,by,d.blast_radius);
                for(var i=0;i<array_length(victims);i++)if(instance_exists(victims[i]))apply_attack_damage(victims[i],_dmg*d.blast_part,pl,0);
                spell_fx_burst(bx,by,d.blast_radius,1,.35,0);light_own(bx,by,d.blast_radius*2.2,element_color(0,1),.8,.25);
                if(!variable_global_exists("weapon_elem_sfx") || now-global.weapon_elem_sfx>.18){global.weapon_elem_sfx=now;fg_sfx("explosion");}
            }
            break;
        }
        case 1: { // ice
            _t.slow_time=max(_t.slow_time,d.chill_seconds*room_speed);_t.slow_factor=actor ? min(_t.slow_factor,d.chill_boss) : min(_t.slow_factor,d.chill_factor);
            if(actor)break; // bosses are never frozen: control must not skip a boss mechanic
            if(variable_instance_exists(_t,"elem_frozen_until") && now<_t.elem_frozen_until) {
                // shatter: the frozen body breaks under the hit
                _t.elem_frozen_until=0;_t.hit_stun=min(_t.hit_stun,.1);
                spell_fx_burst(_t.x,_t.y-10,30,2,.3,0);
                apply_attack_damage(_t,_dmg*d.shatter_part,pl,0);
                break;
            }
            if(variable_instance_exists(_t,"elem_freeze_lock") && now<_t.elem_freeze_lock)break; // no permanent freeze
            if(!variable_instance_exists(_t,"elem_frost") || now>_t.elem_frost_until)_t.elem_frost=0;
            _t.elem_frost++;_t.elem_frost_until=now+d.chill_seconds;
            if(_t.elem_frost>=d.freeze_hits) {
                _t.elem_frost=0;_t.elem_frozen_until=now+d.freeze_seconds;_t.elem_freeze_lock=now+d.freeze_lock;
                _t.hit_stun=max(_t.hit_stun,d.freeze_seconds);_t.chase_vx=0;_t.chase_vy=0;
                spell_fx_burst(_t.x,_t.y-10,22,2,.25,0);
            }
            break;
        }
        case 2: { // lightning: arc to the nearest other enemies around the target
            _t.shock_time=max(_t.shock_time,d.shock_seconds*room_speed);
            if(variable_instance_exists(pl,"elem_arc_next") && now<pl.elem_arc_next && now>=pl.elem_arc_next-d.arc_gap)break; // one chain per arc_gap
            pl.elem_arc_next=now+d.arc_gap;
            var fx0=_t.x,fy0=_t.y-12,taken=[_t.id];
            for(var n=0;n<d.arcs;n++) {
                var best=noone,bd=d.arc_range;
                with(ObjectMonster)if(hp>0 && !array_contains(taken,id)){var dd=point_distance(x,y,fx0,fy0+12);if(dd<bd){bd=dd;best=id;}}
                with(ObjectBossMonster)if(hp>0 && !array_contains(taken,id)){var db=point_distance(x,y,fx0,fy0+12);if(db<bd){bd=db;best=id;}}
                if(!instance_exists(best))break;
                array_push(taken,best);
                spell_link(fx0,fy0,best.x,best.y-12,3);
                best.shock_time=max(best.shock_time,d.shock_seconds*room_speed);
                apply_attack_damage(best,_dmg*d.arc_parts[min(n,array_length(d.arc_parts)-1)],pl,0);
                if(instance_exists(best)){fx0=best.x;fy0=best.y-12;}
            }
            break;
        }
    }
    global.weapon_elem_proc=false;
}
