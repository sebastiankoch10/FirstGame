/// Bounded, half-resolution world lighting. HUD/telegraphs stay above it.
/// Overbright since 26.11. (Grafik-Overhaul): the light map is applied twice (2 * light * world), so 0.5 in the map is
/// neutral and light sources can brighten the world up to double instead of only lifting the darkness. Every source
/// therefore writes half its strength (LIGHT_SCALE); the ambient comes from the level profile (fx_level_profile).
#macro LIGHT_SCALE .5
// Since K46 (03.12.2026, style rule set 8.5) the map holds half of that again and sh_fx_light doubles it with a soft
// knee, so stacked lights never clip into a flat disc with an edge. Lights also fall off smoothly to zero.
#macro LIGHT_STORE .5
#macro LIGHT_RADIUS_MAX 320
function atmosphere_init() {
    light_surface=-1; light_sprite=-1; light_width=0; light_height=0;
    light_camera=camera_create_view(0,0,128,128,0,noone,-1,-1,-1,-1);
    global.light_pulses=[]; global.light_metrics={sources:0,draw_ms:0};
}
function light_pulse(_x,_y,_radius,_color,_strength=1,_duration=0.22) {
    if(!variable_global_exists("light_pulses")) global.light_pulses=[];
    if(light_merge(global.light_pulses,_x,_y,_radius,_color,_strength,_duration))return;
    if(array_length(global.light_pulses)>=40) array_delete(global.light_pulses,0,1);
    array_push(global.light_pulses,{x:_x,y:_y,radius:_radius,color:_color,strength:_strength,life:_duration,total:_duration});
}
/// Strong, short light flash for powerful attacks (Phase 2A): an intense light source, an additive glare on the world
/// and an optional lift of the ambient darkness (_lift 0..1, e.g. lightning). Scaled down by "Lichtblitze: Reduziert".
/// Always fired on the damage event of the attack, so light and hit stay in sync.
function light_flash(_x,_y,_radius,_color,_strength=1.4,_duration=.28,_lift=0,_glare=.55) {
    if(!variable_global_exists("light_flashes"))global.light_flashes=[];
    if(array_length(global.light_flashes)>=8)array_delete(global.light_flashes,0,1);
    var k=light_flash_reduced() ? .35 : 1;
    if(light_merge(global.light_flashes,_x,_y,_radius,_color,_strength*k,_duration))return;
    array_push(global.light_flashes,{x:_x,y:_y,radius:_radius,color:_color,strength:_strength*k,life:_duration,total:_duration,lift:_lift*k,glare:_glare*k});
}
/// Light of own attacks (user 04.12.2026, "feiner und leiser"): half the strength and four fifths of the radius of
/// the same call to light_pulse / light_flash, so the hero's effects light the scene less than the dangers of the boss.
#macro OWN_LIGHT .5
function light_own(_x,_y,_radius,_color,_strength=1,_duration=.22) {light_pulse(_x,_y,_radius*.8,_color,_strength*OWN_LIGHT,_duration);}
function light_own_flash(_x,_y,_radius,_color,_strength=1.4,_duration=.28,_lift=0,_glare=.55) {light_flash(_x,_y,_radius*.8,_color,_strength*OWN_LIGHT,_duration,_lift*OWN_LIGHT,_glare*OWN_LIGHT);}
/// No stacking (style rule set 8.5): a light of the same colour within half its radius of a living one renews that one
/// (strongest wins, life restarts) instead of adding a second one on top. Returns true when merged.
function light_merge(_list,_x,_y,_radius,_color,_strength,_duration) {
    for(var i=array_length(_list)-1;i>=0;i--){var p=_list[i];
        if(p.color!=_color || point_distance(p.x,p.y,_x,_y)>max(p.radius,_radius)*.5)continue;
        p.radius=max(p.radius*p.life/p.total,_radius);p.strength=max(p.strength*p.life/p.total,_strength);p.x=_x;p.y=_y;p.life=_duration;p.total=_duration;return true;}
    return false;
}
function light_flash_reduced() {
    if(!variable_global_exists("flash_reduced_level")){ini_open("firstgame_settings.ini");global.flash_reduced_level=ini_read_real("Grafik","blitze",0)!=0;ini_close();}
    return global.flash_reduced_level;
}
function light_flash_toggle() {global.flash_reduced_level=!light_flash_reduced();ini_open("firstgame_settings.ini");ini_write_real("Grafik","blitze",global.flash_reduced_level ? 1 : 0);ini_close();}
function light_flash_label() {return light_flash_reduced() ? ": Reduziert" : ": Normal";}
/// Ambient lift of all active flashes (strongest wins), eased out quickly.
function light_flash_lift() {
    var best={k:0,col:c_white};if(!variable_global_exists("light_flashes"))return best;
    for(var i=0;i<array_length(global.light_flashes);i++){var f=global.light_flashes[i],k=f.lift*power(f.life/f.total,2);if(k>best.k){best.k=k;best.col=merge_color(f.color,c_white,.55);}}
    return best;
}
function atmosphere_step(_dt) {
    if(!variable_global_exists("light_flashes")) global.light_flashes=[];
    for(var i=array_length(global.light_flashes)-1;i>=0;i--){global.light_flashes[i].life-=_dt;if(global.light_flashes[i].life<=0)array_delete(global.light_flashes,i,1);}
    if(!variable_global_exists("light_pulses")) global.light_pulses=[];
    for(var i=array_length(global.light_pulses)-1;i>=0;i--) {
        global.light_pulses[i].life-=_dt;
        if(global.light_pulses[i].life<=0) array_delete(global.light_pulses,i,1);
    }
}
function atmosphere_source(_x,_y,_radius,_color,_strength,_rect) {
    if(global.light_metrics.sources>=72 || _radius<=0) return;
    _radius=min(_radius,LIGHT_RADIUS_MAX); // upper limit of every light (style rule set 8.5)
    if(_x+_radius<_rect.left || _x-_radius>_rect.right || _y+_radius<_rect.top || _y-_radius>_rect.bottom) return;
    draw_sprite_ext(light_sprite,0,(_x-_rect.left)*0.5,(_y-_rect.top)*0.5,_radius/128,_radius/128,0,_color,_strength*LIGHT_SCALE*LIGHT_STORE);
    fx_probe_add(_x,_y,_radius,_color,_strength*LIGHT_SCALE); // key light of the figure (rim light, shadow direction)
    global.light_metrics.sources++;
}
function atmosphere_draw() {
    if(!instance_exists(ObjectPlayer) || !global.round_active) return;
    var stamp=get_timer(),r=combat_view_rect(),ww=ceil((r.right-r.left)*0.5),hh=ceil((r.bottom-r.top)*0.5);
    var old_view=matrix_get(matrix_view),old_projection=matrix_get(matrix_projection);
    if(!sprite_exists(light_sprite)) {
        // smooth falloff (1-d^2)^2: reaches zero with zero slope, so no light shows an edge (style rule set 8.5; the
        // linear gradient of draw_circle_color drew a visible rim where lights were strong)
        var temp=surface_create(128,128); if(!surface_exists(temp)) return;
        var buf=buffer_create(128*128*4,buffer_fixed,1);
        for(var yy=0;yy<128;yy++)for(var xx=0;xx<128;xx++){var dx=(xx+.5-64)/64,dy=(yy+.5-64)/64,d=dx*dx+dy*dy,c=d>=1 ? 0 : round(255*sqr(1-d));buffer_write(buf,buffer_u8,c);buffer_write(buf,buffer_u8,c);buffer_write(buf,buffer_u8,c);buffer_write(buf,buffer_u8,255);}
        buffer_set_surface(buf,temp,0);buffer_delete(buf);
        light_sprite=sprite_create_from_surface(temp,0,0,128,128,false,false,64,64);surface_free(temp);
        matrix_set(matrix_view,old_view);matrix_set(matrix_projection,old_projection);
    }
    if(!surface_exists(light_surface) || light_width!=ww || light_height!=hh) {
        if(surface_exists(light_surface)) surface_free(light_surface);
        light_surface=surface_create(ww,hh);light_width=ww;light_height=hh;
    }
    if(!surface_exists(light_surface)) return;
    var old_world=matrix_get(matrix_world);matrix_set(matrix_world,matrix_build_identity());
    surface_set_target(light_surface);camera_set_view_size(light_camera,ww,hh);camera_apply(light_camera);
    fx_probe_reset();
    var lift=light_flash_lift(),amb=merge_color(weather_ambient(),lift.col,clamp(lift.k,0,.85)),ak=LIGHT_SCALE*(lift.k>0 ? lerp(fx_level_profile().ambient_k,1,clamp(lift.k,0,1)) : fx_level_profile().ambient_k);
    ak*=LIGHT_STORE;draw_clear(make_color_rgb(color_get_red(amb)*ak,color_get_green(amb)*ak,color_get_blue(amb)*ak));
    global.light_metrics.sources=0;gpu_set_blendmode(bm_add);
    atmosphere_source(ObjectPlayer.x,ObjectPlayer.y-18,210,make_color_rgb(172,186,188),0.72,r); // a little wider and brighter since the world is darker (29.11.2026): the figure and the ground around it stay readable
    if(w3_on())w3_lights(r); // fire bowls, blossoms, corals of the 3D level (scripts/world3d)
    equipment_lights(r);spell_vfx_lights(r);fx_attacks_lights(r);fx_world_lights(r);hz_pre_lights(r);atmos_lights(r);
    for(var i=0;i<array_length(global.light_pulses);i++) {
        var p=global.light_pulses[i];atmosphere_source(p.x,p.y,p.radius,p.color,p.strength*p.life/p.total,r);
    }
    if(variable_global_exists("light_flashes"))for(var i=0;i<array_length(global.light_flashes);i++) {
        // overbright light: flashes write less into the map than before (they clipped at 1x, now they could reach 2x)
        var f=global.light_flashes[i],k=power(f.life/f.total,1.5)*.6;atmosphere_source(f.x,f.y,f.radius,f.color,f.strength*k,r);atmosphere_source(f.x,f.y,f.radius*.45,c_white,f.strength*k*.6,r);
    }
    // Charge light: the dragon's mouth brightens while fire gathers (synchronised with vfx_charge).
    if(instance_exists(global.active_boss) && global.active_boss.dragon_enabled && global.active_boss.boss_state=="windup" && (global.active_boss.boss_cast=="beam" || global.active_boss.boss_cast=="arc" || global.active_boss.boss_cast=="sweep")) {
        var bb=global.active_boss,m=dragon_mouth(bb,false),cp=clamp(bb.v2_state_age/max(.1,bb.enc_cfg.warning),0,1);
        atmosphere_source(m.x,m.y,80+130*cp,style_ramp(1,1)[2],.25+.6*cp,r); // enemy fire (style_colors); peak lower since 04.12.2026 (the mouth lit the whole body)
    }
    if(instance_exists(global.active_boss) && global.active_boss.dragon_enabled && global.active_boss.boss_state=="active") {
        var g=dragon_attack_geometry(global.active_boss);
        // overbright light: the beam lights the ground along it, not the body that breathes it (K46 Block 1, 04.12.2026:
        // the late beam tinted the whole dragon light yellow): small at the mouth, the strongest at the end
        var fc=style_ramp(1,1);
        atmosphere_source(lerp(g.x,g.ex,.22),lerp(g.y,g.ey,.22),110,fc[1],.25,r); // in front of the mouth: the head behind it stays unlit
        atmosphere_source(lerp(g.x,g.ex,.55),lerp(g.y,g.ey,.55),200,fc[2],0.42,r);
        atmosphere_source(g.ex,g.ey,190,merge_color(fc[2],fc[3],.35),0.7,r);
    }
    var types=[ObjectFireball,ObjectLightningball];
    for(var t=0;t<2;t++) for(var i=0;i<instance_number(types[t]);i++) {
        // light of the flight: smaller since 04.12.2026 (user: "den Kreis von dem Leuchten ein bisschen kleiner"), colours
        // from the central table (fire, ice, lightning)
        var p=instance_find(types[t],i),col=style_ramp([1,2,3][t])[2];
        atmosphere_source(p.x,p.y,t==0 ? 85 : 70,col,0.7,r);
    }
    // Budget guarantees projectiles/player/impacts priority over crowded status lights.
    for(var i=0;i<array_length(global.chain_segments);i++) {
        var e=global.chain_segments[i];atmosphere_source(e.bx,e.by,155,style_ramp(3)[1],e.life/0.16,r); // lightning ramp (style_colors)
    }
    var enemies=[ObjectBossMonster,ObjectMonster];
    for(var t=0;t<2;t++) for(var i=0;i<instance_number(enemies[t]);i++) {
        if(global.light_metrics.sources>=72) break;
        var e=instance_find(enemies[t],i);
        if(e.burn_time>0) atmosphere_source(e.x,e.y-18,100,style_ramp(1)[2],0.7+0.10*sin(current_time/83+e.particle_phase),r);
        else if(e.shock_time>0) atmosphere_source(e.x,e.y-18,105,style_ramp(3)[2],0.8,r);
        else if(e.slow_time>0) atmosphere_source(e.x,e.y-18,72,style_ramp(2)[2],0.5,r);
    }
    gpu_set_blendmode(bm_normal);surface_reset_target();matrix_set(matrix_world,old_world);
    matrix_set(matrix_view,old_view);matrix_set(matrix_projection,old_projection);
    // 3D level: the same map lights the 3D world in its shader (w3_present); here it lights the pixel layer, whose
    // coverage (alpha) must stay
    var w3=w3_on();if(w3){w3_lm_set(light_surface,r);w3_zero();gpu_set_colorwriteenable(true,true,true,false);}
    gpu_set_texfilter(true);gpu_set_blendmode_ext(bm_dest_colour,bm_src_colour);draw_set_alpha(1);draw_set_color(c_white); // 2 * light * world
    var soft=shader_is_compiled(sh_fx_light);if(soft)shader_set(sh_fx_light); // doubles the stored map with a soft knee
    draw_surface_stretched(light_surface,r.left,r.top,r.right-r.left,r.bottom-r.top);
    if(soft)shader_reset();
    // Additive glare of flashes on top of the lit world (short; never a permanent overexposure).
    if(variable_global_exists("light_flashes") && array_length(global.light_flashes)>0) {
        gpu_set_blendmode(bm_add);
        for(var i=0;i<array_length(global.light_flashes);i++){var f=global.light_flashes[i],k=power(f.life/f.total,2)*f.glare;draw_sprite_ext(light_sprite,0,f.x,f.y,f.radius/64,f.radius/64,0,f.color,k);}
    }
    gpu_set_blendmode(bm_normal);gpu_set_texfilter(false);
    if(w3){gpu_set_colorwriteenable(true,true,true,true);w3_ground();}
    global.light_metrics.draw_ms=(get_timer()-stamp)/1000;
}
function atmosphere_cleanup() {
    if(surface_exists(light_surface)) surface_free(light_surface);
    if(sprite_exists(light_sprite)) sprite_delete(light_sprite);
    camera_destroy(light_camera);
}
function boss_navigation_step(_b,_dt) {
    var cfg=boss_navigation_config(),r=combat_view_rect();
    _b.teleport_cooldown=max(0,_b.teleport_cooldown-_dt);
    var off=_b.x+_b.body_radius<r.left || _b.x-_b.body_radius>r.right || _b.y<r.top || _b.y-_b.visual_height>r.bottom;
    var distance=point_distance(_b.x,_b.y,ObjectPlayer.x,ObjectPlayer.y);
    _b.offscreen_time=off && distance>cfg.distance ? _b.offscreen_time+_dt : 0;
    if(_b.teleport_warning>0) {
        _b.teleport_warning-=_dt;
        if(_b.teleport_warning<=0) {
            light_pulse(_b.x,_b.y,180,style_ramp(4,1)[2],0.9);
            _b.x=_b.teleport_x;_b.y=_b.teleport_y;
            _b.teleport_cooldown=cfg.cooldown;_b.offscreen_time=0;
            _b.boss_state="intro";_b.boss_timer=1.1;
            light_pulse(_b.x,_b.y,260,style_ramp(4,1)[2],1,0.45);
        }
        return true;
    }
    if(_b.offscreen_time>=cfg.delay && _b.teleport_cooldown<=0) {
        for(var i=0;i<12;i++) {
            var angle=point_direction(ObjectPlayer.x,ObjectPlayer.y,_b.x,_b.y)+i*30;
            var safe=cfg.arrival+_b.body_radius;
            var xx=clamp(ObjectPlayer.x+lengthdir_x(safe,angle),_b.body_radius,room_width-_b.body_radius);
            var yy=clamp(ObjectPlayer.y+lengthdir_y(safe,angle),_b.visual_height,room_height-32);
            if(point_distance(xx,yy,ObjectPlayer.x,ObjectPlayer.y)<safe-8) continue;
            if(!population_spawn_safe(xx,yy)) continue;
            boss_cleanup(_b.id,true);global.active_boss=_b;global.boss_exists=true;
            _b.teleport_x=xx;_b.teleport_y=yy;_b.teleport_warning=0.8;return true;
        }
    }
    return false;
}
// Technical fallback only: ordinary distances are handled by the bosses' own announced catch-up moves (boss_choreo).
function boss_navigation_config() {static cfg={distance:850,delay:6,cooldown:12,arrival:210};return cfg;}
function boss_direction_draw() {
    if(!instance_exists(global.active_boss) || !instance_exists(ObjectPlayer)) return;
    var b=global.active_boss,p=ObjectPlayer,desired=point_direction(p.x,p.y,b.x,b.y);
    boss_direction_update(p,b,0.18);
    var a=p.boss_arrow_angle,xx=p.x+lengthdir_x(64,a),yy=p.y-12+lengthdir_y(64,a);
    draw_set_alpha(combat_target_visible(b) ? 0.55 : 0.95);draw_set_color(make_color_rgb(255,210,116));
    draw_triangle(xx+lengthdir_x(8,a),yy+lengthdir_y(8,a),xx+lengthdir_x(6,a+135),yy+lengthdir_y(6,a+135),xx+lengthdir_x(6,a-135),yy+lengthdir_y(6,a-135),false);
    draw_set_alpha(1);draw_set_color(c_white);
    if(b.teleport_warning>0) {
        draw_set_color(style_ramp(4,1)[1]);draw_circle(b.teleport_x,b.teleport_y,b.body_radius+20,true); // enemy arcane (K46)
        draw_set_color(c_white);
    }
}
function boss_direction_update(_pl,_boss,_blend) {
    var desired=point_direction(_pl.x,_pl.y,_boss.x,_boss.y);
    if(!variable_instance_exists(_pl,"boss_arrow_angle")) _pl.boss_arrow_angle=desired;
    _pl.boss_arrow_angle+=angle_difference(desired,_pl.boss_arrow_angle)*clamp(_blend,0,1);
}
/// contact_burst_*: ordinary enemies together take at most this share of the maximum life per window (order 28.11.,
/// untested design values): no invulnerability after a hit, but a crowd cannot kill in a single frame.
function loot_config() {static cfg={magnet_chance:0,magnet_speed:960,contact_interval:0.65,contact_burst_share:.3,contact_burst_window:.5};return cfg;} // share .35 until 09.12.2026, .125 until 17.12.2026 (user: 30 % per half second)
function boss_body_mask(_radius,_height) {
    if(!variable_global_exists("boss_masks")) global.boss_masks={};
    var key="r"+string(_radius)+"h"+string(_height);
    if(variable_struct_exists(global.boss_masks,key)) return variable_struct_get(global.boss_masks,key);
    var mask=sprite_duplicate(spr_fg_boss_golem);
    sprite_set_offset(mask,192,360);
    sprite_collision_mask(mask,false,2,192-_radius,360-min(310,_height*0.80),192+_radius,360,2,0);
    variable_struct_set(global.boss_masks,key,mask);return mask;
}
function combat_body_distance(_target,_x,_y) {
    if(_target.object_index==ObjectBossMonster) {
        var d=point_distance(_x,_y,clamp(_x,_target.bbox_left,_target.bbox_right),clamp(_y,_target.bbox_top,_target.bbox_bottom));
        // Composite bosses: head and neck are hit shapes of the same unit (dragon_parts; the hydra fills dp.shapes too).
        if(variable_instance_exists(_target,"dp") && _target.dp.active)d=min(d,dragon_parts_distance(_target,_x,_y));
        return d;
    }
    return max(0,point_distance(_x,_y,_target.x,_target.y-10)-_target.contact_radius);
}
function boss_large_draw() {
    if(variable_instance_exists(id,"court")){court_draw_actor(id);return;}
    if(variable_instance_exists(id,"hyd"))return; // the hydra is drawn before every figure (hydra_solid_draw)
    if(dragon_enabled) {var os=style_side_set(1);dragon_draw(id);style_side_set(os);return;} // enemy colours (style_colors)
    if(variable_instance_exists(id,"v2_enabled") && v2_enabled){bv2_actor_draw(id,false);return;}
    var frame=boss_state=="windup" ? 2 : ((boss_state=="recovery" || boss_state=="charge") ? 1 : 0); // 0 stand, 1 step, 2 fists raised
    if(variable_instance_exists(id,"mini_sprite") && mini_sprite>=0 && sprite_exists(mini_sprite)) {
        // own model per miniboss, baked at game size (tests/tools/bosses/build_minibosses.py): drawn unscaled on whole pixels
        draw_sprite_ext(mini_sprite,frame,px_snap(x),px_snap(y),image_xscale,1,0,hurt_flash_timer>0 ? make_color_rgb(255,200,180) : element_tint(id),1);
    } else {
        var spr=boss_data.species=="dragon" ? spr_fg_boss_dragon : spr_fg_boss_golem;
        var size=visual_height/330;
        draw_sprite_ext(spr,frame,x,y,size*image_xscale,size,0,hurt_flash_timer>0 ? make_color_rgb(255,200,180) : element_tint(id),1);
    }
    for(var i=0;i<3;i++) {
        var xx=x+(i-1)*18,yy=y-visual_height*0.4-((current_time div 90+i*3) mod 8);
        if(burn_time>0) {draw_set_color(style_ramp(1)[2]);draw_triangle(xx-3,yy+4,xx+3,yy+4,xx,yy-6,false);}
        if(slow_time>0) {draw_set_color(style_ramp(2)[1]);draw_triangle(xx,yy-5,xx-3,yy,xx+3,yy,false);}
        if(shock_time>0) {draw_set_color(style_ramp(3)[1]);draw_line_width(xx-4,yy,xx+3,yy-5,2);draw_line(xx+3,yy-5,xx,yy-9);}
    }
    draw_set_color(c_white);
}
/// Boss reward and, since 01.12.2026, a rare pickup of the run (run_pickup_spawn).
function magnet_drop(_x,_y,_guaranteed=false) {
    if(_guaranteed) return instance_create_layer(_x,_y,"Instances",ObjectMagnetOrb);
    return noone;
}
