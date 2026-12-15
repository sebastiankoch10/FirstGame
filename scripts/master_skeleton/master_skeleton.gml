/// Fully articulated new skeletons. Old monster art is never resolved.
function master_skeleton_init() {
    master_skeleton=true;monster_species="master_skeleton";skeleton_role="warrior";
    skeleton_clock=0;skeleton_action="idle";skeleton_direction="down";
    skeleton_attacking=false;skeleton_attack_time=0;skeleton_strike=false;skeleton_sprite_key_a="";skeleton_sprite_key_d="";
    monster_visual_sprite=player_artpack_sprite("spr_master_skeleton_idle_down");
    sprite_index=monster_visual_sprite;image_index=0;image_speed=0;image_xscale=1;
}
function master_skeleton_step(_dt) {
    if(guardian_kind!=""){guardian_step(_dt);return;} // the guardian of a map place (scripts/guardians)
    var dist=instance_exists(ObjectPlayer) ? point_distance(x,y,ObjectPlayer.x,ObjectPlayer.y) : 99999;
    // forest fairy, snake and wisp (scripts/forest_enemies): only the snake also bites like a skeleton
    var special=forest_role!="",melee=!special || forest_role=="snake"; // forest_enemy_is inline (forest_role starts empty, Create)
    if(melee && !skeleton_attacking && dist<48 && hit_stun<=0 && !(special && forest_cast>=0)) {skeleton_attacking=true;skeleton_attack_time=0;}
    skeleton_strike=false;
    var action=dist>55 ? "walk" : "idle";
    if(skeleton_attacking) {
        var struck_before=skeleton_attack_time>=.20;
        skeleton_attack_time+=_dt;skeleton_strike=skeleton_attack_time>=.20 && skeleton_attack_time<.36;
        action="attack";
        // the stroke as its own picture (effect board of Codex): slash, dart or ground quake in front of the figure
        if(skeleton_strike && !struck_before && !special && art_px<=0 && instance_exists(ObjectPlayer)) { // the Laubpavian strikes in its own picture
            var sa=point_direction(x,y,ObjectPlayer.x,ObjectPlayer.y);
            // warrior and guard: the small slash of the technique book in steel (K46, second delivery), the guard a size
            // larger and still with its blow into the ground; the scout keeps its dart
            if(skeleton_role=="guard"){forest_fx_add("quake",x+lengthdir_x(30,sa),y+lengthdir_y(22,sa)-4,.34);tech_fx_add("schlag_skelett",x+lengthdir_x(28,sa),y-26+lengthdir_y(20,sa),0,1,.3,2,1,1,sa,1);}
            else if(skeleton_role=="scout" || is_undefined(tech_fx_add("schlag_skelett",x+lengthdir_x(26,sa),y-20+lengthdir_y(20,sa),0,0,.28,2,1,1,sa,1)))forest_fx_add(skeleton_role=="scout" ? "dart" : "slash",x+lengthdir_x(26,sa),y-20+lengthdir_y(20,sa),.24,sa);
        }
        if(skeleton_attack_time>=.72){skeleton_attacking=false;skeleton_strike=false;}
    }
    if(monster_hurt_timer>0 || hit_stun>0) {
        monster_hurt_timer=max(0,monster_hurt_timer-1);action="hurt";skeleton_strike=false;
    }
    if(skeleton_strike && dist<=43)player_contact(ObjectPlayer,id);
    var forest_action=special ? forest_enemy_step(id,_dt,dist) : "";
    if(forest_action!="" && action!="hurt"){action=forest_action;skeleton_attacking=false;}
    var angle=instance_exists(ObjectPlayer) ? point_direction(x,y,ObjectPlayer.x,ObjectPlayer.y) : 270;
    // Lock the facing once the telegraphed sword strike begins.
    if(!skeleton_attacking || skeleton_attack_time<.12)skeleton_direction=player_visual_direction(angle);
    if(action!=skeleton_action){skeleton_clock=0;skeleton_action=action;}
    skeleton_clock+=_dt;
    // Same sprite as before; looked up by name only when action or facing changes (was a string lookup per frame).
    if(skeleton_sprite_key_a!=action || skeleton_sprite_key_d!=skeleton_direction) { // keys start empty (master_skeleton_init)
        skeleton_sprite_key_a=action;skeleton_sprite_key_d=skeleton_direction;skeleton_sprite_cached=player_artpack_sprite(master_skeleton_prefix(id)+action+"_"+skeleton_direction);
    }
    sprite_index=skeleton_sprite_cached;
    if(special && forest_role=="wisp_elite"){var es=asset_get_index("spr_en_wispelite");if(sprite_exists(es))sprite_index=es;} // one pose
    var count=sprite_get_number(sprite_index);
    image_xscale=1;image_yscale=1;image_speed=0;
    if(action=="attack")image_index=min(count-1,(special && forest_pose>=0) ? forest_pose : (count>=8 ? baboon_attack_frame(skeleton_attack_time) : (skeleton_attack_time<.20 ? 0 : 1)));
    else if(action=="hurt")image_index=min(count-1,floor(skeleton_clock*20));
    else {
        // walk cycle speed follows the role (visual only): the scout's legs move faster, the guard's slower
        var walk_rate=skeleton_role=="scout" ? 13 : (skeleton_role=="guard" ? 7.5 : 10);
        if(count<=2)walk_rate*=.45; // the new figures have two walk poses: a slower beat reads as steps, not as flicker
        image_index=floor(skeleton_clock*(action=="walk" ? walk_rate : (count>=8 ? 8 : 3))) mod count; // painted idle loops of eight
    }
}
/// Sprite prefix of a forest skeleton. Prepared for new art in pixel density 1:1 (docs/Design/Assets & Pipeline.md,
/// "Anforderungen für neue Grafik"): if a role set spr_master_skeleton_<role>_<action>_<dir> exists (drawn at the role's
/// on-screen size), it is used and drawn unscaled (skeleton_baked -> monster_art_div). Without it nothing changes.
function master_skeleton_prefix(_e) {
    if(!variable_instance_exists(_e,"skeleton_prefix")) {
        // a painted horde (level_horde_art: the Laubpavian in the temple) in every skeleton role, at the size of a warrior
        var ha=level_horde_art();
        if(ha!="" && !forest_enemy_is(_e)){_e.skeleton_baked=true;_e.art_px=BABOON_ART;_e.skeleton_prefix=ha;return ha;}
        var role_prefix=forest_enemy_is(_e) ? "spr_en_"+(_e.forest_role=="wisp_elite" ? "wisp" : _e.forest_role)+"_" : "spr_master_skeleton_"+_e.skeleton_role+"_";
        _e.skeleton_baked=sprite_exists(asset_get_index(role_prefix+"idle_down"));
        _e.skeleton_prefix=_e.skeleton_baked ? role_prefix : "spr_master_skeleton_";
    }
    return _e.skeleton_prefix;
}
function master_skeleton_remains(_enemy) {
    if(instance_number(ObjectSkeletonRemains)>=32)with(instance_find(ObjectSkeletonRemains,0))instance_destroy();
    var rem=instance_create_layer(_enemy.x,_enemy.y,"Instances",ObjectSkeletonRemains);
    rem.sprite_index=player_artpack_sprite(master_skeleton_prefix(_enemy)+"death_"+_enemy.skeleton_direction);
    rem.remains_scale=_enemy.monster_scale;rem.remains_art=monster_art_div(_enemy);rem.depth=-_enemy.y;rem.life=0;
}
