/// Guardians of the map places (user 06.12.2026, Bugs & Ideen 26: "deutlich groesser und sichtbar markiert; sie stehen
/// still und greifen erst an, wenn man sie angreift"). The leader of a guard place (scripts/run_progress) is an elite
/// drawn with the figures of Codex (FirstGame_ArtPack/enemies/waechter_2026-12/, imported by
/// tests/tools/enemies/import_guardians.py): the root guardian in the forest, the shrine guardian in the temples. It rests
/// at its place with its escorts and a floating sign over its head; the first harm to any of the group wakes all of it:
/// the escorts at once, the guardian after rising (awaken strip). Awake it walks slowly, strikes with its eight attack
/// frames (contact at frame 5) and has the heavy strike of scripts/foe_heavy. A hero who leaves the place far behind
/// loses it: once out of sight it stands at its post again, resting, with the life it has left.
/// Numbers are first values of the agent (07.12.2026), not played by a person.
function guardian_config() {
    // stand: it stops this far from the hero (its body reaches about 65 px to the side, the lunge of its blow about 95;
    // closer it would hide the hero). reach: lunge plus half the hero, so the blow hits where it is seen to hit
    static c={awaken:.9,speed:.82,scale:4.3,stand:90,blow_start:100,reach:110,blow_time:.9,blow_hit:.45,walk_fps:6,rest_fps:4,
        mask_r:26,mask_h:120,contact_r:24,sign_y:178,cull_extra:170,leash:900};
    return c;
}
/// Kind of guardian of the running level: the shrine guardian of stone in the temples and the castle, the root guardian in
/// the forest (also 2D).
function guardian_level_kind() {var k=w3_level_key();return (k=="tempel" || k=="schrein" || k=="nebelgrat") ? "schrein" : "wald";}
/// Makes the elite _e a resting guardian of kind _kind ("wald", "schrein"). Without its figures it stays a plain elite.
function guardian_make(_e,_kind) {
    if(probe_on())return false; // no pixel guardians in the probe level (scripts/probe_level)
    var c=guardian_config(),pre="spr_en_guardian_"+_kind+"_",rest=asset_get_index(pre+"idle_down");
    if(!instance_exists(_e) || !sprite_exists(rest))return false;
    _e.guardian_kind=_kind;_e.skeleton_role="guardian";_e.forest_role="";
    _e.skeleton_prefix=pre;_e.skeleton_baked=true;_e.monster_scale=c.scale;_e.cull_extra=c.cull_extra; // drawn 1:1 (monster_art_div)
    _e.mask_index=boss_body_mask(c.mask_r,c.mask_h);_e.contact_radius=c.contact_r;
    _e.base_move_speed=c.speed;_e.elite_ability="";_e.elite_traits=[];
    _e.guardian_sign=asset_get_index("spr_ui_guardian_sign_"+_kind);_e.guardian_post={x:_e.x,y:_e.y};
    _e.dormant=true;_e.guardian_wake_t=-1;_e.rest_hp=_e.hp;
    _e.sprite_index=rest;_e.image_index=0;_e.image_speed=0;_e.skeleton_direction="down";_e.skeleton_sprite_key_a="";_e.skeleton_clock=0;
    return true;
}
/// An escort of the guardian _g rests with it and wakes with it.
function guardian_escort(_e,_g) {
    if(!instance_exists(_e) || !instance_exists(_g))return;
    _e.dormant=true;_e.guardian_of=_g;_e.guardian_wake_t=-1;_e.rest_hp=_e.hp;
}
/// Wakes the whole group of the guardian _g: escorts at once, the guardian rises first (with its cue when _sound).
function guardian_wake(_g,_sound=true) {
    var woke=false;
    with(ObjectMonster)if(self.dormant && guardian_wake_t<0 && (id==_g || guardian_of==_g)) {
        if(guardian_kind!=""){guardian_wake_t=0;skeleton_clock=0;woke=true;}else dormant=false;
    }
    if(woke && _sound)fg_sfx("boss_phase");
}
/// The awake guardian stands close enough to strike: it walks no closer (ObjectMonster Step holds it).
function guardian_near() {return guardian_kind!="" && instance_exists(ObjectPlayer) && point_distance(x,y,ObjectPlayer.x,ObjectPlayer.y)<guardian_config().stand;}
/// Instead of enemy_pursue while resting, rising or close to the hero: it stands, the timers of a hit run on.
function guardian_hold() {
    speed=0;chase_vx=0;chase_vy=0;
    enemy_reaction_step(min(.05,max(0,delta_time/1000000)));
    if(slow_time>0)slow_time--;
    if(shock_time>0)shock_time--;
}
/// Step of a resting member of a guard place (ObjectMonster Step, after the death check): any harm wakes the group;
/// the guardian plays its rest loop and then its rising.
function guardian_dormant_step(_dt) {
    var c=guardian_config();
    if(guardian_wake_t<0 && (hp<rest_hp || hit_stun>0 || slow_time>0 || shock_time>0 || burn_time>0 || rx_frozen(id)))
        guardian_wake(instance_exists(guardian_of) ? guardian_of : id);
    skeleton_clock+=_dt;image_speed=0;image_xscale=1;image_yscale=1;
    if(guardian_kind=="") { // an escort: its resting pose, facing down
        var s=asset_get_index(master_skeleton_prefix(id)+"idle_down");if(sprite_exists(s))sprite_index=s;
        image_index=floor(skeleton_clock*3) mod max(1,sprite_get_number(sprite_index));
        return;
    }
    var pre=master_skeleton_prefix(id);
    if(guardian_wake_t<0){sprite_index=asset_get_index(pre+"idle_down");image_index=floor(skeleton_clock*c.rest_fps) mod sprite_get_number(sprite_index);return;}
    guardian_wake_t+=_dt;
    sprite_index=asset_get_index(pre+"awaken_down");
    image_index=min(sprite_get_number(sprite_index)-1,floor(guardian_wake_t/c.awaken*sprite_get_number(sprite_index)));
    if(guardian_wake_t>=c.awaken){dormant=false;guardian_wake_t=-1;skeleton_clock=0;skeleton_sprite_key_a="";skeleton_direction="down";}
}
/// Step of an awake guardian (from master_skeleton_step): walk, plain blow, hit pose; its heavy strike runs before it
/// (scripts/foe_heavy). Movement is enemy_pursue's, as for every enemy.
function guardian_step(_dt) {
    var c=guardian_config(),pl=ObjectPlayer,has=instance_exists(pl),dist=has ? point_distance(x,y,pl.x,pl.y) : 99999;
    // the hero left the place far behind and the guardian is out of sight: it stands at its post again, resting
    var cr=global.enemy_cull,seen=x>cr.left && x<cr.right && y>cr.top && y<cr.bottom+cull_extra;
    if(has && !seen && !is_struct(fh_state) && point_distance(pl.x,pl.y,guardian_post.x,guardian_post.y)>c.leash) {
        x=guardian_post.x;y=guardian_post.y;dormant=true;guardian_wake_t=-1;rest_hp=hp;skeleton_attacking=false;skeleton_strike=false;skeleton_clock=0;
        burn_time=0;slow_time=0;shock_time=0;hit_stun=0;elem_frozen_until=0; // or the next resting step would wake it at once, out of sight
        return;
    }
    skeleton_strike=false;
    if(!skeleton_attacking && dist<c.blow_start && hit_stun<=0){skeleton_attacking=true;skeleton_attack_time=0;}
    var action=dist>c.blow_start+8 ? "walk" : "idle";
    if(skeleton_attacking) {
        hit_stun=0; // a heavy body: hits do not stop its blow (player_contact refuses a staggered enemy)
        var before=skeleton_attack_time>=c.blow_hit;
        skeleton_attack_time+=_dt;action="attack";
        skeleton_strike=skeleton_attack_time>=c.blow_hit && skeleton_attack_time<c.blow_hit+.16;
        // the blow as its own picture: the skeleton guard's stroke (no quake: spr_fx_en_quake is cut wrongly, Bugs & Ideen)
        if(skeleton_strike && !before && has) {
            var sa=point_direction(x,y,pl.x,pl.y);
            tech_fx_add("schlag_skelett",x+lengthdir_x(78,sa),y-34+lengthdir_y(46,sa),0,1,.3,2,1,1,sa,1);
        }
        if(skeleton_attack_time>=c.blow_time){skeleton_attacking=false;skeleton_strike=false;}
    } else if(monster_hurt_timer>0 || hit_stun>0){monster_hurt_timer=max(0,monster_hurt_timer-1);action="hurt";}
    if(skeleton_strike && dist<=c.reach)player_contact(pl,id,c.reach);
    var angle=has ? point_direction(x,y,pl.x,pl.y) : 270;
    if(!skeleton_attacking || skeleton_attack_time<.12)skeleton_direction=player_visual_direction(angle);
    if(action!=skeleton_action){skeleton_clock=0;skeleton_action=action;}
    skeleton_clock+=_dt;
    var key=action=="idle" ? "walk" : action;
    if(skeleton_sprite_key_a!=key || skeleton_sprite_key_d!=skeleton_direction) {
        skeleton_sprite_key_a=key;skeleton_sprite_key_d=skeleton_direction;skeleton_sprite_cached=player_artpack_sprite(master_skeleton_prefix(id)+key+"_"+skeleton_direction);
    }
    sprite_index=skeleton_sprite_cached;
    var n=sprite_get_number(sprite_index);
    image_xscale=1;image_yscale=1;image_speed=0;
    if(action=="attack")image_index=min(n-1,floor(skeleton_attack_time/c.blow_time*n));
    else if(action=="hurt")image_index=min(n-1,floor(skeleton_clock*20));
    else if(action=="walk")image_index=floor(skeleton_clock*c.walk_fps) mod n;
    else image_index=0; // standing: the first walk pose
}
/// Floating sign over the guardian's head (Draw of ObjectMonster): six frames of Codex, a slow beat, whole pixels. It
/// floats while the guardian rests (Visuelles Leitbild 5.3, "in Ruhe") and fades while it rises.
function guardian_sign_draw(_e) {
    if(!sprite_exists(_e.guardian_sign) || !_e.dormant)return;
    var a=_e.guardian_wake_t<0 ? 1 : 1-clamp(_e.guardian_wake_t/guardian_config().awaken,0,1);
    var f=floor(current_time/125) mod sprite_get_number(_e.guardian_sign),bob=(current_time div 600) mod 2;
    draw_sprite_ext(_e.guardian_sign,f,px_snap(_e.x),px_snap(_e.y)-guardian_config().sign_y-bob,1,1,0,c_white,a);
}
