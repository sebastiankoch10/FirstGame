/// Shared attack looks of every boss and miniboss (paths merged 27.11., docs/Systeme/Bosse.md): ONE place for how a
/// bv2 hazard announces itself (warning), how it looks while it hits (active) and what sound and light its ignition has.
/// bv2_hazards_draw and bv2_hazards_step call these first; returning false keeps the look by element (telegraph_draw
/// with hz_auto_look, hz_act_auto, vfx_beam_stream) or the generic ignition light. Hit test, clock and geometry stay in boss_hazards_v2.
/// Hazard fields used here (all optional): col (colour override), warn_g (warning shape when it differs from the hit
/// shape, e.g. the full extent of an expanding ring), ring_fn/ring_origin (expanding ring, see hz_ring_at), src_x/src_y
/// (where a lobbed projectile starts), enc (part of the running encounter attack), marker (announcement only).

/// Expanding ring of a hazard at active time _t (seconds since activation): the one geometry for hit test, picture and
/// the boss suite's oracle. Dragon slam and vortex use dragon_ring_geometry (unchanged formula).
function hz_ring_at(_h,_t) {return dragon_ring_geometry(_h.ring_fn,_h.ring_origin,clamp(_t,0,_h.active),_h.active);}

function hz_look_warning(_h,_col) {
    var k=_h.kind,g=_h.g;
    if(dragon3d_owns(_h))return true; // the dragon's attacks as 3D bodies (scripts/dragon3d, Boss-Design E2a)
    if(k=="env_thorns" || k=="mini_thorns"){telegraph_draw(g,_col,5,"thorns");return true;} // environment (world progression) and thorn keeper: roots creep, thorns sprout
    if(k=="forest_fairy" || k=="forest_wisp"){telegraph_draw(g,_col,k=="forest_fairy" ? 6 : 2,"flames");return true;} // forest enemies: motes of their light gather in the circle
    if(k=="mini_cast"){hz_pre_cast(_h,_col);return true;} // a bullet fan gathers at the caster, no sector on the ground
    if(k=="elite_slam"){telegraph_draw(g,_col,5);telegraph_draw(g,_col,5,"shadow");return true;} // the full warning, in it the shadow of the leaping elite grows (user 08.12.2026: clearer)
    if(k=="dragon_twister"){hzd_twister_warning(_h);return true;} // a small funnel forms where the tornado will rise
    if(k=="dragon_slam"){hzd_slam_warning(_h);return true;} // no circle: dust gathers at the dragon's feet (user 02.12.2026)
    // dragon (pilot): the attack is the warning - precursors instead of a marker (hz_pre_render)
    if(string_pos("dragon_",k)==1){var look=hz_dragon_look(_h);if(look!=""){
        var w=g;if(variable_struct_exists(_h,"warn_g")){w=_h.warn_g;w.elapsed=_h.age;w.duration=_h.warning;w.height=_h.height;}
        var ex=variable_struct_exists(_h,"sweep_from") ? {from:_h.sweep_from,to:_h.sweep_to} : undefined;
        telegraph_draw(w,_col,1,look,ex);return true;}}
    if(variable_struct_exists(_h,"warn_g")){var w=_h.warn_g;w.elapsed=_h.age;w.duration=_h.warning;telegraph_draw(w,_col,hz_element_of(k));return true;}
    if(k=="mini_lob") {
        telegraph_draw(g,_col,1,"shadow"); // the shadow of the lobbed shot grows on its landing circle
        hz_lob_ball(_h);return true;
    }
    return bc_hazard_telegraph(_h,_col);
}
/// The lobbed shot of a miniboss in flight with its small shadow (the attack itself, drawn also with warnings off).
function hz_lob_ball(_h) {
    var g=_h.g,p=clamp(_h.age/max(.001,_h.warning),0,1),xx=lerp(_h.src_x,g.x,p),gy=lerp(_h.src_y,g.y,p),hh=sin(p*pi)*125;
    draw_set_alpha(.5);draw_set_color(c_black);draw_ellipse(xx-11,gy-4,xx+11,gy+4,false);
    var vx=_h.g.x-_h.src_x,vy=(_h.g.y-_h.src_y)-125*pi*cos(p*pi);draw_set_alpha(1);
    tech_flug_draw(xx,gy-hh,1,0,point_direction(0,0,vx,vy),_h.age); // K46 Flug along the arc (enemy fire)
}
function hz_look_active(_h,_age,_col) {
    var k=_h.kind,g=_h.g;
    if(dragon3d_owns(_h))return true; // drawn as 3D bodies (scripts/dragon3d)
    if(string_pos("dragon_",k)==1 && hz_dragon_active(_h,_age))return true; // the attack itself (hz_act_*)
    if(k=="env_thorns" || k=="mini_thorns"){hz_act_thorns(g,_age,_h.active,round(g.x*.37+g.y*.71));return true;}
    if(k=="forest_fairy" || k=="forest_wisp")return true; // the burst is the effect picture of the enemy (forest_fx_add)
    // the twins' fire-and-ice ring: darkened ground under the band of the technique book, fire on the left half, ice on the
    // right (K46, second delivery; it was a row of flame caps)
    if(k=="twins_ring" && tech_sprite("ring_band","k")>=0){var gk=hz_act_fade(_age,_h.active);geo_fill(g,merge_color(vfx_palette(1)[0],c_black,.72),gk*.34);hz_act_fire_sea(g,_age,_h.active,round(g.x*.37+g.y*.71),false,false,.4); // the ground burns (it carries the sides of the ring)
        hz_band_ring(g,1,0,_age,_h.active,90,270);hz_band_ring(g,2,0,_age,_h.active,270,450);draw_set_alpha(1);return true;}
    // the twins' ring novas: their element over the ring as before, on it the ring band of the technique book in its drawn
    // size, fire and ice halves for the double nova (06.12.2026; it was the nova ring at twice its size in the safe middle)
    if((k=="twins_fire_nova" || k=="twins_dual_nova") && tech_sprite("ring_band","k")>=0){
        hz_act_auto(g,hz_element_of(k),_age,_h.active,round(g.x*.37+g.y*.71));
        if(k=="twins_dual_nova"){hz_band_ring(g,1,1,_age,_h.active,90,270);hz_band_ring(g,2,1,_age,_h.active,270,450);}else hz_band_ring(g,1,1,_age,_h.active);
        draw_set_alpha(1);return true;}
    // the mud wave rolls as the travelling front of the technique book (K46, second delivery; it was a flat band)
    if(k=="swamp_wave" && variable_struct_exists(_h,"wave_angle") && tech_sprite("front_seite","k")>=0){
        tech_front_draw(g.x+lengthdir_x(g.radius*.5,_h.wave_angle),g.y+lengthdir_y(g.radius*.5,_h.wave_angle),_h.wave_angle,_h.wave_width,5,1,_age,_h.active,hz_act_fade(_age,_h.active),1,make_color_rgb(196,184,170));return true;} // mud: the earth ramp a step darker
    if(k=="mini_charge")return true; // the rushing body is the picture
    // the twins' fly-through lanes and their burning trails: the lane look plus a Glutwind over the whole lane (02.12.2026)
    if(string_pos("twins_strafe_",k)==1 || string_pos("twins_trail_",k)==1){bc_hazard_active_draw(_h,_age,_col);hzd_lane_wind(g,_age,_h.active,string_pos("ice",k)>0 ? 2 : 1,round(g.x*.37+g.y*.71),string_pos("twins_trail_",k)==1);return true;}
    if(k=="mini_lob"){hz_act_auto(g,1,_age,_h.active,round(g.x*.37+g.y*.71));draw_set_alpha(1);draw_set_color(c_white);return true;} // the shot bursts into fire (the impact of the technique book, hz_tech_activate)
    if(k=="mini_lightning") { // the bolt strikes, the ground crackles over exactly the hit circle
        hz_act_auto(g,3,_age,_h.active,round(g.x*.37+g.y*.71));
        var fade=1-clamp(_age/(_h.active+.28),0,1),lp=vfx_palette(3),bx=[g.x-6,g.x+8,g.x-7,g.x],by=[g.y-145,g.y-83,g.y-46,g.y];
        gpu_set_blendmode(bm_add);hz_soft_glow(g.x,g.y-4,g.radius*1.2,lp[1],fade*.6);gpu_set_blendmode(bm_normal); // its light on the ground
        for(var s=0;s<3;s++){vfx_pixel_line(bx[s],by[s],bx[s+1],by[s+1],5,lp[0],fade*.7);vfx_pixel_line(bx[s],by[s],bx[s+1],by[s+1],3,lp[1],fade);vfx_pixel_line(bx[s],by[s],bx[s+1],by[s+1],1,lp[2],fade);}
        draw_set_alpha(1);draw_set_color(c_white);return true;
    }
    return bc_hazard_active_draw(_h,_age,_col);
}
/// Ignition (first active frame): sounds and light of the attack. True = handled (no generic light).
function hz_look_activate(_h) {
    var k=_h.kind,g=_h.g,o=_h.owner;
    if(string_pos("hydra_",k)==1)return true; // the hydra's bodies, sounds and light come from its own events (scripts/hydra_attacks)
    hz_look_impact_fx(_h);
    if(variable_struct_exists(_h,"enc") && (k=="dragon_meteor" || k=="dragon_magma")) {
        // one eruption sound and one flash per attack frame; further fields of that frame only glow (several flashes at
        // once washed out the screen, recording 27.11.)
        if(!variable_instance_exists(o,"enc_sfx_at") || o.enc_sfx_at!=o.v2_clock){fg_sfx(k=="dragon_meteor" ? "dragon_meteor" : "dragon_magma");o.enc_sfx_at=o.v2_clock;light_flash(g.x,g.y,min(300,g.radius*1.6+40),style_ramp(1,1)[2],.7,.3,.02);}
        else light_pulse(g.x,g.y,220,style_ramp(1,1)[2],.6,.25);
        if(dragon3d_owns(_h))return true; // a 3D body shows the eruption (scripts/dragon3d): no painted tornado or impact
        if(k=="dragon_magma")hzd_spawn(o,g.x,g.y,g.radius,_h.active,round(g.x*.37+g.y*.71)+round(g.radius)); // fire tornado (scripts/hazard_depth)
        // the impact of the technique book in the damage frame (K46 Block 4): Stufe 6, enemy fire
        tech_fx_add("einschlag",g.x,g.y,1,1,.55,2,tech_fill("einschlag",1,g.radius),1,0,1);
        return true;
    }
    switch(k) {
        case "mini_charge":fg_sfx("dragon_slam");return true;
        case "mini_thorns":case "env_thorns":{fg_sfx("swamp_1");repeat(fxp_n(8)){var a=vfx_random(360);fxp_add(g.x+lengthdir_x(vfx_random(g.radius),a),g.y+lengthdir_y(vfx_random(g.radius),a),lengthdir_x(40,a),-vfx_random_range(20,50),vfx_random_range(.4,.7),5,vfx_choose(3,4),FXP_PUFF,FXP_LIT,-6,2,.2,.7);}return true;}
        case "dragon_slam":{fg_sfx("dragon_slam");var so=_h.ring_origin;if(dragon3d_owns(_h))return true; // Bodeneinschlag: impact of the technique book in earth with its dust ring (K46); in 3D a body (scripts/dragon3d)
            tech_fx_add("einschlag",so.x,so.y,5,1,.55,2,2,1,0,1);tech_fx_add("staubkranz",so.x,so.y,5,0,.7,2,1,1,0,1);return true;}
        case "dragon_twister":return true; // the fire whirl's own sound plays at the release
        case "dragon_vortex":fg_sfx("dragon_vortex");return true;
        case "dragon_arc":case "dragon_bite":case "dragon_tail":case "dragon_beam_line":return true; // the breath/strike light comes from the dragon's state change
        // the passes of the Feuerstrahl ignite with a soft pool on the beam in front of the mouth (K46, 04.12.2026: they
        // fell through to the generic big flash at the mouth, radius 420 with glare, and lit the whole dragon white-yellow)
        case "dragon_beam":light_pulse(g.x+lengthdir_x(260,g.angle),g.y+lengthdir_y(260,g.angle),240,style_ramp(1,1)[2],.6,.25);return true;
        case "dragon_burn_cell":return true; // the impact before it already flashed
        // the twins' ice nova runs out as the nova ring of the technique book (K46, second delivery); its light stays generic
        case "twins_ice_nova":tech_fx_add("ring_nova",g.x,g.y,2,1,.6,2,1,1,0,1);return false; // the nova ring in its drawn size (06.12.2026; twice until then); the two ring novas carry the ring band while they hit (hz_look_active)
        case "dragon_meteor_cell":{var vr=combat_view_rect(),vx=(vr.left+vr.right)*.5,vy=(vr.top+vr.bottom)*.5;fg_sfx("dragon_meteor");light_flash(vx,vy,420,style_ramp(1,1)[2],.7,.3,.02);fx_shock(vx,vy,260,3,.3);return true;}
        case "dragon_cone":case "dragon_fire_ring":case "dragon_meteor_ring":case "dragon_magma_cell":{
            if(k=="dragon_fire_ring" && (!variable_instance_exists(o,"enc_sfx_at") || o.enc_sfx_at!=o.v2_clock)){o.enc_sfx_at=o.v2_clock;fg_sfx("dragon_wall");} // one crackle per ring (the cue of the former labyrinth)
            // one soft light per attack frame: three cones igniting together flashed the screen white (visual-qa 27.11.)
            if(!variable_instance_exists(o,"enc_light_at") || o.enc_light_at!=o.v2_clock){o.enc_light_at=o.v2_clock;var cx=g.x,cy=g.y;if(g.shape=="sector"){cx+=lengthdir_x(min(g.radius,500)*.4,g.angle);cy+=lengthdir_y(min(g.radius,500)*.4,g.angle);}light_pulse(cx,cy,320,style_ramp(1,1)[2],.8,.3);}
            return true;
        }
        case "mini_lightning":fg_sfx("lightning");light_pulse(g.x,g.y,700,style_ramp(3,1)[1],1.5,.32);return true;
        case "mini_lob":fg_sfx("explosion");light_pulse(g.x,g.y,390,style_ramp(1,1)[2],1.5,.32);return true;
    }
    return false;
}
/// The technique book on the strikes of every boss (K46, Techniken & Farben 5.5): a short strike on a circle shows the
/// impact of Codex in its element in the damage frame (Stufe 1 for minibosses and elites, Stufe 6 for main bosses),
/// earth adds the dust ring. Not for the dragon (its own ignitions), rings, cells, closing waves, the environment and the
/// forest enemies (their own effect pictures). At most six impacts per boss and attack frame.
function hz_tech_activate(_h) {
    var k=_h.kind,g=_h.g,o=_h.owner;
    if(!is_string(k) || string_pos("dragon_",k)==1 || string_pos("hydra_",k)==1 || string_pos("env_",k)==1 || string_pos("forest_",k)==1 || k=="mini_charge" || string_pos("_nova",k)>0)return; // novas: their ring (hz_look_activate)
    if(g.shape!="circle" || variable_struct_exists(_h,"cell") || variable_struct_exists(_h,"closing") || variable_struct_exists(_h,"ring_fn") || _h.expand_from>=0)return;
    if(g.radius<16 || g.radius>260 || _h.active>1.2)return;
    if(instance_exists(o)){if(!variable_instance_exists(o,"tech_at") || o.tech_at!=o.v2_clock){o.tech_at=o.v2_clock;o.tech_n=0;}if(o.tech_n>=6)return;o.tech_n++;}
    var el=hz_element_of(k),row=(string_pos("mini_",k)==1 || string_pos("elite_",k)==1) ? 0 : 1;
    tech_fx_add("einschlag",g.x,g.y,el,row,.55,2,tech_fill("einschlag",row,g.radius),1,0,1);
    if(el==5)tech_fx_add("staubkranz",g.x,g.y,5,0,.6,2,1,1,0,1);
}
/// The ring band of the technique book on a ring hazard (Techniken & Farben 2.6, second delivery): the band stands on the
/// inner edge, the wall that faces the open middle; it rises in .15 s and sinks with the hazard (hz_act_fade), leaves the
/// gap of a ring free and is limited to _a0.._a1 (the twins' ring: fire on one half, ice on the other). False when the
/// sheet is missing (the caller keeps its old look).
function hz_band_ring(_g,_el,_row,_age,_active,_a0=0,_a1=360) {
    if(tech_sprite("ring_band","k")<0 && tech_sprite("ring_band","f")<0)return false;
    var k=hz_act_fade(_age,_active)*clamp(_age/.15,0,1);if(k<=0)return true;
    var r0=geo_inner(_g),bw=_g.radius-r0,arc=geo_arc(_g),b0=_a0,b1=_a1;
    if(arc[1]<360 && _a1-_a0>=360){b0=arc[0];b1=arc[0]+arc[1];} // a ring with a gap: only its covered arc
    tech_band_ring("ring_band",_g.x,_g.y,r0+min(18,bw*.3),_el,_row,_age,k,1,b0,b1);
    return true;
}
/// Falling bodies (Fall, Techniken & Farben 2.4): meteors of the dragon and the twins, the ice rain, start the fall of the
/// technique book so its damage column meets the impact (the warning pictures are off since 03.12.2026, the fall shows
/// what comes from above).
function hz_tech_pre(_h) {
    var k=_h.kind;
    if(_h.activated || variable_struct_exists(_h,"tech_pre") || !is_string(k))return;
    if(k!="dragon_meteor" && k!="twins_meteor" && k!="twins_ice_rain")return;
    if(dragon3d_owns(_h))return; // the dragon's meteor falls as a 3D body (scripts/dragon3d)
    if(_h.age<_h.warning-tech_fx_lead(.6))return;
    _h.tech_pre=true;var row=k=="dragon_meteor" ? 1 : 0;
    tech_fx_add("fall",_h.g.x,_h.g.y,hz_element_of(k),row,.6,0,tech_fill("fall",row,_h.g.radius),1,0,1);
}
/// Lasting ice and earth areas (Flaeche, Techniken & Farben 2.5): the field sheet of Codex loops at a few points inside
/// the hit shape on a darkened ground instead of flat drawn shards; count from the area, phases offset.
function hz_act_field(_g,_age,_seed,_el,_k) {
    var vg=hz_vis_g(_g),w=tech_width("flaeche",0),v=combat_view_rect();
    geo_fill(_g,merge_color(vfx_palette(_el)[0],c_black,.72),_k*.34); // darkened ground under the field (never a bright sheet)
    var n=clamp(round(geo_area(vg)/(w*w*.55)),1,8);
    for(var i=0;i<n;i++) {
        var pt=i==0 ? geo_sample(vg,_g.shape=="circle" ? 0 : .5,.5) : geo_sample(vg,.15+.8*(vfx_hash(i,_seed+91)*.5+.5),vfx_hash(i,_seed+93)*.5+.5);
        if(pt.x<v.left-80 || pt.x>v.right+80 || pt.y<v.top-20 || pt.y>v.bottom+100 || !telegraph_contains(_g,pt.x,pt.y))continue;
        tech_loop_draw("flaeche",pt.x,pt.y-20,_el,0,_age*1.1+i*.37,_k,1);
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Remove the hazards of the running encounter attack of _b (e.g. the boss repositions mid-attack); pattern hazards stay.
function bv2_clear_enc(_b) {
    if(!variable_global_exists("bv2_hazards"))return;
    for(var i=array_length(global.bv2_hazards)-1;i>=0;i--){var h=global.bv2_hazards[i];if(h.owner==_b && variable_struct_exists(h,"enc"))array_delete(global.bv2_hazards,i,1);}
}
/// Hit cadence of a hazard: _interval seconds between hits while active, or once.
function bv2_cadence(_h,_interval,_once) {if(is_struct(_h)){_h.interval=_interval;_h.hit_once=_once;}return _h;}

/// Impact particles of the dragon's attacks on ignition (HD-2D attack structure: core, sparks, shock ring, dust).
/// Visual only; budgets follow "Effektqualitaet" (fxp_n). Cells of a field-wide board burst in at most 8 visible cells.
function hz_look_impact_fx(_h) {
    if(string_pos("dragon_",_h.kind)!=1)return;
    var k=_h.kind,g=_h.g;
    if(dragon3d_owns(_h)){ // 3D bodies (scripts/dragon3d): no pixel particles; the shock in the air stays (render_fx)
        if(k=="dragon_slam")fx_shock(_h.ring_origin.x,_h.ring_origin.y,330,3.5,.45);else if(k=="dragon_arc")fx_shock(g.x,g.y,60,2,.25);
        else if(k=="dragon_bite" || k=="dragon_tail")fx_shock(g.x+lengthdir_x(g.radius*.5,g.angle),g.y+lengthdir_y(g.radius*.5,g.angle),70,2,.2);
        return;}
    switch(k) {
        case "dragon_arc":case "dragon_cone":{
            repeat(fxp_n(k=="dragon_arc" ? 14 : 6)){var pt=geo_sample(g,vfx_random(1),vfx_random(1));fxp_add(pt.x,pt.y,vfx_random_range(-20,20),-vfx_random_range(40,110),vfx_random_range(.3,.6),1,vfx_choose(1,2),FXP_EMBER,FXP_EMIT,-60,2,0);}
            fx_shock(g.x,g.y,60,2,.25);
        }break;
        case "dragon_magma":case "dragon_meteor":fxp_impact(g.x,g.y,1,k=="dragon_meteor" ? .6 : .5,1);break;
        case "dragon_magma_cell":case "dragon_meteor_cell":{var cells=geo_checker_cells(g),c=g.radius;for(var i=0;i<min(k=="dragon_meteor_cell" ? 14 : 8,array_length(cells));i++){var j=k=="dragon_meteor_cell" ? i : floor(vfx_random(array_length(cells)));fxp_impact(cells[j][0]+c*.5,cells[j][1]+c*.5,1,k=="dragon_meteor_cell" ? .5 : .3,1);}}break;
        case "dragon_slam":{
            var o=_h.ring_origin;fx_shock(o.x,o.y,330,3.5,.45);
            repeat(fxp_n(16)){var a=vfx_random(360);fxp_add(o.x+lengthdir_x(40,a),o.y+lengthdir_y(20,a),lengthdir_x(160,a),lengthdir_y(70,a)-10,vfx_random_range(.5,.9),5,vfx_choose(4,5,6),FXP_PUFF,FXP_LIT,-8,1.8,.2,.8);}
        }break;
        case "dragon_vortex":{var o=_h.ring_origin;repeat(fxp_n(18)){var a=vfx_random(360),r=vfx_random_range(100,300);fxp_add(o.x+lengthdir_x(r,a),o.y+lengthdir_y(r,a),lengthdir_x(120,a+90),lengthdir_y(120,a+90),vfx_random_range(.3,.6),1,1,FXP_EMBER,FXP_EMIT,-30,1.5,0);}}break;
        case "dragon_bite":case "dragon_tail":{
            repeat(fxp_n(8)){var pt=geo_sample(g,vfx_random(1),vfx_random(1));fxp_add(pt.x,pt.y,vfx_random_range(-30,30),-vfx_random_range(10,30),vfx_random_range(.4,.7),5,vfx_choose(3,4),FXP_PUFF,FXP_LIT,-6,2,.2,.7);}
            fx_shock(g.x+lengthdir_x(g.radius*.5,g.angle),g.y+lengthdir_y(g.radius*.5,g.angle),70,2,.2);
        }break;
        case "dragon_fire_ring":case "dragon_meteor_ring":{repeat(fxp_n(10)){var pt=geo_sample(g,vfx_random(1),vfx_random(1));fxp_add(pt.x,pt.y,0,-vfx_random_range(40,90),vfx_random_range(.3,.5),1,1,FXP_EMBER,FXP_EMIT,-50,2,0);}}break;
    }
}

// ---------------- "Die Attacke ist die Warnung" (Leitbild G19, Kampf & Begegnungen 5.0, Boss-Design B2) ----------------
/// Precursors: the attack announces itself with its own elements, which build up exactly inside the hit shape and
/// intensify until they trigger (flames sprout and flicker, magma cracks glow, a meteor falls with its shadow, the ground
/// quakes, dust is kicked up, embers race along the lane a beam will ignite). Fairness:
///   - form = hit area: every element is sampled inside the shape and its boundary is lined with elements;
///   - same clock as the hit (p = elapsed / duration of the hazard), so lead time and trigger are unchanged;
///   - drawn on the readability layer (telegraph_flush): crisp, never post-processed, soonest mechanic on top, later ones
///     dimmed; the glow comes from the world light (hz_pre_lights, post-processed);
///   - height reads from the elements: ground attacks stay flat (cracks, low flames, dust), "all" attacks rise above figure
///     height (tall flames, falling rock), "high" attacks float at body height (embers in the air).
/// Pilot: the dragon (hz_dragon_look). Since 30.11.2026 every enemy attack is announced this way (hz_auto_look); the
/// marker renderer is gone.

/// Look of a dragon hazard kind ("" = the precursor of its element and shape, hz_auto_look).
function hz_dragon_look(_h) {
    switch(_h.kind) {
        case "dragon_arc":case "dragon_cone":case "dragon_fire_ring":return "flames";
        case "dragon_meteor_ring":return _h.g.shape=="ring" ? "flames" : "meteor";
        case "dragon_beam":case "dragon_beam_line":return "lane";
        case "dragon_magma":case "dragon_magma_cell":return "magma";
        case "dragon_meteor_cell":return "meteorfield"; // board of meteors (order 28.11.); its burning follow-up dragon_burn_cell is quiet
        case "dragon_meteor":return "meteor";
        case "dragon_slam":return "quake";
        case "dragon_vortex":return "swirl";
        case "dragon_bite":case "dragon_tail":return "dust";
    }
    return "";
}
/// Boundary points of a shape, inset by 2 px, every _step px (only those inside the view).
function hz_pre_edge_pts(_g,_step) {
    var out=[],v=combat_view_rect(),m=8;
    if(geo_is_checker(_g)) {
        var cells=geo_checker_cells(_g),c=_g.radius,w=c-5;
        for(var i=0;i<array_length(cells);i++){var x0=cells[i][0]+2,y0=cells[i][1]+2;for(var d=0;d<w;d+=_step)array_push(out,[x0+d,y0],[x0+w,y0+d],[x0+w-d,y0+w],[x0,y0+w-d]);}
        return out;
    }
    if(geo_is_line(_g)) {
        var hw=_g.width*.5-2,len=fx_beam_visible_len(_g.x,_g.y,_g.angle,_g.radius);
        for(var d=4;d<len;d+=_step)for(var s=-1;s<=1;s+=2){var px=_g.x+lengthdir_x(d,_g.angle)+lengthdir_x(hw*s,_g.angle+90),py=_g.y+lengthdir_y(d,_g.angle)+lengthdir_y(hw*s,_g.angle+90);if(px>v.left-m && px<v.right+m && py>v.top-m && py<v.bottom+m)array_push(out,[px,py]);}
        return out;
    }
    var arc=geo_arc(_g),r=_g.radius-2,r0=geo_inner(_g),n=max(6,round(arc[1]*pi/180*r/_step));
    for(var i=0;i<=n;i++){var a=arc[0]+arc[1]*i/n,px=_g.x+lengthdir_x(r,a),py=_g.y+lengthdir_y(r,a);if(px>v.left-m && px<v.right+m && py>v.top-m && py<v.bottom+m)array_push(out,[px,py]);}
    if(r0>4){var k=max(6,round(arc[1]*pi/180*r0/_step));for(var i=0;i<=k;i++){var a=arc[0]+arc[1]*i/k;array_push(out,[_g.x+lengthdir_x(r0+2,a),_g.y+lengthdir_y(r0+2,a)]);}}
    if(arc[1]<360)for(var s=0;s<2;s++){var a=arc[0]+arc[1]*s+(s==0 ? 1 : -1)*min(3,arc[1]*.1);for(var d=r0+4;d<r;d+=_step)array_push(out,[_g.x+lengthdir_x(d,a),_g.y+lengthdir_y(d,a)]);}
    return out;
}
/// One precursor element at (px,py). _h: stable hash 0..1, _tall: rises above figure height ("all").
function hz_pre_sprout(_px,_py,_kind,_el,_p,_k,_h,_t,_tall) {
    // per-frame budget (telegraph_flush): later mechanics draw from their own small pool, the next one keeps its elements
    if((_px>global.hz_brl && _px<global.hz_brr && _py>global.hz_brt && _py<global.hz_brb) || (_px>global.hz_prl && _px<global.hz_prr && _py>global.hz_prt && _py<global.hz_prb))return; // dragon body / player figure
    if(global.hz_pre_later){if(global.hz_pre_left_late<=0)return;global.hz_pre_left_late--;}else{if(global.hz_pre_left<=0)return;global.hz_pre_left--;}
    var pal=vfx_palette(_el),x0=round(_px),y0=round(_py),late=clamp((_p-.7)/.3,0,1);
    if(late>0 && (floor(_t*24+_h*7) mod 2)==0)x0+=_h>.5 ? 1 : -1; // it trembles just before it triggers
    switch(_kind) {
        case "flame":{
            var hgt=max(2,round((2+(_tall ? 11 : 6)*_p)*(.55+.45*_h)+sin(_t*17+_h*20)*(1+_p)));
            draw_set_alpha(_k*(.55+.45*_p));draw_set_color(pal[0]);draw_rectangle(x0-1,y0,x0+1,y0,false);
            draw_set_color(pal[1]);draw_rectangle(x0,y0-hgt+1,x0+1,y0-1,false);
            draw_set_alpha(_k*(.7+.3*_p));draw_set_color(late>.5 ? c_white : pal[2]);draw_rectangle(x0,y0-hgt,x0,y0-hgt+1,false);
        }break;
        case "bubble":{
            var ph=frac(_t*(.8+_h)+_h),s=ph<.7 ? 1 : 2;
            draw_set_alpha(_k*(.35+.65*_p)*(ph<.85 ? 1 : (1-ph)/.15));draw_set_color(ph<.5 ? pal[1] : pal[2]);draw_rectangle(x0,y0,x0+s-1,y0+s-1,false);
        }break;
        case "pebble":{
            var hop=round(abs(sin(_t*11+_h*30))*(1+3*late)*_p);
            draw_set_alpha(_k*(.55+.45*_p));draw_set_color(make_color_rgb(40,32,26));draw_rectangle(x0,y0+1,x0+1,y0+1,false);
            draw_set_color(make_color_rgb(112,96,78));draw_rectangle(x0,y0-hop-1,x0+1,y0-hop+(_h>.6 ? 0 : -1),false);draw_set_color(make_color_rgb(176,156,124));draw_point(x0,y0-hop-1);
        }break;
        case "dust":{
            var rise=round(frac(_t*(1+_h)+_h)*(2+4*_p));
            draw_set_alpha(_k*(.3+.6*_p)*(1-frac(_t*(1+_h)+_h)*.6));draw_set_color(merge_color(make_color_rgb(150,128,98),make_color_rgb(220,200,160),_h));
            draw_rectangle(x0,y0-rise,x0+(_p>.4 ? 1 : 0),y0-rise,false);
        }break;
        case "blob":{ // poison: a bubble that swells out of the ground and bursts
            var ph=frac(_t*(.7+.6*_h)+_h),r=1+round((1+2*_p)*ph),a=_k*(.55+.45*_p)*(ph<.85 ? 1 : (1-ph)/.15);
            draw_set_alpha(a*.8);draw_set_color(pal[0]);draw_circle(x0,y0,r+1,false);
            draw_set_alpha(a);draw_set_color(ph<.6 ? pal[1] : pal[2]);draw_circle(x0,y0,r,ph>.8);
            if(ph<=.8){draw_set_color(pal[2]);draw_point(x0-1,y0-1);}
        }break;
        case "crystal":{ // ice: a small shard that grows out of the ground
            var hgt=max(2,round((2+(_tall ? 12 : 8)*_p)*(.5+.5*_h)));
            draw_set_alpha(_k*(.6+.4*_p));draw_set_color(pal[0]);draw_rectangle(x0-1,y0-hgt+2,x0+1,y0,false);
            draw_set_color(pal[1]);draw_rectangle(x0,y0-hgt+1,x0,y0-1,false);
            draw_set_color(late>.5 ? c_white : pal[2]);draw_point(x0,y0-hgt);
        }break;
        case "spark":{ // lightning: a short arc that jumps and is gone
            var tick=floor(_t*14+_h*9),on=(vfx_hash(tick,round(_h*997))*.5+.5)<.35+.5*_p;
            if(on){var dx=round(vfx_hash(tick,7)*3),dy=round(2+3*_p);
                draw_set_alpha(_k*(.6+.4*_p));draw_set_color(pal[1]);draw_line(x0,y0,x0+dx,y0-dy);draw_set_color(late>.5 ? c_white : pal[2]);draw_line(x0+dx,y0-dy,x0+dx-round(vfx_hash(tick,11)*3),y0-dy*2);}
        }break;
        case "thorn":{ // a thorn that pushes out of the ground and grows until the burst
            var hgt=max(2,round((2+10*_p)*(.5+.5*_h)));
            draw_set_alpha(_k*(.7+.3*_p));draw_set_color(make_color_rgb(30,20,16));draw_rectangle(x0-2,y0-hgt,x0+1,y0,false);
            draw_set_color(make_color_rgb(186,160,120));draw_rectangle(x0-1,y0-hgt+1,x0,y0-1,false);
            draw_set_color(make_color_rgb(236,222,190));draw_point(x0-1,y0-hgt);
        }break;
        default:{ // ember: a flickering point of the element at body height for "high" attacks
            draw_set_alpha(_k*(.5+.5*_p)*(.65+.35*sin(_t*23+_h*40)));draw_set_color(_h>.5 ? pal[1] : pal[2]);draw_rectangle(x0,y0,x0+1,y0+(_p>.5 ? 1 : 0),false);
        }break;
    }
}
/// Elements spread over the area (area-uniform, stable positions) plus a lined boundary.
function hz_pre_field(_g,_kind,_el,_p,_k,_seed,_t,_tall,_dens=260,_edge=8) {
    var q=vfx_quality(),n=clamp(round(geo_area(_g)/_dens*(q==0 ? .5 : (q==1 ? .75 : 1))),8,260),v=combat_view_rect();
    var grow=.6+.4*_p; // most elements from the start (lead time readable, visual-qa 27.11.), the rest toward the trigger
    for(var i=0;i<n;i++) {
        var h1=vfx_hash(i,_seed+1)*.5+.5;if(h1>grow)continue;
        var pt=geo_sample(_g,frac(h1*7.31),vfx_hash(i,_seed+5)*.5+.5);
        if(pt.x<v.left-10 || pt.x>v.right+10 || pt.y<v.top-10 || pt.y>v.bottom+14)continue;
        if(!telegraph_contains(_g,pt.x,pt.y))continue;
        hz_pre_sprout(pt.x,pt.y,_kind,_el,_p,_k,vfx_hash(i,_seed+9)*.5+.5,_t,_tall);
    }
    // the boundary as a fringe of elements, irregular (jittered inward, some missing), not as a dotted line
    var e=(_edge>0 && _g.shape!="ring") ? hz_pre_edge_pts(_g,_edge) : [];
    for(var i=0;i<array_length(e);i++){var h=vfx_hash(i,_seed+13)*.5+.5,h2=vfx_hash(i,_seed+17)*.5+.5;if(h2<.22)continue;
        var px=e[i][0]+(h-.5)*12,py=e[i][1]+(h2-.5)*12;if(!telegraph_contains(_g,px,py)){px=e[i][0];py=e[i][1];}
        hz_pre_sprout(px,py,_kind,_el,_p,_k*.9,h,_t,_tall);}
}
/// Fire swirling around inside a ring band (vortex): embers circling on several radii, faster and denser toward the trigger.
function hz_pre_swirl(_g,_p,_k,_seed,_t,_el) {
    var pal=vfx_palette(_el),r0=max(geo_inner(_g),4),r1=_g.radius,arc=geo_arc(_g),rings=4;
    for(var j=0;j<rings;j++) {
        var rr=lerp(r0+4,r1-4,(j+.5)/rings),n=max(8,round(rr*arc[1]*pi/180/16)),spin=_t*(30+60*_p)*(j mod 2 ? -1 : 1);
        for(var i=0;i<n;i++) {
            if(vfx_hash(i+j*97,_seed)*.5+.5>.3+.7*_p)continue;
            var a=arc[0]+frac(i/n+spin/max(1,arc[1]))*arc[1],px=round(_g.x+lengthdir_x(rr,a)),py=round(_g.y+lengthdir_y(rr,a)),tail=round(2+3*_p);
            vfx_pixel_line(px,py,px+lengthdir_x(tail,a+(j mod 2 ? 90 : -90)),py+lengthdir_y(tail,a+(j mod 2 ? 90 : -90)),1,j<2 ? pal[1] : pal[2],_k*(.4+.6*_p));
        }
    }
    var e=hz_pre_edge_pts(_g,14);
    for(var i=0;i<array_length(e);i++){var h=vfx_hash(i,_seed+13)*.5+.5;if(h<.45)continue;var px=e[i][0]+(vfx_hash(i,_seed+19))*8,py=e[i][1]+(vfx_hash(i,_seed+23))*8;if(telegraph_contains(_g,px,py))hz_pre_sprout(px,py,_el==2 ? "crystal" : (_el==3 ? "spark" : (_el==6 ? "bubble" : "flame")),_el,_p*(.6+.4*h),_k*.85,h,_t,false);}
}
/// Lane of a rushing body: dust is torn up along it. Soft clouds that drift down the lane give it body from the first
/// frame (uneven, inside the hit width, never a tinted rectangle), streaks race ahead of the rush, pebbles hop, dust
/// rises along both sides.
function hz_pre_rush(_g,_p,_k,_seed,_t) {
    _k=max(_k,.8); // a rush is short: readable from its first frame, also as a later mechanic
    var pal=vfx_palette(5),len=fx_beam_visible_len(_g.x,_g.y,_g.angle,_g.radius),hw=_g.width*.5,ux=lengthdir_x(1,_g.angle),uy=lengthdir_y(1,_g.angle),nx=-uy,ny=ux;
    var dust=merge_color(pal[1],make_color_rgb(150,132,104),.4),m=clamp(round(len/30),5,30),n=round(54+50*_p);
    for(var i=0;i<m;i++) {
        var h=vfx_hash(i,_seed+51)*.5+.5,d=frac(i/m+_t*(.12+.1*h))*len,o=vfx_hash(i,_seed+53)*hw*.15;
        hz_soft_glow(_g.x+ux*d+nx*o,_g.y+uy*d+ny*o,hw*(.7+.15*h),dust,_k*(.32+.2*_p)*(.75+.25*sin(_t*4+i*1.7)));
    }
    for(var i=0;i<n;i++) {
        var h1=vfx_hash(i,_seed)*.5+.5,h2=vfx_hash(i+7,_seed)*.5+.5,d=frac(h1+_t*(.5+.6*h2)*(.7+_p))*len,o=(h2-.5)*(hw*2-8),tl=round(4+8*_p);
        var px=_g.x+ux*d+nx*o,py=_g.y+uy*d+ny*o;
        vfx_pixel_line(px,py,px-ux*tl,py-uy*tl,h2>.6 ? 2 : 1,h2>.5 ? pal[2] : pal[1],_k*(.65+.35*_p));
    }
    var e=hz_pre_edge_pts(_g,9);
    for(var i=0;i<array_length(e);i++)if(vfx_hash(i,_seed+3)*.5+.5>.25)hz_pre_sprout(e[i][0],e[i][1],"dust",5,max(_p,.4),_k,vfx_hash(i,_seed+5)*.5+.5,_t,false);
    hz_pre_field(_g,"pebble",5,_p,_k,_seed,_t,false,900,0);
}
/// Lane a beam will ignite: embers race out along it inside the hit width, sputtering sides, flame licks in the last 30 %.
function hz_pre_lane(_g,_p,_k,_seed,_t,_el=1) {
    var pal=vfx_palette(_el),len=fx_beam_visible_len(_g.x,_g.y,_g.angle,_g.radius),hw=_g.width*.5,ux=lengthdir_x(1,_g.angle),uy=lengthdir_y(1,_g.angle),nx=-uy,ny=ux;
    var n=round(16+56*_p);
    for(var i=0;i<n;i++) {
        var h1=vfx_hash(i,_seed)*.5+.5,h2=vfx_hash(i+7,_seed)*.5+.5,d=frac(h1+_t*(.35+.5*h2)*(.6+_p))*len,o=(h2-.5)*(hw*2-6),tl=round(2+5*_p);
        var px=_g.x+ux*d+nx*o,py=_g.y+uy*d+ny*o;
        vfx_pixel_line(px,py,px-ux*tl,py-uy*tl,1,h2>.6 ? pal[2] : pal[1],_k*(.45+.55*_p));
    }
    var e=hz_pre_edge_pts(_g,10),tick=floor(_t*10);
    for(var i=0;i<array_length(e);i++)if(vfx_hash(i,_seed+tick)*.5+.5<.35+.55*_p)hz_pre_sprout(e[i][0],e[i][1],"ember",_el,_p,_k,vfx_hash(i,_seed+3)*.5+.5,_t,false);
    if(_p>.7)fxp_lane_licks(_g,len,(_p-.7)/.3,_k,_t,_seed,_el);
}
/// Embers that drift across the fan a sweep will cross, in the sweep direction, from 40 % of the warning on.
/// _x {from,to}: centre angles of the sweep (undefined = no sweep).
function hz_pre_drift(_g,_x,_p,_k,_seed,_t,_el) {
    if(!is_struct(_x) || _p<=.4)return;
    var pal=vfx_palette(_el),len=geo_is_line(_g) ? fx_beam_visible_len(_g.x,_g.y,_g.angle,_g.radius) : _g.radius,span=_x.to-_x.from,dirn=sign(span),m=round(32+56*_p),lim=min(len,900);
    for(var i=0;i<m;i++) {
        var h1=vfx_hash(i,_seed+21)*.5+.5,h2=vfx_hash(i,_seed+23)*.5+.5,d=60+h2*(lim-60),a=_x.from+span*frac(h1+_t*(.25+.3*h2)),px=_g.x+lengthdir_x(d,a),py=_g.y+lengthdir_y(d,a);
        vfx_pixel_line(px,py,px-lengthdir_x(6,a+90*dirn),py-lengthdir_y(6,a+90*dirn),1,h2>.7 ? pal[2] : pal[1],_k*(.3+.45*(_p-.4)/.6));
    }
}
/// Short flame licks along the lane near ignition (inside 80 % of the hit width).
function fxp_lane_licks(_g,_len,_q,_k,_t,_seed,_el=1) {
    var pal=vfx_palette(_el),hw=_g.width*.4,ux=lengthdir_x(1,_g.angle),uy=lengthdir_y(1,_g.angle),nx=-uy,ny=ux,n=round(10+30*_q),reach=_len*_q;
    for(var i=0;i<n;i++){var h1=vfx_hash(i,_seed+41)*.5+.5,h2=vfx_hash(i,_seed+43)*.5+.5,d=h1*reach,o=(h2-.5)*2*hw,fl=round(2+4*_q*(.6+.4*sin(_t*20+i)));
        var px=_g.x+ux*d+nx*o,py=_g.y+uy*d+ny*o;draw_set_alpha(_k*(.5+.5*_q));draw_set_color(h2>.5 ? pal[1] : pal[2]);draw_rectangle(round(px),round(py)-fl,round(px),round(py),false);}
}
/// Meteor: the penumbra of its shadow is the exact hit circle from the start (faint), the umbra grows to it by the impact,
/// heat glints line the rim, the rock falls in.
function hz_pre_meteor(_g,_p,_k,_seed,_t,_later) {
    _k=max(_k,.75); // a later meteor stays readable on dark ground (visual-qa 27.11.)
    geo_fill(_g,c_black,_k*(.30+.08*_p));
    geo_fill_band(_g,0,max(1,_g.radius*_p),c_black,_k*(.15+.25*_p));
    var mp=vfx_palette(1);gpu_set_blendmode(bm_add);geo_fill(_g,mp[0],_k*(.05+.10*_p));gpu_set_blendmode(bm_normal); // the rock's glow on the ground
    if(_p>.35){var pal=vfx_palette(1),n=round(8+22*_p),q=(_p-.35)/.65;
        for(var i=0;i<n;i++){var pt=geo_sample(_g,vfx_hash(i,_seed+71)*.5+.5,vfx_hash(i,_seed+73)*.5+.5),fl=.6+.4*sin(_t*21+i*1.7);
            draw_set_alpha(_k*q*fl);draw_set_color(i mod 3==0 ? pal[2] : pal[1]);draw_point(round(pt.x),round(pt.y));}}
    hz_meteor_rock(_g,_p,_t,_seed);
}
/// Heat of the attack on the ground over exactly its hit area: a flickering glow that deepens toward the trigger (no
/// outline, no filling countdown). With the elements on top it carries the form; recording 27.11.: elements alone were
/// too faint to read the safe area at play size.
function hz_pre_heat(_g,_el,_p,_k,_t,_seed) {
    var pal=vfx_palette(_el),fl=.85+.15*sin(_t*9+_seed);
    var kk=geo_is_checker(_g) ? max(_k,.55) : _k;
    // pale and a little desaturated (order 28.11.): a warning must not look like the burning ground of the hit
    // the exact shape carries a thin veil of heat (readable from the start, visual-qa 27.11.); glowing patches that
    // wander inside it make the ground smoulder unevenly instead of showing one flat tinted shape (29.11.2026)
    var hc=merge_color(merge_color(pal[0],c_black,.25),make_color_rgb(150,138,128),.3);
    geo_fill(_g,hc,kk*(.13+.08*_p)*fl);
    if(!geo_is_checker(_g) && !geo_is_line(_g)) {
        var vg=hz_vis_g(_g),n=hz_act_budget(clamp(round(geo_area(vg)/9000),3,12)),rr=clamp(_g.radius*.16,14,46);
        for(var i=0;i<n;i++) {
            var pt=geo_sample(vg,.1+.8*(vfx_hash(i,_seed+101)*.5+.5),.1+.8*(vfx_hash(i,_seed+103)*.5+.5));
            if(!telegraph_contains(_g,pt.x,pt.y))continue;
            hz_soft_glow(pt.x,pt.y,rr*(.8+.4*sin(_t*2.3+i)),merge_color(pal[0],pal[1],.35+.3*_p),kk*(.16+.2*_p)*(.7+.3*sin(_t*5+i*1.9)));
        }
    }
    if(_p>.6)geo_fill(_g,pal[1],_k*.06*(_p-.6)/.4*fl);
}
/// Precursor of a warning that names no look of its own (every boss, miniboss, elite and enemy since 30.11.2026): the
/// shape decides between lane, swirl and field, the element what builds up in it.
function hz_auto_look(_g,_el) {
    if(geo_is_line(_g))return (_el==5 || _el==0) ? "rush" : "lane"; // a lane: dust (a rushing body) or the element of a beam races along it
    if(_el==5)return "quake";            // earth: the ground cracks, pebbles hop
    if(_el==0)return "dust";             // a physical strike: dust is kicked up
    if(_g.shape=="ring")return "swirl";  // a ring band: its element circles inside it
    switch(_el) {
        case 2:return "frost";
        case 3:return "sparks";
        case 6:return "ooze";
    }
    return "flames"; // fire, arcane, light: embers of the element gather
}
/// Announcement of a bullet fan or ring: energy gathers at the caster, short rays flicker out in the directions the
/// shots will take and lengthen until the release. No sector on the ground.
function hz_pre_cast(_h,_col) {
    var g=_h.g,p=clamp(_h.age/max(.05,_h.warning),0,1),t=current_time/1000,hot=merge_color(_col,c_white,.55),x0=round(g.x),y0=round(g.y);
    for(var i=0;i<14;i++) {
        var h1=vfx_hash(i,7)*.5+.5,h2=vfx_hash(i,11)*.5+.5,life=frac(t*(1.4+h2)+h1),d=(30+18*p)*(1-life),px=round(g.x+lengthdir_x(d,h1*360)),py=round(g.y+lengthdir_y(d,h1*360));
        draw_set_alpha((.3+.7*p)*(.3+.7*life));draw_set_color(life>.7 ? hot : _col);draw_rectangle(px,py,px+1,py+1,false);
    }
    var core=2+5*p+sin(t*24)*p,n=max(3,round(g.span/14)+1),reach=18+46*p;
    draw_set_alpha(.35+.3*p);draw_set_color(_col);draw_circle(x0,y0,core*1.7,false);
    draw_set_alpha(.6+.4*p);draw_set_color(hot);draw_circle(x0,y0,core,false);
    for(var i=0;i<n;i++) {
        var a=g.angle-g.span*.5+g.span*i/(n-1),fl=.55+.45*sin(t*19+i*2.3),r0=10+4*p,r1=r0+reach*fl;
        vfx_pixel_line(g.x+lengthdir_x(r0,a),g.y+lengthdir_y(r0,a),g.x+lengthdir_x(r1,a),g.y+lengthdir_y(r1,a),1,i mod 2 ? _col : hot,(.3+.6*p)*fl);
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Shadow of something that will land (a lobbed shot, a leaping elite): the faint penumbra is the exact hit circle from
/// the start, the dark core grows out to it until the landing.
function hz_pre_shadow(_g,_p,_k) {
    _k=max(_k,.75);
    geo_fill(_g,c_black,_k*(.22+.08*_p));
    geo_fill_band(_g,0,max(1,_g.radius*_p),c_black,_k*(.15+.3*_p));
}
/// Render one queued precursor (called from telegraph_flush in time-to-impact order).
function hz_pre_render(_g,_col,_el,_later,_look,_x) {
    // order 28.11.: precursors stay pale (HZ_PRE_K) and show no flames before the ignition (embers and glints only).
    // Since 29.11.2026 no edge line: the heat on the ground and the elements lined along the boundary carry the form.
    var p=clamp(_g.elapsed/max(.001,_g.duration),0,1),t=current_time/1000,k=(_later ? .4 : 1)*HZ_PRE_K,seed=round(_g.x*.37+_g.y*.71)+round(_g.radius);
    global.hz_pre_later=_later;
    var tall=variable_struct_exists(_g,"height") && _g.height=="all",ground=variable_struct_exists(_g,"height") && _g.height=="ground";
    var hel=(_look=="magma" || _el<1) ? 1 : _el; // fire for the dragon's looks; the others carry the element of their attack
    // the dragon announces through its own animation only (user 01.12.2026, picture 3: "diese Gefahrenmarkierung komplett
    // raus"): no glow, no tint and no crack net over its areas; embers, bubbles, rocks and shadows stay
    var drg=variable_struct_exists(_g,"dragon");
    if(!drg && (_look=="flames" || _look=="magma" || _look=="swirl" || _look=="lane" || _look=="frost" || _look=="sparks" || _look=="ooze"))hz_pre_heat(_g,hel,p,k,t,seed);
    if(_look=="dust" && !drg){var dp=vfx_palette(5);geo_fill(_g,merge_color(dp[0],dp[1],.5),k*(.12+.12*p));}
    // environment thorns are independent bursts: never dimmed as "later" (their warning must read from the start)
    if(_look=="thorns"){k=1;global.hz_pre_later=false;var tp=vfx_palette(5);
        geo_fill_band(_g,_g.radius*.6,_g.radius,make_color_rgb(26,17,13),.34+.22*p);          // dark broken rim: reads on bright paving
        geo_fill_band(_g,0,_g.radius*.6,merge_color(tp[0],tp[1],.6),.2+.18*p);}                 // lighter churned core: reads on dark forest floor
    switch(_look) {
        case "thorns":hz_crack_net(_g,p,k,seed,false,true);hz_pre_field(_g,"thorn",5,p,k,seed,t,false,150,0);break;
        case "flames":hz_pre_field(_g,"ember",hel,p,k,seed,t,false,420,14);break;
        // further elements (30.11.2026): ice crystals creep out of the ground, sparks jump, poison bubbles up
        case "frost":hz_pre_field(_g,"crystal",2,p,k,seed,t,tall,330,12);break;
        case "sparks":hz_pre_field(_g,"spark",3,p,k,seed,t,false,380,12);hz_crackle(_g,t,k*(.25+.6*p),seed);break;
        case "ooze":hz_pre_field(_g,"blob",6,p,k,seed,t,false,300,10);break;
        case "rush":hz_pre_rush(_g,p,k,seed,t);break;
        case "shadow":hz_pre_shadow(_g,p,k);hz_pre_field(_g,"dust",5,p,max(k,.75),seed,t,false,520,10);break;
        case "magma":if(!drg)hz_crack_net(_g,p,k,seed,false);hz_pre_field(_g,"bubble",1,p,k,seed,t,false,900,0);if(drg)hz_pre_core_flames(_g,p,k,t,seed);break;
        case "meteorfield":{
            // a meteor falls diagonally onto every dangerous cell in view: rows alternate between the upper left and the
            // upper right. Its shadow grows in the cell, the rock arrives exactly when the cell ignites.
            if(!drg){var mp=vfx_palette(1);geo_fill(_g,merge_color(mp[1],make_color_rgb(190,170,150),.5),max(k,.55)*(.13+.1*p));} // one pale warm tint (not for the dragon since 01.12.2026: shadows and rocks announce)
            var cells=geo_checker_cells(_g),cs=_g.radius,fall=clamp((p-.3)/.7,0,1);
            for(var i=0;i<array_length(cells);i++) {
                var mx=cells[i][0]+cs*.5,my=cells[i][1]+cs*.5,row=floor((cells[i][1]-_g.y)/cs),side=(((row mod 2)+2) mod 2)==0 ? -1 : 1;
                draw_set_color(c_black);draw_set_alpha((_later ? .12 : .2)+.3*fall);draw_ellipse(mx-6-cs*.26*fall,my-3-cs*.14*fall,mx+6+cs*.26*fall,my+3+cs*.14*fall,false);
                if(!_later && fall>0)hz_meteor_rock({x:mx,y:my,radius:cs*.4,dragon:true},fall,t,seed+i*13,side*250,-310,true);
            }
        }break;
        case "meteor":hz_pre_meteor(_g,p,k,seed,t,_later);break;
        case "quake":if(!drg){var dp=vfx_palette(5);geo_fill(_g,merge_color(dp[0],dp[1],.5),k*(.12+.10*p));hz_crack_net(_g,p,k,seed,false,true);}hz_pre_field(_g,"pebble",5,p,k,seed,t,false,700,12);break;
        case "swirl":hz_pre_swirl(_g,p,k,seed,t,hel);break;
        case "dust":hz_pre_field(_g,"dust",5,p,k,seed,t,tall,240,10);break;
        case "lane":hz_pre_lane(_g,p,k,seed,t,hel);break;
    }
    hz_pre_drift(_g,_x,p,k,seed,t,hel); // a sweep: embers drift across the fan it will cross
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Light of the dragon's attacks on the world (inside atmosphere_draw; post-processed glow, never a hard shape): the
/// precursors glow up toward the trigger, burning and molten ground lights its surroundings while active (beams light
/// themselves in fx_attacks_lights).
function hz_pre_lights(_rect) {
    if(!variable_global_exists("bv2_hazards"))return;
    var lit=0,col=style_ramp(1,1)[2]; // enemy fire of the colour table (K46)
    for(var i=0;i<array_length(global.bv2_hazards) && lit<8;i++) {
        var h=global.bv2_hazards[i];if(string_pos("dragon_",h.kind)!=1)continue;
        var look=hz_dragon_look(h);if(look=="" || look=="dust" || look=="quake")continue;
        var g=variable_struct_exists(h,"warn_g") ? h.warn_g : h.g,s=0;
        if(h.age>=h.warning) {
            var aa=h.age-h.warning;if(h.active<=0 || aa>h.active+.3 || look=="lane")continue;
            g=variable_struct_exists(h,"ring_fn") ? hz_ring_at(h,aa) : h.g;
            s=hz_act_fade(aa,h.active)*(look=="magma" || look=="meteor" ? .7 : .62);
        } else s=.08+.2*clamp(h.age/max(.001,h.warning),0,1); // faint glow of the warning, clearly below the hit (order 28.11.)
        if(geo_is_checker(g))continue; // field-wide boards: the cells' own glow is enough
        if(geo_is_line(g)){for(var k=1;k<=3;k++){var d=min(g.radius,700)*k/3;atmosphere_source(g.x+lengthdir_x(d,g.angle),g.y+lengthdir_y(d,g.angle),120,col,s*.66,_rect);}lit++;continue;}
        // rings light their burning band, not the centre: the dragon stands there and three rings stacked their light
        // on it until it glowed light green (K46 Block 1, 04.12.2026; no stacking, Visuelles Leitbild 8.5)
        if(g.shape=="ring" && g.radius>90){var gin=variable_struct_exists(g,"inner") ? g.inner : g.radius*.8,mid=(g.radius+gin)*.5,lr=clamp((g.radius-gin)*1.4,70,170),nn=clamp(round(2*pi*mid/240),4,8);
            for(var k=0;k<nn;k++){var la=k*360/nn+h.age*12;atmosphere_source(g.x+lengthdir_x(mid,la),g.y+lengthdir_y(mid,la),lr,col,s*.55,_rect);}lit++;continue;}
        var cx=g.x,cy=g.y;if(g.shape=="sector"){cx+=lengthdir_x(min(g.radius,600)*.55,g.angle);cy+=lengthdir_y(min(g.radius,600)*.55,g.angle);}
        atmosphere_source(cx,cy,min(380,g.radius*1.25),col,s,_rect);lit++;
    }
}
/// One crack segment; dark ground fissures get a lit lower lip (top-down light).
function hz_crack_seg(_ax,_ay,_bx,_by,_w,_col,_a,_dark,_pal) {
    vfx_pixel_line(_ax,_ay,_bx,_by,_w,_col,_a);
    if(_dark)vfx_pixel_line(_ax,_ay+2,_bx,_by+2,1,_pal[2],_a*.3);
}

// ---------------- Active looks of the dragon's attacks (pilot, HD-2D attack structure) ----------------
/// While a dragon attack hits, its area shows the attack itself instead of a marker: burning ground for fire sheets,
/// molten crust for magma and meteor craters, a dust wave for the slam, a swipe for bite and tail. Exactly the hit
/// geometry (the filled ground gives the edge; no outline, no countdown); the glow reaches the world through
/// hz_pre_lights. Visual only; per-frame element budget.
function hz_pre_cap() {return vfx_quality()==0 ? 500 : (vfx_quality()==1 ? 900 : 1400);} // precursor elements per frame
function hz_act_cap() {return vfx_quality()==0 ? 300 : (vfx_quality()==1 ? 550 : 800);}  // elements of active pictures per frame
function hz_act_budget(_n) {
    var f=variable_global_exists("hz_frame") ? global.hz_frame : 0;
    if(!variable_global_exists("hz_act_frame") || global.hz_act_frame!=f){global.hz_act_frame=f;global.hz_act_left=hz_act_cap();hz_boss_rect();}
    var n=max(0,min(_n,global.hz_act_left));global.hz_act_left-=n;return n;
}
/// Fade of an active surface: quick ignition, burns while active, dies down over 0.3 s afterwards.
function hz_act_fade(_age,_active) {return _age<=_active ? clamp(_age/.05,.35,1) : clamp(1-(_age-_active)/.3,0,1);}
/// The part of a round shape that can be on screen (sampling only; fills and hit tests keep the full shape): the radius
/// is cut at the farthest view corner and, when the centre lies off screen, the arc at the angular window of the view.
/// Big rings and long cones would otherwise spend their elements off screen.
function hz_vis_g(_g) {
    if(geo_is_checker(_g) || geo_is_line(_g))return _g;
    var v=combat_view_rect(),cx=[v.left,v.right,v.left,v.right],cy=[v.top,v.top,v.bottom,v.bottom],m=0,an=[];
    for(var i=0;i<4;i++){m=max(m,point_distance(_g.x,_g.y,cx[i],cy[i]));array_push(an,point_direction(_g.x,_g.y,cx[i],cy[i]));}
    var inside=_g.x>=v.left && _g.x<=v.right && _g.y>=v.top && _g.y<=v.bottom;
    if(m>=_g.radius && inside)return _g;
    var c=variable_clone(_g);c.radius=max(geo_inner(_g)+1,min(_g.radius,m));if(inside)return c;
    array_sort(an,true);var best=0,bi=0;
    for(var i=0;i<4;i++){var gap=(i<3 ? an[i+1] : an[0]+360)-an[i];if(gap>best){best=gap;bi=i;}}
    var arc=geo_arc(_g),w0=((bi<3 ? an[bi+1] : an[0])-arc[0]+720) mod 360,w1=w0+360-best,lo=0,hi=0;
    if(arc[1]>=360){lo=w0;hi=w1;}
    else {var l1=max(0,w0),h1=min(arc[1],min(w1,360)),l2=0,h2=min(arc[1],max(0,w1-360));if(h1-l1>=h2-l2){lo=l1;hi=h1;}else{lo=l2;hi=h2;}}
    var sp=max(.5,hi-lo);
    if(_g.shape=="ring"){c.gap_width=360-sp;c.gap_angle=arc[0]+lo+sp+c.gap_width*.5;}
    else {c.shape="sector";c.angle=arc[0]+lo+sp*.5;c.span=sp;}
    return c;
}
/// One pixel flame, built in steps that taper upward: a wide dark-red foot, an orange body, two side tongues, a swaying
/// tip and a yellow heart (white while _hot). _s is its size: up to 1 a small flame, up to about 2 a tall tongue.
function hz_act_flame(_px,_py,_s,_k,_pal,_hot,_t,_h) {
    if(_s<=.05 || (_px>global.hz_brl && _px<global.hz_brr && _py>global.hz_brt && _py<global.hz_brb) || (_px>global.hz_prl && _px<global.hz_prr && _py>global.hz_prt+14 && _py<global.hz_prb+14))return;
    var x0=round(_px),y0=round(_py),hh=max(3,round(4+13*_s)),w=max(1,round(1.5+4.6*_s)),sw=round(sin(_t*9+_h*20)*(.5+1.6*_s)),w7=max(1,round(w*.72)),w4=max(1,round(w*.44)),w2=max(1,round(w*.22));
    draw_set_alpha(_k*.92);draw_set_color(_pal[0]);
    draw_rectangle(x0-w,y0-round(hh*.22),x0+w-1,y0,false);draw_rectangle(x0-w7,y0-round(hh*.45),x0+w7-1,y0-round(hh*.22),false);
    if(_s>.5){var sl=round(sin(_t*7+_h*31)*2);draw_rectangle(x0-w-1,y0-round(hh*.5)+sl,x0-w7,y0-round(hh*.18),false);draw_rectangle(x0+w7,y0-round(hh*.42)-sl,x0+w,y0-round(hh*.15),false);} // side tongues
    draw_set_color(_pal[1]);
    draw_rectangle(x0-w7,y0-round(hh*.4),x0+w7-1,y0-1,false);draw_rectangle(x0-w4+round(sw*.5),y0-round(hh*.72),x0+w4-1+round(sw*.5),y0-round(hh*.4),false);
    draw_rectangle(x0-w2+sw,y0-hh+1,x0+w2-1+sw,y0-round(hh*.72),false);
    if(_s>.4 || _hot){draw_set_color(_hot ? c_white : _pal[2]);draw_rectangle(x0-w4,y0-round(hh*.34),x0+w4-1,y0-1,false);draw_rectangle(x0-w2,y0-round(hh*.55),x0+w2-1,y0-round(hh*.34),false);}
    if(_s>.6){draw_set_color(_pal[2]);draw_point(x0+sw,y0-hh);}
}
/// Soft round glow (vertex alpha fan, centre _a, rim 0): light without a hard edge.
function hz_soft_glow(_x,_y,_r,_col,_a) {
    if(_a<=0 || _r<1)return;
    // perf 03.12.2026: the twelve rim directions come from a table, and each rim point is computed once
    static DX=undefined;static DY=undefined;
    if(DX==undefined){DX=array_create(13,0);DY=array_create(13,0);for(var i=0;i<=12;i++){DX[i]=lengthdir_x(1,i*30);DY[i]=lengthdir_y(1,i*30)*.8;}}
    var ex=_x+_r*DX[0],ey=_y+_r*DY[0];
    draw_primitive_begin(pr_trianglelist);
    for(var i=1;i<=12;i++){var fx=_x+_r*DX[i],fy=_y+_r*DY[i];draw_vertex_colour(_x,_y,_col,_a);draw_vertex_colour(ex,ey,_col,0);draw_vertex_colour(fx,fy,_col,0);ex=fx;ey=fy;}
    draw_primitive_end();
}
/// Smooth radial glow of a round shape from its origin (vertex alpha, light layer of the surface).
function hz_glow_radial(_g,_col,_a_in,_a_out,_r) {
    var arc=geo_arc(_g),steps=max(8,ceil(arc[1]/6)),r=min(_r,_g.radius);
    draw_primitive_begin(pr_trianglelist);
    for(var i=0;i<steps;i++){var a=arc[0]+arc[1]*i/steps,b=arc[0]+arc[1]*(i+1)/steps;
        draw_vertex_colour(_g.x,_g.y,_col,_a_in);draw_vertex_colour(_g.x+lengthdir_x(r,a),_g.y+lengthdir_y(r,a),_col,_a_out);draw_vertex_colour(_g.x+lengthdir_x(r,b),_g.y+lengthdir_y(r,b),_col,_a_out);}
    draw_primitive_end();
}
/// Ember bed of a burning area: glowing pixels scattered evenly over exactly the hit shape, each flickering on its own.
/// It gives the area its texture between the flames (no flat colour sheet).
function hz_act_embers(_g,_vg,_area,_k,_t,_seed,_pal,_v) {
    var n=hz_act_budget(clamp(round(_area/300),16,260));
    for(var i=0;i<n;i++) {
        var pt=geo_sample(_vg,vfx_hash(i,_seed+61)*.5+.5,vfx_hash(i,_seed+63)*.5+.5);
        if(pt.x<_v.left || pt.x>_v.right || pt.y<_v.top || pt.y>_v.bottom || !telegraph_contains(_g,pt.x,pt.y))continue;
        var h=vfx_hash(i,_seed+67)*.5+.5,f=.5+.5*sin(_t*(6+9*h)+h*40),x0=round(pt.x),y0=round(pt.y-(h>.7 ? frac(_t*.8+h)*10 : 0));
        draw_set_alpha(_k*(.35+.65*f));draw_set_color(h>.8 ? _pal[2] : (h>.35 ? _pal[1] : _pal[0]));
        draw_rectangle(x0,y0,x0+(h>.6 ? 1 : 0),y0+(h>.6 ? 1 : 0),false);
    }
}
/// Breath of fire: bright streaks race outward along rays from the mouth, inside the hit sector.
function hz_act_streaks(_g,_vg,_k,_t,_seed,_pal) {
    var arc=geo_arc(_g),n=hz_act_budget(clamp(round(arc[1]/5),6,24)),r0=geo_inner(_g),r1=min(_vg.radius,_g.radius);
    for(var i=0;i<n;i++) {
        var h=vfx_hash(i,_seed+71)*.5+.5,a=arc[0]+arc[1]*(.04+.92*(i+h)/n),q=frac(_t*(1.5+h)+h*3),d0=lerp(r0+10,r1-26,q),len=18+26*h;
        var ax=_g.x+lengthdir_x(d0,a),ay=_g.y+lengthdir_y(d0,a),bx=_g.x+lengthdir_x(min(r1-4,d0+len),a),by=_g.y+lengthdir_y(min(r1-4,d0+len),a);
        vfx_pixel_line(ax,ay,bx,by,2,_pal[1],_k*.55*sin(q*pi));
        vfx_pixel_line(lerp(ax,bx,.4),lerp(ay,by,.4),bx,by,1,_pal[2],_k*.9*sin(q*pi));
    }
}
/// Fire vortex: four arms of flame wind through the ring band and turn with the fire; embers are drawn inwards.
function hz_act_spiral(_ring,_age,_active,_seed) {
    var k=hz_act_fade(_age,_active);if(k<=0)return;
    var pal=vfx_palette(1),t=current_time/1000,r0=geo_inner(_ring)+6,r1=_ring.radius-6,v=combat_view_rect();if(r1<=r0)return;
    var arms=4,steps=hz_act_budget(11),rot=t*150+_seed;
    for(var arm=0;arm<arms;arm++)for(var q=0;q<steps;q++) {
        var u=q/max(1,steps-1),rr=lerp(r1,r0,u),aa=rot+arm*360/arms+u*110,px=_ring.x+lengthdir_x(rr,aa),py=_ring.y+lengthdir_y(rr,aa);
        if(px<v.left-12 || px>v.right+12 || py<v.top-12 || py>v.bottom+24)continue;
        hz_act_flame(px,py,(.75+.75*sin(u*pi))*(.85+.15*sin(t*17+q)),k,pal,u>.35 && u<.65,t,u+arm*.3);
    }
    for(var i=0;i<hz_act_budget(26);i++) {
        var h=vfx_hash(i,_seed+81)*.5+.5,u=frac(t*(.7+.6*h)+h),rr=lerp(r1,r0,u),aa=rot*1.3+h*360+u*200;
        vfx_px(_ring.x+lengthdir_x(rr,aa),_ring.y+lengthdir_y(rr,aa),h>.6 ? 2 : 1,h>.5 ? pal[2] : pal[1],k*sin(u*pi));
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Eruption at the ignition of molten ground (magma eruption, meteor impact): a white-hot heart, a crown of tall flames
/// in the middle of the area and glowing rocks thrown out in arcs; over after about half a second.
function hz_act_eruption(_g,_age,_k,_t,_seed,_pal,_meteor) {
    var dur=_meteor ? .5 : .6;if(_age>=dur)return;
    var q=_age/dur,r=_g.radius,cx=_g.x,cy=_g.y;
    if(_g.shape=="sector"){var arc=geo_arc(_g);cx=_g.x+lengthdir_x(r*.55,arc[0]+arc[1]*.5);cy=_g.y+lengthdir_y(r*.55,arc[0]+arc[1]*.5);r*=.5;}
    gpu_set_blendmode(bm_add);hz_soft_glow(cx,cy-6,r*(.5+.5*q),_pal[1],_k*.5*(1-q));hz_soft_glow(cx,cy-6,r*.3,c_white,_k*.55*(1-q)*(1-q));gpu_set_blendmode(bm_normal);
    var n=hz_act_budget(_meteor ? 7 : 11);
    for(var i=0;i<n;i++) {
        var h=vfx_hash(i,_seed+91)*.5+.5,a=i*360/n+h*30,d=r*(.08+.3*h)*(.4+.6*q);
        hz_act_flame(cx+lengthdir_x(d,a),cy+lengthdir_y(d*.6,a),(1-q)*(1.1+1.3*h),_k,_pal,q<.3,_t,h);
    }
    var m=hz_act_budget(_meteor ? 8 : 12);
    for(var i=0;i<m;i++) {
        var h=vfx_hash(i,_seed+95)*.5+.5,a=i*360/m+h*40,d=r*(.15+.75*q)*(.6+.4*h),lift=sin(pi*q)*r*(.35+.4*h),x0=round(cx+lengthdir_x(d,a)),y0=round(cy+lengthdir_y(d*.6,a)-lift);
        draw_set_alpha(_k*(1-q*.6));draw_set_color(make_color_rgb(54,32,26));draw_rectangle(x0-1,y0-1,x0+2,y0+2,false);
        draw_set_color(h>.5 ? _pal[2] : _pal[1]);draw_rectangle(x0,y0,x0+1,y0+1,false);
    }
    draw_set_alpha(1);draw_set_color(c_white);
}

/// Burning ground over the exact hit shape: scorched red ground, uneven glow, a living carpet of flames that sprout,
/// peak and die, a smaller flame fringe at the edge; breath fans glow brighter toward the mouth.
function hz_act_fire(_g,_age,_active,_seed,_src,_el=1,_dens=1) {
    var k=hz_act_fade(_age,_active);if(k<=0)return;
    var pal=vfx_palette(_el),t=current_time/1000,v=combat_view_rect(),vg=hz_vis_g(_g),area=geo_area(vg),ign=clamp(1-_age/.12,0,1);
    geo_fill(_g,_el==1 ? make_color_rgb(22,8,6) : merge_color(pal[0],c_black,.85),k*.34); // charred ground under the fire (dark, never a bright sheet)
    var band=_g.shape=="ring",n=hz_act_budget(clamp(round(area/(band ? 620 : 1300)*_dens),4,110)),hot=_age<.15,px=array_create(n,-99999),py=array_create(n,0),ps=array_create(n,0),ph=array_create(n,0);
    for(var i=0;i<n;i++) {
        var h0=vfx_hash(i,_seed+31)*.5+.5,life=t*2.4+h0*3,cyc=floor(life),q=life-cyc;
        var pt=geo_sample(vg,vfx_hash(i*7+cyc,_seed+33)*.5+.5,vfx_hash(i*5+cyc,_seed+35)*.5+.5);
        if(pt.x<v.left-10 || pt.x>v.right+10 || pt.y<v.top-4 || pt.y>v.bottom+22 || !telegraph_contains(_g,pt.x,pt.y))continue;
        px[i]=pt.x;py[i]=pt.y;ps[i]=sin(q*pi)*(.4+.6*h0);ph[i]=h0;
    }
    gpu_set_blendmode(bm_add);
    geo_fill(_g,pal[0],k*(.05+.02*sin(t*11+_seed)));
    if(_src && !geo_is_checker(_g))hz_glow_radial(_g,pal[1],k*.26,0,min(vg.radius,_g.radius*.7));
    if(ign>0 && area<160000)geo_fill(_g,pal[2],ign*.18);
    for(var i=0;i<n;i++)if(px[i]>-99999)hz_soft_glow(px[i],py[i]-4,14+22*ps[i],pal[0],k*.3*ps[i]);
    gpu_set_blendmode(bm_normal);
    hz_act_embers(_g,vg,area,k,t,_seed,pal,v);
    if(_src && !geo_is_checker(_g) && !band)hz_act_streaks(_g,vg,k,t,_seed,pal);
    for(var i=0;i<n;i++)if(px[i]>-99999){
        for(var c=1;c<=3;c++){var ox=vfx_hash(i*3+c,_seed+37)*7,oy=vfx_hash(i*3+c,_seed+39)*2+1,sc=ps[i]*(.45+.2*c/3)*(.8+.2*sin(t*13+c+i));if(telegraph_contains(_g,px[i]+ox,py[i]+oy))hz_act_flame(px[i]+ox,py[i]+oy,sc,k,pal,false,t,ph[i]+c*.21);}
        hz_act_flame(px[i],py[i],min(1.9,ps[i]*1.9),k,pal,hot,t,ph[i]);
    }
    // flame fringe along every boundary of the shape (outer and inner rim of a ring too): the edge of the danger is a
    // wall of small flames, not a line
    var e=geo_is_checker(_g) ? [] : hz_pre_edge_pts(_g,9),m=hz_act_budget(array_length(e));
    for(var i=0;i<m;i++){var h=vfx_hash(i,_seed+13)*.5+.5;if(h<.22)continue;var q=frac(t*2.1+h*5);hz_act_flame(e[i][0]+(h-.5)*5,e[i][1]+vfx_hash(i,_seed+17)*2,(.3+.4*h)*(.55+.45*sin(q*pi)),k*.95,pal,false,t,h);}
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Network of jagged cracks scattered over the area (each runs both ways from a stable start and stops at the edge);
/// no radial star. Dark hairlines that glow up toward the trigger, or molten (_hot: wide glow, bright core).
function hz_crack_net(_g,_p,_k,_seed,_hot,_dark=false) {
    var dp=vfx_palette(5),pal=vfx_palette(1),vg=hz_vis_g(_g),area=geo_area(vg),n=clamp(round(area/2600),4,36),glow=clamp((_p-.2)/.8,0,1),v=combat_view_rect();
    var col=_hot ? pal[2] : merge_color(make_color_rgb(30,18,14),pal[1],glow),a0=_k*(.5+.5*_p),seg=geo_is_checker(_g) ? max(4,_g.radius*.11) : clamp(sqrt(area/n)*.16,5,13);
    for(var i=0;i<n;i++) {
        var pt=geo_sample(vg,vfx_hash(i,_seed+81)*.5+.5,vfx_hash(i,_seed+83)*.5+.5),a1=(vfx_hash(i,_seed+85)*.5+.5)*360,steps=round(2+4*(vfx_hash(i,_seed+87)*.5+.5));
        if(pt.x<v.left-60 || pt.x>v.right+60 || pt.y<v.top-60 || pt.y>v.bottom+60)continue;
        for(var dir=0;dir<2;dir++){var x0=pt.x,y0=pt.y,a=a1+dir*180;
            for(var s=0;s<steps;s++){a+=vfx_hash(i*17+s+dir*7,_seed+89)*38;var x1=x0+lengthdir_x(seg,a),y1=y0+lengthdir_y(seg,a);if(!telegraph_contains(_g,x1,y1))break;
                var mx=(x0+x1)*.5,my=(y0+y1)*.5;if(mx>global.hz_prl-4 && mx<global.hz_prr+4 && my>global.hz_prt && my<global.hz_prb+4){x0=x1;y0=y1;continue;} // never across the figure
                if(_hot){vfx_pixel_line(x0,y0,x1,y1,3,pal[0],_k*.6);vfx_pixel_line(x0,y0,x1,y1,1,s<steps-1 ? col : pal[1],_k);}
                else if(_dark)hz_crack_seg(x0,y0,x1,y1,2,make_color_rgb(30,22,17),a0,true,dp);
                else vfx_pixel_line(x0,y0,x1,y1,1,col,a0);
                x0=x1;y0=y1;}}
    }
}
/// Molten ground (magma eruption, meteor crater): a hot burst, then dark crust split by glowing cracks (the same network
/// that cracked during the warning), lava bubbles, eruption flames in the first moments; it cools while active.
function hz_act_magma(_g,_age,_active,_seed,_meteor) {
    var k=hz_act_fade(_age,_active);if(k<=0)return;
    var pal=vfx_palette(1),t=current_time/1000,v=combat_view_rect(),vg=hz_vis_g(_g),area=geo_area(vg),heat=clamp(1-_age/(_active+.3),0,1),ign=clamp(1-_age/(_meteor ? .16 : .12),0,1);
    if(_age>_active){geo_fill(_g,make_color_rgb(52,48,46),k*.5);return;} // cooled: grey, no glow (3a: what is safe looks safe)
    geo_fill(_g,make_color_rgb(24,10,8),k*.58);
    gpu_set_blendmode(bm_add);
    geo_fill(_g,pal[0],k*(.06+.10*heat)*(.9+.1*sin(t*8+_seed)));
    if(ign>0){geo_fill(_g,pal[1],ign*.12);if(!geo_is_checker(_g))hz_glow_radial(_g,pal[2],ign*.3,ign*.03,_g.radius);}
    gpu_set_blendmode(bm_normal);
    hz_crack_net(_g,1,k*(.55+.45*heat),_seed,true);
    var n=hz_act_budget(clamp(round(area/700),5,120));
    for(var i=0;i<n;i++) {
        var pt=geo_sample(vg,vfx_hash(i,_seed+41)*.5+.5,vfx_hash(i,_seed+43)*.5+.5);
        if(pt.x<v.left-8 || pt.x>v.right+8 || pt.y<v.top-4 || pt.y>v.bottom+22)continue;
        var h=vfx_hash(i,_seed+47)*.5+.5,q=frac(t*(.9+h)+h),x0=round(pt.x),y0=round(pt.y);
        if(_age<.4 && h>.4){hz_act_flame(pt.x,pt.y,(1-_age/.4)*(.55+.45*h),k,pal,_age<.1,t,h);continue;}
        var s=q<.6 ? 2 : 3;draw_set_alpha(k*(.45+.55*heat)*(q<.85 ? 1 : (1-q)/.15));draw_set_color(pal[0]);draw_rectangle(x0-1,y0-1,x0+s-1,y0+s-1,false);draw_set_color(q<.4 ? pal[2] : pal[1]);draw_rectangle(x0,y0,x0+s-2,y0+s-2,false);
    }
    if(!geo_is_checker(_g))hz_act_eruption(_g,_age,k,t,_seed,pal,_meteor);
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Bite and tail strike: curved swipe trails (warm dust tones, unlike the player's white sword arcs) sweep through the
/// exact sector (bite: from both sides, closing like jaws; tail: one sweep across), kicked-up dust settles over it.
function hz_act_swipe(_g,_age,_tail,_seed) {
    if(_age>.4)return;
    var pal=vfx_palette(0),dust=vfx_palette(5),q=clamp(_age/.1,0,1),k=_age<.12 ? 1 : clamp(1-(_age-.12)/.28,0,1),a0=_g.angle-_g.span*.5,sp=_g.span;
    geo_fill(_g,merge_color(dust[0],dust[1],.4),.34*k);
    var rows=_tail ? [.62,.8,.95] : [.7,.9],sweeps=_tail ? 1 : 2;
    for(var j=0;j<array_length(rows);j++)for(var s=0;s<sweeps;s++) {
        var rr=_g.radius*rows[j],w=_tail ? 7-j : 6,head=_tail ? q : (s==0 ? .5*q : 1-.5*q),dir=s==0 ? 1 : -1,tl=clamp(head-dir*.35,0,1);
        for(var i=0;i<10;i++){var u0=lerp(tl,head,i/10),u1=lerp(tl,head,(i+1)/10),fr=(i+1)/10,aa=a0+sp*u0,bb=a0+sp*u1,ax=_g.x+lengthdir_x(rr,aa),ay=_g.y+lengthdir_y(rr,aa),bx=_g.x+lengthdir_x(rr,bb),by=_g.y+lengthdir_y(rr,bb);
            vfx_pixel_line(ax,ay,bx,by,max(1,round(w*fr))+2,dust[0],k*(.3+.6*fr));
            vfx_pixel_line(ax,ay,bx,by,max(1,round(w*fr)),fr>.8 ? pal[2] : pal[1],k*(.35+.65*fr));}
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
/// The dragon's burning ground since 01.12.2026 (user, pictures 2 and 4: "ein Meer aus Flammen", "viel mehr brennen",
/// "Saeulen, die hochschiessen, mit verschiedenen Ebenen von sich drehenden Pixeln, maechtig und voluminoes"): the carpet
/// of hz_act_fire (_base), a second, denser layer of taller flames over the whole hit shape and fire pillars that shoot
/// up at changing places inside it. Only the dragon; the other bosses keep hz_act_fire.
function hz_act_fire_sea(_g,_age,_active,_seed,_src,_base=true,_dens=1) {
    if(_base)hz_act_fire(_g,_age,_active,_seed,_src,1,_dens);
    var k=hz_act_fade(_age,_active);if(k<=0)return;
    var pal=vfx_palette(1),t=current_time/1000,v=combat_view_rect(),vg=hz_vis_g(_g),area=geo_area(vg);
    var n=hz_act_budget(clamp(round(area/380*_dens),4,240)); // _dens < 1: a field that carries a fire vortex (scripts/hazard_vortex)
    for(var i=0;i<n;i++) {
        var h0=vfx_hash(i,_seed+131)*.5+.5,life=t*1.8+h0*4,cyc=floor(life),q=life-cyc;
        var pt=geo_sample(vg,vfx_hash(i*3+cyc,_seed+133)*.5+.5,vfx_hash(i*5+cyc,_seed+137)*.5+.5);
        if(pt.x<v.left-10 || pt.x>v.right+10 || pt.y<v.top-4 || pt.y>v.bottom+26 || !telegraph_contains(_g,pt.x,pt.y))continue;
        hz_act_flame(pt.x,pt.y,(.9+1.4*h0)*(.45+.55*sin(q*pi)),k,pal,_age<.12,t,h0);
    }
    var pc=_dens<1 ? 0 : hz_act_budget(clamp(round(area/20000),1,7)); // the vortex replaces the pillars
    for(var i=0;i<pc;i++) {
        var h0=vfx_hash(i,_seed+141)*.5+.5,life=t*.9+h0*2.3,cyc=floor(life),q=life-cyc;
        var pt=geo_sample(vg,vfx_hash(i*7+cyc,_seed+143)*.5+.5,vfx_hash(i*11+cyc,_seed+147)*.5+.5);
        if(pt.x<v.left-20 || pt.x>v.right+20 || pt.y<v.top || pt.y>v.bottom+80 || !telegraph_contains(_g,pt.x,pt.y))continue;
        hz_fire_pillar(pt.x,pt.y,sin(q*pi),k,t,h0,pal);
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
/// A fire pillar: a column of flame shooting up 60-130 px with a hot core, three rings of pixels turning around it at
/// different heights, in opposite directions (the volume of the column), and a glow at its foot.
function hz_fire_pillar(_x,_y,_q,_k,_t,_h,_pal) {
    if(_q<=.02)return;
    var hgt=(60+70*_h)*_q,w=(5+4*_h)*(.6+.4*_q)*(.9+.1*sin(_t*23+_h*50)),x0=round(_x),y0=round(_y);
    gpu_set_blendmode(bm_add);hz_soft_glow(x0,y0-4,28+14*_q,_pal[1],_k*.45*_q);gpu_set_blendmode(bm_normal);
    draw_set_alpha(_k*.85);draw_set_color(_pal[0]);draw_rectangle(round(x0-w),round(y0-hgt*.85),round(x0+w),y0,false);
    draw_set_color(_pal[1]);draw_rectangle(round(x0-w*.6),round(y0-hgt),round(x0+w*.6),y0,false);
    draw_set_color(_pal[2]);draw_rectangle(round(x0-max(1,w*.25)),round(y0-hgt*.9),round(x0+max(1,w*.25)),y0,false);
    for(var l=0;l<3;l++) {
        var ly=y0-hgt*(.25+.3*l),lr=w*(2.2-.4*l),sp=((l mod 2)==0 ? 1 : -1)*(380+140*l);
        for(var j=0;j<8;j++){var a=j*45+_t*sp+_h*90,front=lengthdir_y(1,a)>0;vfx_px(round(x0+lengthdir_x(lr,a)),round(ly+lengthdir_y(lr*.35,a)),front ? 2 : 1,front ? _pal[2] : _pal[0],_k*(front ? .95 : .5));}
    }
    hz_act_flame(x0,y0-hgt,.8*_q,_k,_pal,true,_t,_h);
    draw_set_alpha(1);
}
/// The dragon's announcement of molten ground (picture 3: no marked circle any more): a cluster of small flames grows in
/// the middle of the coming eruption and embers start to rise; the area itself carries no colour and no cracks.
function hz_pre_core_flames(_g,_p,_k,_t,_seed) {
    hz_act_budget(0); // makes sure the figure rects of this frame exist (hz_act_flame skips them)
    var pal=vfx_palette(1),n=3+round(6*_p);
    for(var i=0;i<n;i++){var h=vfx_hash(i,_seed+151)*.5+.5,a=i*137.5+_t*20,d=_g.radius*.18*h;hz_act_flame(_g.x+lengthdir_x(d,a),_g.y+lengthdir_y(d*.6,a),(.25+.9*_p)*(.6+.4*h),max(.5,_k),pal,false,_t,h);}
}
/// Active look of a dragon hazard; false = generic renderer.
function hz_dragon_active(_h,_age) {
    var k=_h.kind,g=_h.g,seed=round(g.x*.37+g.y*.71)+round(g.radius);
    switch(k) {
        // a sea of flames with pillars on every burning surface of the dragon (01.12.2026)
        case "dragon_arc":case "dragon_cone":hz_act_fire_sea(g,_age,_h.active,seed,true,true,.2);hzd_breath(g,_age,_h.active,seed);return true; // the ground burns, the breath flies over it (02.12.2026)
        case "dragon_twister":hzd_twister_active(_h,_age);return true; // roaming fire tornado (fire whirl, phase 1)
        // fire races round the ring (02.12.2026); the ring band of the technique book stands on its inner edge (K46, second delivery)
        case "dragon_fire_ring":if(tech_sprite("ring_band","k")>=0){hz_act_fire_sea(g,_age,_h.active,seed,false,false,.45);hz_band_ring(g,1,1,_age,_h.active);return true;} // with the band: flames on the ground (they carry the sides), no caps
            hz_act_fire_sea(g,_age,_h.active,seed,false,true,.5);hzd_ring_flow(_h,g,_age,_h.active,seed);return true;
        case "dragon_meteor_ring":if(g.shape=="ring")hz_act_fire_sea(g,_age,_h.active,seed,false);else{hz_act_magma(g,_age,_h.active,seed,true);hz_act_fire_sea(g,_age,_h.active,seed,false,false);}return true;
        case "dragon_magma":hz_act_magma(g,_age,_h.active,seed,false);hz_act_fire_sea(g,_age,_h.active,seed,false,false,hzd_ground_density());return true; // the fire tornado rises from it (scripts/hazard_depth)
        case "dragon_magma_cell":hz_act_magma(g,_age,_h.active,seed,false);hz_act_fire_sea(g,_age,_h.active,seed,false,false);return true;
        case "dragon_meteor_cell":hz_act_magma(g,_age,_h.active,seed,true);return true;  // impact crater in every cell
        case "dragon_burn_cell":hz_act_fire_sea(g,_age,_h.active,seed,false);hzd_cell_embers(g,_age,_h.active,seed);return true; // the cells keep burning, embers rise
        case "dragon_meteor":hz_act_magma(g,_age,_h.active,seed,true);hz_act_fire_sea(g,_age,_h.active,seed,false,false);return true;
        case "dragon_slam":case "dragon_vortex":{
            if(_age>_h.active)return true;
            var o=_h.ring_origin,ring=hz_ring_at(_h,_age),sd=round(o.x*.37+o.y*.71); // the hit test reads the same ring
            // the slam is its dust wave only: the flat disc over the whole reach went with the markers (user 01.12.2026,
            // picture 3; it was still on the dragon test pictures of 02.12.2026)
            if(k=="dragon_slam")hzd_earth_wave(ring,_age,_h.active,sd); // a wave of earth with height (02.12.2026, scripts/hazard_depth)
            else {hz_act_fire_sea(ring,_age,_h.active,sd,false);hz_act_spiral(ring,_age,_h.active,sd);}
            return true;
        }
        case "dragon_bite":case "dragon_tail":hz_act_swipe(g,_age,k=="dragon_tail",seed);return true;
    }
    return false;
}
/// The falling meteor: a dark rock with glowing cracks inside a hot glow, a tapered flame trail back along its path.
function hz_meteor_rock(_g,_p,_t,_seed,_dx=-50,_dy=-300,_lite=false) {
    // _dx,_dy: where the rock starts relative to its impact point (default: steep from the upper left)
    var dl=max(1,point_distance(0,0,_dx,_dy)),pal=vfx_palette(1),rx=_g.x+_dx*(1-_p),ry=_g.y+_dy*(1-_p),ux=-_dx/dl,uy=-_dy/dl,s=round(6+5*_p),len=22+22*_p;
    if(variable_struct_exists(_g,"dragon"))hzd_meteor_trail(rx,ry,ux,uy,_seed); // the dragon's meteors pull a layered tail (02.12.2026)
    gpu_set_blendmode(bm_add);hz_soft_glow(rx,ry,s*3.2,pal[0],.55);if(!_lite)hz_soft_glow(rx,ry,s*1.8,pal[1],.35);gpu_set_blendmode(bm_normal);
    var lay=[[s*2.6,pal[0],.8],[s*1.8,pal[1],.9],[max(2,s*.9),pal[2],1]];
    // _lite (boards: a rock per cell): two layers with three segments instead of three with five
    for(var L=_lite ? 1 : 0;L<3;L++)for(var i=0;i<5;i+=(_lite ? 2 : 1)){var d0=len*i/5,d1=len*min(5,i+(_lite ? 2 : 1))/5,w=max(1,round(lay[L][0]*(1-i/6)*(.85+.15*sin(_t*30+i+L))));
        vfx_pixel_line(rx-ux*d0,ry-uy*d0,rx-ux*d1,ry-uy*d1,w,lay[L][1],lay[L][2]*(1-i*.15));}
    var x0=round(rx),y0=round(ry);
    draw_set_alpha(1);draw_set_color(make_color_rgb(54,34,28));draw_circle(x0,y0,s,false);draw_circle(x0+1,y0-1,s-1,false);
    draw_set_color(make_color_rgb(96,64,50));draw_circle(x0-round(s*.3),y0-round(s*.3),max(1,round(s*.5)),false);
    draw_set_color(pal[1]);draw_rectangle(x0+1,y0-1,x0+3,y0,false);draw_rectangle(x0-3,y0+2,x0-2,y0+3,false);draw_set_color(pal[2]);draw_point(x0+2,y0);draw_point(x0-1,y0+1);
}

/// Screen rectangle of the dragon's body (per frame): ground elements there would lie on the body, so they are skipped
/// (the body stands in front of the ground; the fill below stays so the hit area is never hidden).
function hz_boss_rect() {
    global.hz_brl=0;global.hz_brr=0;global.hz_brt=0;global.hz_brb=0;global.hz_prl=0;global.hz_prr=0;global.hz_prt=0;global.hz_prb=0;
    if(instance_exists(ObjectPlayer)){var pl=ObjectPlayer;global.hz_prl=pl.x-17;global.hz_prr=pl.x+17;global.hz_prt=pl.y-46;global.hz_prb=pl.y+6;} // sprite width of the figure (visual-qa 27.11.)
    if(!variable_global_exists("active_boss") || !instance_exists(global.active_boss))return;
    var b=global.active_boss;if(!b.dragon_enabled || !variable_instance_exists(b,"visual_height"))return;
    var vh=b.visual_height;global.hz_brl=b.x-vh*.42;global.hz_brr=b.x+vh*.42;global.hz_brt=b.y-vh*.85;global.hz_brb=b.y-6;
}

/// Active picture of an attack without a look of its own, by element (30.11.2026: no framed surfaces any more): fire
/// burns, ice and earth shoot up as shards, lightning crackles, poison boils. Always over exactly the hit geometry, the
/// edge carried by the elements standing along it.
/// _tech (K46): lasting areas (0.8 s and longer) of every element but lightning show the field of the technique book
/// (Flaeche, hz_act_field) instead of the drawn shards, bubbles and flame cones; rings, lanes and cells keep their look
/// (Welle/Ring waits for Codex), the dragon passes false (its own surfaces).
function hz_act_auto(_g,_el,_age,_active,_seed,_tech=true) {
    if(_tech && _active>=.8 && _el!=3 && _g.shape!="ring" && !geo_is_line(_g) && !geo_is_checker(_g) && tech_sprite("flaeche","k")>=0){var k=hz_act_fade(_age,_active);if(k>0)hz_act_field(_g,_age,_seed,_el,k);return;}
    switch(_el) {
        case 2:hz_act_spikes(_g,_age,_active,_seed,2);return;
        case 5:case 0:hz_act_spikes(_g,_age,_active,_seed,5);return;
        case 3:case 6:hz_act_element(_g,_el,_age,_active,_seed);return;
    }
    hz_act_fire(_g,_age,_active,_seed,false,_el<1 ? 1 : _el); // fire, arcane and light burn in their own colours
}
/// Shards over the hit area (ice crystals, rock): they shoot up at once, stand while the area hurts and sink back.
function hz_act_spikes(_g,_age,_active,_seed,_el) {
    var k=_age<=_active ? 1 : clamp(1-(_age-_active)/.3,0,1);if(k<=0)return;
    if(_active>=.8 && !geo_is_line(_g) && !geo_is_checker(_g) && tech_sprite("flaeche","k")>=0){hz_act_field(_g,_age,_seed,_el,k);return;} // K46: lasting areas as Flaeche
    var live=_age<=_active,rise=clamp(.45+_age/.05,0,1)*(live ? 1 : k),pal=vfx_palette(_el),v=combat_view_rect(),vg=hz_vis_g(_g),round_shape=!geo_is_checker(_g) && !geo_is_line(_g);
    var inner=hz_act_budget(clamp(round(geo_area(vg)/520),8,70)),e=round_shape ? hz_pre_edge_pts(_g,13) : [],n=inner+hz_act_budget(array_length(e));
    var dark=merge_color(pal[0],c_black,.72),body=live ? pal[1] : merge_color(pal[1],c_gray,.6),side=live ? pal[0] : merge_color(pal[0],c_gray,.6);
    geo_fill(_g,dark,k*.34); // darkened ground under the shards (never a bright sheet)
    for(var i=0;i<n;i++) {
        var h=vfx_hash(i,_seed+95)*.5+.5,pt;
        if(i<inner)pt=geo_sample(vg,vfx_hash(i,_seed+91)*.5+.5,vfx_hash(i,_seed+93)*.5+.5);else pt={x:e[i-inner][0],y:e[i-inner][1]};
        if(pt.x<v.left-10 || pt.x>v.right+10 || pt.y<v.top-4 || pt.y>v.bottom+30)continue;
        if(i<inner && !telegraph_contains(_g,pt.x,pt.y))continue;
        if(pt.x>global.hz_prl-6 && pt.x<global.hz_prr+6 && pt.y>global.hz_prt && pt.y<global.hz_prb+22)continue; // the figure stays visible
        var x0=round(pt.x),y0=round(pt.y),hh=max(3,round((13+16*h)*rise*(i<inner ? 1 : .7))),lean=round((h-.5)*7);
        draw_set_alpha(k);draw_set_color(dark);draw_triangle(x0-5,y0,x0+5,y0,x0+lean,y0-hh-1,false);
        draw_set_color(body);draw_triangle(x0-3,y0,x0+3,y0,x0+lean,y0-hh+2,false);
        draw_set_color(side);draw_triangle(x0,y0,x0+3,y0,x0+lean,y0-hh+2,false);
        if(live){draw_set_color(pal[2]);draw_rectangle(x0+lean-1,y0-hh,x0+lean,y0-hh+2,false);}
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Lightning (crackling arcs over a glowing ground) and poison (a boiling pool with rising bubbles) over the hit area.
function hz_act_element(_g,_el,_age,_active,_seed) {
    var k=hz_act_fade(_age,_active);if(k<=0)return;
    var pal=vfx_palette(_el),t=current_time/1000,v=combat_view_rect(),vg=hz_vis_g(_g),area=geo_area(vg);
    geo_fill(_g,merge_color(pal[0],c_black,.78),k*(_el==6 ? .4 : .28));
    gpu_set_blendmode(bm_add);
    geo_fill(_g,pal[0],k*(.06+.03*sin(t*11+_seed)));
    var gn=hz_act_budget(clamp(round(area/9000),3,12));
    for(var i=0;i<gn;i++){var pt=geo_sample(vg,.1+.8*(vfx_hash(i,_seed+101)*.5+.5),.1+.8*(vfx_hash(i,_seed+103)*.5+.5));if(telegraph_contains(_g,pt.x,pt.y))hz_soft_glow(pt.x,pt.y,18+16*sin(t*3+i),pal[0],k*.3);}
    gpu_set_blendmode(bm_normal);
    hz_act_embers(_g,vg,area,k,t,_seed,pal,v);
    if(_el==3){hz_crackle(_g,t,k,_seed);hz_crackle(_g,t+.37,k*.8,_seed+5);}
    else {
        var n=hz_act_budget(clamp(round(area/700),8,90));
        for(var i=0;i<n;i++) {
            var h0=vfx_hash(i,_seed+31)*.5+.5,life=t*(1.1+h0)+h0*3,cyc=floor(life),q=life-cyc;
            var pt=geo_sample(vg,vfx_hash(i*7+cyc,_seed+33)*.5+.5,vfx_hash(i*5+cyc,_seed+35)*.5+.5);
            if(pt.x<v.left-8 || pt.x>v.right+8 || pt.y<v.top-8 || pt.y>v.bottom+12 || !telegraph_contains(_g,pt.x,pt.y))continue;
            var x0=round(pt.x),y0=round(pt.y-q*6),r=q<.75 ? 1+round(2*q) : 3;
            draw_set_alpha(k*(q<.8 ? .85 : (1-q)/.2*.85));draw_set_color(q<.5 ? pal[1] : pal[2]);draw_circle(x0,y0,r,q>=.75); // a bubble swells, then bursts as a ring
        }
    }
    // the edge: elements along the boundary instead of a line
    var e=(geo_is_checker(_g) || geo_is_line(_g)) ? [] : hz_pre_edge_pts(_g,10),m=hz_act_budget(array_length(e));
    for(var i=0;i<m;i++){var h=vfx_hash(i,_seed+13)*.5+.5;if(h<.25)continue;var f=.5+.5*sin(t*(7+6*h)+i);
        draw_set_alpha(k*(.45+.55*f));draw_set_color(h>.6 ? pal[2] : pal[1]);draw_rectangle(round(e[i][0]),round(e[i][1])-(_el==3 ? round(3*f) : 1),round(e[i][0])+1,round(e[i][1]),false);}
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Thorn burst of the environment (world progression): spikes shoot up over the exact hit circle and sink back.
function hz_act_thorns(_g,_age,_active,_seed) {
    var k=_age<=_active ? 1 : clamp(1-(_age-_active)/.3,0,1);if(k<=0)return; // full from the first hitting frame
    var live=_age<=_active,rise=clamp(.45+_age/.05,0,1)*(live ? 1 : k),tp=vfx_palette(5),inner=hz_act_budget(clamp(round(geo_area(_g)/420),8,48)),e=hz_pre_edge_pts(_g,13),n=inner+hz_act_budget(array_length(e));
    geo_fill_band(_g,_g.radius*.6,_g.radius,make_color_rgb(22,14,11),k*.6);
    geo_fill_band(_g,0,_g.radius*.6,live ? merge_color(tp[0],tp[1],.5) : make_color_rgb(96,92,88),k*.42);
    for(var i=0;i<n;i++) {
        var h=vfx_hash(i,_seed+95)*.5+.5,pt;
        if(i<inner)pt=geo_sample(_g,vfx_hash(i,_seed+91)*.5+.5,vfx_hash(i,_seed+93)*.5+.5);else pt={x:e[i-inner][0],y:e[i-inner][1]}; // spikes along the rim carry the edge
        if(pt.x>global.hz_prl-6 && pt.x<global.hz_prr+6 && pt.y>global.hz_prt && pt.y<global.hz_prb+22)continue; // the figure stays visible (rank 1)
        var x0=round(pt.x),y0=round(pt.y),hh=max(3,round((16+18*h)*rise*(i<inner ? 1 : .7))),lean=round((h-.5)*8);
        draw_set_alpha(k);draw_set_color(make_color_rgb(26,16,13));draw_triangle(x0-6,y0,x0+6,y0,x0+lean,y0-hh-1,false);
        draw_set_color(live ? make_color_rgb(170,140,100) : make_color_rgb(128,124,118));draw_triangle(x0-4,y0,x0+3,y0,x0+lean,y0-hh+2,false);
        draw_set_color(live ? make_color_rgb(104,76,52) : make_color_rgb(84,82,78));draw_triangle(x0,y0,x0+3,y0,x0+lean,y0-hh+2,false);
        if(live){draw_set_color(make_color_rgb(240,228,198));draw_rectangle(x0+lean-1,y0-hh,x0+lean,y0-hh+2,false);}
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
