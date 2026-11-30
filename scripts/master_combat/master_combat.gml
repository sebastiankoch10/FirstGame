/// One automatic attack is a complete three-hit chain, with separate windups/active contacts.
function master_sword_start(_target) {
    sword_combo_active=true;sword_combo_clock=0;sword_combo_event=0;
    sword_combo_direction=point_direction(x,y,_target.x,_target.y);
    weapon_cooldown=max(24,ceil(68/(1+weapon_haste)));
    global.sword_combo_metrics.chains++;
    // Talent "Sturmangriff": a chain started shortly after a dodge roll is empowered once.
    // Auto-hit sequence (large talent nodes): a chain plays hits 1-3, with the second large node the next chains play
    // 4-6 for as long as the player takes no damage (weapon_seq_break). Legacy mode: always the three old hits.
    var hits=weapon_hits_unlocked();
    sword_chain_base=(!spell_legacy() && hits>=6 && variable_instance_exists(id,"weapon_seq") && weapon_seq>=3) ? 3 : 0;
    sword_chain_limit=spell_legacy() ? 3 : (sword_chain_base==3 ? 3 : min(3,hits));
    weapon_seq_abort=false;
    master_sword_step();
}
/// The chain is the attack timeline "sword_chain" on the owner's clock sword_combo_clock (cursor sword_combo_event).
/// Timeline of the melee chain of the current class.
function master_chain_name() {return talent_class_key()=="Samurai" ? "samurai_chain" : "sword_chain";}
function master_sword_step() {
    var tl=atl_get(master_chain_name()),samurai=talent_class_key()=="Samurai";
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
            attack_stage=stage;attack_direction=sword_combo_direction;
            attack_duration=max(1,ceil(ev.dur/(1+weapon_haste)));
            attack_timer=attack_duration;
        } else {
            var hit=instance_create_layer(x,y,"Instances",ObjectSwordHitbox);
            var k=sword_chain_base+stage; // auto hit 1-6
            if(!spell_legacy() && !weapon_seq_abort)weapon_seq=k;
            hit.owner=id;hit.direction=sword_combo_direction;hit.combo_stage=stage;
            hit.damage=max(1,floor(round(weapon.damage+player_power*weapon.power_scale)*ev.mult+.5));
            hit.hit_radius=ev.radius*spell_area;hit.hit_half_angle=ev.span;
            // Talents and equipment (all neutral at rank 0 / without gear).
            var gear=variable_instance_exists(id,"weapon_damage_mult") ? weapon_damage_mult : 1;
            hit.damage=max(1,round(hit.damage*gear*(1+talent_stat("sword_dmg_pct"))));
            hit.hit_radius*=1+talent_stat("sword_reach_pct");
            // hits 4-6 (second large node). New, untested values; one table for the game and the talent preview.
            var sh=master_hit_shape(k,samurai,hit.hit_radius,hit.hit_half_angle);
            hit.hit_radius=sh.radius;hit.hit_half_angle=sh.span;hit.damage=round(hit.damage*sh.mult);hit.baked=sh.baked;
            if(sh.wave>0)class_fx_add("sword_wave",x,y-10,hit.damage*sh.wave_mult,sh.wave*spell_area,.42);
            if(sh.light>0)light_pulse(x,y-12,sh.light,make_color_rgb(255,214,140),sh.light>=250 ? .9 : .8,sh.light>=250 ? .3 : .25);
            hit.lifetime=ev.life;hit.total_lifetime=ev.life;
            global.sword_combo_metrics.swings++;if(ev.finisher)global.sword_combo_metrics.finishers++;
            fg_sfx("sword_swing");with(hit)event_perform(ev_step,0);
            // Visual only: sparks along the swing arc (bounded spell particle pool).
            for(var sp=0;sp<ev.sparks;sp++){var sa=hit.direction-hit.hit_half_angle+2*hit.hit_half_angle*(sp+.5)/ev.sparks,sr=hit.hit_radius*vfx_random_range(.55,.9);spell_particle(x+lengthdir_x(sr,sa),y-12+lengthdir_y(sr,sa),lengthdir_x(90,sa+90*ev.sweep),lengthdir_y(90,sa+90*ev.sweep),vfx_random_range(.12,.22),2,vfx_choose(make_color_rgb(255,214,140),c_white,make_color_rgb(255,170,90)),1,0);}
            light_pulse(x+lengthdir_x(70,attack_direction),y-12+lengthdir_y(70,attack_direction),ev.light_r,make_color_rgb(255,190,83),ev.light_a,.16);
            fx_sword_swing(x,y-12,hit.direction,hit.hit_half_angle,hit.hit_radius,ev.sweep,ev.finisher); // graphics overhaul: speed lines
        }
    }
    sword_combo_clock+=1+weapon_haste;
}
/// Shape of auto hit _k (1-6) of the melee classes from the timeline values of its stage: reach, half angle, damage
/// factor, pressure wave (radius, share of the hit damage), light and whether the figure's own frames carry the stroke
/// (then the engine draws no slash). Read by master_sword_step and by the live preview of the talent screen.
function master_hit_shape(_k,_samurai,_radius,_span) {
    var s={radius:_radius,span:_span,mult:1,wave:0,wave_mult:0,light:0,baked:false};
    if(_samurai) { // double slash (wide), piercing thrust (very long), fan storm (nearly all around, with a wave)
        if(_k==4){s.span=78;s.radius*=1.1;s.mult=1.5;}
        if(_k==5){s.radius*=1.5;s.span=13;s.mult=1.5;}
        if(_k==6){s.span=150;s.radius*=1.2;s.mult=1.4;s.wave=120;s.wave_mult=.7;s.light=250;}
        s.baked=s.span<100; // her frames carry the stroke; the engine draws only the wide ones
    } else { // sword: whirl, wave, storm finale
        if(_k==4){s.span=180;s.radius*=1.08;s.mult=1.5;s.light=220;}
        if(_k==5){s.mult=1.3;s.wave=95;s.wave_mult=.6;}
        if(_k==6){s.span=180;s.radius*=1.25;s.mult=1.4;s.wave=135;s.wave_mult=.8;s.light=260;}
    }
    return s;
}
function master_slash_draw() {
    if(!instance_exists(owner))return;
    var progress=clamp(1-lifetime/max(1,total_lifetime),0,1),rim=undefined;
    vfx_slash_reach(x,y,direction,hit_half_angle,hit_radius,progress,combo_stage);
    if(variable_instance_exists(id,"baked") && baked)return; // the figure's own frames carry the stroke
    // An equipped weapon item tints the blade rim in its rarity colour (visual only).
    if(variable_global_exists("equipment") && is_struct(global.equipment[$ "weapon"]))rim=equipment_rarity_color(global.equipment[$ "weapon"].rarity);
    var wev=weapon_element_vfx();if(wev>=0)rim=vfx_palette(wev)[1]; // elemental blade: the rim burns, freezes or crackles in its colour
    vfx_slash_draw(x,y,direction,hit_half_angle,hit_radius,progress,combo_stage,weapon_visual_tier(),rim);
}
/// Where the hit lands (user 30.11.2026: every attack gets a slash set on top that shows where it goes in, without a
/// danger marking). Placeholder until the user's slash graphics: a thin bright crescent on the real reach of the hit
/// over its whole angle, flashing as the blow lands and gone at once. No filled area.
function vfx_slash_reach(_x,_y,_dir,_span,_radius,_progress,_stage) {
    if(_progress<.18 || _progress>.72)return;
    var u=(_progress-.18)/.54,fade=u<.25 ? u/.25 : 1-(u-.25)/.75,sweep=(_stage mod 2==1) ? 1 : -1,span=min(_span,179);
    var a0=_dir-span*sweep,a1=_dir+span*sweep,band=clamp(_radius*.07,3,9),n=max(8,ceil(span*_radius/260)),pal=vfx_palette(0);
    if(vfx_quality()>0){gpu_set_blendmode(bm_add);vfx_crescent(_x,_y-16,a0,a1,0,1,_radius,band,n,3,pal[1],.3*fade);gpu_set_blendmode(bm_normal);}
    vfx_crescent(_x,_y-16,a0,a1,0,1,_radius,band,n,1,pal[1],.75*fade);
    vfx_crescent(_x,_y-16,a0,a1,0,1,_radius,band,n,2,pal[2],fade);
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Sword swing as a pixel crescent (render_pipeline: primitives land on the world grid, no stretched sprite): centred
/// on the chest, radius about the blade length, thickest in the middle and pointed at both ends: a light rim on the
/// blade-tip path, a pale-gold body and a thin dark inner edge. The visible part runs along the swing and fades in
/// steps. The finisher is wider and warmer with after-image rims. The hitbox is unchanged (reach = _radius).
function vfx_slash_draw(_x,_y,_dir,_span,_radius,_progress,_stage,_tier,_rim=undefined) {
    var fin=_stage>=3,sweep=(_stage mod 2==1) ? 1 : -1,a0=_dir-_span*sweep,a1=_dir+_span*sweep;
    var head=clamp(_progress*1.6,0,1),tail=clamp(_progress*1.6-.9,0,1),fade=_progress<.6 ? 1 : (_progress<.8 ? .7 : .4);
    if(head-tail<.02)return;
    // a thin trail of the blade since 29.11.2026 (review picture 4): the wide filled crescent read like a warning area
    var cy=_y-16,ro=_radius*(fin ? .56 : .5),band=ro*(fin ? .13 : .1),n=max(10,ceil(abs(a1-a0)*(head-tail)*ro/120)),pal=vfx_palette(0);
    var body=fin ? make_color_rgb(255,206,118) : pal[1],dark=fin ? make_color_rgb(150,84,38) : pal[0],light=pal[2];
    if(!is_undefined(_rim))light=merge_color(light,_rim,.45);
    var k=_tier<=1 ? .6 : (_tier==2 ? .82 : 1); // tier scales glow and after-images; the blade itself is always solid
    if(vfx_quality()>0){gpu_set_blendmode(bm_add);vfx_crescent(_x,cy,a0,a1,tail,head,ro,band,n,3,body,.25*k*fade);gpu_set_blendmode(bm_normal);}
    vfx_crescent(_x,cy,a0,a1,tail,head,ro,band,n,1,body,.8*fade);
    vfx_crescent(_x,cy,a0,a1,tail,head,ro,band,n,2,light,fade);
    if(fin && _tier>=2)for(var g=1;g<=2;g++)vfx_crescent(_x,cy,a0,a1,max(0,tail-.15*g),max(0,head-.15*g),ro+3*g,2,n,2,light,.45*k*fade/g);
    draw_set_alpha(1);draw_set_color(c_white);
}
/// One layer of a crescent over the arc part [_t0,_t1]: thickness _band*sin(pi*u)^.7 (pointed ends).
/// _layer 0 = dark inner edge, 1 = body, 2 = light rim on the outer radius, 3 = glow around everything.
function vfx_crescent(_x,_y,_a0,_a1,_t0,_t1,_ro,_band,_n,_layer,_col,_alpha) {
    if(_alpha<=0 || _t1<=_t0)return;
    draw_set_color(_col);draw_set_alpha(min(1,_alpha));draw_primitive_begin(pr_trianglestrip);
    for(var i=0;i<=_n;i++) {
        var u=i/_n,a=lerp(_a0,_a1,lerp(_t0,_t1,u)),inner=_ro-_band*power(max(0,sin(pi*u)),.7),r0,r1;
        switch(_layer){case 0:r0=inner;r1=min(_ro,inner+1.6);break;case 1:r0=min(_ro,inner+1);r1=_ro-2.5;break;case 2:r0=_ro-2.5;r1=_ro+.8;break;default:r0=inner-2;r1=_ro+3;}
        if(r1<r0)r1=r0;
        draw_vertex(round(_x+lengthdir_x(r0,a)),round(_y+lengthdir_y(r0,a)));
        draw_vertex(round(_x+lengthdir_x(r1,a)),round(_y+lengthdir_y(r1,a)));
    }
    draw_primitive_end();
}
/// Body contact poses come from the same timeline as the damage events (frame keys of "sword_chain").
function master_sword_frame(_stage,_clock) {return atl_frame(atl_get(master_chain_name()),_stage,_clock);}
