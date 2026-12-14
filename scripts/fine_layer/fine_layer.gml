/// Sharp layer (K65, user 14.12.2026: the new looks in every level, never on the old pixel grid). The painted looks
/// (scripts/player_looks, 2 image pixels per world unit) are not drawn into the 960x540 pixel layer: ObjectPlayer Draw
/// leaves their body out there and draws only what lies around it (shadow, ring, auras, fox, health bar). fine_draw
/// (ObjectController Draw End, once the light map of the frame exists) draws afterimages, flail and body into a surface
/// of the output size with the camera of the frame, tested against the depth of walls and pillars and lit by the same
/// light map, then the silhouette behind walls; render_present lays it over the pixel layer. So the figure lies in front
/// of the enemies and effects of the pixel layer, accepted until the whole game uses the new standard (Visuelles
/// Leitbild 4.4). An output wider than FINE_MAX_W is drawn at that width and scaled.
#macro FINE_MAX_W 3840
global.fine_pass=false; // true while the sharp layer draws: w3_blendmode keeps the coverage in alpha (scripts/world3d)
function fine_state() {static s={surf:-1,ready:false,room:-1};return s;}
/// ObjectController Draw End (after atmosphere_draw): true when it drew the figure this frame.
function fine_draw() {
    var S=fine_state();S.ready=false;
    if(!instance_exists(ObjectPlayer))return false;
    var p=instance_find(ObjectPlayer,0);
    if(!variable_instance_exists(p,"visual_fine") || !p.visual_fine)return false;
    var w3=w3_on();
    if(w3 ? !array_contains(global.w3.hidden,p) : !p.visible)return false; // the 3D level hides what it draws itself
    var o=render_out_rect(),k=min(1,FINE_MAX_W/max(1,o.w)),fw=max(1,round(o.w*k)),fh=max(1,round(o.h*k));
    if(!surface_exists(S.surf) || surface_get_width(S.surf)!=fw || surface_get_height(S.surf)!=fh) {
        if(surface_exists(S.surf))surface_free(S.surf);
        S.surf=surface_create(fw,fh);
        if(!surface_exists(S.surf))return false;
    }
    var mv=matrix_get(matrix_view),mp=matrix_get(matrix_projection),mw=matrix_get(matrix_world),tf=gpu_get_texfilter(),me=gpu_get_tex_mip_enable(),mf=gpu_get_tex_mip_filter();
    surface_set_target(S.surf);
    draw_clear_alpha(c_black,0);draw_clear_depth(1);
    if(w3) {
        var W=global.w3;
        matrix_set(matrix_view,W.view);matrix_set(matrix_projection,W.pid);matrix_set(matrix_world,matrix_build_identity());
        gpu_set_ztestenable(true);gpu_set_zwriteenable(true);gpu_set_cullmode(cull_noculling);
        gpu_set_colorwriteenable(false,false,false,false);
        w3_world_submit(false);hydra_fx_depth();b3d_depth(); // what hides a figure in the pixel layer (w3_layer_begin)
        gpu_set_colorwriteenable(true,true,true,true);gpu_set_zwriteenable(false);
    } else {matrix_set(matrix_view,mv);matrix_set(matrix_projection,mp);matrix_set(matrix_world,matrix_build_identity());}
    global.fine_pass=true;
    gpu_set_blendmode_ext_sepalpha(bm_src_alpha,bm_inv_src_alpha,bm_one,bm_inv_src_alpha); // colours premultiplied, coverage in alpha
    gpu_set_texfilter(true);gpu_set_tex_mip_enable(mip_on);gpu_set_tex_mip_filter(tf_linear);
    with(p) {
        fine_decoy_draw(id);
        w3_up(x,y);
        fx_dash_draw(id,2); // afterimages of the dash (the speed lines stay in the pixel layer)
        if(visual_actor=="hero")alt_flail_draw(false);
        player_body_draw();
        if(visual_actor=="hero")alt_flail_draw(true);
    }
    gpu_set_tex_mip_enable(me);gpu_set_tex_mip_filter(mf);
    if(w3){gpu_set_ztestenable(false);w3_ground();}
    fine_light(w3);
    gpu_set_blendmode_ext_sepalpha(bm_src_alpha,bm_inv_src_alpha,bm_one,bm_inv_src_alpha);
    if(w3)with(p)fine_behind();
    global.fine_pass=false;
    gpu_set_texfilter(tf);
    surface_reset_target();
    matrix_set(matrix_view,mv);matrix_set(matrix_projection,mp);matrix_set(matrix_world,mw);
    gpu_set_blendmode(bm_normal);
    S.ready=true;S.room=room;
    return true;
}
/// The light of the pixel layer on the figure (atmosphere_draw, called in ObjectController): the same light map as
/// twice light times colour, colour channels only; without a running round the cool ambient of the 3D level
/// (w3_draw_instances). The additive glare of flashes is not repeated here.
function fine_light(_w3) {
    gpu_set_colorwriteenable(true,true,true,false);
    if(global.round_active && variable_instance_exists(id,"light_surface") && surface_exists(light_surface)) {
        var r=combat_view_rect();
        if(_w3)w3_zero();
        gpu_set_texfilter(true);gpu_set_blendmode_ext(bm_dest_colour,bm_src_colour);draw_set_alpha(1);draw_set_color(c_white);
        var soft=shader_is_compiled(sh_fx_light);if(soft)shader_set(sh_fx_light);
        draw_surface_stretched(light_surface,r.left,r.top,r.right-r.left,r.bottom-r.top);
        if(soft)shader_reset();
        if(_w3)w3_ground();
    } else if(_w3) {
        var W=global.w3;gpu_set_blendmode_ext(bm_dest_colour,bm_zero);
        draw_set_color(W.tint);draw_rectangle(W.fx-4000,W.fy-4000,W.fx+4000,W.fy+4000,false);draw_set_color(c_white);
    }
    gpu_set_colorwriteenable(true,true,true,true);
}
/// The part of the painted figure that a wall hides, as the flat bright silhouette of w3_hero_behind (call in the player).
function fine_behind() {
    if(!variable_instance_exists(id,"fx_draw") || !is_struct(fx_draw) || !sprite_exists(fx_draw.spr))return;
    gpu_set_ztestenable(true);gpu_set_zfunc(cmpfunc_greater);gpu_set_fog(true,make_color_rgb(150,230,240),0,0);
    w3_up(x,y);draw_sprite_ext(fx_draw.spr,fx_draw.frame,fx_draw.x,fx_draw.y,fx_draw.xs,fx_draw.ys,0,c_white,.62);
    gpu_set_fog(false,c_white,0,0);gpu_set_zfunc(cmpfunc_lessequal);gpu_set_ztestenable(false);
    w3_ground();
}
/// The after-image of the ghost step (scripts/abilities_v3 ab3_pv_draw draws it for the pixel looks): the figure of the
/// last frame, tinted, where the hero stood (call in the player).
function fine_decoy_draw(_pl) {
    var S=ab3_pv_state();
    if(!is_struct(S) || S.decoy.t<=0 || !variable_instance_exists(_pl,"fx_draw") || !is_struct(_pl.fx_draw) || !sprite_exists(_pl.fx_draw.spr))return;
    var d=_pl.fx_draw;w3_up(S.decoy.x,S.decoy.y);
    draw_sprite_ext(d.spr,d.frame,S.decoy.x,S.decoy.y,d.xs,d.ys,0,make_color_rgb(170,200,255),.35*clamp(S.decoy.t/.4,0,1));
}
/// render_present and w3_capture: the sharp layer of this frame over the pixel layer, premultiplied.
function fine_present(_x,_y,_w,_h) {
    var S=fine_state();
    if(!S.ready || S.room!=room || !surface_exists(S.surf))return;
    gpu_set_blendenable(true);gpu_set_blendmode_ext(bm_one,bm_inv_src_alpha);
    gpu_set_texfilter(surface_get_width(S.surf)!=_w);
    draw_surface_stretched(S.surf,_x,_y,_w,_h);
    gpu_set_texfilter(false);
}
/// Recordings and tests outside a 3D level: pixel layer plus sharp layer, in the size of the pixel layer.
function fine_capture(_file) {
    var w=surface_get_width(application_surface),h=surface_get_height(application_surface),s=surface_create(w,h);
    surface_set_target(s);draw_clear(c_black);
    gpu_set_blendmode_ext(bm_one,bm_inv_src_alpha);draw_surface(application_surface,0,0);
    fine_present(0,0,w,h);
    gpu_set_blendmode(bm_normal);surface_reset_target();
    surface_save(s,_file);surface_free(s);
}
