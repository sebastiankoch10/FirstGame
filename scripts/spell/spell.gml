/// spell.gml
// IDs & Helper zentral

enum SPELL_TYPE {
    ACTIVE = 1,
    PASSIVE = 2
}

enum SPELL {
    // Aktive
    FIREBALL   = 101,
    ICEBALL    = 102,
    LIGHTNING  = 103,

    FROST_NOVA=104, ARC_BARRAGE=105, HEAL=106,
    EMBER_FIELD=107,LANCE=108,ORBIT_BLADES=109,STONE_SPIKES=110,WISP=111,THUNDER_SEAL=112,
    STARFALL=113,GRAVITY=114,ICE_PRISON=115,GLAIVE=116,PRISM=117,VERDICT=118,

    // Passive
    SHIELD     = 201,
    POWER_UP   = 202,
    MOVE_SPEED = 203,
    HASTE=204, VITALITY=205, MULTISHOT=206,
    CRIT=207,PROJECTILE_SPEED=208,AREA=209,COOLDOWN=210,EMBER=211,CONDUCTOR=212,WINTER=213,
    ARMOR=214,REGEN=215,PICKUP=216,LINGER=217,RESONANCE=218,

    // Passive since 28.11. (scripts/passives_v3): healing, shields, control, companions
    RENEWAL=301,BURST_SHIELD=302,LIFE_SHIELD=303,FROST_AURA=304,STAG=305,FAIRY=306
}
#macro ACTIVE_SLOTS 3 // 3 until 02.12.2026, 4 until 04.12.2026 (user: "nur 3 Zauber und 3 Passive", the hero was far too strong)
#macro PASSIVE_SLOTS 3
/// Pool and slots since 28.11.2026 (user decisions): six active abilities (three slots, cast by key) and six passive
/// abilities (three slots) are offered. The other 12 active and 18 stat passives stay in code and catalog, switched off.
/// Legacy mode keeps the former 18 + 18 with six slots each alive for the old automated suites and simulations.
function spell_legacy() {return variable_global_exists("spell_legacy_mode") && global.spell_legacy_mode;}
function spell_slot_limit(_active) {return spell_legacy() ? 6 : (_active ? ACTIVE_SLOTS : PASSIVE_SLOTS);}
function spell_in_pool(_d) {return spell_legacy() ? _d.id<300 : (variable_struct_exists(_d,"pool") && _d.pool);}
/// German display name (the catalog name stays the internal key).
function spell_title(_sid) {var d=GetSpellData(_sid);return is_struct(d) ? ((!spell_legacy() && variable_struct_exists(d,"title")) ? d.title : d.name) : "";}

/// @func name_to_spell_id(name)
/// @desc Mappt UI-Namen auf SPELL-ID
function name_to_spell_id(_name) {
 var nm=string(_name);if(nm=="IceBall")nm="Iceball";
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
        if(_target.burn_time>0 || _target.slow_time>0 || _target.shock_time>0){factor*=1+pl.resonance;if(pl.resonance>0){run_stats_cast(SPELL.RESONANCE);fx_resonance_spark(_target);}}
        critical=pl.crit_chance>0 && random(1)<pl.crit_chance;if(critical){factor*=pl.crit_damage;run_stats_get(SPELL.CRIT).hits++;run_stats_cast(SPELL.CRIT);}
        if(_sid>0 && boss_is_actor(_target))factor*=spell_boss_factor(_sid)*spell_variant_boss_factor(_sid); // final ranks clear groups, bosses take the earlier damage
        // talents of acts 2 and 3: spell damage, Machtfluss (spells while life is high), Hinrichtung (normal enemies at low life)
        if(_sid>0){factor+=talent_stat("spell_pct");if(talent_stat("flow_pct")>0 && pl.hp>=pl.max_hp*.8)factor+=talent_stat("flow_pct");}
        if(talent_stat("execute_pct")>0 && !boss_is_actor(_target) && _target.hp<_target.max_hp*.3)factor*=1+talent_stat("execute_pct");
        if(_sid>0 && spell_awake(_sid)){if(is_struct(d) && d.type==SPELL_TYPE.ACTIVE)factor*=SPELL_AWAKE_DAMAGE;spell_awake_fx(_target.x,_target.y-12);} // power stage (passives: scripts/passives_v3)
    }
    factor*=elite_guard_factor(_target)*spell_mark_factor(_target)*spell_player_damage_factor(); // a guarding elite halves, marks and curses raise, counter and frenzy (order 02.12.2026)
    var actual_damage = round(max(1, _amount*factor));
    actual_damage=elite_shield_take(_target,actual_damage); // the shield trait of an elite takes the first third
    if(dev_cheats().oneshot && !variable_instance_exists(_target,"troom_dummy"))actual_damage=max(actual_damage,ceil(_target.hp)); // test helper of the options tab: every hit kills (not the training dummy)
    var shared=boss_shared_target(_target),hp_before=shared.hp;
    shared.hp=max(0,shared.hp-actual_damage);_target.hp=shared.hp;
    run_stats_damage(_sid,hp_before-_target.hp);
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

    if(_sid==0){weapon_element_hit(_target,actual_damage);ab3_overload(_target,actual_damage);combo_thunder_hit(_target,actual_damage);rx_weapon_hit(_target,actual_damage,_source);} // reactions: the weapon sets them off
    else if(_sid>0 && instance_exists(_target)){rx_mark(_target,_sid);rx_fused_hit(_target,_sid,actual_damage);} // the spell leaves its element; a fusion sets its pair off // element of the large talent node (scripts/weapon_elements): ignite, freeze, arc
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
            if (entries[i].level >= d.max_level) return false; // rank 9 is the Haki stage by itself (spell_awake)
            entries[i].level += 1;
            fg_sfx("spell_upgrade");
            return true;
        }
    }
    if (array_length(entries) >= spell_slot_limit(active)) return false;
    array_push(entries, {id:_sid, name:d.name, type:active ? "active" : "passive", level:1,
        cooldown:active ? d.cooldown : 0, cooldown_timer:0});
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
    var kind=sid==SPELL.FIREBALL ? "fire" : (sid==SPELL.ICEBALL ? "ice" : _projectile.projectile_kind);
    var impact_x=variable_instance_exists(_projectile,"hit_x") ? _projectile.hit_x : _projectile.x,impact_y=variable_instance_exists(_projectile,"hit_y") ? _projectile.hit_y : _projectile.y;
    impact_add(impact_x,impact_y,kind,_projectile.direction);
    if(kind=="arcane")fxp_impact(impact_x,impact_y,4,.16+.06*vfx_spell_band(sid));
    fg_sfx(kind=="bolt" ? "arrow_hit" : (kind=="fire" ? "explosion" : (kind=="ice" ? "ice_hit" : (kind=="arcane" ? "arcane_hit" : "magic_hit"))));
    if(sid==SPELL.FIREBALL) {
        spell_fireball_explode(_projectile,impact_x,impact_y);
    } else {
        apply_attack_damage(_target,_projectile.damage,_projectile,sid);
        if(sid==SPELL.ICEBALL) {_target.slow_factor=min(_target.slow_time>0 ? _target.slow_factor : 1,_projectile.slow_factor);_target.slow_time=max(_target.slow_time,_projectile.slow_time);}
        if(sid>0)spell_fx_burst(impact_x,impact_y,sid==102 ? 52 : 48,sid==102 ? 2 : 4,.4,vfx_spell_band(sid));
        if(sid==SPELL.ICEBALL)fxp_impact(impact_x,impact_y,2,.4+.25*vfx_spell_band(sid)); // graphics overhaul: glass-like ice shards, frost mist, frost mark
    }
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
    spell_vfx_trail(x,y,direction,spell_id==SPELL.FIREBALL ? "fire" : (spell_id==SPELL.ICEBALL ? "ice" : (spell_id==0 ? projectile_kind : "arcane")));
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
/// Haki stage (idea of the user 30.11.2026; since 01.12.2026 every ability reaches it by itself on rank 9, the cards
/// "Erwachen" of a complete build are gone). An active ability in its Haki stage deals SPELL_AWAKE_DAMAGE times its
/// damage, a passive works like SPELL_AWAKE_LEVELS further levels (scripts/passives_v3). Every ability in this stage,
/// whatever its element, carries the same mark: the crimson crown on its icon and crimson sparks on its hits. First values.
#macro SPELL_AWAKE_DAMAGE 1.5
#macro SPELL_AWAKE_LEVELS 3
function spell_entry(_sid) {
    for(var g=0;g<2;g++){var list=g==0 ? global.active_spells : global.passive_spells;for(var i=0;i<array_length(list);i++)if(list[i].id==_sid)return list[i];}
    return undefined;
}
function spell_awake(_sid) {var e=spell_entry(_sid);return is_struct(e) && !spell_legacy() && e.level>=9;}
/// The shared mark on an icon: a dark crimson frame with small flames on its upper edge.
function spell_awake_mark(_x,_y,_size) {
    var t=current_time/1000,p=.6+.4*sin(t*5),dark=make_color_rgb(70,6,22),hot=make_color_rgb(255,64,96);
    draw_set_alpha(1);draw_set_color(dark);draw_rectangle(_x-1,_y-1,_x+_size,_y+_size,true);
    draw_set_color(merge_color(dark,hot,p));draw_rectangle(_x,_y,_x+_size-1,_y+_size-1,true);
    for(var k=0;k<4;k++){
        var fx=round(_x+_size*(.12+.25*k)),h=3+round(3*(.5+.5*sin(t*7+k*1.9)));
        draw_set_color(dark);draw_rectangle(fx-1,_y-h-1,fx+2,_y-1,false);draw_set_color(hot);draw_rectangle(fx,_y-h,fx+1,_y-1,false);
    }
    draw_set_color(c_white);
}
/// The shared mark in the world: a few crimson sparks rising from a hit of an awakened ability (visual only, limited
/// to a handful per frame so wide areas do not flood the particle pool).
function spell_awake_fx(_x,_y) {
    if(!variable_global_exists("spell_awake_fx_frame") || global.spell_awake_fx_frame!=current_time){global.spell_awake_fx_frame=current_time;global.spell_awake_fx_count=0;}
    if(global.spell_awake_fx_count>=5 || vfx_quality()==0)return;
    global.spell_awake_fx_count++;
    repeat(fxp_n(3))fxp_add(_x+vfx_random_range(-8,8),_y-6+vfx_random_range(-8,4),vfx_random_range(-26,26),-70-vfx_random(70),.28+vfx_random(.2),9,vfx_random(1)<.4 ? 2 : 1,FXP_STREAK);
}
/// Frame of an icon sheet of Codex: each sheet holds three drafts the user chooses from (user 30.11.2026, they are no
/// stages). Until a choice is recorded here, draft 1 is shown everywhere.
function icon_variant(_spr) {return 0;}
function spell_ui_icon(_sid,_x,_y,_size,_single=false) {
    if(_sid==-2){var c=talent_class_key(),spr=c=="Mage" ? icon_fg_magic_arcane : (c=="Ranger" ? icon_fg_nature : icon_fg_sword);draw_sprite_stretched(spr,0,_x,_y,_size,_size);return;}
    var d=GetSpellData(_sid);
    if (!is_struct(d)) return;
    // icon sheets of Codex (29.11.2026): three drafts per ability for the user to choose from (30.11.2026); until he has
    // chosen, the first draft is the icon at every level (icon_variant)
    var fp=_single ? -1 : spell_fused_partner(_sid);if(fp>0){spell_fusion_icon(_sid,fp,_x,_y,_size);return;} // a fusion shows both (03.12.2026); _single: its own icon
    var ab=asset_get_index("icon_ab_"+string(_sid));
    if(sprite_exists(ab))draw_sprite_stretched(ab,icon_variant(ab),_x,_y,_size,_size);
    else {var spr=asset_get_index(d.icon_sprite_name);if (sprite_exists(spr)) draw_sprite_stretched(spr,0,_x,_y,_size,_size);}
    if(spell_awake(_sid))spell_awake_mark(_x,_y,_size);
}
/// Icon sprite and frame of ability _sid: [sprite, frame], or undefined.
function spell_icon_source(_sid) {
    var ab=asset_get_index("icon_ab_"+string(_sid));if(sprite_exists(ab))return [ab,icon_variant(ab)];
    var d=GetSpellData(_sid);if(!is_struct(d))return undefined;
    var spr=asset_get_index(d.icon_sprite_name);return sprite_exists(spr) ? [spr,0] : undefined;
}
/// The partner fused into active ability _sid (scripts/reactions), or -1.
function spell_fused_partner(_sid) {
    if(!variable_global_exists("active_spells") || _sid<=0)return -1;
    var A=global.active_spells;for(var i=0;i<array_length(A);i++)if(A[i].id==_sid && variable_struct_exists(A[i],"fused"))return A[i].fused;
    return -1;
}
/// Icon of a fusion (user 03.12.2026: "beide Icons links und rechts, ein Strich in der Mitte"): the middle half of
/// ability _a on the left, of _b on the right, a golden seam between them and the two element marks at the bottom.
function spell_fusion_icon(_a,_b,_x,_y,_size) {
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
/// Short text of a fusion for cards and tooltips: origin, elements and the reaction it sets off.
function spell_fusion_lines(_a,_b) {
    var ea=rx_spell_element(_a),eb=rx_spell_element(_b),P=(ea>=0 && eb>=0) ? rx_pair(ea,eb) : undefined;
    return {origin:"Aus "+spell_title(_a)+" + "+spell_title(_b),
            elements:"Elemente: "+(ea>=0 ? element_name(ea) : "-")+" und "+(eb>=0 ? element_name(eb) : "-"),
            reaction:is_struct(P) ? "Reaktion: "+P.name+" - "+P.text : "",
            rule:"Ein Platz fuer beide. Beide wirken weiter wie bisher; ihre Treffer loesen die Reaktion selbst aus, ohne Waffe."};
}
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

function spell_orbit_step(_pl) {
    if (!instance_exists(_pl)) return;
    if (!variable_instance_exists(_pl,"orbit_frame")) {_pl.orbit_frame=0; _pl.orbit_angle=0;}
    _pl.orbit_frame++;
    if (_pl.damage_reduction<=0) return;
    var d=GetSpellData(SPELL.SHIELD);
    _pl.orbit_angle=(_pl.orbit_angle+d.shield_speed) mod 360;
    var ox=_pl.x+lengthdir_x(d.shield_radius,_pl.orbit_angle);
    var oy=_pl.y+lengthdir_y(d.shield_radius,_pl.orbit_angle);
    var hits=ds_list_create();
    collision_circle_list(ox,oy,10,ObjectMonster,false,true,hits,false);
    collision_circle_list(ox,oy,10,ObjectBossMonster,false,true,hits,false);boss_parts_collide(ox,oy,10,hits);
    for(var i=0;i<ds_list_size(hits);i++) {
        var target=hits[| i];
        if (!variable_instance_exists(target,"orbit_last_hit")) target.orbit_last_hit=-d.shield_hit_interval;
        if (_pl.orbit_frame-target.orbit_last_hit>=d.shield_hit_interval) {
            if(apply_attack_damage(target,spell_values(SPELL.SHIELD,spell_level(SPELL.SHIELD)).orbit_damage,_pl,SPELL.SHIELD))run_stats_cast(SPELL.SHIELD);
            target.orbit_last_hit=_pl.orbit_frame;
        }
    }
    ds_list_destroy(hits);
}
