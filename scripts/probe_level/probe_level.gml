/// The probe level "Tempel (Probe)" (K66, user 14.12.2026; Soll: docs/Design/Visuelles Leitbild & Animation.md 4.4).
/// The temple of level 2 in the new standard: no pixel grid. The world layer of figures and effects is drawn into an
/// application surface of 1920x1080 (2 image pixels per world unit) instead of 960x540, with filtered textures; the
/// painted art of Codex (tests/tools/art/import_probe_temple.py, sprites spr_probe_*) is drawn at scale PROBE_K, so on
/// Full HD every picture appears 1:1 and on 1440p and 4K the whole surface is scaled up softly (render_present).
/// Only what exists in the new standard appears here: the painted looks C, the Laubpavian as the whole horde, the
/// court bosses Seidenkoenigin, Glasheilige and Aschebraut with their painted poses, the painted pickups. Pixel-only
/// content (forest roles, guardians, equipment drops, elite auras, the strike pictures of the skeletons, the
/// Arkanistin) is off.
#macro PROBE_K .5          // world units per image pixel of the painted art
#macro PROBE_APP_W 1920    // application surface of the probe level: VIEW_W x 2
#macro PROBE_APP_H 1080
#macro PROBE_LEVEL 9       // index of the probe level in level_definitions (after the nine campaign levels)
#macro PROBE_ART 2.8       // art divisor of the Laubpavian: painted at the size of a warrior (monster scale 1.4 / PROBE_K)
#macro PROBE_BETWEEN .09   // seconds a painted transition of a court boss is shown after a change of pose
// every world drawing of the probe level is filtered, whatever a draw function asks for (render_present and the GUI
// keep their own choice): the same macro pattern as w3_blendmode (scripts/world3d)
#macro gpu_set_texfilter probe_texfilter
#macro probe_texfilter_base gpu_set_texfilter
function probe_texfilter(_on) {probe_texfilter_base(_on || (probe_on() && global.w3_draw));}

/// The running room is the 3D room and the chosen level is the probe.
function probe_on() {return room==RoomWorld3D && variable_global_exists("selected_level") && global.selected_level==PROBE_LEVEL;}
function level_is_probe(_index) {var d=level_def(_index);return variable_struct_exists(d,"probe") && d.probe;}
function probe_app_w() {return probe_on() ? PROBE_APP_W : VIEW_W;}
function probe_app_h() {return probe_on() ? PROBE_APP_H : VIEW_H;}
/// Classes with a look in the new standard (the painted looks C); the Arkanistin A is pixel art.
function probe_class_ok(_class) {return _class!="Mage";}
/// Test menu (run, scene, room): the probe has no Arkanistin yet, a test there falls back to the swordsman.
function probe_test_class(_level,_class) {return level_is_probe(_level) && !probe_class_ok(_class) ? "Sword" : _class;}
/// The six abilities of the probe (K66, chosen in the build): the forms Geschoss, Strahl and Nova, Aura, Schild and
/// Wall, drawn only by the swarm technique (soft dots here). The Begleiter is a pixel figure, so it waits; the forms
/// stay neutral (no element container, so no reactions with their pixel sheets).
function probe_pool() {static p=[401,403,405,501,502,505];return p;}

// ---------------------------------------------------------------- pickups (painted by Codex, K66 delivery 1)
/// The chest in place of draw_self (w3_draw_instances), its shine on the painted anchor.
function probe_chest_draw(_c) {
    var a=probe_anchor("chest");
    draw_sprite_ext(spr_probe_chest,0,_c.x,_c.y,PROBE_K,PROBE_K,0,c_white,1);
    gpu_set_blendmode(bm_add);
    draw_sprite_ext(spr_probe_shine,floor(current_time/90) mod 8,_c.x+a[0],_c.y+a[1],PROBE_K,PROBE_K,0,c_white,.85);
    gpu_set_blendmode(bm_normal);
}
/// The magnet orb (ObjectMagnetOrb Draw): the painted orb already holds the former factor 1.1.
function probe_magnet_draw(_m) {
    var yy=_m.y-12+sin(current_time/220)*2,a=probe_anchor("magnet");
    master_shadow_draw(_m.x,_m.y,12,4,.25);
    draw_sprite_ext(spr_probe_magnet,0,_m.x,yy,PROBE_K,PROBE_K,0,c_white,1);
    gpu_set_blendmode(bm_add);
    draw_sprite_ext(spr_probe_shine,floor(current_time/90+3) mod 8,_m.x+a[0],yy+a[1],PROBE_K,PROBE_K,0,c_white,.7);
    gpu_set_blendmode(bm_normal);
}
/// Potion and bomb of the run (run_pickup_draw): shadow and soft glow by the game, the painted body and its shine or fuse.
function probe_run_pickup_draw(_p) {
    var heal=_p.pickup_kind=="heal",gy=_p.y,yy=gy-10+sin(current_time/260+_p.x*.05)*2,pulse=.5+.5*sin(current_time/180);
    master_shadow_draw(_p.x,gy,8,3,.3);
    gpu_set_blendmode(bm_add);
    draw_sprite_ext(spr_probe_dot,0,_p.x,yy,.85+.06*pulse,.85+.06*pulse,0,heal ? make_color_rgb(255,96,120) : make_color_rgb(255,170,64),.22+.12*pulse);
    gpu_set_blendmode(bm_normal);
    draw_sprite_ext(heal ? spr_probe_heal : spr_probe_bomb,0,_p.x,yy,PROBE_K,PROBE_K,0,c_white,1);
    var a=probe_anchor(heal ? "heal" : "bomb");
    gpu_set_blendmode(bm_add);
    draw_sprite_ext(heal ? spr_probe_shine : spr_probe_fuse,floor(current_time/(heal ? 90 : 70)) mod 8,_p.x+a[0],yy+a[1],PROBE_K,PROBE_K,0,c_white,heal ? .6 : 1);
    gpu_set_blendmode(bm_normal);
}
/// One glowing point of an element cloud (element_clouds_draw): the painted light point of its element (7: the white of
/// experience), one or two units large, centred on _x/_y.
function probe_point_draw(_x,_y,_kind,_big) {
    draw_sprite_ext(spr_probe_point,clamp(_kind,0,7)*2+(_big ? 1 : 0),_x,_y,PROBE_K,PROBE_K,0,c_white,1);
}

// ---------------------------------------------------------------- soft particles (technique primitive of the agent)
/// fm_pb / fm_q / fm_run (scripts/forms) in the probe level: every point of a swarm is a soft round dot at its exact
/// position instead of a square on the world grid, areas are filled with the solid middle of the dot. Same batches.
function probe_pb() {
    static tex=sprite_get_texture(spr_probe_dot,0);
    static uv=sprite_get_uvs(spr_probe_dot,0);
    global.probe_dot_uv=uv;
    draw_primitive_begin_texture(pr_trianglelist,tex);
}
function probe_q(_x,_y,_c,_a) {
    var uv=global.probe_dot_uv,tall=global.fm_tall,hx=tall ? 1.15 : .9,hy=tall ? 1.4 : .9,cx=_x+.5,cy=_y+(tall ? 1 : .5);
    var x0=cx-hx,x1=cx+hx,y0=cy-hy,y1=cy+hy,u0=uv[0],v0=uv[1],u1=uv[2],v1=uv[3];
    draw_vertex_texture_colour(x0,y0,u0,v0,_c,_a);draw_vertex_texture_colour(x1,y0,u1,v0,_c,_a);draw_vertex_texture_colour(x0,y1,u0,v1,_c,_a);
    draw_vertex_texture_colour(x1,y0,u1,v0,_c,_a);draw_vertex_texture_colour(x1,y1,u1,v1,_c,_a);draw_vertex_texture_colour(x0,y1,u0,v1,_c,_a);
}
function probe_run(_x0,_x1,_y0,_y1,_c,_a) {
    var uv=global.probe_dot_uv,u=(uv[0]+uv[2])*.5,v=(uv[1]+uv[3])*.5;
    draw_vertex_texture_colour(_x0,_y0,u,v,_c,_a);draw_vertex_texture_colour(_x1,_y0,u,v,_c,_a);draw_vertex_texture_colour(_x0,_y1,u,v,_c,_a);
    draw_vertex_texture_colour(_x1,_y0,u,v,_c,_a);draw_vertex_texture_colour(_x1,_y1,u,v,_c,_a);draw_vertex_texture_colour(_x0,_y1,u,v,_c,_a);
}

// ---------------------------------------------------------------- the Laubpavian (K66 delivery 2)
/// Frame of the 8-frame strike for the time of the skeleton attack (master_skeleton_step): the hands go up until the
/// stroke (0.20 s), frame 4 lands with it (contact, the window of the hit lasts until 0.36 s), then it rises again.
function probe_attack_frame(_t) {
    if(_t<.20)return floor(_t/.05);
    if(_t<.28)return 4;
    if(_t<.36)return 5;
    return min(7,6+floor((_t-.36)/.18));
}

// ---------------------------------------------------------------- court bosses (K64 logic, painted poses of K66)
/// Painted sprites of a court boss for the probe level, or undefined (court_init keeps the K64 sprites then).
function probe_court_sprites(_id) {
    if(!probe_on())return undefined;
    var b=asset_get_index("spr_probe_court_"+_id),p=asset_get_index("spr_probe_court_"+_id+"_parts"),f=asset_get_index("spr_probe_court_"+_id+"_fx");
    if(!sprite_exists(b) || !sprite_exists(p) || !sprite_exists(f) || sprite_get_number(b)!=8 || sprite_get_number(f)!=12)return undefined;
    return {body:b,parts:p,fx:f};
}
/// Body frame of a main pose with the painted transition: for PROBE_BETWEEN seconds after a change of pose the
/// transition between the two neighbours is shown (transition n lies between pose n and n+1, the last one between 3
/// and 0, both ways). _cycle >= 0: a running pose cycle (the dance of the Aschebraut) shows pose and transition in turn.
function probe_court_frame(_C,_pose,_t,_cycle=-1) {
    if(_cycle>=0)return floor(_cycle) mod 8;
    if(!variable_struct_exists(_C,"pp")){_C.pp=_pose;_C.pt=-1;_C.pb=-1;}
    if(_pose!=_C.pp) {
        var a=_C.pp,b=_pose;
        _C.pb=((a+1) mod 4==b) ? a : (((b+1) mod 4==a) ? b : -1);
        _C.pt=_t;_C.pp=_pose;
    }
    if(_C.pb>=0 && _t-_C.pt<PROBE_BETWEEN)return _C.pb*2+1;
    return _pose*2;
}
/// One effect piece in its three layers (far behind the core, slower; near in front, faster) at the same origin.
function probe_court_fx(_spr,_frame,_x,_y,_rot,_alpha,_side,_color) {
    var f=_frame mod 4,t=current_time/1000,s=_x*.013+_y*.017+f;
    var fx=sin(t*1.1+s)*1.5,fy=cos(t*.9+s),nx=sin(t*2.6+s*1.3)*2.6,ny=cos(t*2.2+s)*1.8;
    draw_sprite_ext(_spr,f,_x+fx,_y+fy,_side*PROBE_K,PROBE_K,_rot-4*sin(t*.7+s),_color,_alpha*.85);
    draw_sprite_ext(_spr,f+4,_x,_y,_side*PROBE_K,PROBE_K,_rot,_color,_alpha);
    draw_sprite_ext(_spr,f+8,_x+nx,_y+ny,_side*PROBE_K,PROBE_K,_rot+6*sin(t*1.9+s),_color,_alpha);
}
