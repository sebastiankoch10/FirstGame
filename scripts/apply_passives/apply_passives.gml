/// Rebuild modifiers from baselines every time; no stacking through repeated application.
function apply_passives(_pl) {
 if(!instance_exists(_pl))return;
 // Base values; talents and equipment add on top (talent_equipment_apply). The 18 stat passives that raised them are gone
 // since 05.12.2026 (user: "Altmodus komplett raus").
 _pl.player_power=_pl.__base_player_power;_pl.moveSpeed=_pl.__base_moveSpeed;
 _pl.damage_reduction=0;_pl.weapon_haste=0;_pl.crit_chance=0;_pl.crit_damage=1.6;_pl.spell_area=1;_pl.spell_cdr=1;
 _pl.fire_bonus=0;_pl.storm_bonus=0;_pl.cold_bonus=0;_pl.armor_flat=0;_pl.regen_rate=0;_pl.pickup_radius=96;
 // Level growth (28.11., "fewer, bigger level-ups"): every level also raises the base values a little.
 var lg=level_growth();_pl.player_power+=lg.power;_pl.weapon_haste+=lg.haste;
 var bonus=lg.hp,previous=_pl.passive_hp_bonus;
 _pl.max_hp=_pl.__base_max_hp+bonus;
 var before=_pl.hp;_pl.hp=min(_pl.max_hp,_pl.hp+max(0,bonus-previous));
 _pl.passive_hp_bonus=bonus;
 pv3_apply(_pl); // shield capacities of the passives since 28.11.
 talent_equipment_apply(_pl); // talent trees and equipment add on top of the rebuilt spell values
}
/// Level growth: what one level adds (level_growth_step) and the sum for the current level. It stands in for the average
/// of the former stat passives, so that three + three slots carry about the power of six + six. New, untested values.
function level_growth_step() {static g={power:.15,hp:1.2,haste:.003};return g;}
function level_growth() {
 var n=max(0,global.current_level-1),g=level_growth_step();
 return {power:n*g.power,hp:round(n*g.hp),haste:n*g.haste};
}
function spell_passive_step(_dt) {
 var pl=ObjectPlayer;pl.regen_clock+=_dt;
 if(pl.regen_clock>=1){pl.regen_clock-=1;if(pl.regen_rate>0 && pl.hp<pl.max_hp){var before=pl.hp;pl.hp=min(pl.max_hp,pl.hp+pl.regen_rate);fx_heal_motes(pl,pl.hp-before);}}
}
