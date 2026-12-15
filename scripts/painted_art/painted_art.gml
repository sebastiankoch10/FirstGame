/// Painted art in the game (K66 delivery of Codex for the temple, in the campaign since K67, Visuelles Leitbild 4.5):
/// the Laubpavian as the horde of the temple (level 2, level_horde_art), the painted poses, transitions, parts and
/// three-layer pieces of the court bosses Seidenkoenigin, Glasheilige and Aschebraut, and in every level the chest,
/// the magnet orb, potion and bomb and the light points of the element clouds. Imported by
/// tests/tools/art/import_temple_art.py as spr_probe_* (texture group Probe_Tempel, the name of the delivery), drawn at
/// PAINT_K between paint_begin and paint_end (scripts/render_pipeline): on Full HD every picture appears 1:1.
#macro PAINT_K .5          // world units per image pixel of the painted art
#macro BABOON_ART 2.8      // art divisor of the Laubpavian: painted at the size of a warrior (monster scale 1.4 / PAINT_K)
#macro COURT_BETWEEN .09   // seconds a painted transition of a court boss is shown after a change of pose

// ---------------------------------------------------------------- pickups (K66 delivery 1, every level since K67)
/// The chest in place of draw_self (w3_draw_instances), its shine on the painted anchor (paint_anchor).
function paint_chest_draw(_c) {
    var a=paint_anchor("chest");
    paint_begin();
    draw_sprite_ext(spr_probe_chest,0,px_snap(_c.x),px_snap(_c.y),PAINT_K,PAINT_K,0,c_white,1);
    gpu_set_blendmode(bm_add);
    draw_sprite_ext(spr_probe_shine,floor(current_time/90) mod 8,px_snap(_c.x+a[0]),px_snap(_c.y+a[1]),PAINT_K,PAINT_K,0,c_white,.85);
    gpu_set_blendmode(bm_normal);
    paint_end();
}
/// The magnet orb (ObjectMagnetOrb Draw): the painted orb already holds the former factor 1.1.
function paint_magnet_draw(_m) {
    var yy=px_snap(_m.y-12+sin(current_time/220)*2),xx=px_snap(_m.x),a=paint_anchor("magnet");
    master_shadow_draw(_m.x,_m.y,12,4,.25);
    paint_begin();
    draw_sprite_ext(spr_probe_magnet,0,xx,yy,PAINT_K,PAINT_K,0,c_white,1);
    gpu_set_blendmode(bm_add);
    draw_sprite_ext(spr_probe_shine,floor(current_time/90+3) mod 8,xx+a[0],yy+a[1],PAINT_K,PAINT_K,0,c_white,.7);
    gpu_set_blendmode(bm_normal);
    paint_end();
}
/// Potion and bomb of the run (run_pickup_draw): shadow and soft glow by the game, the painted body and its shine or fuse.
function paint_pickup_draw(_p) {
    var heal=_p.pickup_kind=="heal",xx=px_snap(_p.x),yy=px_snap(_p.y-10+sin(current_time/260+_p.x*.05)*2),pulse=.5+.5*sin(current_time/180);
    master_shadow_draw(_p.x,_p.y,8,3,.3);
    var a=paint_anchor(heal ? "heal" : "bomb");
    paint_begin();
    gpu_set_blendmode(bm_add);
    draw_sprite_ext(spr_probe_dot,0,xx,yy,.85+.06*pulse,.85+.06*pulse,0,heal ? make_color_rgb(255,96,120) : make_color_rgb(255,170,64),.22+.12*pulse);
    gpu_set_blendmode(bm_normal);
    draw_sprite_ext(heal ? spr_probe_heal : spr_probe_bomb,0,xx,yy,PAINT_K,PAINT_K,0,c_white,1);
    gpu_set_blendmode(bm_add);
    draw_sprite_ext(heal ? spr_probe_shine : spr_probe_fuse,floor(current_time/(heal ? 90 : 70)) mod 8,xx+a[0],yy+a[1],PAINT_K,PAINT_K,0,c_white,heal ? .6 : 1);
    gpu_set_blendmode(bm_normal);
    paint_end();
}
/// The painted light points of the element clouds (element_clouds_draw, between paint_begin and paint_end) as textured
/// triangle batches: one sprite call per point cost about 9 ms a frame in the horde (perf 15.12.2026). Like the former
/// squares, at most 80 points per primitive (the runner drops the vertices of large primitives, Rendering "Bekannte
/// Probleme"). The quad of a frame follows its place on the texture page (autocrop: sprite_get_uvs 4-7).
function paint_points_begin() {
    static F=undefined;
    if(is_undefined(F)) {
        F=[];var s=spr_probe_point,w=sprite_get_width(s),h=sprite_get_height(s),ox=sprite_get_xoffset(s),oy=sprite_get_yoffset(s);
        for(var i=0;i<sprite_get_number(s);i++){var uv=sprite_get_uvs(s,i);array_push(F,{tex:sprite_get_texture(s,i),u0:uv[0],v0:uv[1],u1:uv[2],v1:uv[3],x0:(uv[4]-ox)*PAINT_K,y0:(uv[5]-oy)*PAINT_K,w:w*uv[6]*PAINT_K,h:h*uv[7]*PAINT_K});}
    }
    global.paint_pts={F:F,tex:-1,n:0};
}
/// One point: its element (7: the white of experience), one or two units large, centred on _x/_y.
function paint_point_add(_x,_y,_kind,_big) {
    var P=global.paint_pts,f=P.F[clamp(_kind,0,7)*2+(_big ? 1 : 0)];
    if(P.n>=80 || P.tex!=f.tex){if(P.n>0)draw_primitive_end();draw_primitive_begin_texture(pr_trianglelist,f.tex);P.tex=f.tex;P.n=0;}
    var x0=_x+f.x0,y0=_y+f.y0,x1=x0+f.w,y1=y0+f.h;
    draw_vertex_texture_colour(x0,y0,f.u0,f.v0,c_white,1);draw_vertex_texture_colour(x1,y0,f.u1,f.v0,c_white,1);draw_vertex_texture_colour(x0,y1,f.u0,f.v1,c_white,1);
    draw_vertex_texture_colour(x1,y0,f.u1,f.v0,c_white,1);draw_vertex_texture_colour(x1,y1,f.u1,f.v1,c_white,1);draw_vertex_texture_colour(x0,y1,f.u0,f.v1,c_white,1);
    P.n++;
}
function paint_points_end() {if(global.paint_pts.n>0)draw_primitive_end();global.paint_pts.n=0;}

/// Frame of the 8-frame strike of the Laubpavian for the time of the skeleton attack (master_skeleton_step): the hands
/// go up until the stroke (0.20 s), frame 4 lands with it (contact, the window of the hit lasts until 0.36 s), then it
/// rises again.
function baboon_attack_frame(_t) {
    if(_t<.20)return floor(_t/.05);
    if(_t<.28)return 4;
    if(_t<.36)return 5;
    return min(7,6+floor((_t-.36)/.18));
}
/// Painted sprites of a court boss, or undefined (court_init keeps the K64 pixel sprites then).
function court_paint_sprites(_id) {
    var b=asset_get_index("spr_probe_court_"+_id),p=asset_get_index("spr_probe_court_"+_id+"_parts"),f=asset_get_index("spr_probe_court_"+_id+"_fx");
    if(!sprite_exists(b) || !sprite_exists(p) || !sprite_exists(f) || sprite_get_number(b)!=8 || sprite_get_number(f)!=12)return undefined;
    return {body:b,parts:p,fx:f};
}
/// Body frame of a main pose with the painted transition: for COURT_BETWEEN seconds after a change of pose the
/// transition between the two neighbours is shown (transition n lies between pose n and n+1, the last one between 3
/// and 0, both ways). _cycle >= 0: a running pose cycle (the dance of the Aschebraut) shows pose and transition in turn.
function court_paint_frame(_C,_pose,_t,_cycle=-1) {
    if(_cycle>=0)return floor(_cycle) mod 8;
    if(!variable_struct_exists(_C,"pp")){_C.pp=_pose;_C.pt=-1;_C.pb=-1;}
    if(_pose!=_C.pp) {
        var a=_C.pp,b=_pose;
        _C.pb=((a+1) mod 4==b) ? a : (((b+1) mod 4==a) ? b : -1);
        _C.pt=_t;_C.pp=_pose;
    }
    if(_C.pb>=0 && _t-_C.pt<COURT_BETWEEN)return _C.pb*2+1;
    return _pose*2;
}
/// One effect piece in its three layers (far behind the core, slower; near in front, faster) at the same origin.
function court_paint_fx(_spr,_frame,_x,_y,_rot,_alpha,_side,_color) {
    var f=_frame mod 4,t=current_time/1000,s=_x*.013+_y*.017+f;
    var fx=sin(t*1.1+s)*1.5,fy=cos(t*.9+s),nx=sin(t*2.6+s*1.3)*2.6,ny=cos(t*2.2+s)*1.8;
    draw_sprite_ext(_spr,f,_x+fx,_y+fy,_side*PAINT_K,PAINT_K,_rot-4*sin(t*.7+s),_color,_alpha*.85);
    draw_sprite_ext(_spr,f+4,_x,_y,_side*PAINT_K,PAINT_K,_rot,_color,_alpha);
    draw_sprite_ext(_spr,f+8,_x+nx,_y+ny,_side*PAINT_K,PAINT_K,_rot+6*sin(t*1.9+s),_color,_alpha);
}
