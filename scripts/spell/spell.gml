/// spell.gml
// IDs & Helper zentral

enum SPELL_TYPE {
    ACTIVE = 1,
    PASSIVE = 2
}

enum SPELL {
    // Active (pool since 02.12.2026: these six and AB3_* 119 and 123 in scripts/abilities_v3; 120 is gone since K62)
    FIREBALL=101,LIGHTNING=103,FROST_NOVA=104,STARFALL=113,GRAVITY=114,VERDICT=118,
    // Passive since 28.11. (scripts/passives_v3): healing, shields, control, companions; 307-312 as PV3_* there
    RENEWAL=301,BURST_SHIELD=302,LIFE_SHIELD=303,FROST_AURA=304,STAG=305,FAIRY=306
    // 102, 105-112, 115-117 and the stat passives 201-218 are gone since 05.12.2026 (user: "Altmodus komplett raus")
}
#macro ACTIVE_SLOTS 3 // 3 until 02.12.2026, 4 until 04.12.2026 (user: "nur 3 Zauber und 3 Passive", the hero was far too strong)
#macro PASSIVE_SLOTS 3
/// Pool and slots since 28.11.2026 (user decisions): six active abilities (three slots, cast by key) and six passive
/// abilities (three slots) are offered (12 + 12 since 02.12.2026, three slots each since 04.12.2026). The former 18 + 18
/// and their legacy mode are gone since 05.12.2026 (user: "Altmodus komplett raus").
function spell_slot_limit(_active) {return (_active ? ACTIVE_SLOTS : PASSIVE_SLOTS);}
function spell_in_pool(_d) {return (variable_struct_exists(_d,"pool") && _d.pool);}
/// German display name (the catalog name stays the internal key).
function spell_title(_sid) {var d=GetSpellData(_sid);return is_struct(d) ? ((variable_struct_exists(d,"title")) ? d.title : d.name) : "";}

/// @func name_to_spell_id(name)
/// @desc Mappt UI-Namen auf SPELL-ID
function name_to_spell_id(_name) {
 var nm=string(_name);
 var data=spell_catalog();for(var i=0;i<array_length(data);i++)if(data[i].name==nm)return data[i].id;
 return undefined;
}

function apply_attack_damage(_target, _amount, _source, _sid=0) {
    if (!instance_exists(_target) || _amount <= 0) return false;
    if (!variable_instance_exists(_target, "hp") || _target.hp<=0) return false;
    if (dult_untargetable(_target)) return false; // the dragon high above the field (scripts/dragon_ultimate)

    var pl=instance_exists(ObjectPlayer) ? ObjectPlayer : noone;
    var factor=1,critical=false;
    if(instance_exists(pl)) {
        var d=GetSpellData(_sid),element=is_struct(d) ? d.element : 0;
        if(element==1)factor+=pl.fire_bonus;if(element==2)factor+=pl.cold_bonus;if(element==3)factor+=pl.storm_bonus;
        critical=pl.crit_chance>0 && random(1)<pl.crit_chance;if(critical)factor*=pl.crit_damage;
        if(_sid>0 && boss_is_actor(_target))factor*=spell_boss_factor(_sid)*spell_variant_boss_factor(_sid); // final ranks clear groups, bosses take the earlier damage
        // talents of acts 2 and 3: spell damage, Machtfluss (spells while life is high), Hinrichtung (normal enemies at low life)
        if(_sid>0){factor*=fm_damage_factor(_sid);factor+=talent_stat("spell_pct");if(talent_stat("flow_pct")>0 && pl.hp>=pl.max_hp*.8)factor+=talent_stat("flow_pct");}
        factor+=equipment_hit_bonus(_sid,_source); // equipment since K71: damage with one element, reactions, the finishing hit
        if(_sid>0)factor*=fmc_factor(_sid,_target); // choice ranks of the forms (K72, scripts/form_choices)
        if(talent_stat("execute_pct")>0 && !boss_is_actor(_target) && _target.hp<_target.max_hp*.3)factor*=1+talent_stat("execute_pct");
    }
    factor*=elite_guard_factor(_target)*spell_mark_factor(_target)*spell_player_damage_factor()*fm_schritt_factor(_sid,_source); // a guarding elite halves, marks and curses raise, counter and frenzy (order 02.12.2026); the Riposte's blow (scripts/form_schritt)
    var actual_damage = round(max(1, _amount*factor));
    actual_damage=elite_shield_take(_target,actual_damage); // the shield trait of an elite takes the first third
    if(dev_cheats().oneshot && !(variable_instance_exists(_target,"troom_dummy") && _target.troom_dummy))actual_damage=max(actual_damage,ceil(_target.hp)); // test helper of the options tab: every hit kills (not the training dummy)
    var shared=boss_shared_target(_target),hp_before=shared.hp;
    shared.hp=max(0,shared.hp-actual_damage);_target.hp=shared.hp;
    run_stats_damage(_sid,hp_before-_target.hp);
    if(_sid>0)fmc_hit(_sid,_target); // slowing and healing of the choice ranks of the forms (K72)
    global.last_damage_event = {
        target: object_get_name(_target.object_index),
        hp_before: hp_before,
        hp_after: _target.hp,
        damage: actual_damage,source_kind:damage_source_kind(_sid)
    };

    if (variable_instance_exists(_target, "monster_hurt_timer")) {
        _target.monster_hurt_timer = max(_target.monster_hurt_timer, ceil(room_speed * 0.25));
    }
    _target.hurt_flash_timer = 6;
    _target.damage_number = actual_damage;
    _target.damage_number_timer = 30;
    _target.damage_number_y = -20;

    if(_sid==0){weapon_element_hit(_target,actual_damage);combo_thunder_hit(_target,actual_damage);rx_weapon_hit(_target,actual_damage,_source);} // reactions: the weapon sets them off
    else if(_sid>0 && instance_exists(_target)){rx_mark(_target,_sid,actual_damage);rx_fused_hit(_target,_sid,actual_damage);fm_hit(_target,_sid,actual_damage);} // the spell leaves its element; a fusion sets its pair off // element of the large talent node (scripts/weapon_elements): ignite, freeze, arc
    hit_reaction(_target,_source,_sid);
    fx_hit(_target,_source,_sid,critical); // overhaul hit sparks (visual only)
    if(hp_before>_target.hp)damage_number_add(_target,hp_before-_target.hp,_sid);
    return true;
}

// Shared computed values: execution, preview and catalog use these formulas.
function spell_values(_sid,_level){return spell_v2_values(_sid,_level);}

function learn_spell(_sid) {
    var d = GetSpellData(_sid);
    if (!is_struct(d)) return false;
    var active = d.type == SPELL_TYPE.ACTIVE;
    var entries = active ? global.active_spells : global.passive_spells;
    for (var i=0; i<array_length(entries); i++) {
        if (name_to_spell_id(entries[i].name) == _sid) {
            if (entries[i].level >= d.max_level) return false; // rank 9 is the last rank
            entries[i].level += 1;
            fg_sfx("spell_upgrade");
            return true;
        }
    }
    if (array_length(entries) >= spell_slot_limit(active)) return false;
    array_push(entries, fm_entry_init({id:_sid, name:d.name, type:active ? "active" : "passive", level:1,
        cooldown:active ? d.cooldown : 0, cooldown_timer:0})); // form and elements of the entry (K54, scripts/forms)
    fg_sfx("spell_select");
    if (active) {global.active_spells=entries;}
    else global.passive_spells=entries;
    return true;
}

function spell_projectile_hit(_projectile,_target) {
    if(!instance_exists(_target) || _target.hp<=0 || array_contains(_projectile.hit_targets,_target.id))return false;
    var sid=_projectile.spell_id,piercing=sid==0 && _projectile.projectile_kind=="bolt";
    if(_projectile.hit_done && !piercing)return false;
    array_push(_projectile.hit_targets,_target.id);
    if(!piercing)_projectile.hit_done=true;
    var kind=sid==SPELL.FIREBALL ? "fire" : _projectile.projectile_kind;
    var impact_x=variable_instance_exists(_projectile,"hit_x") ? _projectile.hit_x : _projectile.x,impact_y=variable_instance_exists(_projectile,"hit_y") ? _projectile.hit_y : _projectile.y;
    impact_add(impact_x,impact_y,kind,_projectile.direction);
    fg_sfx(kind=="bolt" ? "arrow_hit" : (kind=="fire" ? "explosion" : "magic_hit"));
    if(sid==SPELL.FIREBALL) {
        spell_fireball_explode(_projectile,impact_x,impact_y);
    } else apply_attack_damage(_target,_projectile.damage,_projectile,sid); // shots of the class weapons
    if(!piercing)with(_projectile)instance_destroy();return true;
}
/// Explosion of a fireball at _x/_y: area damage, burning, light and particles.
function spell_fireball_explode(_projectile,_x,_y) {
    var sid=SPELL.FIREBALL;
    combat_area_hit(_x,_y,_projectile.explosion_radius,_projectile.damage,_projectile.owner,_projectile.burn_time,_projectile.burn_dps,0,1,sid);
    effect_add(_x,_y,_projectile.explosion_radius,style_ramp(1)[2],18,"fire");
    // compact inside the hit area (user 04.12.2026); the impact sheet of Codex since K46 Block 2, its core flash in the damage frame
    spell_fx_burst(_x,_y,_projectile.explosion_radius*.85,1,.4,vfx_spell_band(sid),"einschlag",tech_row(spell_level(sid)));
    // graphics overhaul: white core, radial spark lines, shock ring, smoke, scorch mark; endgame band shifts the scene
    var band=vfx_spell_band(sid);fxp_impact(_x,_y,1,.45+.27*band);if(band>=2){fx_scene_tint(make_color_rgb(255,160,80),.1,.25);fx_aberration(1.2,.12);}
    spell_fireball_variants(_x,_y,_projectile.explosion_radius,_projectile.damage); // choice ranks (scripts/spell_variants)
}
/// A piercing fireball (ranks 7-9, user order 29.11.2026) flies through normal enemies and burns each one it touches
/// once; it explodes at its end point (the place it was aimed at), at an obstacle or at a boss.
function spell_fireball_pierce_hit(_projectile,_target,_x,_y) {
    var touched=_projectile.hit_targets;array_push(touched,_target.id); // worded differently from spell_projectile_hit: that line is a telemetry anchor
    apply_attack_damage(_target,_projectile.damage,_projectile.owner,SPELL.FIREBALL);
    if(instance_exists(_target) && _projectile.burn_time>0){if(_target.burn_time<=0 || _projectile.burn_dps>=_target.burn_dps){_target.burn_dps=_projectile.burn_dps;_target.burn_spell_id=SPELL.FIREBALL;}_target.burn_time=max(_target.burn_time,_projectile.burn_time);}
    impact_add(_x,_y,"fire",_projectile.direction);fxp_impact(_x,_y,1,.2);
}
function spell_projectile_step() {
    if(global.game_paused)return;
    var steps=max(1,ceil(projectile_speed/2)),piercing=spell_id==0 && projectile_kind=="bolt";
    var fire_pierce=spell_id==SPELL.FIREBALL && variable_instance_exists(id,"pierce") && pierce;
    var hits=ds_list_create();
    repeat(steps) {
        x+=lengthdir_x(projectile_speed/steps,direction);y+=lengthdir_y(projectile_speed/steps,direction);
        var nose=piercing ? 10 : visual_width*0.25,probe_x=x+lengthdir_x(nose,direction),probe_y=y+lengthdir_y(nose,direction);
        ds_list_clear(hits);collision_circle_list(probe_x,probe_y,damage_radius,ObjectMonster,true,true,hits,false);collision_circle_list(probe_x,probe_y,damage_radius,ObjectBossMonster,true,true,hits,false);boss_parts_collide(probe_x,probe_y,damage_radius,hits);
        for(var i=0;i<ds_list_size(hits);i++) {
            var target=hits[| i];
            if(target.hp<=0 || array_contains(hit_targets,target.id))continue;
            if(fire_pierce && !boss_is_actor(target)){spell_fireball_pierce_hit(id,target,probe_x,probe_y);continue;}
            hit_x=probe_x;hit_y=probe_y;spell_projectile_hit(id,target);
            if(!piercing){ds_list_destroy(hits);return;}
        }
        if(fire_pierce && scenery_point_blocked(probe_x,probe_y,4)){ds_list_destroy(hits);fg_sfx("explosion");spell_fireball_explode(id,probe_x,probe_y);instance_destroy();return;} // obstacle
        if(x<0 || y<0 || x>room_width || y>room_height){ds_list_destroy(hits);instance_destroy();return;}
    }
    ds_list_destroy(hits);lifetime--;
    if(lifetime<=0 && fire_pierce){fg_sfx("explosion");spell_fireball_explode(id,x,y);} // a piercing fireball bursts where it was aimed
    if(lifetime<=0)instance_destroy();depth=-y; // exact wording: telemetry anchor (QA/tools/telemetry_injections.py)
    spell_vfx_trail(x,y,direction,spell_id==SPELL.FIREBALL ? "fire" : projectile_kind);
    fx_projectile_trail(id); // graphics overhaul: element trail of every projectile (fx_world)
}

function spell_ui_layout() {
    var w=display_get_gui_width(), h=display_get_gui_height();
    var compact=w<640;
    var cw=compact ? w-32 : min(360, w*0.38);
    return {x:16, y:96, w:cw, row:72, gap:12, compact:compact,
        tx:compact ? 16 : cw+32, ty:compact ? 360 : 96,
        tw:compact ? w-32 : w-cw-48, bottom:h-24};
}
/// The entry (struct) of ability _sid among the learned actives and passives, or undefined.
/// (The Haki stage on rank 9, 30.11.-05.12.2026, is gone: user 05.12.2026 "Haki komplett raus", rank 9 not stronger.)
function spell_entry(_sid) {
    for(var g=0;g<2;g++){var list=g==0 ? global.active_spells : global.passive_spells;for(var i=0;i<array_length(list);i++)if(list[i].id==_sid)return list[i];}
    return undefined;
}
/// Frame of an icon sheet of Codex: each sheet holds three drafts the user chooses from (user 30.11.2026, they are no
/// stages). Until a choice is recorded here, draft 1 is shown everywhere.
function icon_variant(_spr) {return 0;}
function spell_ui_icon(_sid,_x,_y,_size,_single=false,_el=-2) {
    if(_sid==-2){var c=talent_class_key(),spr=c=="Mage" ? icon_fg_magic_arcane : (c=="Ranger" ? icon_fg_nature : icon_fg_sword);draw_sprite_stretched(spr,0,_x,_y,_size,_size);return;}
    var d=GetSpellData(_sid);
    if (!is_struct(d)) return;
    // icon sheets of Codex (29.11.2026): three drafts per ability for the user to choose from (30.11.2026); until he has
    // chosen, the first draft is the icon at every level (icon_variant)
    if(!_single && _el==-2 && spell_is_fusion(_sid)){spell_fusion_icon(_sid,_x,_y,_size);return;} // a fusion shows its two elements (K54)
    var src=spell_icon_source(_sid,_el);if(is_array(src))draw_sprite_stretched(src[0],src[1],_x,_y,_size,_size);
}
/// Icon sprite and frame of ability _sid: [sprite, frame], or undefined. The icons of the forms (K54) have one frame per
/// element (0 steel, 1-7 fire ... dark, tests/tools/art/build_form_icons.py): the element of the entry, or _el (-1 steel,
/// -2 the entry's) for a card that shows what the form becomes. An own ability of a form (K62) names its frame in the
/// catalog (icon_frame).
function spell_icon_source(_sid,_el=-2) {
    var ab=asset_get_index("icon_ab_"+string(_sid));if(sprite_exists(ab))return [ab,icon_variant(ab)];
    var d=GetSpellData(_sid);if(!is_struct(d))return undefined;
    var spr=asset_get_index(d.icon_sprite_name);if(!sprite_exists(spr))return undefined;
    if(variable_struct_exists(d,"icon_frame"))return [spr,clamp(d.icon_frame,0,sprite_get_number(spr)-1)];
    if(!fm_is(_sid))return [spr,0];
    var el=_el==-2 ? fm_el(_sid) : _el;return [spr,clamp(el+1,0,sprite_get_number(spr)-1)];
}
/// Fusion (K58, as before K54; user 10.12.2026 evening: only from two actives on rank 9 whose elements have a
/// reaction, never through a container): the second ability leaves its place and casts on beside the first
/// (scripts/reactions rx_take, rx_fused_step). The partner fused into active ability _sid, or -1.
function spell_fused_partner(_sid) {
    if(!variable_global_exists("active_spells") || _sid<=0)return -1;
    var A=global.active_spells;for(var i=0;i<array_length(A);i++)if(A[i].id==_sid && variable_struct_exists(A[i],"fused"))return A[i].fused;
    return -1;
}
/// The entry of a fused partner (it left the lists, global.rx.fused), or undefined.
function spell_fused_entry(_sid) {
    if(!variable_global_exists("rx") || !variable_struct_exists(global.rx,"fused"))return undefined;
    var F=global.rx.fused;for(var i=0;i<array_length(F);i++)if(F[i].id==_sid)return F[i];
    return undefined;
}
function spell_is_fusion(_sid) {return spell_fused_partner(_sid)>0;}
/// Icon of a fusion (user 03.12.2026: "beide Icons links und rechts, ein Strich in der Mitte"): the middle half of
/// ability _a on the left, of _b on the right, a golden seam between them and the two element marks at the bottom.
function spell_fusion_pair_icon(_a,_b,_x,_y,_size) {
    var h=_size/2,src=[spell_icon_source(_a),spell_icon_source(_b)];
    for(var k=0;k<2;k++){var s=src[k];if(!is_array(s))continue;
        var sw=sprite_get_width(s[0]),sh=sprite_get_height(s[0]);
        draw_sprite_part_ext(s[0],s[1],sw*.25,0,sw*.5,sh,_x+k*h,_y,h/(sw*.5),_size/sh,c_white,1);}
    var cx=round(_x+h);
    draw_set_alpha(1);draw_set_color(make_color_rgb(48,32,12));draw_rectangle(cx-2,_y,cx+1,_y+_size-1,false);
    draw_set_color(make_color_rgb(255,214,120));draw_rectangle(cx-1,_y,cx,_y+_size-1,false);
    var m=max(3,round(_size*.11)),els=[rx_spell_element(_a),rx_spell_element(_b)];
    for(var k=0;k<2;k++){if(els[k]<0)continue;var px=k==0 ? _x+m+2 : _x+_size-m-2,py=_y+_size-m-2;
        draw_set_color(make_color_rgb(24,18,10));draw_triangle(px,py-m-1,px-m-1,py,px+m+1,py,false);draw_triangle(px,py+m+1,px-m-1,py,px+m+1,py,false);
        draw_set_color(element_color(els[k],1));draw_triangle(px,py-m,px-m,py,px+m,py,false);draw_triangle(px,py+m,px-m,py,px+m,py,false);}
    draw_set_color(c_white);
}
function spell_fusion_icon(_sid,_x,_y,_size) {spell_fusion_pair_icon(_sid,spell_fused_partner(_sid),_x,_y,_size);}
/// A fusion as the new ability it is (user 08.12.2026: "nach der Fusion zeigt die Karte nur die neue Faehigkeit"): the
/// name and short line of its reaction, the elements of the equation and the two old abilities as origin.
function spell_fusion_pair_lines(_a,_b) {
    var ea=rx_spell_element(_a),eb=rx_spell_element(_b),P=(ea>=0 && eb>=0) ? rx_pair(ea,eb) : undefined;
    return {name:is_struct(P) ? P.name : "Fusion",text:is_struct(P) ? P.text : "",ea:ea,eb:eb,a:_a,b:_b,origin:"aus "+spell_title(_a)+" + "+spell_title(_b)};
}
function spell_fusion_lines(_sid) {return spell_fusion_pair_lines(_sid,spell_fused_partner(_sid));}
function spell_ui_panel(_x,_y,_w,_h,_selected) {
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(16,24,34));
    draw_rectangle(_x,_y,_x+_w,_y+_h,false);
    draw_set_color(_selected ? make_color_rgb(239,197,112) : make_color_rgb(89,111,134));
    draw_rectangle(_x,_y,_x+_w,_y+_h,true);
    draw_set_color(make_color_rgb(41,53,67));
    draw_rectangle(_x+3,_y+3,_x+_w-3,_y+_h-3,true);
    draw_set_color(c_white);
}
function spell_tooltip(_sid,_level,_x,_y,_width,_bottom,_offer){spell_detail_draw(_sid,_level,_x,_y,_width,_bottom,_offer);}

