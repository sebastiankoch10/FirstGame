/// One automatic attack is a complete three-hit chain, with separate windups/active contacts.
function master_sword_start(_target) {
    sword_combo_active=true;sword_combo_clock=0;sword_combo_event=0;
    sword_combo_direction=point_direction(x,y,_target.x,_target.y);
    weapon_cooldown=max(24,ceil(68/(1+weapon_haste)));
    global.sword_combo_metrics.chains++;
    // Talent "Sturmangriff": a chain started shortly after a dodge roll is empowered once.
    // Auto-hit sequence (large talent nodes): a chain plays hits 1-3, with the second large node the next chains play
    // 4-6 for as long as the player takes no damage (weapon_seq_break).
    var hits=weapon_hits_unlocked();
    var seq=variable_instance_exists(id,"weapon_seq") ? weapon_seq : 0;
    sword_chain_base=((hits>=9 && seq>=6) ? 6 : ((hits>=6 && seq>=3) ? 3 : 0)); // 1-3, 4-6, then 7-9 (02.12.2026)
    sword_chain_limit=(sword_chain_base>=3 ? 3 : min(3,hits));
    weapon_seq_abort=false;
    master_sword_step();
}
/// The chain is the attack timeline "sword_chain" on the owner's clock sword_combo_clock (cursor sword_combo_event).
/// Only the hero (class Sword) plays it; the Samurai strikes heavy single hits since 07.12.2026 (scripts/samurai_heavy).
function master_sword_step() {
    var tl=atl_get("sword_chain");
    while(atl_due(tl,sword_combo_event,sword_combo_clock)) {
        var ev=tl.events[sword_combo_event];sword_combo_event++;
        if(ev.ev=="end") {sword_combo_active=false;attack_timer=0;return;}
        if(ev.ev=="pose")continue;
        var stage=ev.stage;
        // the chain stops after the last unlocked hit, and at once when damage broke the flow
        if(stage>sword_chain_limit || (ev.ev=="windup" && stage>1 && weapon_seq_abort)){sword_combo_active=false;attack_timer=0;return;}
        if(ev.ev=="windup") {
            var target=combat_nearest(id,150);
            if(instance_exists(target))sword_combo_direction=point_direction(x,y,target.x,target.y);
            attack_stage=stage;attack_direction=sword_combo_direction;attack_hit=sword_chain_base+stage;
            attack_duration=max(1,ceil(ev.dur/(1+weapon_haste)));
            attack_timer=attack_duration;
        } else {
            var hit=instance_create_layer(x,y,"Instances",ObjectSwordHitbox);
            var k=sword_chain_base+stage; // auto hit 1-6
            if(!weapon_seq_abort){weapon_seq=k;if(k==weapon_hits_unlocked())spell_event_combo(id);} // the combo finish of the melee classes
            hit.owner=id;hit.direction=sword_combo_direction;hit.combo_stage=stage;
            hit.damage=max(1,floor(round(weapon.damage+player_power*weapon.power_scale)*ev.mult+.5));
            hit.hit_radius=ev.radius*spell_area;hit.hit_half_angle=ev.span;
            // Talents and equipment (all neutral at rank 0 / without gear).
            var gear=variable_instance_exists(id,"weapon_damage_mult") ? weapon_damage_mult : 1;
            hit.damage=max(1,round(hit.damage*gear*(1+talent_stat("sword_dmg_pct"))));
            hit.hit_radius*=1+talent_stat("sword_reach_pct");
            // hits 4-6 (second large node). New, untested values; one table for the game and the talent preview.
            var sh=master_hit_shape(k,hit.hit_radius,hit.hit_half_angle);
            hit.hit_radius=sh.radius;hit.hit_half_angle=sh.span;hit.damage=round(hit.damage*sh.mult);
            // the picture of the hit is its band over the real sector (K52, scripts/hit_bands): steel, or the ramp of
            // the element of the node that owns the hit (user 03.12.2026); no slash, sparks or speed lines besides it
            var wel=weapon_element(),wc=weapon_fx_color(wel,1);
            if(sh.wave>0){var wf=class_fx_add("sword_wave",x,y-10,hit.damage*sh.wave_mult,sh.wave*spell_area,.42);if(is_struct(wf))wf.el=wel;} // its damage; its picture is a ring of the bands
            hb_sword_hit(k,x,y,hit.direction,hit.hit_half_angle,hit.hit_radius,ev.sweep,sh.wave*spell_area,heavy_ramp_el(wel));
            if(sh.light>0)light_own(x,y-12,sh.light,wc,sh.light>=250 ? .9 : .8,sh.light>=250 ? .3 : .25);
            hit.lifetime=ev.life;hit.total_lifetime=ev.life;
            global.sword_combo_metrics.swings++;if(ev.finisher)global.sword_combo_metrics.finishers++;
            fg_sfx("sword_swing");with(hit)event_perform(ev_step,0);
            light_own(x+lengthdir_x(70,attack_direction),y-12+lengthdir_y(70,attack_direction),ev.light_r,wc,ev.light_a,.16);
        }
    }
    sword_combo_clock+=1+weapon_haste;
}
/// Shape of auto hit _k (1-6) of the melee classes from the timeline values of its stage: reach, half angle, damage
/// factor, pressure wave (radius, share of the hit damage) and light. Read by master_sword_step and by the live preview
/// of the talent screen; the picture of the hit is its band (scripts/hit_bands).
function master_hit_shape(_k,_radius,_span) {
    var s={radius:_radius,span:_span,mult:1,wave:0,wave_mult:0,light:0};
    // Hero (class Sword): whirl, wave, storm finale (the Samurai strikes heavy hits since 07.12.2026, scripts/samurai_heavy)
    if(_k==4){s.span=180;s.radius*=1.08;s.mult=1.5;s.light=220;}
    if(_k==5){s.mult=1.3;s.wave=95;s.wave_mult=.6;}
    if(_k==6){s.span=180;s.radius*=1.25;s.mult=1.4;s.wave=135;s.wave_mult=.8;s.light=260;}
    if(_k==7){s.span=120;s.mult=1.7;s.wave=110;s.wave_mult=.7;}               // Doppelwelle
    if(_k==8){s.span=90;s.radius*=1.3;s.mult=2;s.light=230;}                   // Kreuzhieb
    if(_k==9){s.span=40;s.radius*=1.8;s.mult=2.6;s.wave=160;s.wave_mult=1;s.light=300;} // Himmelsspalter
    return s;
}
