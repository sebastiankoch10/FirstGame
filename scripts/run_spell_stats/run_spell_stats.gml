/// Actual run contributions: clipped HP loss/healing, successful casts, real impacts.
function run_stats_reset() {global.run_spell_stats={};}
function run_stats_get(_sid) {
    if(!variable_global_exists("run_spell_stats")) run_stats_reset();
    var key="s"+string(_sid);
    if(!variable_struct_exists(global.run_spell_stats,key)) variable_struct_set(global.run_spell_stats,key,{dot_damage:0,damage:0,healing:0,hits:0,casts:0,blocked:0,t0:-1}); // t0: first damage or healing (damage meter)
    return variable_struct_get(global.run_spell_stats,key);
}
function run_stats_damage(_sid,_amount,_hit=true) {
    if(_amount<=0) return;
    run_progress_damage(_sid,_amount,_hit); // run totals (status page, world map): spell or auto damage
    // since K70 (17.12.2026, damage meter) also the weapon (0), discharges (-3) and reactions (-4); the blast of a
    // reaction (combo_area inside rx_fire) belongs to the reaction, not to the discharges
    if(_sid==-3 && variable_global_exists("rx_firing") && global.rx_firing)_sid=-4;
    var s=run_stats_get(_sid);s.damage+=_amount;if(_hit)s.hits++;if(s.t0<0)s.t0=global.round_seconds;
}
function run_stats_heal(_sid,_amount) {if(_amount>0){_amount+=equipment_heal_bonus(_amount);var s=run_stats_get(_sid); // heal_pct of the equipment (K71)
    s.healing+=_amount;if(s.t0<0)s.t0=global.round_seconds;run_totals().healing+=_amount;}}
function run_stats_cast(_sid) {run_stats_get(_sid).casts++;run_totals().casts++;}
