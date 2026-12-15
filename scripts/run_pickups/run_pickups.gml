/// Pickups of a run (user order 01.12.2026 after the first own playtest: more rewarding moments in a run). Rare drops
/// of ordinary enemies: a healing potion, a bomb, a magnet. An elite always leaves something: a chest (a free choice
/// like a level-up, the existing ObjectChest) at most once per chest_gap seconds, otherwise one of the small pickups.
/// The magnet is the existing ObjectMagnetOrb (pulls every particle); potion and bomb are ObjectRunPickup with a
/// placeholder look until the user designs them. Own random generator, so the global stream of seeded runs stays as it
/// was. First values, untested.
function run_pickup_config() {
    static c={heal_chance:.0025,bomb_chance:.0012,magnet_chance:.0008,heal_gap:20,bomb_gap:30,magnet_gap:45,chest_gap:60,
        heal_share:.25,elite_hit_share:.25,radius:28,max_each:3};
    return c;
}
function run_pickup_reset() {
    var seed=(variable_global_exists("run_token") ? global.run_token : 1)*7919+104729;
    global.run_pickups={rng:seed mod 2147483646+1,last:{heal:-1000,bomb:-1000,magnet:-1000,chest:-1000},
        dropped:{heal:0,bomb:0,magnet:0,chest:0},taken:{heal:0,bomb:0},bomb_hits:0};
}
function run_pickup_state() {if(!variable_global_exists("run_pickups") || !is_struct(global.run_pickups))run_pickup_reset();return global.run_pickups;}
function run_pickup_random() {var s=run_pickup_state();s.rng=(s.rng*16807) mod 2147483647;return s.rng/2147483647;}
/// Drop of a dying enemy (death branch of ObjectMonster).
function run_pickup_drop(_e) {
    if(global.game_over || !instance_exists(_e))return;
    var c=run_pickup_config(),s=run_pickup_state(),t=global.round_seconds;
    if(elite_is(_e)) {
        if(t-s.last.chest>=c.chest_gap){run_pickup_spawn("chest",_e.x,_e.y);return;}
        var r=run_pickup_random();
        run_pickup_spawn(r<.4 ? "heal" : (r<.75 ? "bomb" : "magnet"),_e.x,_e.y,true);
        return;
    }
    var r=run_pickup_random(),k="";
    if(r<c.heal_chance)k="heal";
    else if(r<c.heal_chance+c.bomb_chance)k="bomb";
    else if(r<c.heal_chance+c.bomb_chance+c.magnet_chance)k="magnet";
    if(k!="" && t-s.last[$ k]>=c[$ k+"_gap"])run_pickup_spawn(k,_e.x,_e.y);
}
/// Places a pickup ("heal", "bomb", "magnet", "chest"); at most max_each potions or bombs lie at once unless _forced.
function run_pickup_spawn(_kind,_x,_y,_forced=false) {
    var c=run_pickup_config(),s=run_pickup_state(),xx=clamp(_x,32,room_width-32),yy=clamp(_y,32,room_height-32),p=noone;
    if((_kind=="heal" || _kind=="bomb") && !_forced){var n=0;with(ObjectRunPickup)if(pickup_kind==_kind)n++;if(n>=c.max_each)return noone;}
    if(_kind=="chest")p=instance_create_layer(xx,yy,"Instances",ObjectChest);
    else if(_kind=="magnet")p=magnet_drop(xx,yy,true);
    else {p=instance_create_layer(xx,yy,"Instances",ObjectRunPickup);p.pickup_kind=_kind;}
    s.last[$ _kind]=global.round_seconds;variable_struct_set(s.dropped,_kind,variable_struct_get(s.dropped,_kind)+1);
    return p;
}
/// Step of a potion or a bomb: taken when the player walks over it; a pickup of an earlier run disappears.
function run_pickup_step(_p) {
    if(_p.run_token!=global.run_token){instance_destroy(_p);return;}
    if(global.game_paused || global.game_over || !instance_exists(ObjectPlayer))return;
    var pl=ObjectPlayer;if(point_distance(_p.x,_p.y,pl.x,pl.y-6)>run_pickup_config().radius)return;
    run_pickup_take(_p.pickup_kind,pl);instance_destroy(_p);
}
/// Potion: heals heal_share of the maximum life. Bomb: every ordinary enemy in view falls (particles and kills as
/// usual), elites lose elite_hit_share of their life; bosses, their adds and the twin actor are spared.
function run_pickup_take(_kind,_pl) {
    var c=run_pickup_config(),s=run_pickup_state();
    variable_struct_set(s.taken,_kind,variable_struct_get(s.taken,_kind)+1);
    if(_kind=="heal") {
        var amount=max(0,min(_pl.max_hp-_pl.hp,_pl.max_hp*c.heal_share));
        _pl.hp+=amount;fx_heal_motes(_pl,max(6,amount));fg_sfx("heal_cast");
        return;
    }
    var r=combat_view_rect(),hit=0;
    with(ObjectMonster) {
        if(hp<=0 || !point_in_rectangle(x,y,r.left,r.top,r.right,r.bottom))continue;
        if((variable_instance_exists(id,"boss_minion") && boss_minion) || (variable_instance_exists(id,"boss_twin") && boss_twin))continue;
        if(elite_is(id))hp=max(1,hp-max_hp*c.elite_hit_share);else hp=0;
        hurt_flash_timer=6;hit++;
    }
    s.bomb_hits+=hit;
    fx_shock(_pl.x,_pl.y-10,360,4,.45);spell_vfx_burst(_pl.x,_pl.y-10,120,1,2);fg_sfx("explosion");
}
/// Placeholder look until the user designs the pickups: a red potion and a dark bomb with a burning fuse, both on a
/// soft pulsing glow so they stand out on the forest floor. Whole pixels.
function run_pickup_draw(_p) {paint_pickup_draw(_p);} // the painted potion and bomb (scripts/painted_art)
