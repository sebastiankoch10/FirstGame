/// Combo charges of the auto hits (user order 02.12.2026, docs/Design/Progression & Builds.md "Kombo-Stufen" and
/// docs/Design/Klassen.md "Auto-Hits 1-9 und Entladungen"). Third large node "Ladung": every combo finish gives a charge,
/// three discharge by themselves; a hit only resets the combo, the charges stay. Fourth large node "Kombo 7-9 und
/// Makellos": hits 7-9 (loop 7-8-9); every hit 9 while untouched gives a flawless charge, three discharge big; any hit
/// (also one on a shield) clears them. The element of the node decides the discharge (B: a twist, D: the form). Pictures
/// are first versions of the agent until Codex delivers (FirstGame_ArtPack/vfx/AUFTRAG_CODEX_ATTACKEN_2026-12.md).
global.combo={charge:0,flawless:0,flash:0,lost:0,thunder:0,thunder_t:0};
function combo_reset() {global.combo={charge:0,flawless:0,flash:0,lost:0,thunder:0,thunder_t:0};}
function combo_prefix() {var c=talent_core_id();return c=="" ? "s" : string_copy(c,1,1);}
function combo_has_charge() {return !spell_legacy() && talent_stat("combo_charge")>0;}
function combo_has_nine() {return !spell_legacy() && talent_stat("weapon_nine")>0 && talent_stat("weapon_flow")>0;}
/// Element of the node that owns the discharge (-1 plain): "_form2" the charge, "_form3" the flawless one.
function combo_element(_flawless) {var nid=combo_prefix()+(_flawless ? "_form3" : "_form2");return talent_big_reached(nid) ? talent_big_active(nid) : -1;}
function combo_flawless(_pl) {return global.combo.flawless;}
/// Damage base of a discharge: the weapon hit of the class (power, gear and class talents), x1.5 with the second rank.
function combo_power(_pl,_flawless) {
    var w=round(_pl.weapon.damage+_pl.player_power*_pl.weapon.power_scale)*(variable_instance_exists(_pl,"weapon_damage_mult") ? _pl.weapon_damage_mult : 1);
    var rank=_flawless ? talent_stat("weapon_nine") : talent_stat("combo_charge");
    return max(1,round(w*(rank>=2 ? 1.5 : 1)*.6)); // *.6 since 03.12.2026: strongest single source of damage (K33)
}
function combo_charge_add(_pl,_n) {
    if(!combo_has_charge() || !instance_exists(_pl))return;
    var C=global.combo;C.charge+=_n;C.flash=.35;fg_sfx("spell_upgrade");
    if(C.charge>=3){C.charge=0;combo_discharge(_pl,false);}
}
/// The combo finish (spell_event_combo): a charge; a hit 9 while untouched, a flawless charge.
function combo_on_finish(_pl) {
    if(spell_legacy())return;
    var k=variable_instance_exists(_pl,"weapon_seq") ? _pl.weapon_seq : 0;
    if(combo_has_charge())combo_charge_add(_pl,(spell_var(AB3_DESPAIR,"honor") && ab3_desperate(_pl)) ? 2 : 1);
    if(combo_has_nine() && k>=9) {
        var C=global.combo;C.flawless++;C.flash=.35;fg_sfx("ui_click");
        if(C.flawless>=3){C.flawless=0;combo_discharge(_pl,true);}
    }
}
/// Any hit on the hero (before shields): the flawless charges are gone.
function combo_on_hit(_pl) {
    var C=global.combo;if(C.flawless>0){C.flawless=0;C.lost=.8;fg_sfx("player_hit");}
}
/// Discharge: the class gives the form; for the charge (B) the element adds a twist, for the flawless one (D) the element
/// decides the form.
function combo_discharge(_pl,_flawless,_cls=undefined,_el=undefined) { // class and element can be given (tests)
    var cls=is_undefined(_cls) ? talent_class_key() : _cls,el=is_undefined(_el) ? combo_element(_flawless) : _el,pw=combo_power(_pl,_flawless),x0=_pl.x,y0=_pl.y-10;
    var dir=variable_instance_exists(_pl,"attack_direction") ? _pl.attack_direction : 0,t=combat_nearest(_pl,420);
    if(instance_exists(t))dir=point_direction(_pl.x,_pl.y-10,t.x,t.y-10);
    // a discharge with a board of Codex shows only that board (03.12.2026: old effects go where a new one overlaps): no
    // distortion and no drawn storm, wave or flash line of the plain discharge; the long forms of the flawless one stay
    var bd=!spell_legacy() && attack_fx_has(cls,_flawless ? "flaw" : "dis");
    run_stats_cast(-3);if(!bd)fx_shock(_pl.x,_pl.y,_flawless ? 200 : 120,_flawless ? 3.5 : 2.5);fg_sfx(_flawless ? "explosion" : "spell_select"); // a colourless distortion (its 4th argument was a colour until 03.12.2026: a huge strength drew a black ring)
    feedback_toast_add(combo_discharge_name(cls,el,_flawless),_flawless ? make_color_rgb(255,214,120) : make_color_rgb(170,210,255));
    attack_fx_discharge(_pl,cls,el,_flawless,dir,t); // Codex's board of the discharge on top of its drawn form (scripts/attack_fx)
    if(!_flawless) {
        switch(cls) {
            case "Sword":spell_field_add(-3,"cx_storm",x0,y0,170,round(pw*1.1),1.05,0,{el:el,board:bd});break;
            case "Mage":spell_field_add(-3,"cx_wave",x0,y0,240,round(pw*2.4),.7,4,{el:el,board:bd});break;
            case "Ranger":{var tg=instance_exists(t) ? t : _pl;spell_field_add(-3,"cx_rain",tg.x,tg.y-10,115,round(pw*.9),1.3,0,{el:el,board:bd});break;}
            default:spell_field_add(-3,"cx_iai",x0,y0,22,round(pw*4),.8,0,{el:el,angle:dir,board:bd});break;
        }
        return;
    }
    // flawless: element decides the form
    switch(cls) {
        case "Sword":
            if(el==0)spell_field_add(-3,"cx_meteorball",instance_exists(t) ? t.x : x0,instance_exists(t) ? t.y-10 : y0,170,pw*6,5.8,1,{el:el});
            else if(el==1)spell_field_add(-3,"cx_ally",x0+30,y0,70,round(pw*1.6),10,2,{style:"golem",every:.6,el:el});
            else if(el==2){global.combo.thunder=8;}
            else spell_field_add(-3,"cx_titan",x0,y0,40,round(pw*1.2),8,0,{el:el,ang:0});
            break;
        case "Mage":
            if(el==1){var v=spell_targets(x0,y0,260);for(var i=0;i<array_length(v);i++)if(!boss_is_actor(v[i]))v[i].hit_stun=max(v[i].hit_stun,3);spell_field_add(-3,"cx_shatter",x0,y0,260,pw*4,3.1,2,{el:el});}
            else if(el==2)spell_field_add(-3,"cx_crown",x0,y0,0,round(pw*1.5),8,3,{el:el});
            else spell_field_add(-3,"cx_beam",x0,y0,el==0 ? 22 : 16,round(pw*(el==0 ? .9 : 1.1)),el==0 ? 10 : 6,el==0 ? 1 : 7,{el:el,angle:dir,sweep:el==0});
            break;
        case "Ranger":
            spell_field_add(-3,"cx_ally",x0,y0-30,80,round(pw*(el==0 ? .8 : 1.5)),10,el==0 ? 1 : (el==1 ? 2 : (el==2 ? 3 : 0)),{style:el==0 ? "phoenix" : (el==1 ? "wolf" : (el==2 ? "eagle" : "falcon")),every:el==0 ? .25 : .6,el:el});
            break;
        default:
            if(el==1){var r=combat_view_rect(0),list=[];with(ObjectMonster)if(hp>0 && !boss_is_actor(id) && point_in_rectangle(x,y,r.left,r.top,r.right,r.bottom)){hit_stun=max(hit_stun,2.2);array_push(list,id);}spell_field_add(-3,"cx_stop",x0,y0,0,pw*3,2.3,2,{el:el,list:list});}
            else if(el==2){_pl.guard_time=max(variable_instance_exists(_pl,"guard_time") ? _pl.guard_time : 0,1.2);spell_field_add(-3,"cx_dash",x0,y0,0,pw*3,1,3,{el:el,left:8});}
            else spell_field_add(-3,"cx_ally",x0-30,y0,70,round(pw*1.4),10,el==0 ? 1 : 4,{style:"clone",every:.45,el:el,boom:el==0});
    }
}
function combo_discharge_name(_cls,_el,_flawless) {
    if(!_flawless)return _cls=="Sword" ? "Kettensturm" : (_cls=="Mage" ? "Arkane Welle" : (_cls=="Ranger" ? "Pfeilregen" : "Iai-Schnitt"));
    var N={Sword:["Meteorball","Frostkoloss","Donnerkette","Titanenball"],Mage:["Drachenatem","Frostsphaere","Gewitterkrone","Sternenstrahl"],
        Ranger:["Phoenix","Frostwolf","Sturmadler","Falke"],Samurai:["Flammenklon","Zeitstillstand","Blitzschritt","Schattenklon"]};
    var row=variable_struct_exists(N,_cls) ? N[$ _cls] : N.Samurai;return row[_el>=0 && _el<=2 ? _el : 3];
}
/// The element twist of a charge discharge at a place: fire leaves burning ground, ice freezes, lightning strikes.
function combo_twist(_el,_x,_y,_r,_pw) {
    if(_el==0)spell_field_add(-3,"cx_burn",_x,_y,_r*.8,max(1,round(_pw*.3)),3,1);
    else if(_el==1){var v=spell_targets(_x,_y,_r);for(var i=0;i<array_length(v);i++)if(!boss_is_actor(v[i]))v[i].hit_stun=max(v[i].hit_stun,1.5);spell_fx_burst(_x,_y,_r,2,.4,2);}
    else if(_el==2){var v=spell_targets(_x,_y,_r*1.4);for(var i=0;i<min(6,array_length(v));i++){apply_attack_damage(v[i],_pw,ObjectPlayer,-3);chain_segment_add(v[i].x-20,v[i].y-220,v[i].x,v[i].y-12,2,true);}}
}
/// Donnerkette: auto hits call a bolt on their target and jump on (apply_attack_damage, weapon hits).
function combo_thunder_hit(_target,_damage) {
    var C=global.combo;if(C.thunder<=0 || !instance_exists(_target) || C.thunder_t>global.round_seconds)return;
    C.thunder_t=global.round_seconds+.12;
    chain_segment_add(_target.x-18,_target.y-240,_target.x,_target.y-12,2,true);
    var n=spell_targets(_target.x,_target.y-10,150),k=0;for(var i=0;i<array_length(n) && k<3;i++)if(n[i]!=_target){apply_attack_damage(n[i],_damage*.6,ObjectPlayer,-3);chain_segment_add(_target.x,_target.y-12,n[i].x,n[i].y-12,1);k++;}
}
function combo_step(_dt) {
    var C=global.combo;C.flash=max(0,C.flash-_dt);C.lost=max(0,C.lost-_dt);C.thunder=max(0,C.thunder-_dt);
}

// ---------------- Fields of the discharges (kinds "cx_*", from spell_v2_step / spell_v2_draw) ----------------
/// Area damage of a discharge (weapon-like source -3: counts as the auto hit's own power, no spell rules).
function combo_area(_x,_y,_r,_dmg,_ids=undefined) {
    var v=spell_targets(_x,_y,_r),n=0;
    for(var i=0;i<array_length(v);i++){var e=v[i];if(is_array(_ids)){if(array_contains(_ids,e.id))continue;array_push(_ids,e.id);}if(apply_attack_damage(e,_dmg,ObjectPlayer,-3))n++;}
    return n;
}
function combo_field_step(_f,_dt) {
    if(string_pos("cx_",_f.kind)!=1)return;
    var pl=ObjectPlayer;
    switch(_f.kind) {
        case "cx_storm": // Kettensturm: three whirls in a second around the hero, a slight pull
            _f.x=pl.x;_f.y=pl.y-10;
            if(_f.age>=_f.next){_f.next=_f.age+.33;combo_area(_f.x,_f.y,_f.radius,_f.damage);with(ObjectMonster)if(hp>0 && !boss_is_actor(id)){var dd=point_distance(x,y-10,_f.x,_f.y);if(dd<_f.radius*1.3 && dd>30){var a=point_direction(x,y,_f.x,_f.y);knock_vx+=lengthdir_x(60,a);knock_vy+=lengthdir_y(60,a);}}}
            if(_f.age>=_f.duration-.05 && !variable_struct_exists(_f,"ended")){_f.ended=true;combo_twist(_f.el,_f.x,_f.y,_f.radius,_f.damage);}
            break;
        case "cx_wave": // Arkane Welle: a ring runs out from the hero, every enemy is hit once
            var rr=_f.radius*clamp(_f.age/_f.duration,0,1);
            var v=spell_targets(_f.x,_f.y,rr);for(var i=0;i<array_length(v);i++){var e=v[i];if(array_contains(_f.hit_ids,e.id))continue;array_push(_f.hit_ids,e.id);apply_attack_damage(e,_f.damage,pl,-3);if(_f.el==1 && !boss_is_actor(e))e.hit_stun=max(e.hit_stun,1.5);}
            if(_f.age>=_f.duration-.05 && !variable_struct_exists(_f,"ended")){_f.ended=true;if(_f.el==0)spell_field_add(-3,"cx_burn",_f.x,_f.y,_f.radius*.6,max(1,round(_f.damage*.15)),3,1);if(_f.el==2)spell_field_add(-3,"cx_orbit",_f.x,_f.y,70,max(1,round(_f.damage*.3)),3,3);}
            break;
        case "cx_rain": // Pfeilregen: waves of arrows on the group
            if(_f.age>=_f.next && _f.ticks<6){_f.next=_f.age+.2;_f.ticks++;combo_area(_f.x,_f.y,_f.radius,_f.damage);if(_f.ticks==6)combo_twist(_f.el,_f.x,_f.y,_f.radius,_f.damage);}
            break;
        case "cx_iai": // Iai-Schnitt: a line across the screen after a breath
            if(_f.ticks==0 && _f.age>=.3){_f.ticks=1;var ex=_f.x+lengthdir_x(520,_f.angle),ey=_f.y+lengthdir_y(520,_f.angle);
                var v=spell_targets((_f.x+ex)*.5,(_f.y+ey)*.5,290);for(var i=0;i<array_length(v);i++)if(boss_point_segment_distance(v[i].x,v[i].y-10,_f.x,_f.y,ex,ey)<=_f.radius+v[i].contact_radius)apply_attack_damage(v[i],_f.damage,pl,-3);
                if(_f.el==2){_f.angle2=_f.angle+90;var cx=(_f.x+ex)*.5,cy=(_f.y+ey)*.5,ax=cx-lengthdir_x(200,_f.angle2),ay=cy-lengthdir_y(200,_f.angle2),bx=cx+lengthdir_x(200,_f.angle2),by=cy+lengthdir_y(200,_f.angle2);var w=spell_targets(cx,cy,210);for(var i=0;i<array_length(w);i++)if(boss_point_segment_distance(w[i].x,w[i].y-10,ax,ay,bx,by)<=_f.radius+w[i].contact_radius)apply_attack_damage(w[i],_f.damage*.6,pl,-3);}
                if(_f.el==0)for(var s=0;s<6;s++)spell_field_add(-3,"cx_burn",_f.x+lengthdir_x(60+s*80,_f.angle),_f.y+lengthdir_y(60+s*80,_f.angle),34,max(1,round(_f.damage*.06)),2,1);
                if(_f.el==1){var z=spell_targets((_f.x+ex)*.5,(_f.y+ey)*.5,290);for(var i=0;i<array_length(z);i++)if(!boss_is_actor(z[i]) && boss_point_segment_distance(z[i].x,z[i].y-10,_f.x,_f.y,ex,ey)<=40)z[i].hit_stun=max(z[i].hit_stun,1.5);}
                fx_shock(_f.x+lengthdir_x(260,_f.angle),_f.y+lengthdir_y(260,_f.angle),90,3);}
            break;
        case "cx_burn": // burning ground of a fire twist
            if(_f.age>=_f.next){_f.next=_f.age+.5;var v=spell_targets(_f.x,_f.y,_f.radius);for(var i=0;i<array_length(v);i++){apply_attack_damage(v[i],_f.damage,pl,-3);v[i].burn_time=max(v[i].burn_time,60);}}
            break;
        case "cx_orbit": // ball lightning of the lightning wave, turning around the hero
            _f.x=pl.x+lengthdir_x(70,_f.age*240);_f.y=pl.y-10+lengthdir_y(50,_f.age*240);
            if(_f.age>=_f.next){_f.next=_f.age+.25;combo_area(_f.x,_f.y,40,_f.damage);}
            break;
        case "cx_meteorball": // Meteorball: the ball falls from the sky, then lava for 5 s
            if(_f.ticks==0 && _f.age>=.7){_f.ticks=1;combo_area(_f.x,_f.y,_f.radius,_f.damage);fxp_impact(_f.x,_f.y,1,.9);fx_shock(_f.x,_f.y,_f.radius,3);fg_sfx("explosion");}
            if(_f.ticks>=1 && _f.age>=_f.next){_f.next=_f.age+.5;var v=spell_targets(_f.x,_f.y,_f.radius*.8);for(var i=0;i<array_length(v);i++){apply_attack_damage(v[i],max(1,round(_f.damage*.05)),pl,-3);v[i].burn_time=max(v[i].burn_time,60);}}
            break;
        case "cx_titan": // Titanenball: a huge ball rolls in a circle around the hero
            _f.ang+=200*_dt;_f.x=pl.x+lengthdir_x(110,_f.ang);_f.y=pl.y-10+lengthdir_y(80,_f.ang);
            var v=spell_targets(_f.x,_f.y,_f.radius);for(var i=0;i<array_length(v);i++){var e=v[i];if(variable_instance_exists(e,"titan_next") && e.titan_next>global.round_seconds)continue;e.titan_next=global.round_seconds+.4;apply_attack_damage(e,_f.damage,pl,-3);if(!boss_is_actor(e)){var a=point_direction(_f.x,_f.y,e.x,e.y);e.knock_vx=lengthdir_x(220,a);e.knock_vy=lengthdir_y(220,a);}}
            break;
        case "cx_shatter": // Frostsphaere: what froze shatters
            if(_f.ticks==0 && _f.age>=3){_f.ticks=1;combo_area(_f.x,_f.y,_f.radius,_f.damage);spell_fx_burst(_f.x,_f.y,_f.radius,2,.5,2);fxp_impact(_f.x,_f.y,2,.8);}
            break;
        case "cx_crown": // Gewitterkrone: bolts on everything in view, one after another
            if(_f.age>=_f.next){_f.next=_f.age+.18;var r=combat_view_rect(0),list=[];with(ObjectMonster)if(hp>0 && point_in_rectangle(x,y,r.left,r.top,r.right,r.bottom))array_push(list,id);with(ObjectBossMonster)if(hp>0)array_push(list,id);
                if(array_length(list)>0){var e=list[_f.ticks mod array_length(list)];_f.ticks++;apply_attack_damage(e,_f.damage,pl,-3);chain_segment_add(e.x-20,e.y-260,e.x,e.y-12,2,true);light_pulse(e.x,e.y-12,120,style_ramp(3)[1],.5,.15);}}
            break;
        case "cx_beam": { // Sternenstrahl / Drachenatem: a beam from the hero; the fire breath sweeps through the densest group
            var t=noone;if(_f.sweep){var best=-1;with(ObjectMonster)if(hp>0 && point_distance(x,y,pl.x,pl.y)<420){var n=0,ex=x,ey=y;with(ObjectMonster)if(hp>0 && point_distance(x,y,ex,ey)<70)n++;if(n>best){best=n;t=id;}}}
            else t=spell_strongest(pl,420);
            if(instance_exists(t)){var want=point_direction(pl.x,pl.y-14,t.x,t.y-10);_f.angle+=clamp(angle_difference(want,_f.angle),-90*_dt,90*_dt);}
            _f.x=pl.x;_f.y=pl.y-14;
            if(_f.age>=_f.next){_f.next=_f.age+.15;var ex=_f.x+lengthdir_x(460,_f.angle),ey=_f.y+lengthdir_y(460,_f.angle),v=spell_targets((_f.x+ex)*.5,(_f.y+ey)*.5,250);
                for(var i=0;i<array_length(v);i++)if(boss_point_segment_distance(v[i].x,v[i].y-10,_f.x,_f.y,ex,ey)<=_f.radius+v[i].contact_radius){apply_attack_damage(v[i],_f.damage,pl,-3);if(_f.el==0)v[i].burn_time=max(v[i].burn_time,60);}}
            break;}
        case "cx_ally": { // companions and clones: walk to the nearest enemy and strike it
            // they appear and vanish through the technique book (K46 Beschwoerung, Vergehen), clones and the knight as well
            if(!variable_struct_exists(_f,"summoned")){_f.summoned=true;tech_summon(_f.x,_f.y,_f.element,0);}
            if(_f.age>=_f.duration-.3 && !variable_struct_exists(_f,"vanished")){_f.vanished=true;tech_summon(_f.x,_f.y,_f.element,0,true);}
            var t=combat_nearest(pl,420),goal_x=pl.x+(_f.style=="clone" || _f.style=="golem" ? -30 : 0),goal_y=pl.y-(_f.style=="falcon" || _f.style=="eagle" || _f.style=="phoenix" ? 50 : 0);
            if(_f.style=="phoenix"){goal_x=pl.x+lengthdir_x(120,_f.age*120);goal_y=pl.y-20+lengthdir_y(80,_f.age*120);}
            else if(instance_exists(t)){goal_x=t.x;goal_y=t.y-(_f.style=="falcon" || _f.style=="eagle" ? 40 : 0);}
            var sp=(_f.style=="falcon" || _f.style=="eagle") ? 360 : 220,dd=point_distance(_f.x,_f.y,goal_x,goal_y),a=point_direction(_f.x,_f.y,goal_x,goal_y);
            if(dd>24){_f.x+=lengthdir_x(min(dd-20,sp*_dt),a);_f.y+=lengthdir_y(min(dd-20,sp*_dt),a);_f.face=goal_x>=_f.x ? 1 : -1;}
            if(_f.age>=_f.next){_f.next=_f.age+_f.every;
                if(_f.style=="phoenix"){var v=spell_targets(_f.x,_f.y+20,_f.radius);for(var i=0;i<array_length(v);i++){apply_attack_damage(v[i],_f.damage,pl,-3);v[i].burn_time=max(v[i].burn_time,60);}}
                else if(_f.style=="eagle"){if(instance_exists(t)){apply_attack_damage(t,_f.damage,pl,-3);chain_segment_add(_f.x,_f.y,t.x,t.y-12,2,true);}}
                else if(instance_exists(t) && point_distance(_f.x,_f.y,t.x,t.y)<90){_f.strike=.2;var n=combo_area(t.x,t.y-10,_f.radius*.6,_f.damage);if(_f.style=="wolf"){t.slow_time=max(t.slow_time,90);t.slow_factor=min(t.slow_factor,.5);}}}
            _f.strike=max(0,(variable_struct_exists(_f,"strike") ? _f.strike : 0)-_dt);
            if(_f.age>=_f.duration-.05 && variable_struct_exists(_f,"boom") && _f.boom && !variable_struct_exists(_f,"ended")){_f.ended=true;combo_area(_f.x,_f.y,120,_f.damage*3);fxp_impact(_f.x,_f.y,1,.8);fg_sfx("explosion");}
            break;}
        case "cx_stop": // Zeitstillstand: after two seconds every frozen enemy takes all the cuts at once
            if(_f.ticks==0 && _f.age>=2){_f.ticks=1;for(var i=0;i<array_length(_f.list);i++){var e=_f.list[i];if(instance_exists(e) && e.hp>0){apply_attack_damage(e,_f.damage,pl,-3);chain_segment_add(e.x-24,e.y-30,e.x+24,e.y+6,1);}}fx_shock(pl.x,pl.y,260,3);}
            break;
        case "cx_dash": // Blitzschritt: the samurai jumps through up to eight enemies
            if(_f.left>0 && _f.age>=_f.next){_f.next=_f.age+.1;var t=combat_nearest(pl,360);
                if(instance_exists(t)){var ox=pl.x,oy=pl.y;chain_segment_add(pl.x,pl.y-14,t.x,t.y-14,2);pl.x=t.x+lengthdir_x(16,point_direction(ox,oy,t.x,t.y));pl.y=t.y+lengthdir_y(16,point_direction(ox,oy,t.x,t.y));scenery_resolve(pl,ox,oy);apply_attack_damage(t,_f.damage,pl,-3);}
                _f.left--;}
            break;
        default:rx_field_step(_f,_dt); // fields of the reactions (scripts/reactions)
    }
}
function combo_field_draw(_f,_k) {
    if(string_pos("cx_",_f.kind)!=1)return false; // other fields are drawn by their own code
    if(variable_struct_exists(_f,"board") && _f.board)return true; // a plain discharge with a board of Codex: the board is its look (03.12.2026)
    var pl=ObjectPlayer,fel=variable_struct_exists(_f,"el") ? _f.el : -1,ec=fel>=0 && fel<=2 ? spell_element_color(fel+1) : (talent_class_key()=="Mage" ? make_color_rgb(240,230,200) : weapon_fx_color(-1,2)); // element from the table (style_colors, K46); weapon classes: steel without an element (03.12.2026)
    switch(_f.kind) {
        case "cx_storm": // three rings of wind turning at different heights, the near one brightest (3D)
            for(var l=0;l<3;l++){var rr=_f.radius*(.55+l*.22),h=6+l*10,a0=_f.age*(700-l*120);for(var s=0;s<14;s++){var a=a0+s*25,px=_f.x+lengthdir_x(rr,a),py=_f.y-h+lengthdir_y(rr*.45,a),front=lengthdir_y(1,a)>0;draw_set_alpha((front ? .75 : .3)*_k);draw_set_color(front ? ec : merge_color(ec,c_black,.4));draw_rectangle(px,py,px+(front ? 2 : 1),py+1,false);}}
            return true;
        case "cx_wave": var rr=_f.radius*clamp(_f.age/_f.duration,0,1);draw_set_alpha(.6*_k);draw_set_color(style_ramp(4)[1]);draw_ellipse(_f.x-rr,_f.y-rr*.55,_f.x+rr,_f.y+rr*.55,true);draw_set_alpha(.3*_k);draw_ellipse(_f.x-rr*.9,_f.y-rr*.5-8,_f.x+rr*.9,_f.y+rr*.5-8,true);return true;
        case "cx_rain": for(var i=0;i<10;i++){var a=i*36+_f.age*50,r=_f.radius*((i*7) mod 10)/10,px=_f.x+lengthdir_x(r,a),py=_f.y+lengthdir_y(r*.5,a),fall=((_f.age*3+i*.1) mod 1);draw_set_alpha(.4*_k);draw_set_color(c_black);draw_ellipse(px-3,py-1,px+3,py+1,false);draw_set_alpha(.9*_k);draw_set_color(style_ramp(0)[1]);draw_line(px-6*(1-fall),py-90*(1-fall),px,py-80*(1-fall)+10);}return true;
        case "cx_iai": if(_f.ticks>0){var ex=_f.x+lengthdir_x(520,_f.angle),ey=_f.y+lengthdir_y(520,_f.angle),q=clamp(1-(_f.age-.3)/.5,0,1);vfx_glow_line(_f.x,_f.y,ex,ey,10,ec,.5*q*_k);vfx_pixel_line(_f.x,_f.y,ex,ey,2,c_white,q*_k);if(variable_struct_exists(_f,"angle2")){var cx=(_f.x+ex)*.5,cy=(_f.y+ey)*.5;vfx_pixel_line(cx-lengthdir_x(200,_f.angle2),cy-lengthdir_y(200,_f.angle2),cx+lengthdir_x(200,_f.angle2),cy+lengthdir_y(200,_f.angle2),2,ec,q*_k);}}else{draw_set_alpha(.5*_k);draw_set_color(c_white);draw_circle(pl.x,pl.y-14,6+_f.age*20,true);}return true;
        case "cx_burn":case "cx_meteorball":
            if(_f.kind=="cx_meteorball" && _f.ticks==0){var p=clamp(_f.age/.7,0,1),bx=lerp(_f.x-160,_f.x,p),by=lerp(_f.y-340,_f.y,p);draw_set_alpha(.25+.4*p);draw_set_color(c_black);draw_ellipse(_f.x-_f.radius*.4*p,_f.y-_f.radius*.15*p,_f.x+_f.radius*.4*p,_f.y+_f.radius*.15*p,false);draw_set_alpha(1);draw_set_color(style_ramp(5)[3]);draw_circle(bx,by,22,false);draw_set_color(style_ramp(1)[1]);draw_circle(bx-6,by-6,10,false);for(var s=0;s<8;s++){var a=s*45;draw_set_color(style_ramp(5)[1]);draw_triangle(bx+lengthdir_x(20,a-8),by+lengthdir_y(20,a-8),bx+lengthdir_x(20,a+8),by+lengthdir_y(20,a+8),bx+lengthdir_x(30,a),by+lengthdir_y(30,a),false);}vfx_pixel_streak(bx-80,by-160,bx,by,style_ramp(1)[2],.9);return true;}
            draw_set_alpha(.25*_k);draw_set_color(style_ramp(1)[3]);draw_ellipse(_f.x-_f.radius,_f.y-_f.radius*.5,_f.x+_f.radius,_f.y+_f.radius*.5,false);
            for(var i=0;i<8;i++){var a=i*45+_f.x,px=_f.x+lengthdir_x(_f.radius*.6,a),py=_f.y+lengthdir_y(_f.radius*.3,a),fl=10+6*sin(_f.age*9+i);draw_set_alpha(.8*_k);draw_set_color(style_ramp(1)[2]);draw_triangle(px-4,py,px+4,py,px,py-fl,false);}
            return true;
        case "cx_orbit":draw_set_alpha(.9*_k);draw_set_color(style_ramp(3)[0]);draw_circle(_f.x,_f.y,6,false);draw_set_alpha(.4*_k);draw_set_color(style_ramp(3)[2]);draw_circle(_f.x,_f.y,12,false);return true;
        case "cx_titan": // a huge spiked ball with a highlight above its shadow
            draw_set_alpha(.35*_k);draw_set_color(c_black);draw_ellipse(_f.x-36,_f.y+22,_f.x+36,_f.y+34,false);
            draw_set_alpha(_k);draw_set_color(style_ramp(0)[3]);draw_circle(_f.x,_f.y,30,false);draw_set_color(style_ramp(0)[2]);draw_circle(_f.x-6,_f.y-6,22,false);draw_set_color(style_ramp(0)[0]);draw_circle(_f.x-12,_f.y-12,6,false);
            for(var s=0;s<10;s++){var a=s*36+_f.ang;draw_set_color(style_ramp(0)[1]);draw_triangle(_f.x+lengthdir_x(28,a-7),_f.y+lengthdir_y(28,a-7),_f.x+lengthdir_x(28,a+7),_f.y+lengthdir_y(28,a+7),_f.x+lengthdir_x(42,a),_f.y+lengthdir_y(42,a),false);}
            return true;
        case "cx_shatter":if(_f.ticks==0){draw_set_alpha(.18*_k);draw_set_color(style_ramp(2)[1]);draw_ellipse(_f.x-_f.radius,_f.y-_f.radius*.55,_f.x+_f.radius,_f.y+_f.radius*.55,false);vfx_pixel_ring(_f.x,_f.y,_f.radius,style_ramp(2)[0],.7*_k,_f.age*15,4,2);}return true;
        case "cx_crown":for(var i=0;i<6;i++){var a=i*60+_f.age*90,px=pl.x+lengthdir_x(18,a),py=pl.y-46+lengthdir_y(6,a);draw_set_alpha(.8*_k);draw_set_color(style_ramp(3)[1]);draw_triangle(px-2,py,px+2,py,px,py-7,false);}return true;
        case "cx_beam": { // beam with a hot core, a glow and rings along it
            var ex=_f.x+lengthdir_x(460,_f.angle),ey=_f.y+lengthdir_y(460,_f.angle),c1=_f.el==0 ? style_ramp(1)[2] : make_color_rgb(190,170,255),c2=_f.el==0 ? style_ramp(1)[1] : make_color_rgb(250,245,255); // fire from the table; the star beam keeps its class colour
            gpu_set_blendmode(bm_add);vfx_glow_line(_f.x,_f.y,ex,ey,_f.radius*1.6,c1,.45*_k);gpu_set_blendmode(bm_normal);
            vfx_pixel_line(_f.x,_f.y,ex,ey,max(2,round(_f.radius*.5)),c1,.9*_k);vfx_pixel_line(_f.x,_f.y,ex,ey,2,c2,_k);
            for(var r=0;r<6;r++){var u=frac(_f.age*1.5+r/6),px=lerp(_f.x,ex,u),py=lerp(_f.y,ey,u);draw_set_alpha(.6*_k);draw_set_color(c2);draw_ellipse(px-4,py-_f.radius*.6,px+4,py+_f.radius*.6,true);}
            return true;}
        case "cx_ally": { // a companion with height and shadow (first version until Codex draws them)
            var bob=round(sin(_f.age*8)*2),up=(_f.style=="falcon" || _f.style=="eagle" || _f.style=="phoenix") ? 40 : 0,fc=variable_struct_exists(_f,"face") ? _f.face : 1;
            draw_set_alpha(.35*_k);draw_set_color(c_black);draw_ellipse(_f.x-10,_f.y+up-2,_f.x+10,_f.y+up+3,false);draw_set_alpha(_k);
            // figures of the technique book (K46, Codex formen): the ice golem, frost wolf, phoenix, storm eagle and falcon
            // the knight of Seelenfrost is the Eisgeist (second delivery, gray, drawn through the ice ramp at its full size)
            var fname=_f.style=="golem" ? "eisgolem" : (_f.style=="wolf" ? "frostwolf" : (_f.style=="phoenix" ? "phoenix" : (_f.style=="eagle" ? "sturmadler" : (_f.style=="falcon" ? "falke" : (_f.style=="knight" ? "eisgeist" : "")))));
            if(fname!=""){var st=variable_struct_exists(_f,"strike") && _f.strike>0,fd=tech_form_dir(_f,fc>0 ? 0 : 180);
                if(tech_form_draw(fname,st ? "angriff" : (_f.fmove>0 || up>0 ? "laufen" : "stehen"),_f.x,_f.y,fd,_f.age,_k,1,st ? (_f.strike>.12 ? 0 : 1) : -1,fname=="eisgeist" ? 2 : -1)){
                    if(_f.style=="phoenix"){draw_set_alpha(.3*_k);draw_set_color(style_ramp(1)[2]);draw_ellipse(_f.x-_f.radius,_f.y+up-_f.radius*.4,_f.x+_f.radius,_f.y+up+_f.radius*.4,false);}
                    draw_set_alpha(1);return true;}}
            switch(_f.style) {
                case "clone":draw_sprite_ext(pl.sprite_index,pl.image_index,_f.x,_f.y,pl.image_xscale*fc,pl.image_yscale,0,_f.el==0 ? make_color_rgb(255,150,80) : make_color_rgb(110,90,160),.75*_k);break;
                case "golem":case "knight":draw_set_color(make_color_rgb(120,190,230));draw_rectangle(_f.x-12,_f.y-30+bob,_f.x+12,_f.y,false);draw_set_color(make_color_rgb(220,245,255));draw_rectangle(_f.x-12,_f.y-30+bob,_f.x-4,_f.y-6,false);draw_set_color(make_color_rgb(90,90,100));draw_circle(_f.x+16*fc,_f.y-18+bob,7,false);break;
                case "wolf":draw_set_color(make_color_rgb(170,215,240));draw_ellipse(_f.x-14,_f.y-14+bob,_f.x+14,_f.y-2+bob,false);draw_circle(_f.x+13*fc,_f.y-14+bob,6,false);draw_set_color(c_white);draw_triangle(_f.x+11*fc,_f.y-20+bob,_f.x+15*fc,_f.y-20+bob,_f.x+13*fc,_f.y-26+bob,false);break;
                default: { // falcon, eagle, phoenix: wings beating above the shadow
                    var wc=_f.style=="phoenix" ? make_color_rgb(255,140,40) : (_f.style=="eagle" ? make_color_rgb(150,200,255) : make_color_rgb(200,170,120)),wb=sin(_f.age*18)*8;
                    draw_set_color(wc);draw_triangle(_f.x,_f.y-4,_f.x-16,_f.y-8-wb,_f.x-4,_f.y,false);draw_triangle(_f.x,_f.y-4,_f.x+16,_f.y-8-wb,_f.x+4,_f.y,false);draw_set_color(merge_color(wc,c_white,.5));draw_circle(_f.x,_f.y-4,4,false);
                    if(_f.style=="phoenix"){draw_set_alpha(.3*_k);draw_set_color(make_color_rgb(255,120,30));draw_ellipse(_f.x-_f.radius,_f.y+up-_f.radius*.4,_f.x+_f.radius,_f.y+up+_f.radius*.4,false);}
                }
            }
            if(variable_struct_exists(_f,"strike") && _f.strike>0){draw_set_alpha(_f.strike*4*_k);draw_set_color(ec);draw_circle(_f.x+14*fc,_f.y-12,10,true);}
            return true;}
        case "cx_stop":if(_f.ticks==0){draw_set_alpha(.14*_k);draw_set_color(style_ramp(2)[1]);var r=combat_view_rect(0);draw_rectangle(r.left,r.top,r.right,r.bottom,false);}return true;
        case "cx_dash":return true;
    }
    return rx_field_draw(_f,_k); // fields of the reactions (scripts/reactions)
}
/// The charges beside the auto-hit bar and the glow of the hero before a discharge.
function combo_hud_draw(_ui) {
    if(spell_legacy() || !instance_exists(ObjectPlayer))return;
    var C=global.combo,x0=_ui.combo_x1+10,yy=_ui.combo_y+_ui.combo_h/2;
    if(combo_has_charge())for(var i=0;i<3;i++){var on=i<C.charge,cx=x0+i*14;draw_set_alpha(.8);draw_set_color(make_color_rgb(8,12,20));draw_triangle(cx,yy-7,cx+6,yy,cx,yy+7,false);draw_triangle(cx,yy-7,cx-6,yy,cx,yy+7,false);draw_set_alpha(1);draw_set_color(on ? make_color_rgb(140,200,255) : make_color_rgb(60,70,90));draw_triangle(cx,yy-5,cx+4,yy,cx,yy+5,false);draw_triangle(cx,yy-5,cx-4,yy,cx,yy+5,false);}
    if(combo_has_nine()){var y2=yy-14,lost=C.lost>0 && (floor(C.lost*10) mod 2==0);for(var i=0;i<3;i++){var on=i<C.flawless,cx=x0+i*14;draw_set_color(lost ? make_color_rgb(220,60,60) : (on ? make_color_rgb(255,214,120) : make_color_rgb(80,70,50)));draw_triangle(cx,y2-5,cx+4,y2,cx,y2+5,false);draw_triangle(cx,y2-5,cx-4,y2,cx,y2+5,false);}}
    draw_set_alpha(1);draw_set_color(c_white);
}
function combo_glow_draw() {
    if(spell_legacy() || !instance_exists(ObjectPlayer))return;
    var C=global.combo,pl=ObjectPlayer,p=.6+.4*sin(current_time/90);
    if(C.charge>=2)vfx_glow_disc(pl.x,pl.y-20,22,make_color_rgb(140,200,255),.25*p);
    if(C.flawless>=2)vfx_glow_disc(pl.x,pl.y-20,28,make_color_rgb(255,214,120),.3*p);
    if(C.flash>0)vfx_glow_disc(pl.x,pl.y-20,30,c_white,C.flash);
}
