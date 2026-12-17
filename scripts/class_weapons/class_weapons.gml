/// Automatic base weapons, separate from the six active spell slots.
function class_weapon_init() {class_combo_index=0;class_pending=0;class_release=0;class_target=noone;class_target_x=x;class_target_y=y;}
function class_fx_add(_kind,_x,_y,_damage,_radius,_duration,_sx=0,_sy=0,_angle=0) {
    if(!variable_global_exists("class_effects"))global.class_effects=[];
    if(array_length(global.class_effects)>=48)return undefined;
    var f={kind:_kind,x:_x,y:_y,sx:_sx,sy:_sy,damage:_damage,radius:_radius,duration:_duration,age:0,ticks:0,angle:_angle};
    rx_hit_stamp(f); // number and element of the auto hit, for the finisher rule of the reactions (scripts/reactions)
    array_push(global.class_effects,f);
    return f;
}
function class_weapon_area(_x,_y,_radius,_damage) {
    var targets=spell_targets(_x,_y,_radius);for(var i=0;i<array_length(targets);i++)apply_attack_damage(targets[i],_damage,ObjectPlayer,0);
}
function class_weapon_projectile(_pl,_dir,_damage,_ranger) {
    var shot=instance_create_layer(_pl.x+lengthdir_x(23,_dir),_pl.y-20+lengthdir_y(23,_dir),"Instances",ObjectLightningball);
    shot.owner=_pl;shot.direction=_dir;shot.image_angle=_dir;shot.damage=_damage;shot.spell_id=0;
    shot.projectile_kind=_ranger ? "bolt" : "wand";shot.projectile_speed=(_ranger ? 16 : 10);shot.lifetime=ceil(_pl.weapon.range*(variable_instance_exists(_pl,"weapon_range_mult") ? _pl.weapon_range_mult : 1)/shot.projectile_speed);shot.damage_radius=_ranger ? 5 : 10;
    rx_hit_stamp(shot); // the shot knows its auto hit when it lands (reactions: only finishers set states off)
    shot.class_weapon_v2=true;shot.shot_vel=heavy_ramp_el(weapon_element());shot.class_tier=weapon_visual_tier();return shot; // shot_vel: its band is steel or the element of the hit (K52)
}
function class_weapon_auto_step() {
    if(global.game_paused || hp<=0)return;
    if(class_pending>0) {
        class_release--;
        if(class_release<=0) {class_move_release(id,class_pending-100);class_pending=0;}
        return;
    }
    if(weapon_cooldown>0)return;
    var target=combat_nearest(id,weapon.range*(variable_instance_exists(id,"weapon_range_mult") ? weapon_range_mult : 1));if(!instance_exists(target))return;
    class_target=target;class_target_x=target.x;class_target_y=target.y-10;
    attack_direction=point_direction(x,y-10,class_target_x,class_target_y);
    var tl,pending;
    // auto-hit sequence (large talent nodes; talents.gml weapon_seq_advance)
    var k=weapon_seq_advance(id);
    tl=class_move_timeline(k);pending=100+k;class_combo_index=k;
    var wind=tl.events[0];
    attack_stage=wind.stage;attack_duration=wind.dur;attack_hit=class_combo_index;attack_release=atl_time(tl,"release");
    attack_timer=attack_duration;class_pending=pending;class_release=atl_time(tl,"release");
    weapon_cooldown=max(12,ceil(weapon.cooldown/(1+weapon_haste)));
}
/// The six auto hits of every class (order 29.11.2026, second version): name and a short text for the talent card.
/// Hit 1 is free, 2-3 come from the first large node, 4-6 from the second. All multipliers below are new, untested values.
function weapon_moves(_class) {
    static moves={
        Sword:[{name:"Hieb",text:"Ein schneller Schwerthieb."},{name:"Rueckhieb",text:"Die Klinge kommt zurueck."},{name:"Schwerer Hieb",text:"Ein breiter, schwerer Hieb beendet die Folge."},
               {name:"Rundumhieb",text:"360 Grad um dich herum."},{name:"Wellenhieb",text:"Der Hieb loest eine Druckwelle aus."},{name:"Sturmfinale",text:"Grosser Rundumhieb mit weiter Druckwelle."},
               {name:"Doppelwelle",text:"Ein breiter Hieb mit Welle."},{name:"Kreuzhieb",text:"Zwei schwere Hiebe als X."},{name:"Himmelsspalter",text:"Ein Schlag reisst den Boden weit auf."}],
        Mage:[{name:"Sternenbolzen",text:"Ein Geschoss auf das naechste Ziel."},{name:"Sternensichel",text:"Eine Sichel schneidet durch alle Gegner vor dir."},{name:"Glyphenkreis",text:"Ein Kreis entlaedt sich unter dem Ziel."},
              {name:"Sternenorb",text:"Ein Stern stuerzt auf das Ziel."},{name:"Sternenfaecher",text:"Drei Bolzen im Faecher."},{name:"Supernova",text:"Der Stern zieht Gegner an und explodiert zweimal."},
              {name:"Sternenlanze",text:"Eine Lichtsichel schneidet weit nach vorn."},{name:"Doppelnova",text:"Zwei Novae nacheinander."},{name:"Kometenfall",text:"Ein grosser Stern stuerzt auf das Ziel."}],
        Samurai:[{name:"Schnitt",text:"Ein langer Schnitt mit dem Nodachi."},{name:"Stich",text:"Ein gerader, weiter Stich nach vorn."},{name:"Faecher",text:"Ein breiter Faecher aus Schnitten."},
                 {name:"Wirbel",text:"Ein schneller Schnitt rundum."},{name:"Gegenwirbel",text:"Der Schnitt kommt rundum zurueck."},{name:"Sturmwirbel",text:"Der dritte Schnitt rundum beendet Combo 2."},
                 {name:"Blitzhieb",text:"Ein schneller Hieb nach vorn."},{name:"Kreuzhieb",text:"Zwei schnelle Schnitte als X."},{name:"Mondkreis",text:"Aufladen, ein Schnitt rundum, dann drei Schwertkreise."}],
        Ranger:[{name:"Pfeil",text:"Ein schneller Pfeil."},{name:"Dreierschuss",text:"Drei Pfeile im engen Faecher."},{name:"Fuenferfaecher",text:"Fuenf Pfeile im Faecher."},
                {name:"Pfeilhagel",text:"Pfeile regnen auf das Ziel."},{name:"Siebenerfaecher",text:"Sieben Pfeile im weiten Faecher."},{name:"Sturmhagel",text:"Ein grosser Hagel mit mehr Wellen."},
                {name:"Durchschuss",text:"Drei schwere Pfeile eng beieinander."},{name:"Neunerfaecher",text:"Neun Pfeile im Halbkreis."},{name:"Sternenpfeil",text:"Ein Pfeil zerbirst oben, Splitter regnen."}]
    };
    return variable_struct_exists(moves,_class) ? moves[$ _class] : moves.Sword;
}
/// Numbers of the six auto hits of the ranged classes: damage factor (per projectile or wave), projectiles, radius,
/// waves. class_move_release fires with them and the talent window shows them (talent_hit_detail).
function weapon_move_numbers(_class) {
    static t={
        Mage:[{mult:1,count:1,radius:0,waves:0},{mult:1.4,count:1,radius:155,waves:0},{mult:1.8,count:1,radius:130,waves:0},
              {mult:3.5,count:1,radius:170,waves:0},{mult:.9,count:3,radius:0,waves:0},{mult:3.5,count:1,radius:190,waves:0},
              {mult:2.2,count:1,radius:210,waves:0},{mult:2.5,count:1,radius:160,waves:0},{mult:5,count:1,radius:230,waves:0}],
        Ranger:[{mult:1,count:1,radius:0,waves:0},{mult:.75,count:3,radius:0,waves:0},{mult:.65,count:5,radius:0,waves:0},
                {mult:1,count:1,radius:125,waves:5},{mult:.65,count:7,radius:0,waves:0},{mult:1,count:1,radius:150,waves:7},
                {mult:1.8,count:3,radius:0,waves:0},{mult:.6,count:9,radius:0,waves:0},{mult:1.3,count:1,radius:190,waves:9}]};
    return _class=="Mage" ? t.Mage : t.Ranger;
}
/// Attack timeline of auto hit _k (attack_timeline.gml).
function class_move_timeline(_k) {
    if(global.selected_character=="Mage")return atl_get(_k==5 ? "mage_1" : ((_k==6 || _k>=8) ? "mage_4" : (_k==7 ? "mage_2" : "mage_"+string(_k))));
    return atl_get(_k==1 ? "ranger_light" : ((_k==4 || _k==6 || _k==9) ? "ranger_finisher" : "ranger_heavy"));
}
/// Release of auto hit _k (1-6) of the Arkanistin and the Waldlaeufer.
function class_move_release(_pl,_k) {
    var mage=global.selected_character=="Mage",amount=round(_pl.weapon.damage+_pl.player_power*_pl.weapon.power_scale),tier=sword_visual_tier(global.current_level);
    amount=round(amount*(variable_instance_exists(_pl,"weapon_damage_mult") ? _pl.weapon_damage_mult : 1)*(mage ? 1+talent_stat("mage_dmg_pct") : 1+talent_stat("ranger_dmg_pct")));
    var nm=weapon_move_numbers(mage ? "Mage" : "Ranger")[clamp(_k,1,9)-1],t2=noone;
    if(mage) {
        switch(_k) {
            case 1:class_weapon_projectile(_pl,_pl.attack_direction,amount,false);fg_sfx("mage_bolt");break;
            case 2:class_fx_add("mage_arc",_pl.x,_pl.y-10,amount*nm.mult,nm.radius*_pl.spell_area,.42,0,0,_pl.attack_direction);fg_sfx("mage_arc");break;
            case 3:class_fx_add("mage_circle",_pl.class_target_x,_pl.class_target_y,amount*nm.mult,nm.radius*_pl.spell_area,.65);fg_sfx("mage_circle");break;
            case 4:class_fx_add("mage_star",_pl.class_target_x,_pl.class_target_y,amount*nm.mult,nm.radius*_pl.spell_area,1.25,_pl.x,_pl.y-28);fg_sfx("mage_star");break;
            case 5:for(var i=-1;i<=1;i++)class_weapon_projectile(_pl,_pl.attack_direction+i*14,round(amount*nm.mult),false);fg_sfx("mage_bolt");break;
            case 6:class_fx_add("mage_star_nova",_pl.class_target_x,_pl.class_target_y,amount*nm.mult,nm.radius*_pl.spell_area,1.55,_pl.x,_pl.y-28);fg_sfx("mage_star");break;
            // hits 7-9 (02.12.2026): lance, double nova, comet
            case 7:class_fx_add("mage_arc",_pl.x,_pl.y-10,amount*nm.mult,nm.radius*_pl.spell_area,.42,0,0,_pl.attack_direction);fg_sfx("mage_arc");break;
            case 8:{class_fx_add("mage_star_nova",_pl.class_target_x,_pl.class_target_y,amount*nm.mult,nm.radius*_pl.spell_area,1.3,_pl.x,_pl.y-28);t2=spell_second_target(_pl.class_target,nm.radius,420);if(instance_exists(t2))class_fx_add("mage_star_nova",t2.x,t2.y-10,amount*nm.mult,nm.radius*_pl.spell_area,1.55,_pl.x,_pl.y-28);fg_sfx("mage_star");break;}
            case 9:class_fx_add("mage_star",_pl.class_target_x,_pl.class_target_y,amount*nm.mult,nm.radius*_pl.spell_area,1.25,_pl.x,_pl.y-60);fg_sfx("mage_star");break;
        }

    } else {
        if(_k==4 || _k==6 || _k==9) {
            class_fx_add("ranger_rain",_pl.class_target_x,_pl.class_target_y,amount*nm.mult,nm.radius*_pl.spell_area,_k>=6 ? 1.57 : 1.25);
            var rain=array_length(global.class_effects)>0 ? global.class_effects[array_length(global.class_effects)-1] : undefined;
            if(is_struct(rain) && rain.kind=="ranger_rain" && rain.age==0)rain.waves=nm.waves;
            fg_sfx("ranger_rain");
        } else {
            var count=nm.count,part=nm.mult,spread=_k==5 ? 9 : (_k==8 ? 20 : (_k==7 ? 3 : 8));
            for(var i=0;i<count;i++)class_weapon_projectile(_pl,_pl.attack_direction+(i-(count-1)*.5)*spread,round(amount*part),true);
            fg_sfx(count>1 ? "ranger_volley" : "ranger_arrow");
        }
    }
    // The picture of the hit is its bands (K52, user 10.12.2026; scripts/hit_bands): arcs, rings, falls and the trails of
    // the shots, steel or the ramp of the element of the hit's node. The class effects above only deal the damage; their
    // lights take the same colour (el).
    var wel=weapon_element(),vel=heavy_ramp_el(wel);
    if(variable_global_exists("class_effects"))for(var i=0;i<array_length(global.class_effects);i++){var ce=global.class_effects[i];if(ce.age==0 && !variable_struct_exists(ce,"el"))ce.el=wel;}
    hb_class_hit(mage,_k,_pl.x,_pl.y,_pl.attack_direction,_pl.class_target_x,_pl.class_target_y+10,nm.radius*_pl.spell_area,nm.waves,vel,undefined,instance_exists(t2) ? t2.x : undefined,instance_exists(t2) ? t2.y : undefined);
    light_own(_pl.x,_pl.y-25,100+tier*20,weapon_fx_color(wel,1),.5,.12);
}
function class_effects_step(_dt) {
    if(global.game_paused || !instance_exists(ObjectPlayer) || !variable_global_exists("class_effects"))return;
    for(var i=array_length(global.class_effects)-1;i>=0;i--) {
        var f=global.class_effects[i];f.age+=_dt;
        global.rx_hit=f; // hits dealt now belong to the auto hit that made this area (rx_hit_info)
        if(f.kind=="mage_arc" && f.age>=.09 && f.ticks==0) {
            var zone=telegraph_make("sector",f.x,f.y,f.radius,1,f.angle,120),targets=spell_targets(f.x,f.y,f.radius);
            for(var j=0;j<array_length(targets);j++)if(telegraph_contains(zone,targets[j].x,targets[j].y-10))apply_attack_damage(targets[j],f.damage,ObjectPlayer,0);
            f.ticks++;
        }
        if(f.kind=="mage_circle" && f.age>=.3 && f.ticks==0) {
            class_weapon_area(f.x,f.y,f.radius,f.damage);f.ticks++;class_fx_burst(f);
        }
        if(f.kind=="sword_wave" && f.age>=.06 && f.ticks==0) {class_weapon_area(f.x,f.y,f.radius,f.damage+0);f.ticks++;light_own(f.x,f.y,f.radius*.8,weapon_fx_color(variable_struct_exists(f,"el") ? f.el : -1,1),.35,.25);}
        if(f.kind=="mage_star_nova") {
            if(f.age>=1 && f.ticks==0){class_weapon_area(f.x,f.y,f.radius,f.damage+0);f.ticks++;class_fx_burst(f);fg_sfx("mage_implosion");}
            if(f.ticks==1 && f.age<1.32){var pulled=spell_targets(f.x,f.y,f.radius*1.4);for(var j=0;j<array_length(pulled);j++){var e=pulled[j];if(boss_is_actor(e))continue;var ox=e.x,oy=e.y,a=point_direction(e.x,e.y-10,f.x,f.y),pull=min(240*_dt,point_distance(e.x,e.y-10,f.x,f.y));e.x+=lengthdir_x(pull,a);e.y+=lengthdir_y(pull,a);scenery_resolve(e,ox,oy);}}
            if(f.age>=1.32 && f.ticks==1){class_weapon_area(f.x,f.y,f.radius*.85,f.damage*.5);f.ticks++;class_fx_burst(f);fg_sfx("mage_implosion");}
        }
        if(f.kind=="mage_star" && f.age>=1 && f.ticks==0) {class_weapon_area(f.x,f.y,f.radius,f.damage);f.ticks++;class_fx_burst(f);fg_sfx("mage_implosion");}
        if(f.kind=="ranger_rain" && f.age>=.4+f.ticks*.16 && f.ticks<(variable_struct_exists(f,"waves") ? f.waves : 5)) {class_weapon_area(f.x,f.y,f.radius,f.damage*.55);f.ticks++;class_fx_burst(f);}
        if(f.age>=f.duration)array_delete(global.class_effects,i,1);
    }
    global.rx_hit=undefined;
}
/// Light of an impact of a class effect _f (its picture is a ring of scripts/hit_bands): small and soft, in steel or the
/// colour of its element (03.12.2026: stacked big lights formed a bright disc with a hard edge).
function class_fx_burst(_f) {light_own(_f.x,_f.y,min(140,_f.radius),weapon_fx_color(variable_struct_exists(_f,"el") ? _f.el : -1,1),.3,.3);}
/// Shots of the class weapons: row 0 the bolt of the Arkanistin, the Flug of the technique book (Stufe 1, own side, in
/// its drawn size; 06.12.2026, it was an orb drawn by code); row 4 the arrow of the Waldlaeufer, drawn by code until
/// the arrow of Codex arrives (_radius sets its length). Both pull a band of _trail px (K52, scripts/hit_bands); _vel
/// colours band and bolt: steel (0, since 10.12.2026; the bolt was arcane) or the element of the hit.
function class_shot_draw(_row,_x,_y,_radius,_angle=0,_alpha=1,_vel=0,_trail=0) {
    if(_trail>0)hb_trail_draw(_x,_y,_angle,_trail,_row==0 ? HB_W_BOLT : HB_W_ARROW,_vel,_alpha);
    if(_row==0)tech_flug_draw(_x,_y,_vel,0,_angle,-1,_alpha,0);else vfx_arrow_shot(_x,_y,_radius,_angle,_alpha);
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Waldlaeufer arrow in flight (Phase 2B): a plain physical arrow - slim wooden shaft, small steel head, natural
/// fletching. No element colour on the arrow itself: its band (class_shot_draw) carries the element of the hit.
function vfx_arrow_shot(_x,_y,_r,_dir,_alpha) {
    var len=clamp(_r*.75,12,17),tx=_x-lengthdir_x(len,_dir),ty=_y-lengthdir_y(len,_dir),wood=make_color_rgb(150,112,70),light=make_color_rgb(204,170,118);
    vfx_pixel_line(tx,ty,_x,_y,1,wood,_alpha);
    vfx_pixel_line(tx+lengthdir_x(2,_dir),ty+lengthdir_y(2,_dir),_x-lengthdir_x(2,_dir),_y-lengthdir_y(2,_dir),1,light,.55*_alpha);
    // steel head: 3 px point with a bright tip pixel
    vfx_pixel_line(_x,_y,_x+lengthdir_x(3,_dir),_y+lengthdir_y(3,_dir),2,make_color_rgb(150,158,166),_alpha);
    vfx_px(_x+lengthdir_x(3,_dir),_y+lengthdir_y(3,_dir),1,make_color_rgb(232,236,238),_alpha);
    // fletching: two short off-white/brown vanes
    for(var s=-1;s<=1;s+=2)vfx_pixel_line(tx+lengthdir_x(3,_dir),ty+lengthdir_y(3,_dir),tx+lengthdir_x(2*s,_dir+90),ty+lengthdir_y(2*s,_dir+90),1,s<0 ? make_color_rgb(222,214,196) : make_color_rgb(176,148,112),_alpha);
}
/// The flying star of hits 4, 6, 8 and 9 of the Arkanistin (K52): the Flug of the technique book in steel or the element
/// of the hit with its band behind it, on its arc from the staff to the target (the other class effects have no picture
/// of their own, their bands come from scripts/hit_bands). In the 3D level it stands upright where its arc is drawn.
function class_effects_draw() {
    if(!variable_global_exists("class_effects"))return;
    for(var i=0;i<array_length(global.class_effects);i++) {
        var f=global.class_effects[i];if((f.kind!="mage_star" && f.kind!="mage_star_nova") || f.age>=.85)continue;
        var q=f.age/.85,xx=lerp(f.sx,f.x,q),yy=lerp(f.sy,f.y,q)-sin(pi*q)*180,dir=point_direction(0,0,f.x-f.sx,(f.y-f.sy)-180*pi*cos(pi*q));
        var on=w3_fx_up(xx,yy);class_shot_draw(0,xx,yy,20,dir,clamp(q*8,0,1),heavy_ramp_el(variable_struct_exists(f,"el") ? f.el : -1),min(HB_TRAIL_BOLT,f.age*240));w3_fx_end(on);
    }
}
// ---------------- Weapon look tier ----------------
/// Visual tier 1-3 of the class weapon (slash and projectile looks). The five weapon levels and their cards were
/// removed on 28.11.2026 (user order: baseline for now, weapon progress gets a new design later); the tier stays as
/// the one hook that design can use again.
function weapon_visual_tier() {return 1;}
