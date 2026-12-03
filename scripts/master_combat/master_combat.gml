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
    var seq=variable_instance_exists(id,"weapon_seq") ? weapon_seq : 0;
    sword_chain_base=spell_legacy() ? 0 : ((hits>=9 && seq>=6) ? 6 : ((hits>=6 && seq>=3) ? 3 : 0)); // 1-3, 4-6, then 7-9 (02.12.2026)
    sword_chain_limit=spell_legacy() ? 3 : (sword_chain_base>=3 ? 3 : min(3,hits));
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
            attack_stage=stage;attack_direction=sword_combo_direction;attack_hit=spell_legacy() ? 0 : sword_chain_base+stage;
            attack_duration=max(1,ceil(ev.dur/(1+weapon_haste)));
            attack_timer=attack_duration;
        } else {
            var hit=instance_create_layer(x,y,"Instances",ObjectSwordHitbox);
            var k=sword_chain_base+stage; // auto hit 1-6
            if(!spell_legacy() && !weapon_seq_abort){weapon_seq=k;if(k==weapon_hits_unlocked())spell_event_combo(id);} // the combo finish of the melee classes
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
            // attacks go on in a roll or slide (user 01.12.2026, only a jump stops them); the figure then shows its roll
            // instead of the attack pose, so the engine draws the stroke that her own frames would carry
            if(hit.baked && (dodge_timer>0 || motion_state!=player_motion_state.grounded))hit.baked=false;
            var board=!spell_legacy() && attack_fx_has(talent_class_key(),k);
            hit.board=board;if(board)hit.baked=true; // Codex's board of the hit carries the stroke (scripts/attack_fx)
            // weapon hits look like steel; the element of the node that owns the hit colours them (user 03.12.2026)
            var wel=spell_legacy() ? -1 : weapon_element(),wc=spell_legacy() ? make_color_rgb(255,214,140) : weapon_fx_color(wel,1);
            if(sh.wave>0){var wf=class_fx_add("sword_wave",x,y-10,hit.damage*sh.wave_mult,sh.wave*spell_area,.42);if(is_struct(wf)){wf.el=wel;wf.board=board;}} // under a board only its damage (03.12.2026)
            auto_hit_flourish(id,k,hit.direction,hit.hit_radius,hit.hit_half_angle); // own look of every auto hit (01.12.2026)
            if(sh.light>0)light_pulse(x,y-12,sh.light,wc,sh.light>=250 ? .9 : .8,sh.light>=250 ? .3 : .25);
            hit.lifetime=ev.life;hit.total_lifetime=ev.life;
            global.sword_combo_metrics.swings++;if(ev.finisher)global.sword_combo_metrics.finishers++;
            fg_sfx("sword_swing");with(hit)event_perform(ev_step,0);
            // Visual only: sparks along the swing arc and speed lines (bounded particle pools); a board shows the hit
            // alone (user 03.12.2026: "man soll nur die neuen sehen")
            if(!board)for(var sp=0;sp<ev.sparks;sp++){var sa=hit.direction-hit.hit_half_angle+2*hit.hit_half_angle*(sp+.5)/ev.sparks,sr=hit.hit_radius*vfx_random_range(.55,.9);spell_particle(x+lengthdir_x(sr,sa),y-12+lengthdir_y(sr,sa),lengthdir_x(90,sa+90*ev.sweep),lengthdir_y(90,sa+90*ev.sweep),vfx_random_range(.12,.22),2,vfx_choose(wc,c_white,spell_legacy() ? make_color_rgb(255,170,90) : weapon_fx_color(wel,0)),1,0);}
            light_pulse(x+lengthdir_x(70,attack_direction),y-12+lengthdir_y(70,attack_direction),ev.light_r,spell_legacy() ? make_color_rgb(255,190,83) : wc,ev.light_a,.16);
            if(!board)fx_sword_swing(x,y-12,hit.direction,hit.hit_half_angle,hit.hit_radius,ev.sweep,ev.finisher); // graphics overhaul: speed lines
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
        if(_k==7){s.span=12;s.radius*=1.9;s.mult=2;}                               // Iai: a line to far away
        if(_k==8){s.span=90;s.radius*=1.15;s.mult=1.9;s.light=220;}                // Kreuzschnitt
        if(_k==9){s.span=160;s.radius*=1.3;s.mult=2.2;s.wave=150;s.wave_mult=.9;s.light=300;} // Mondsichel
        s.baked=s.span<100; // her frames carry the stroke; the engine draws only the wide ones
    } else { // sword: whirl, wave, storm finale
        if(_k==4){s.span=180;s.radius*=1.08;s.mult=1.5;s.light=220;}
        if(_k==5){s.mult=1.3;s.wave=95;s.wave_mult=.6;}
        if(_k==6){s.span=180;s.radius*=1.25;s.mult=1.4;s.wave=135;s.wave_mult=.8;s.light=260;}
        if(_k==7){s.span=120;s.mult=1.7;s.wave=110;s.wave_mult=.7;}               // Doppelwelle
        if(_k==8){s.span=90;s.radius*=1.3;s.mult=2;s.light=230;}                   // Kreuzhieb
        if(_k==9){s.span=40;s.radius*=1.8;s.mult=2.6;s.wave=160;s.wave_mult=1;s.light=300;} // Himmelsspalter
    }
    return s;
}
/// Own look of every auto hit (user order 01.12.2026: "fuer alles eine eigene Animation ... beim Doppelschnitt sieht
/// man nicht, was man Neues bekommt, beim Durchstoss auch nicht"). A visual effect on top of the figure's own frames and
/// the slash of the hit, from the real direction, reach and half angle; no damage. Samurai: 2 a lance of light, 3 three
/// staggered arcs, 4 two blade trails crossing (Doppelschnitt), 5 a long lance with a winding spiral and a pop at the tip
/// (Durchstoss), 6 a crown of five blades flying out (Faechersturm). Schwertmeister: 4 a full circle, 5 a blade wave
/// flying out, 6 golden rays with a circle. Arkanistin: 5 a turning glyph at the staff. Waldlaeufer: 2, 3, 5 a fan of wind
/// at the bow (one streak per arrow), 6 arrows shot into the sky. First version of the agent until the user's designs.
/// Since 03.12.2026 the boards of Codex (scripts/attack_fx) replace these looks wherever a board could be imported;
/// _tx,_ty is the target of the hit, _el its element (row of the board).
/// Returns the effect struct (game: global.class_effects, talent preview: its own list) or undefined.
function auto_hit_flourish_fx(_cls,_k,_x,_y,_dir,_radius,_span,_tx=undefined,_ty=undefined,_el=-1) {
    var k=clamp(_k,1,9),kind="";
    var cf=attack_fx_make(_cls,k,_x,_y,is_undefined(_tx) ? _x+lengthdir_x(120,_dir) : _tx,is_undefined(_ty) ? _y+lengthdir_y(120,_dir) : _ty,_dir,_el);
    if(is_struct(cf))return cf;
    if(_cls=="Samurai")kind=["","hit_lance","hit_fan","hit_cross","hit_pierce","hit_storm","hit_pierce","hit_cross","hit_storm"][k-1];
    else if(_cls=="Sword")kind=["","","","hit_whirl","hit_wave","hit_crown","hit_wave","hit_whirl","hit_crown"][k-1];
    else if(_cls=="Mage")kind=["","","","","hit_glyph","","","hit_glyph",""][k-1];
    else kind=["","hit_bowfan","hit_bowfan","","hit_bowfan","hit_skyburst","hit_bowfan","hit_bowfan","hit_skyburst"][k-1];
    if(kind=="")return undefined;
    var dur=kind=="hit_pierce" ? .36 : (kind=="hit_cross" ? .34 : ((kind=="hit_storm" || kind=="hit_crown") ? .45 : .26));
    return {kind:kind,x:_x,y:_y,sx:0,sy:0,damage:0,radius:_radius,duration:dur,age:0,ticks:0,angle:_dir,span:_span,k:k};
}
function auto_hit_flourish(_pl,_k,_dir,_radius,_span) {
    if(spell_legacy())return;
    var melee=talent_class_key()=="Sword" || talent_class_key()=="Samurai";
    var tx=(!melee && variable_instance_exists(_pl,"class_target_x")) ? _pl.class_target_x : undefined,ty=(!melee && variable_instance_exists(_pl,"class_target_y")) ? _pl.class_target_y : undefined;
    var f=auto_hit_flourish_fx(talent_class_key(),_k,_pl.x,_pl.y-16,_dir,_radius,_span,tx,ty,weapon_element());if(!is_struct(f))return;
    if(!variable_global_exists("class_effects"))global.class_effects=[];
    if(array_length(global.class_effects)<48)array_push(global.class_effects,f);
}
/// Drawing of the effects of auto_hit_flourish_fx (class_effects_draw). _p: 0..1 over the duration.
function vfx_auto_hit_draw(_f,_p) {
    var x0=_f.x,y0=_f.y,ux=lengthdir_x(1,_f.angle),uy=lengthdir_y(1,_f.angle),nx=-uy,ny=ux,fade=clamp(1-_p,0,1),t=_f.age;
    var gold=make_color_rgb(255,214,140),pale=make_color_rgb(226,240,255),crim=make_color_rgb(255,72,96),white=c_white;
    switch(_f.kind) {
        case "hit_lance": { // Stich: a thin lance of light shooting out
            var len=_f.radius*min(1,_p*4);
            vfx_glow_line(x0,y0,x0+ux*len,y0+uy*len,6,pale,.35*fade);vfx_pixel_line(x0,y0,x0+ux*len,y0+uy*len,1,white,fade);
            for(var s=-1;s<=1;s+=2){var b=len*.55;vfx_pixel_streak(x0+ux*b+nx*s*6,y0+uy*b+ny*s*6,x0+ux*(b+28)+nx*s*6,y0+uy*(b+28)+ny*s*6,pale,.6*fade);}
        } break;
        case "hit_fan": { // Faecher: three arcs one after the other, further out each time
            for(var j=0;j<3;j++){var pj=clamp((_p-j*.12)/.6,0,1);if(pj<=0)continue;var r=_f.radius*(.62+.19*j),head=pj,tail=max(0,pj-.45);
                vfx_crescent(x0,y0,_f.angle-_f.span,_f.angle+_f.span,tail,head,r,3,16,1,gold,.8*fade);vfx_crescent(x0,y0,_f.angle-_f.span,_f.angle+_f.span,tail,head,r,3,16,2,white,fade);}
        } break;
        case "hit_cross": { // Doppelschnitt: two blade trails crossing in front of the figure
            var cx=x0+ux*_f.radius*.5,cy=y0+uy*_f.radius*.5,L=_f.radius*.5;
            for(var j=0;j<2;j++){var pj=clamp((_p-j*.22)/.3,0,1);if(pj<=0)continue;var a=_f.angle+(j==0 ? 55 : -55),dx=lengthdir_x(L,a),dy=lengthdir_y(L,a),sx=cx-dx,sy=cy-dy,ex=lerp(sx,cx+dx,pj),ey=lerp(sy,cy+dy,pj),fj=clamp(1-(_p-j*.22-.3)/.35,0,1);
                vfx_glow_line(sx,sy,ex,ey,9,crim,.35*fj);vfx_pixel_line(sx,sy,ex,ey,3,crim,.85*fj);vfx_pixel_line(sx,sy,ex,ey,1,white,fj);}
            if(_p>.22 && _p<.6){var q=(_p-.22)/.38;for(var s=0;s<10;s++){var a=s*36+vfx_hash(s,round(x0))*20,r=6+q*30;vfx_px(round(cx+lengthdir_x(r,a)),round(cy+lengthdir_y(r,a)),q<.5 ? 2 : 1,s mod 2==0 ? white : gold,1-q);}}
        } break;
        case "hit_pierce": { // Durchstoss: a long lance, a spiral winding along it, a pop at the tip
            var len=_f.radius*min(1,_p*5),tx=x0+ux*len,ty=y0+uy*len;
            vfx_glow_line(x0,y0,tx,ty,12,pale,.3*fade);vfx_pixel_line(x0,y0,tx,ty,3,pale,.8*fade);vfx_pixel_line(x0,y0,tx,ty,1,white,fade);
            for(var d=8;d<len;d+=4){var a=d*7-t*1100,o=lengthdir_x(6,a),front=lengthdir_y(1,a)<0;vfx_px(round(x0+ux*d+nx*o),round(y0+uy*d+ny*o),front ? 2 : 1,front ? white : make_color_rgb(140,190,255),(front ? .9 : .45)*fade);}
            if(_p>.18){var q=clamp((_p-.18)/.5,0,1);vfx_pixel_ring(tx,ty,6+q*26,white,.9*(1-q),t*300,4,2);}
            for(var s=0;s<4;s++){var off=(s-1.5)*7,b=len*(.25+.18*s);vfx_pixel_streak(x0+ux*b+nx*off,y0+uy*b+ny*off,x0+ux*(b+34)+nx*off,y0+uy*(b+34)+ny*off,pale,.55*fade);}
        } break;
        case "hit_storm": { // Faechersturm: five blades fly out over the wide fan, petals scatter
            var r=_f.radius*(.4+.75*_p);
            for(var j=0;j<5;j++){var a=_f.angle-_f.span+j*_f.span*.5;vfx_crescent(x0,y0,a-16,a+16,0,1,r,4,8,1,j mod 2==0 ? crim : gold,.85*fade);vfx_crescent(x0,y0,a-16,a+16,0,1,r,4,8,2,white,fade);}
            for(var s=0;s<14;s++){var a=_f.angle-_f.span+vfx_hash(s,3)*.5*_f.span*2+_f.span,rr=r*(.6+.5*abs(vfx_hash(s,5)));vfx_px(round(x0+lengthdir_x(rr,a)),round(y0+lengthdir_y(rr,a)),2,s mod 3==0 ? crim : gold,.8*fade);}
        } break;
        case "hit_whirl": { // Rundumhieb: the blade runs once around the figure
            var head=min(1,_p*1.6),tail=max(0,_p*1.6-.7),ro=_f.radius*.55;
            vfx_crescent(x0,y0,_f.angle,_f.angle+360,tail,head,ro,ro*.12,36,1,gold,.8*fade);vfx_crescent(x0,y0,_f.angle,_f.angle+360,tail,head,ro,ro*.12,36,2,white,fade);
            for(var s=0;s<12;s++){var a=s*30+t*90;vfx_px(round(x0+lengthdir_x(ro*1.1,a)),round(y0+14+lengthdir_y(ro*.4,a)),2,make_color_rgb(170,150,120),.6*fade);}
        } break;
        case "hit_wave": { // Wellenhieb: a blade wave flies out along the swing
            var d=_f.radius*(.3+1.3*_p);
            vfx_crescent(x0,y0,_f.angle-38,_f.angle+38,0,1,d,6,14,3,gold,.35*fade);vfx_crescent(x0,y0,_f.angle-38,_f.angle+38,0,1,d,5,14,1,gold,.85*fade);vfx_crescent(x0,y0,_f.angle-38,_f.angle+38,0,1,d,5,14,2,white,fade);
        } break;
        case "hit_crown": { // Sturmfinale: golden rays and an expanding circle
            for(var s=0;s<8;s++){var a=s*45+t*60,r=_f.radius*(.5+.8*_p);vfx_pixel_streak(x0+lengthdir_x(r*.4,a),y0+lengthdir_y(r*.4,a),x0+lengthdir_x(r,a),y0+lengthdir_y(r,a),gold,.85*fade);}
            vfx_crescent(x0,y0,0,360,0,1,_f.radius*(.3+.9*_p),4,36,2,white,.7*fade);
        } break;
        case "hit_glyph": { // Sternenfaecher: a glyph of three points turning at the staff
            var gx=x0+ux*24,gy=y0-4+uy*24,pal=vfx_palette(4),r=10+6*_p;
            for(var j=0;j<3;j++){var a=j*120+t*360,b=a+120;vfx_pixel_line(gx+lengthdir_x(r,a),gy+lengthdir_y(r,a),gx+lengthdir_x(r,b),gy+lengthdir_y(r,b),1,pal[2],fade);vfx_px(round(gx+lengthdir_x(r,a))-1,round(gy+lengthdir_y(r,a))-1,3,pal[1],fade);}
        } break;
        case "hit_bowfan": { // Dreier-, Fuenfer-, Siebenerschuss: one streak of wind per arrow at the bow
            var n=_f.k==2 ? 3 : (_f.k==3 ? 5 : 7),spread=_f.k==5 ? 9 : 8,pal=vfx_palette(6);
            for(var j=0;j<n;j++){var a=_f.angle+(j-(n-1)*.5)*spread,r0=14+30*_p,r1=r0+22;vfx_pixel_streak(x0+lengthdir_x(r0,a),y0+lengthdir_y(r0,a),x0+lengthdir_x(r1,a),y0+lengthdir_y(r1,a),j mod 2==0 ? pal[2] : pal[1],.85*fade);}
            vfx_crescent(x0,y0,_f.angle-(n-1)*.5*spread-6,_f.angle+(n-1)*.5*spread+6,0,1,16+20*_p,3,10,2,pal[2],.6*fade);
        } break;
        case "hit_skyburst": { // Sturmhagel: arrows shot up into the sky
            var pal=vfx_palette(6);
            for(var j=0;j<7;j++){var xo=(j-3)*5,h=20+_p*160;vfx_pixel_streak(x0+xo,y0-h+18,x0+xo+2,y0-h,j mod 2==0 ? pal[2] : white,.9*fade);}
        } break;
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
function master_slash_draw() {
    if(!instance_exists(owner))return;
    var progress=clamp(1-lifetime/max(1,total_lifetime),0,1),rim=undefined;
    // the reach crescent was the placeholder until the user's slash graphics: a board shows the hit alone (03.12.2026)
    if(!variable_instance_exists(id,"board") || !board)vfx_slash_reach(x,y,direction,hit_half_angle,hit_radius,progress,combo_stage);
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
