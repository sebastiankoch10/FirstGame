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
    shot.owner=_pl;shot.direction=_dir;shot.image_angle=_dir;shot.damage=_damage+_pl.split_bonus;shot.spell_id=0;
    shot.projectile_kind=_ranger ? "bolt" : "wand";shot.projectile_speed=(_ranger ? 16 : 10)*_pl.projectile_factor;shot.lifetime=ceil(_pl.weapon.range*(variable_instance_exists(_pl,"weapon_range_mult") ? _pl.weapon_range_mult : 1)/shot.projectile_speed);shot.damage_radius=_ranger ? 5 : 10;
    rx_hit_stamp(shot); // the shot knows its auto hit when it lands (reactions: only finishers set states off)
    shot.class_weapon_v2=true;shot.class_tier=weapon_visual_tier();return shot;
}
function class_weapon_auto_step() {
    if(global.game_paused || hp<=0)return;
    if(class_pending>0) {
        class_release--;
        if(class_release<=0) {if(class_pending>100)class_move_release(id,class_pending-100);else class_weapon_release(id,class_pending);class_pending=0;}
        return;
    }
    if(weapon_cooldown>0)return;
    var target=combat_nearest(id,weapon.range*(variable_instance_exists(id,"weapon_range_mult") ? weapon_range_mult : 1));if(!instance_exists(target))return;
    class_target=target;class_target_x=target.x;class_target_y=target.y-10;
    attack_direction=point_direction(x,y-10,class_target_x,class_target_y);
    var tl,pending;
    if(spell_legacy()) {
        // legacy mode of the old suites: the fixed sequences of four (Mage) and twelve (Ranger) steps
        class_combo_index=(class_combo_index mod (global.selected_character=="Mage" ? 4 : 12))+1;
        tl=class_weapon_timeline(class_combo_index);pending=class_combo_index;
    } else {
        // auto-hit sequence 1-6 (large talent nodes; talents.gml weapon_seq_advance)
        var k=weapon_seq_advance(id);
        tl=class_move_timeline(k);pending=100+k;class_combo_index=k;
    }
    var wind=tl.events[0];
    attack_stage=wind.stage;attack_duration=wind.dur;attack_hit=spell_legacy() ? 0 : class_combo_index;attack_release=atl_time(tl,"release");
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
                 {name:"Doppelschnitt",text:"Ein weiter, schwerer Schnitt."},{name:"Durchstoss",text:"Ein sehr langer Stich durch die Reihe."},{name:"Faechersturm",text:"Fast rundum, mit Druckwelle."},
                 {name:"Iai",text:"Ein Schnitt aus der Scheide bis weit nach vorn."},{name:"Kreuzschnitt",text:"Zwei Schnitte als X."},{name:"Mondsichel",text:"Eine Halbmondwelle rollt vorwaerts."}],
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
    var nm=weapon_move_numbers(mage ? "Mage" : "Ranger")[clamp(_k,1,9)-1];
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
            case 8:{class_fx_add("mage_star_nova",_pl.class_target_x,_pl.class_target_y,amount*nm.mult,nm.radius*_pl.spell_area,1.3,_pl.x,_pl.y-28);var t2=spell_second_target(_pl.class_target,nm.radius,420);if(instance_exists(t2))class_fx_add("mage_star_nova",t2.x,t2.y-10,amount*nm.mult,nm.radius*_pl.spell_area,1.55,_pl.x,_pl.y-28);fg_sfx("mage_star");break;}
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
    // Old effects go where a new one shows the same attack (user 03.12.2026: "entferne generell alte Effekte, wenn sie mit
    // neuen ueberlappen"): a hit with a board of Codex keeps its damage and its flying shot, but its drawn arc, circle,
    // arrow rain, impact disc, pixel rings, particles and distortion are not drawn (class_fx_board)
    var bd=!spell_legacy() && attack_fx_has(mage ? "Mage" : "Ranger",_k);
    if(variable_global_exists("class_effects"))for(var i=0;i<array_length(global.class_effects);i++){var ce=global.class_effects[i];if(ce.age==0 && (string_pos("mage_",ce.kind)==1 || string_pos("ranger_",ce.kind)==1) && !variable_struct_exists(ce,"board"))ce.board=bd;}
    light_own(_pl.x,_pl.y-25,100+tier*20,mage ? make_color_rgb(155,115,255) : make_color_rgb(145,240,112),.5,.12);
    auto_hit_flourish(_pl,_k,_pl.attack_direction,60,30); // own look of every auto hit (01.12.2026)
}
/// Attack timeline of a combo step (attack_timeline.gml): Mage 1-4; Ranger 12 = finisher, 3 and 9 = heavy, else light.
function class_weapon_timeline(_step) {
    if(global.selected_character=="Mage")return atl_get("mage_"+string(_step));
    return atl_get(_step==12 ? "ranger_finisher" : (_step==3 || _step==9 ? "ranger_heavy" : "ranger_light"));
}
function class_weapon_release(_pl,_step) {
    var mage=global.selected_character=="Mage",amount=round(_pl.weapon.damage+_pl.player_power*_pl.weapon.power_scale),tier=sword_visual_tier(global.current_level),radius;
    // Equipment weapon damage and class talents (neutral without gear / at rank 0).
    amount=round(amount*(variable_instance_exists(_pl,"weapon_damage_mult") ? _pl.weapon_damage_mult : 1)*(mage ? 1+talent_stat("mage_dmg_pct") : 1+talent_stat("ranger_dmg_pct")));
    if(mage) {
        switch(_step) {
            case 1:class_weapon_projectile(_pl,_pl.attack_direction,amount,false);fg_sfx("mage_bolt");break;
            case 2:
                radius=155*_pl.spell_area;
                class_fx_add("mage_arc",_pl.x,_pl.y-10,amount*1.4,radius,.42,0,0,_pl.attack_direction);fg_sfx("mage_arc");break;
            case 3:
                class_fx_add("mage_circle",_pl.class_target_x,_pl.class_target_y,amount*1.8,130*_pl.spell_area,.65);fg_sfx("mage_circle");break;
            case 4:
                class_fx_add("mage_star",_pl.class_target_x,_pl.class_target_y,amount*3.5,170*_pl.spell_area,1.25,_pl.x,_pl.y-28);fg_sfx("mage_star");break;
        }
    } else {
        if(_step==12) {
            class_fx_add("ranger_rain",_pl.class_target_x,_pl.class_target_y,amount,125*_pl.spell_area,1.25);fg_sfx("ranger_rain");
        }
        else {
            var count=_step==3 ? 3 : (_step==9 ? 5 : 1);
            // The authored 3/5 shot steps stay exact; Split Runes adds damage here, never changes the cycle.
            for(var i=0;i<count;i++)class_weapon_projectile(_pl,_pl.attack_direction+(i-(count-1)*.5)*8,amount,true);
            fg_sfx(count>1 ? "ranger_volley" : "ranger_arrow");
        }
    }
    light_own(_pl.x,_pl.y-25,100+tier*20,mage ? make_color_rgb(155,115,255) : make_color_rgb(145,240,112),.5,.12);
}
function class_effects_step(_dt) {
    if(global.game_paused || !instance_exists(ObjectPlayer) || !variable_global_exists("class_effects"))return;
    for(var i=array_length(global.class_effects)-1;i>=0;i--) {
        var f=global.class_effects[i];f.age+=_dt;
        global.rx_hit=f; // hits dealt now belong to the auto hit that made this area (rx_hit_info)
        fx_class_effect_particles(f,_dt); // graphics overhaul (visual only)
        if(f.kind=="mage_arc" && f.age>=.09 && f.ticks==0) {
            var zone=telegraph_make("sector",f.x,f.y,f.radius,1,f.angle,120),targets=spell_targets(f.x,f.y,f.radius);
            for(var j=0;j<array_length(targets);j++)if(telegraph_contains(zone,targets[j].x,targets[j].y-10))apply_attack_damage(targets[j],f.damage,ObjectPlayer,0);
            f.ticks++;
        }
        if(f.kind=="mage_circle" && f.age>=.3 && f.ticks==0) {
            class_weapon_area(f.x,f.y,f.radius,f.damage);f.ticks++;class_fx_burst(f.x,f.y,f.radius,2,class_fx_board(f));
        }
        if(f.kind=="sword_wave" && f.age>=.06 && f.ticks==0) {class_weapon_area(f.x,f.y,f.radius,f.damage+0);f.ticks++;var fb=class_fx_board(f);light_own(f.x,f.y,f.radius*(fb ? .8 : 2),weapon_fx_color(variable_struct_exists(f,"el") ? f.el : -1,1),fb ? .35 : .7,.25);}
        if(f.kind=="mage_star_nova") {
            if(f.age>=1 && f.ticks==0){class_weapon_area(f.x,f.y,f.radius,f.damage+0);f.ticks++;class_fx_burst(f.x,f.y,f.radius,3,class_fx_board(f));fg_sfx("mage_implosion");}
            if(f.ticks==1 && f.age<1.32){var pulled=spell_targets(f.x,f.y,f.radius*1.4);for(var j=0;j<array_length(pulled);j++){var e=pulled[j];if(boss_is_actor(e))continue;var ox=e.x,oy=e.y,a=point_direction(e.x,e.y-10,f.x,f.y),pull=min(240*_dt,point_distance(e.x,e.y-10,f.x,f.y));e.x+=lengthdir_x(pull,a);e.y+=lengthdir_y(pull,a);scenery_resolve(e,ox,oy);}}
            if(f.age>=1.32 && f.ticks==1){class_weapon_area(f.x,f.y,f.radius*.85,f.damage*.5);f.ticks++;class_fx_burst(f.x,f.y,f.radius*.85,3,class_fx_board(f));fg_sfx("mage_implosion");}
        }
        if(f.kind=="mage_star" && f.age>=1 && f.ticks==0) {class_weapon_area(f.x,f.y,f.radius,f.damage);f.ticks++;class_fx_burst(f.x,f.y,f.radius,3,class_fx_board(f));fg_sfx("mage_implosion");}
        if(f.kind=="ranger_rain" && f.age>=.4+f.ticks*.16 && f.ticks<(variable_struct_exists(f,"waves") ? f.waves : 5)) {class_weapon_area(f.x,f.y,f.radius,f.damage*.55);f.ticks++;class_fx_burst(f.x,f.y,f.radius*.45,5,class_fx_board(f));}
        if(f.age>=f.duration)array_delete(global.class_effects,i,1);
    }
    global.rx_hit=undefined;
}
// light .55 instead of 1: with the overbright world light (graphics overhaul) the full pulse washed the fight out (visual-qa 27.11.)
/// Impact burst: pixel rings and a glow disc (vfx_class_burst) and a light up to twice the radius. _quiet (a hit with a
/// board of Codex, 03.12.2026): only a small soft light; stacked big lights formed a bright disc with a hard edge.
function class_fx_burst(_x,_y,_radius,_row,_quiet=false) {
    var col=_row<4 ? make_color_rgb(166,116,255) : make_color_rgb(166,235,119);
    if(_quiet){light_own(_x,_y,min(140,_radius),col,.3,.3);return;}
    class_fx_add("burst"+string(_row),_x,_y,0,_radius,.4);light_own(_x,_y,min(360,_radius*2),col,.55,.3);
}
function class_fx_board(_f) {return variable_struct_exists(_f,"board") && _f.board;}
/// Class effect sheet rows as pixel composites (render_pipeline): 0 arcane bolt, 4 arrow, 7 dust; others keep the
/// old sprite (no class uses them any more).
function class_fx_sprite(_row,_progress,_x,_y,_radius,_angle=0,_alpha=1) {
    switch(_row) {
        case 0:vfx_arcane_bolt(_x,_y,_radius,_angle,_alpha);break;
        case 4:vfx_arrow_shot(_x,_y,_radius,_angle,_alpha);break;
        case 7:vfx_dust_puff(_x,_y,_radius,_progress,_alpha);break;
        default:var spr=asset_get_index("spr_class_fx_"+string(_row));if(sprite_exists(spr))draw_sprite_ext(spr,min(7,floor(clamp(_progress,0,.999)*8)),_x,_y,_radius*2/256,_radius*2/256,_angle,c_white,_alpha);
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Arkanistin bolt: violet pixel orb with a light core and a short tapering trail.
function vfx_arcane_bolt(_x,_y,_r,_dir,_alpha) {
    var pal=vfx_palette(4),x0=round(_x),y0=round(_y),r=max(3,round(_r*.3));
    if(vfx_quality()>0)vfx_glow_disc(x0,y0,r*2,pal[1],.22*_alpha);
    for(var g=1;g<=4;g++)vfx_px(x0-lengthdir_x(r+g*4,_dir)-1,y0-lengthdir_y(r+g*4,_dir)-1,g<3 ? 3 : 2,g<3 ? pal[1] : pal[0],_alpha*(1-g*.18));
    draw_set_alpha(_alpha);draw_set_color(pal[0]);draw_circle(x0,y0,r,false);draw_set_color(pal[1]);draw_circle(x0,y0,max(1,r-1),false);
    draw_set_color(pal[2]);draw_circle(x0-1,y0-1,max(1,r*.45),false);
}
/// Waldlaeufer arrow in flight: shaft, steel head, green fletching, a faint streak.
/// Baseline arrow (Phase 2B): a plain physical arrow - slim wooden shaft, small steel head, natural fletching, only a
/// faint motion streak. No element colour: poison, fire or lightning looks come only from real element mechanics.
function vfx_arrow_shot(_x,_y,_r,_dir,_alpha) {
    var len=clamp(_r*.75,12,17),tx=_x-lengthdir_x(len,_dir),ty=_y-lengthdir_y(len,_dir),wood=make_color_rgb(150,112,70),light=make_color_rgb(204,170,118);
    if(vfx_quality()>0)vfx_pixel_line(tx-lengthdir_x(10,_dir),ty-lengthdir_y(10,_dir),tx,ty,1,make_color_rgb(214,214,206),.16*_alpha); // motion streak
    vfx_pixel_line(tx,ty,_x,_y,1,wood,_alpha);
    vfx_pixel_line(tx+lengthdir_x(2,_dir),ty+lengthdir_y(2,_dir),_x-lengthdir_x(2,_dir),_y-lengthdir_y(2,_dir),1,light,.55*_alpha);
    // steel head: 3 px point with a bright tip pixel
    vfx_pixel_line(_x,_y,_x+lengthdir_x(3,_dir),_y+lengthdir_y(3,_dir),2,make_color_rgb(150,158,166),_alpha);
    vfx_px(_x+lengthdir_x(3,_dir),_y+lengthdir_y(3,_dir),1,make_color_rgb(232,236,238),_alpha);
    // fletching: two short off-white/brown vanes
    for(var s=-1;s<=1;s+=2)vfx_pixel_line(tx+lengthdir_x(3,_dir),ty+lengthdir_y(3,_dir),tx+lengthdir_x(2*s,_dir+90),ty+lengthdir_y(2*s,_dir+90),1,s<0 ? make_color_rgb(222,214,196) : make_color_rgb(176,148,112),_alpha);
}
/// Dust puff (slam, stomp): three grey-brown pixel clouds that swell and fade.
function vfx_dust_puff(_x,_y,_r,_p,_alpha) {
    var k=(1-_p)*_alpha;
    for(var i=0;i<3;i++){var a=i*120+30,d=_r*.35*_p;draw_set_alpha(k*.8);draw_set_color(i==1 ? make_color_rgb(150,128,96) : make_color_rgb(112,94,72));draw_circle(round(_x+lengthdir_x(d,a)),round(_y+lengthdir_y(d*.6,a)),max(2,_r*(.25+.35*_p)),false);}
}
function class_effects_draw() {
    if(!variable_global_exists("class_effects"))return;
    var tier=weapon_visual_tier();
    for(var i=0;i<array_length(global.class_effects);i++) {
        var f=global.class_effects[i],p=f.age/f.duration;
        if(string_pos("burst",f.kind)==1){vfx_class_burst(f.x,f.y,f.radius,p,real(string_delete(f.kind,1,5)),tier);continue;}
        if(f.kind=="hit_codex"){attack_fx_draw(f,p);continue;} // board of Codex (scripts/attack_fx)
        if(string_pos("hit_",f.kind)==1){vfx_auto_hit_draw(f,p);continue;} // own look of every auto hit (master_combat)
        if(class_fx_board(f) && f.kind!="mage_star" && f.kind!="mage_star_nova")continue; // the board of Codex is the look (03.12.2026)
        if(f.kind=="mage_arc") {
            vfx_arc_sweep(f.x,f.y,f.angle,60,f.radius,p,4,tier);
        }
        if(f.kind=="mage_circle") {
            vfx_magic_circle(f.x,f.y,f.radius,p,f.age,tier);
        }
        if(f.kind=="sword_wave") {
            var p2=clamp(f.age/f.duration,0,1),wcol=weapon_fx_color(variable_struct_exists(f,"el") ? f.el : -1,1);gpu_set_blendmode(bm_add); // steel or the hit's element (03.12.2026)
            // loose strokes of the pressure wave instead of closed rings (29.11.2026: no shape that reads like a marker)
            var wr_=f.radius*(.25+.75*p2);
            for(var ws=0;ws<9;ws++){var wa=ws*40+vfx_hash(ws,round(f.x))*14+p2*30,wl=10+8*(vfx_hash(ws,7)*.5+.5);vfx_pixel_line(f.x+lengthdir_x(wr_,wa),f.y+lengthdir_y(wr_*.8,wa),f.x+lengthdir_x(wr_,wa+wl),f.y+lengthdir_y(wr_*.8,wa+wl),1,wcol,.6*(1-p2));}
            gpu_set_blendmode(bm_normal);draw_set_alpha(1);draw_set_color(c_white);
        }
        if(f.kind=="mage_star" || f.kind=="mage_star_nova") {
            var flight=clamp(f.age/.85,0,1),xx=lerp(f.sx,f.x,flight),ground_y=lerp(f.sy,f.y,flight),height=sin(pi*flight)*180;
            // the orb grows out of the staff instead of covering the figure at launch (visual-qa 27.11.)
            if(f.age<1){var shrink=(f.age>.85 ? 1-(f.age-.85)/.15*.7 : 1)*clamp(flight*6,.3,1);vfx_star_orb(xx,ground_y-height,(20+tier*4)*shrink,f.age);var pal=vfx_palette(4);for(var trail=1;trail<=5;trail++){var prev=max(0,flight-trail*.018),tx=lerp(f.sx,f.x,prev),ty=lerp(f.sy,f.y,prev)-sin(pi*prev)*180;vfx_px(tx-1,ty-1,trail<3 ? 3 : 2,trail<3 ? pal[1] : pal[0],1-trail*.15);}}
        }
        if(f.kind=="ranger_rain") {
            if(f.age>=.25)for(var n=0;n<20+tier*4;n++) {
                var a=n*137.5,r=f.radius*sqrt((n+.5)/(20+tier*4)),xx=f.x+lengthdir_x(r,a),yy=f.y+lengthdir_y(r,a),fall=frac(f.age*3+n*.137);
                if(f.age>.4 && f.age<1.17)vfx_arrow_fall(xx-40*(1-fall),yy-170*(1-fall),285);
                if(fall>.8)vfx_arrow_hit(xx,yy,(fall-.8)/.2,n);
            }
        }
    }
    draw_set_alpha(1);draw_set_color(c_white);
}

// ---------------- Weapon look tier ----------------
/// Visual tier 1-3 of the class weapon (slash and projectile looks). The five weapon levels and their cards were
/// removed on 28.11.2026 (user order: baseline for now, weapon progress gets a new design later); the tier stays as
/// the one hook that design can use again.
function weapon_visual_tier() {return 1;}
// ---------------- Class weapon effects as pixel composites (render_pipeline: everything on the world grid) ----------------
/// Arkanistin sweep: a violet crescent over the hit sector (same crescent as the sword swing, arcane palette).
function vfx_arc_sweep(_x,_y,_dir,_half,_r,_p,_element,_tier) {
    var pal=vfx_palette(_element),head=clamp(_p*1.6,0,1),tail=clamp(_p*1.6-.7,0,1),fade=_p<.6 ? 1 : (_p<.8 ? .7 : .4);
    if(head-tail<.02)return;
    var a0=_dir-_half,a1=_dir+_half,cy=_y-6,ro=_r*.55,band=ro*(.26+.03*_tier),n=max(10,ceil(_half*2*(head-tail)*ro/120)),k=.7+.1*_tier;
    if(vfx_quality()>0){gpu_set_blendmode(bm_add);vfx_crescent(_x,cy,a0,a1,tail,head,ro,band,n,3,pal[1],.25*k*fade);gpu_set_blendmode(bm_normal);}
    vfx_crescent(_x,cy,a0,a1,tail,head,ro,band,n,0,pal[0],.9*fade);
    vfx_crescent(_x,cy,a0,a1,tail,head,ro,band,n,1,pal[1],.8*fade);
    vfx_crescent(_x,cy,a0,a1,tail,head,ro,band,n,2,pal[2],fade);
    var tick=floor(_p*30),sp=4+_tier*2;
    for(var s=0;s<sp;s++){var q=lerp(tail,head,(s+.5)/sp),a=lerp(a0,a1,q),rr=ro+3+5*abs(vfx_hash(s,tick));vfx_px(_x+lengthdir_x(rr,a),cy+lengthdir_y(rr,a),s mod 2 ? 1 : 2,pal[2],fade);}
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Arkanistin circle: two pixel rings turning in opposite directions, runes (pixel diamonds) on the outer ring,
/// a soft fill; it charges up and flashes at the end of its life.
function vfx_magic_circle(_x,_y,_r,_p,_age,_tier) {
    var pal=vfx_palette(4),k=_p<.85 ? 1 : 1-(_p-.85)/.15,grow=min(1,_p*4);
    if(vfx_quality()>0)vfx_glow_disc(_x,_y,_r*grow,pal[1],.10*k);
    vfx_pixel_ring(_x,_y,_r*grow,pal[1],.9*k,_age*40,0,2);
    vfx_pixel_ring(_x,_y,_r*grow*.72,pal[0],.8*k,-_age*70,3,1);
    var runes=6+_tier*2;
    for(var i=0;i<runes;i++) {
        var a=i*360/runes+_age*50,rx=round(_x+lengthdir_x(_r*grow*.86,a)),ry=round(_y+lengthdir_y(_r*grow*.86,a));
        vfx_px(rx-1,ry-2,2,pal[2],k);vfx_px(rx-2,ry-1,1,pal[1],k);vfx_px(rx+1,ry-1,1,pal[1],k);vfx_px(rx-1,ry,2,pal[1],k);
    }
    if(_p>.8){var fl=(_p-.8)/.2;vfx_pixel_ring(_x,_y,_r*(.3+.7*fl),pal[2],1-fl,0,0,2);}
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Falling star of the Arkanistin: layered pixel orb with a turning sparkle cross.
function vfx_star_orb(_x,_y,_r,_age) {
    // Graphics overhaul (27.11.): a translucent body with structure instead of a flat opaque disc (it read as a pink
    // blob under the brighter light): dark shell, counter-rotating pixel rims, three spiral arms into a hot core, and a
    // pulsing star glint. Trail and sparks come from fx_class_effect_particles.
    var pal=vfx_palette(4),x0=round(_x),y0=round(_y),r=max(2,round(_r)),t=_age;
    if(vfx_quality()>0)vfx_glow_disc(x0,y0,r*1.7,pal[1],.07);
    draw_set_alpha(.5);draw_set_color(pal[0]);draw_circle(x0,y0,r,false);
    draw_set_alpha(.3);draw_set_color(pal[1]);draw_circle(x0,y0,max(1,round(r*.7)),false);
    vfx_pixel_ring(x0,y0,r,pal[1],.95,t*140,3,1);
    vfx_pixel_ring(x0,y0,max(2,r-3),pal[2],.65,-t*210,5,1);
    for(var arm=0;arm<3;arm++)for(var k=0;k<6;k++){var q=k/6,a=arm*120+t*260+q*150,d=r*(.86-.7*q);vfx_px(x0+lengthdir_x(d,a),y0+lengthdir_y(d,a),k<3 ? 2 : 1,pal[2],1);}
    draw_set_alpha(.85);draw_set_color(pal[1]);draw_circle(x0,y0,max(1,round(r*.22)),false); // core not burnt out: light violet, white only in the centre
    draw_set_color(c_white);draw_rectangle(x0-1,y0-1,x0,y0,false);
    var s=round(r*.8)+round(1.5*sin(t*20)); // glint inside the body (a cross beyond it read like a crosshair)
    vfx_pixel_line(x0-s,y0,x0+s,y0,1,pal[2],.6);vfx_pixel_line(x0,y0-s,x0,y0+s,1,pal[2],.6);
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Class detonation (row 2: circle, row 3: star implosion): rings collapse, then a shock ring and sparks run out.
function vfx_class_burst(_x,_y,_r,_p,_row,_tier) {
    var pal=vfx_palette(4),k=1-_p,tick=floor(_p*30);
    if(_row==3 && _p<.35){var q=_p/.35;vfx_pixel_ring(_x,_y,_r*(1-q),pal[1],1,q*90,0,2);vfx_pixel_ring(_x,_y,_r*(1-q)*.6,pal[2],1,-q*90,2,1);if(vfx_quality()>0)vfx_glow_disc(_x,_y,_r*.4*q,pal[2],.25);return;}
    var q=_row==3 ? (_p-.35)/.65 : _p;
    if(vfx_quality()>0)vfx_glow_disc(_x,_y,_r*(.3+.7*q),pal[1],.2*(1-q));
    vfx_pixel_ring(_x,_y,_r*(.3+.7*q),pal[2],1-q,0,0,2);
    vfx_pixel_ring(_x,_y,_r*(.2+.6*q),pal[1],.8*(1-q),q*40,4,1);
    var sp=8+_tier*3;
    for(var i=0;i<sp;i++){var a=i*360/sp+11*vfx_hash(i,_row),d=_r*(.25+.85*q)*(.8+.2*abs(vfx_hash(i,tick)));vfx_px(_x+lengthdir_x(d,a),_y+lengthdir_y(d,a),i mod 3 ? 1 : 2,i mod 2 ? pal[2] : pal[1],1-q);}
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Waldlaeufer arrow rain: one falling arrow as pixels (shaft, head, fletching) along its flight direction.
function vfx_arrow_fall(_x,_y,_dir) {
    var tx=_x-lengthdir_x(16,_dir),ty=_y-lengthdir_y(16,_dir);
    vfx_pixel_line(tx,ty,_x,_y,1,make_color_rgb(214,178,120),1);
    vfx_px(_x+lengthdir_x(1,_dir)-1,_y+lengthdir_y(1,_dir)-1,2,make_color_rgb(236,240,232),1);
    vfx_px(tx-1,ty-1,2,make_color_rgb(222,214,196),1); // natural fletching, no element colour
    if(vfx_quality()>0)vfx_pixel_line(tx-lengthdir_x(10,_dir),ty-lengthdir_y(10,_dir),tx,ty,1,make_color_rgb(214,214,206),.18);
}
/// Arrow impact: a short cross and dust pixels.
function vfx_arrow_hit(_x,_y,_q,_seed) {
    var pal=vfx_palette(0),k=1-_q,s=2+round(_q*3); // physical: splinters and dust
    vfx_pixel_line(_x-s,_y,_x+s,_y,1,pal[2],k);vfx_pixel_line(_x,_y-s,_x,_y+s,1,pal[1],k);
    for(var i=0;i<3;i++){var a=i*120+40*vfx_hash(_seed,i);vfx_px(_x+lengthdir_x(3+_q*8,a),_y+lengthdir_y(2+_q*5,a),1,make_color_rgb(150,128,96),k);}
}
