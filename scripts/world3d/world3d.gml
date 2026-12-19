/// The levels in real 3D (user 05.12.2026: the sunken temple; since 06.12.2026 every 3D world runs in the one room
/// RoomWorld3D and a level names its world with w3_key; docs/Systeme/Welt 3D.md, DECISIONS 05.12. and 06.12.). Two layers:
/// the 3D world in full output resolution (w3_present from render_present) and the pixel layer (application surface
/// 960x540) with the same camera, a transparent background and the depth of the world geometry, so pillars and walls hide
/// figures through the depth test. Figures stand as camera-facing billboards at their foot point (one art pixel stays
/// one layer pixel at every distance, Leitbild G8); everything else drawn into the world lies on the ground (z = 0).
/// Game axes: x east, y south, up = -z; 1 m = 48 units. The camera looks north and down (pitch 52 degrees, vertical
/// field 28 degrees, 1083 units away), so one unit is one layer pixel at the focus point.
#macro W3_FOV 28
#macro W3_PITCH 52
#macro W3_DIST 1083
#macro W3_PULL 24      // billboards move this far toward the camera along their own ray: feet and shadows stay above the floor
#macro W3_NEAR 16
#macro W3_FAR 6000
#macro W3_YSIGN 1      // sign of clip y (1: up on screen); checked by the feature suite (w3 projection)
global.w3_draw=false;  // true while the pixel layer of the 3D level is drawn (Draw Begin to Draw End)
// Blending in the pixel layer. GameMaker blends alpha with the factors of the colours, so on a transparent layer a half
// transparent shadow leaves alpha .25 and the world under it stays too bright. Every gpu_set_blendmode of the game
// therefore passes w3_blendmode (macro): while the pixel layer of the 3D level is drawn, normal blending keeps true
// coverage in alpha and adding leaves alpha alone (the light adds to the world under it). Everywhere else nothing changes.
#macro gpu_set_blendmode w3_blendmode
#macro w3_blendmode_base gpu_set_blendmode
global.w3_fx=false;    // true in its effect pass (Draw End): sheets, figures and texts set their own anchor
global.w3_nav_on=false; // true while the way field of the horde exists (w3_nav_init)
global.w3_data=undefined; // floor plan data of the world of the running level (w3_level)

function w3_blendmode(_m) {
    if(global.w3_draw) {
        if(_m==bm_normal){gpu_set_blendmode_ext_sepalpha(bm_src_alpha,bm_inv_src_alpha,bm_one,bm_inv_src_alpha);return;}
        if(_m==bm_add){gpu_set_blendmode_ext_sepalpha(bm_src_alpha,bm_one,bm_zero,bm_one);return;}
    }
    w3_blendmode_base(_m);
}
/// Key of the 3D world a level runs in (level_def().w3_key: "tempel", "schrein"); "" for a level without one.
function w3_level_key(_index=-1) {var d=level_def(_index);return variable_struct_exists(d,"w3_key") ? d.w3_key : "";}
/// Floor plan data of the world of the running level (scripts/w3_worlds, generated): collision, gates, boss place,
/// start. Set by w3_room_start; a caller that comes earlier gets the world of the chosen level.
function w3_level() {
    if(is_undefined(global.w3_data))global.w3_data=w3_world_data(w3_level_key());
    return global.w3_data;
}
/// Side of the land of the running world: 4096 for the floor plans of Codex, more for a generated map (scripts/w3_gen).
/// The room is as large as the largest map; ground map, water map, world map and the places of a run span this.
function w3_size() {var L=w3_level();return variable_struct_exists(L,"size") ? L.size : 4096;}
/// Is a 3D world running in this room?
function w3_on() {return variable_global_exists("w3") && is_struct(global.w3) && global.w3.on && room==RoomWorld3D;}
/// The room of the 3D levels (shadows, collision and enemies follow the forest rules there).
function w3_level_room() {return room==RoomWorld3D;}

/// Camera basis for a focus point on the ground: position C, right R, screen-up U, forward F.
function w3_basis(_fx,_fy) {
    var p=degtorad(W3_PITCH),c=cos(p),s=sin(p);
    return {cx:_fx,cy:_fy+W3_DIST*c,cz:-W3_DIST*s,ux:0,uy:-s,uz:-c,fx:0,fy:-c,fz:s};
}
/// Combined world -> clip matrix (view = this, projection = identity), GameMaker layout (row vector times matrix).
function w3_view_matrix(_fx,_fy) {
    var b=w3_basis(_fx,_fy),k=(VIEW_H*.5)/dtan(W3_FOV*.5),kx=k/(VIEW_W*.5),ky=W3_YSIGN*k/(VIEW_H*.5);
    var A=W3_FAR/(W3_FAR-W3_NEAR),B=-W3_NEAR*W3_FAR/(W3_FAR-W3_NEAR);
    var cr=b.cx,cu=b.cy*b.uy+b.cz*b.uz,cf=b.cy*b.fy+b.cz*b.fz;
    return [kx,0,0,0, 0,b.uy*ky,b.fy*A,b.fy, 0,b.uz*ky,b.fz*A,b.fz, -cr*kx,-cu*ky,-cf*A+B,-cf];
}
/// Screen position (layer pixels) and depth of a world point (z up = negative).
function w3_project(_x,_y,_z=0) {
    var W=global.w3,b=W.basis,dx=_x-b.cx,dy=_y-b.cy,dz=_z-b.cz,k=(VIEW_H*.5)/dtan(W3_FOV*.5);
    var dep=dy*b.fy+dz*b.fz,su=dy*b.uy+dz*b.uz;
    return [VIEW_W*.5+dx/dep*k,VIEW_H*.5-su/dep*k,dep];
}
/// Ground point (z = 0) under a layer pixel.
function w3_unproject(_px,_py) {
    var W=global.w3,b=W.basis,k=(VIEW_H*.5)/dtan(W3_FOV*.5),a=(_px-VIEW_W*.5)/k,e=(VIEW_H*.5-_py)/k;
    var dx=a,dy=b.fy+e*b.uy,dz=b.fz+e*b.uz;
    if(dz<=.0001)return [b.cx+dx*W3_FAR,b.cy+dy*W3_FAR];
    var t=-b.cz/dz;return [b.cx+dx*t,b.cy+dy*t];
}
/// Ground point under the mouse (replaces mouse_x/mouse_y, which only know the 2D camera).
function w3_mouse() {
    var ri=global.render_info,px=(window_mouse_get_x()-ri.x)/max(1,ri.w)*VIEW_W,py=(window_mouse_get_y()-ri.y)/max(1,ri.h)*VIEW_H;
    return w3_unproject(px,py);
}
/// Floor height under a point (the dry hall of the sunken temple lies 0.3 m higher; up = negative).
function w3_floor_z(_x,_y) {
    var a=w3_level().arena;
    return (_x>=a[0] && _x<=a[2] && _y>=a[1] && _y<=a[3]) ? -a[4] : 0;
}

/// A height above the floor as a shift to the north on the ground that shows at the same place of the picture: for
/// 2D systems that only know the ground (particles, the light map).
function w3_lift(_h) {return _h/dtan(W3_PITCH);}
/// The ground plane at height zero (the plane of the logical 2D view, w3_camera_follow): what covers the view rectangle
/// there covers the whole picture. For the light map; w3_ground() afterwards.
function w3_zero() {
    if(!global.w3_draw)return;
    global.w3.am=0;w3_camera_set();matrix_set(matrix_world,matrix_build_identity());
}

/// Upright: what is drawn next stands as a camera-facing billboard with its foot at (_x,_y). No-op outside the 3D level.
/// _z: height of the foot (up = negative) for what does not stand on the floor (a flame in its bowl, scripts/w3_pixfx).
/// _pull: how far it moves toward the camera along its ray (same place and size in the picture, only the depth changes).
function w3_up(_x,_y,_cam=true,_z=undefined,_pull=W3_PULL) {
    if(!global.w3_draw)return;
    var W=global.w3;W.am=1;W.ax=_x;W.ay=_y;
    var b=W.basis,gz=is_undefined(_z) ? w3_floor_z(_x,_y) : _z,dx=_x-b.cx,dy=_y-b.cy,dz=gz-b.cz,len=sqrt(dx*dx+dy*dy+dz*dz),t=1-_pull/max(_pull+1,len);
    var px=b.cx+dx*t,py=b.cy+dy*t,pz=b.cz+dz*t,dep=(py-b.cy)*b.fy+(pz-b.cz)*b.fz,s=dep*dtan(W3_FOV*.5)/(VIEW_H*.5);
    // input (x,y) -> foot' + s*(R*(x-_x) - U*(y-_y)); input z is dropped
    var m=array_create(16,0); // a fresh array per call: matrix_set must not see it change before the batch is drawn
    m[0]=s;m[1]=0;m[2]=0;m[3]=0;
    m[4]=0;m[5]=-s*b.uy;m[6]=-s*b.uz;m[7]=0;
    m[8]=0;m[9]=0;m[10]=0;m[11]=0;
    m[12]=px-s*_x;m[13]=py+s*b.uy*_y;m[14]=pz+s*b.uz*_y;m[15]=1;
    if(_cam)w3_camera_set();
    matrix_set(matrix_world,m);
}
/// Many small billboards in one batch (K61, the shots of the Rares): w3_anchor works out once where a picture with its
/// foot at (_ax,_ay) stands, exactly as under w3_up(_ax,_ay), and keeps it in _o (fields w3px, w3py, w3pz, w3s, no
/// allocation); w3_anchor_quad then writes the rectangle (_x0,_y0)-(_x1,_y1) of the 2D picture there straight into the
/// vertex buffer _vb (format w3_vformat) as two triangles, for one vertex_submit with the world matrix at identity.
/// w3_up costs a matrix (and a break of the batch) per picture.
function w3_vformat() {static f=undefined;if(is_undefined(f)){vertex_format_begin();vertex_format_add_position_3d();vertex_format_add_colour();vertex_format_add_texcoord();f=vertex_format_end();}return f;}
function w3_anchor(_o,_ax,_ay) {
    var b=global.w3.basis,dx=_ax-b.cx,dy=_ay-b.cy,dz=w3_floor_z(_ax,_ay)-b.cz,len=sqrt(dx*dx+dy*dy+dz*dz),t=1-W3_PULL/max(W3_PULL+1,len);
    var py=b.cy+dy*t,pz=b.cz+dz*t;
    _o.w3px=b.cx+dx*t;_o.w3py=py;_o.w3pz=pz;_o.w3s=((py-b.cy)*b.fy+(pz-b.cz)*b.fz)*dtan(W3_FOV*.5)/(VIEW_H*.5);
}
function w3_anchor_quad(_vb,_o,_ax,_ay,_x0,_y0,_x1,_y1,_u0,_v0,_u1,_v1,_col,_a) {
    var b=global.w3.basis,s=_o.w3s,px=_o.w3px,py=_o.w3py,pz=_o.w3pz,sy=s*b.uy,sz=s*b.uz;
    var xa=px+s*(_x0-_ax),xb=px+s*(_x1-_ax),ya=py-sy*(_y0-_ay),yb=py-sy*(_y1-_ay),za=pz-sz*(_y0-_ay),zb=pz-sz*(_y1-_ay);
    vertex_position_3d(_vb,xa,ya,za);vertex_colour(_vb,_col,_a);vertex_texcoord(_vb,_u0,_v0);
    vertex_position_3d(_vb,xb,ya,za);vertex_colour(_vb,_col,_a);vertex_texcoord(_vb,_u1,_v0);
    vertex_position_3d(_vb,xa,yb,zb);vertex_colour(_vb,_col,_a);vertex_texcoord(_vb,_u0,_v1);
    vertex_position_3d(_vb,xb,ya,za);vertex_colour(_vb,_col,_a);vertex_texcoord(_vb,_u1,_v0);
    vertex_position_3d(_vb,xb,yb,zb);vertex_colour(_vb,_col,_a);vertex_texcoord(_vb,_u1,_v1);
    vertex_position_3d(_vb,xa,yb,zb);vertex_colour(_vb,_col,_a);vertex_texcoord(_vb,_u0,_v1);
}
/// Ground: what is drawn next lies flat on the floor (input z dropped, a hair above it). The floor has two heights (the
/// dry hall lies higher): with a point the drawing takes the floor under it, without one the floor under the focus of
/// the camera (the player), where nearly every effect of a fight lies.
function w3_ground(_x=undefined,_y=undefined) {
    if(!global.w3_draw)return;
    var W=global.w3,m=array_create(16,0);m[0]=1;m[5]=1;m[15]=1;
    if(is_undefined(_x)){W.am=0;m[14]=w3_floor_z(W.fx,W.fy)-.6;} else {W.am=2;W.ax=_x;W.ay=_y;m[14]=w3_floor_z(_x,_y)-.6;}
    w3_camera_set();matrix_set(matrix_world,m);
}
/// Effect pass (ObjectController Draw End): what is drawn next stands upright at the ground point (_x,_y), where the 2D
/// game draws it standing (the sheets of Codex carry their own 3/4 view). Returns true when it set the anchor; the caller
/// hands that to w3_fx_end, which returns to the ground. Outside the effect pass nothing happens: an instance drawn by
/// w3_draw_instances keeps its own billboard, and the forest has no 3D at all.
function w3_fx_up(_x,_y) {if(!global.w3_fx)return false;w3_up(_x,_y);return true;}
function w3_fx_end(_on) {if(_on)w3_ground();}
/// The anchor that is set now (undefined outside the 3D level) and back to it: for a draw that needs its own matrix in
/// either pass (a turned ground board).
function w3_keep() {if(!global.w3_draw)return undefined;var W=global.w3;return [W.am,W.ax,W.ay];}
function w3_back(_k) {
    if(is_undefined(_k))return;
    if(_k[0]==1)w3_up(_k[1],_k[2]);else if(_k[0]==2)w3_ground(_k[1],_k[2]);else w3_ground();
}
/// The 3D camera again (a draw that set and reset a surface target gets GameMaker's 2D camera back).
function w3_camera_set() {matrix_set(matrix_view,global.w3.view);matrix_set(matrix_projection,global.w3.pid);}

/// Called by ObjectController Create in every room: builds the world of the 3D level, or switches it off.
/// What the level looks like is the kit of Codex at the places of Codex (w3_kit_load: slabs, tiles, walls, pillars,
/// gates, plants, decals); built here are only the ground under the joints of the slabs, the body of the dry hall under
/// its tiles and the water surface. A world without slabs (temple, forest) gets one ground plane around the openings of
/// its floor, coloured from its materials by the map of the kit (sh_w3_world, ground mode), and water only where its
/// water map says so. Without the kit files the floor plan is built as a grey model.
function w3_room_start() {
    global.w3_draw=false;global.w3_fx=false;global.w3_nav_on=false;
    if(variable_global_exists("w3") && is_struct(global.w3))w3_free();
    global.w3=undefined;
    // the world of the chosen level: a map generated for this run and stage (scripts/w3_gen, K73) or the floor plan
    global.w3_data=(w3_level_room() && w3_level_key()!="" && w3g_enabled()) ? w3g_world(w3_level_key()) : w3_world_data(w3_level_key());
    if(!w3_level_room())return;
    var L=w3_level();
    if(variable_struct_exists(L,"gen") && instance_exists(ObjectPlayer)){ObjectPlayer.x=L.start[0];ObjectPlayer.y=L.start[1];} // the start of the generated map
    vertex_format_begin();vertex_format_add_position_3d();vertex_format_add_normal();vertex_format_add_colour();vertex_format_add_texcoord();
    var fmt=vertex_format_end(),vb=vertex_create_buffer();
    var sf=surface_create(4,4);surface_set_target(sf);draw_clear(c_white);surface_reset_target();
    var wspr=sprite_create_from_surface(sf,0,0,4,4,false,false,0,0),white=sprite_get_texture(wspr,0);surface_free(sf);
    var kit=w3_kit_load(fmt,white),use=is_struct(kit),a=L.arena,gr=use && is_struct(kit.ground);
    vertex_begin(vb,fmt);
    if(use) {
        if(!gr)w3_quad_floor(vb,-600,-600,room_width+600,room_height+600,7,w3_material(7)); // under the lowest slab (a settled one sinks to 4.3)
        w3_box(vb,a[0],a[1],a[2],a[3],a[4]-1.2,w3_material(8),0);
    } else {
        w3_quad_floor(vb,-600,-600,room_width+600,room_height+600,0,w3_material(5));
        if(a[4]>0)w3_box(vb,a[0],a[1],a[2],a[3],a[4],w3_material(6),0);
        else w3_quad_floor(vb,a[0],a[1],a[2],a[3],-.5,w3_material(6)); // a boss place level with the ground: its floor a hair over it
        for(var i=0;i<array_length(L.boxes);i++){var e=L.boxes[i];w3_box(vb,e[0],e[1],e[2],e[3],e[4],w3_material(e[5]));}
        for(var i=0;i<array_length(L.circles);i++){var e=L.circles[i];w3_cylinder(vb,e[0],e[1],e[2],e[3],w3_material(e[4]),w3_floor_z(e[0],e[1]));}
    }
    vertex_end(vb);
    // a world without slabs builds nothing here; an empty buffer must not be frozen (Direct3D refuses a buffer of size 0)
    if(vertex_get_number(vb)>0)vertex_freeze(vb);else{vertex_delete_buffer(vb);vb=-1;}
    var wvb=vertex_create_buffer();vertex_begin(wvb,fmt);w3_quad_floor(wvb,-600,-600,room_width+600,room_height+600,-L.water,c_white);vertex_end(wvb);vertex_freeze(wvb); // the water surface
    var gvb=-1,dvb=-1;
    if(gr){gvb=vertex_create_buffer();vertex_begin(gvb,fmt);w3_ground_quads(gvb,kit.holes);vertex_end(gvb);vertex_freeze(gvb);}
    if(use && array_length(kit.deep)==5){var d=kit.deep;dvb=vertex_create_buffer();vertex_begin(dvb,fmt);w3_quad_floor(dvb,d[0],d[1],d[2],d[3],d[4],c_white);vertex_end(dvb);vertex_freeze(dvb);} // water at the foot of a stair below the floor
    // lights [kind,x,y,height]: of the kit (fire bowls, candles, lantern, corals, blossoms), else the fire bowls of the
    // floor plan; bowls [x,y,height] for the embers
    var lights=use ? kit.lights : [],bowls=[];
    if(!use)for(var i=0;i<array_length(L.bowls);i++)array_push(lights,[0,L.bowls[i][0],L.bowls[i][1],72]);
    for(var i=0;i<array_length(lights);i++)if(lights[i][0]==0)array_push(bowls,[lights[i][1],lights[i][2],lights[i][3]]);
    var p=instance_exists(ObjectPlayer) ? ObjectPlayer : noone;
    var fx=p!=noone ? p.x : L.start[0],fy=p!=noone ? p.y : L.start[1],nets=use && array_length(kit.net)>0;
    global.w3={on:true,fmt:fmt,vb:vb,kit:kit,white_spr:wspr,white:white,stone:use ? kit.stone : white,lights:lights,bowls:bowls,water_vb:wvb,water:(L.pools && !(use && kit.wgrid!=-1)) ? 0 : L.water,ground_vb:gvb,deep_vb:dvb,
        fx:fx,fy:fy,basis:w3_basis(fx,fy),view:w3_view_matrix(fx,fy),pid:matrix_build_identity(),vr:[fx-900,fy-500,fx+900,fy+400],
        hidden:[],vis:[],vis_n:0,vis_frame:-1,u:undefined,world:-1,out:-1,soft:-1,soft2:-1,shade:-1,ww:0,wh:0,am:0,ax:0,ay:0,time:0,ember:0,frame:0,lm:undefined,
        shadow_spr:w3_shadow_sprite(),shadow_col:make_color_rgb(5,10,20),
        // night (look of the style probe of Codex, user 05.12.2026): the moon stands high in the north-west, so
        // shadows fall to the south-east and its sheen lies on the water in the lower left; cool sky, dark water below,
        // mist far away. The warm light (fire bowls, candles, the hero, spells) and the glow of corals and blossoms come
        // from the 2D light system through its light map (w3_lights, w3_lm_set). shade_k: share of the moonlight and of
        // the sky light a moon shadow takes.
        sun:[.34,.42,.84],sun_col:[.4,.48,.62],amb_top:[.32,.4,.52],amb_bot:[.12,.16,.21],fog_col:[.05,.08,.12],fog:[1150,2300],shade_k:[.86,.22],
        // water: clear veil, the net of light of Codex on the stone under it (a loop of pictures, none without the
        // kit), sheen of the moon and glints of fire; plants and banners sway (reach in units); depth of field around
        // the distance of the hero (near, far of the alpha range; sharp band, ramp, strength), dark corners
        water_col:[.24,.5,.6],sky_col:[.2,.3,.46],nets:nets ? .44 : 0,net_size:280,net_fps:8,deep:.5,glint:.4,cover:.16,sway:2.6,glow:1.3,
        depth:[700,1700],dof:[.085,.2,.9],vig:[.3,.4],
        // mist of the closing level (w3_step): centre, radius of the clear ground, presence 0..1; its colour and strength
        zone:[0,0,100000,0],mist_col:[.2,.14,.3],mist:.62,
        // colours of the lights by kind (fire bowl, candles, lantern, blue coral, violet blossom, glowing plant of the
        // forest) and the cool ambient of the figures
        fire:make_color_rgb(255,150,64),light_col:[make_color_rgb(255,150,64),make_color_rgb(255,190,120),make_color_rgb(255,170,90),make_color_rgb(90,150,255),make_color_rgb(190,110,255),make_color_rgb(120,235,190)],
        // crowns of trees and overhangs fade around the hero (w3_world_submit): his point in clip space, the radius of
        // the clearing in half heights of the picture, strength; set each frame by w3_fade_point
        fade:[0,0,.5,0],
        tint:make_color_rgb(178,186,206),pix:undefined,nav:undefined,blocks:[],places:false,
        // gates of the boss place the course of the level has closed (w3_gate_close): their numbers, the rectangles that
        // block feet, the grey model of a world without a kit
        gates_shut:[],block_boxes:[],gate_vb:-1,
        // rooms without a roof (the castle, rooms of the floor plan): share of the sky light and of the sun they lose,
        // the warm light that takes part of its place
        inner:[0,0],inner_col:[0,0,0]};
    var lp=w3_light_profile(L.key); // a world with a light of its own (the castle by day) replaces the night
    if(is_struct(lp)){var ks=variable_struct_get_names(lp);for(var i=0;i<array_length(ks);i++)global.w3[$ ks[i]]=lp[$ ks[i]];}
    w3_nav_init();w3_pix_start();
}
/// The light of a world that does not stand in the night of the temples and the forest (w3_room_start), or undefined.
/// The castle Nebelgrat (style B of Codex's comparison, user 07.12.2026): cool daylight; the sun stands high in the
/// south-east, so the shadows of walls fall to the north-west, away from the camera, and the faces the camera sees are
/// lit; a pale blue sky from above, the valley of mist beyond the cliffs is the clear colour of the world (fog_col).
/// The rooms without a roof lose most of the sun and a third of the sky (inner); a warm glow of hearth and lanterns
/// takes part of its place (inner_col: cool court, warm guard rooms) and the lanterns carry them; the figures keep a bright, cool ambient (tint) for readability.
function w3_light_profile(_key) {
    if(_key=="nebelgrat")return {sun:[-.40,-.36,.84],sun_col:[.84,.8,.72],amb_top:[.54,.6,.68],amb_bot:[.22,.23,.26],fog_col:[.72,.77,.82],fog:[1500,3600],
        shade_k:[.9,.32],sky_col:[.62,.72,.82],tint:make_color_rgb(232,236,242),mist_col:[.44,.4,.52],inner:[.3,.7],inner_col:[.26,.16,.08],vig:[.18,.45]};
    return undefined;
}
function w3_free() {
    var W=global.w3;
    if(W.vb!=-1)vertex_delete_buffer(W.vb);
    vertex_format_delete(W.fmt);
    if(sprite_exists(W.white_spr))sprite_delete(W.white_spr);
    if(sprite_exists(W.shadow_spr))sprite_delete(W.shadow_spr);
    if(is_struct(W.kit)) {
        for(var i=0;i<array_length(W.kit.vbs);i++)vertex_delete_buffer(W.kit.vbs[i]);
        for(var i=0;i<array_length(W.kit.sprites);i++)if(sprite_exists(W.kit.sprites[i]))sprite_delete(W.kit.sprites[i]);
    }
    if(surface_exists(W.world))surface_free(W.world);
    if(surface_exists(W.out))surface_free(W.out);
    if(surface_exists(W.soft))surface_free(W.soft);
    if(surface_exists(W.soft2))surface_free(W.soft2);
    if(surface_exists(W.shade))surface_free(W.shade);
    vertex_delete_buffer(W.water_vb);
    if(W.gate_vb!=-1)vertex_delete_buffer(W.gate_vb);
    if(W.ground_vb!=-1)vertex_delete_buffer(W.ground_vb);
    if(W.deep_vb!=-1)vertex_delete_buffer(W.deep_vb);
    if(is_struct(W.kit) && W.kit.wgrid!=-1)buffer_delete(W.kit.wgrid);
}
/// The ground plane of a world without slabs, at floor height, as rectangles around the openings of its floor (the stair
/// of the descent in the temple): the room with a margin, cut by each opening into at most four strips.
function w3_ground_quads(_vb,_holes) {
    var R=[[-600,-600,room_width+600,room_height+600]];
    for(var h=0;h<array_length(_holes);h++) {
        var o=_holes[h],out=[];
        for(var i=0;i<array_length(R);i++) {
            var r=R[i];
            if(o[0]>=r[2] || o[2]<=r[0] || o[1]>=r[3] || o[3]<=r[1]){array_push(out,r);continue;}
            if(o[1]>r[1])array_push(out,[r[0],r[1],r[2],o[1]]);
            if(o[3]<r[3])array_push(out,[r[0],o[3],r[2],r[3]]);
            var y0=max(r[1],o[1]),y1=min(r[3],o[3]);
            if(o[0]>r[0])array_push(out,[r[0],y0,o[0],y1]);
            if(o[2]<r[2])array_push(out,[o[2],y0,r[2],y1]);
        }
        R=out;
    }
    for(var i=0;i<array_length(R);i++){var r=R[i];w3_quad_floor(_vb,r[0],r[1],r[2],r[3],0,c_white);}
}
/// Is there water at a ground point? The sunken temple stands in water everywhere outside its dry hall; the temple and
/// the forest have shallow water only where their water map says so (water_grid.bin of the kit).
function w3_water_at(_x,_y) {
    var W=global.w3;if(W.water<=0 || w3_floor_z(_x,_y)<0)return false;
    var K=W.kit;if(!is_struct(K) || K.wgrid==-1)return true;
    var c=floor(_x/K.wcell),r=floor(_y/K.wcell);if(c<0 || r<0 || c>=K.wcols || r>=K.wrows)return false;
    return buffer_peek(K.wgrid,r*K.wcols+c,buffer_u8)>0;
}
/// Water under a whole ring of radius _r (a ring on the water must not run over the rim of a pool or the hall).
function w3_water_round(_x,_y,_r) {
    return w3_water_at(_x,_y) && w3_water_at(_x-_r,_y) && w3_water_at(_x+_r,_y) && w3_water_at(_x,_y-_r) && w3_water_at(_x,_y+_r);
}
/// Kit and placement of Codex from the included files (tests/tools/world3d/build_kit.py); undefined when they
/// are missing. Every piece is a set of frozen buffers (solid parts and decals); every instance of the level gets its
/// matrix (place, rotation about the vertical, scale per axis) and a cell of the grid the view picks from (w3_visible).
#macro W3_CELL 256
function w3_kit_load(_fmt,_white) {
    var dir=working_directory+"world3d/"+w3_level().key+"/",fn=dir+"kit.json",L=w3_level(),GN=variable_struct_exists(L,"gen") ? L.gen : undefined;
    if(!file_exists(fn))return undefined;
    var k;
    if(is_struct(GN) && is_struct(GN.kit))k=GN.kit; // a generated map read the kit already (scripts/w3_gen)
    else {var b=buffer_load(fn),txt=buffer_read(b,buffer_text);buffer_delete(b);k=json_parse(txt);}
    var out={pieces:[],names:[],sprites:[],tex:{},spr:{},vbs:[],stone:_white,net:[],lights:[],flames:[],n:0,pm:[],pp:[],pf:[],px:[],py:[],cells:[],cols:0,rows:0,idx:{},flag:[],
        marks:[],isles:[],gates:[],sites:{},holes:[],deep:[],ground:undefined,wmask:-1,wspr:-1,wuv:[0,0,0,0],wgrid:-1,wcols:0,wrows:0,wcell:1};
    for(var i=0;i<array_length(k.pieces);i++) {
        var src=k.pieces[i].parts,opaque=[],over=[];
        for(var j=0;j<array_length(src);j++) {
            var f=dir+src[j].file;if(!file_exists(f))continue;
            var raw=buffer_load(f),pvb=vertex_create_buffer_from_buffer(raw,_fmt);buffer_delete(raw);vertex_freeze(pvb);array_push(out.vbs,pvb);
            var tx=w3_kit_texture(out,dir,src[j].texture),gl=w3_kit_texture(out,dir,src[j].glow),part={vb:pvb,tex:tx==-1 ? _white : tx,glow:gl,lit:gl!=-1,cut:src[j].decal==2};
            if(src[j].decal==1)array_push(over,part);else array_push(opaque,part); // 2: foliage, cut out by its alpha
        }
        var pc=k.pieces[i];
        array_push(out.pieces,{opaque:opaque,over:over});array_push(out.names,pc.name);out.idx[$ pc.name]=i;array_push(out.flag,1);
        array_push(out.marks,variable_struct_exists(pc,"marks") ? pc.marks : []);array_push(out.isles,variable_struct_exists(pc,"islands") ? pc.islands : []);
    }
    var st=w3_kit_texture(out,dir,k.stone);if(st!=-1)out.stone=st;
    for(var i=0;i<array_length(k.net);i++){var t=w3_kit_texture(out,dir,k.net[i]);if(t!=-1)array_push(out.net,t);}
    // instances: 9 numbers each (piece, x, y, z, rotation as in Blender, scale x, y, z, flags)
    var P=is_struct(GN) ? w3g_kit_place(k,out,GN) : k.place,n=array_length(P) div 9,C=W3_CELL,cols=ceil(room_width/C),rows=ceil(room_height/C),cells=array_create(cols*rows);
    for(var i=0;i<cols*rows;i++)cells[i]=[];
    var pm=array_create(n),pp=array_create(n),pf=array_create(n),px=array_create(n),py=array_create(n);
    for(var i=0;i<n;i++) {
        var o=i*9,c=dcos(P[o+4]),s=dsin(P[o+4]),m=array_create(16,0);
        // x east, y south, up = -z: a turn counter-clockwise from above takes the x axis to (c,-s) and the y axis to (s,c)
        m[0]=P[o+5]*c;m[1]=-P[o+5]*s;m[4]=P[o+6]*s;m[5]=P[o+6]*c;m[10]=P[o+7];m[12]=P[o+1];m[13]=P[o+2];m[14]=P[o+3];m[15]=1;
        pm[i]=m;pp[i]=P[o];pf[i]=P[o+8];px[i]=P[o+1];py[i]=P[o+2];out.flag[P[o]]=P[o+8];
        array_push(cells[clamp(floor(P[o+2]/C),0,rows-1)*cols+clamp(floor(P[o+1]/C),0,cols-1)],i);
    }
    out.n=n;out.pm=pm;out.pp=pp;out.pf=pf;out.px=px;out.py=py;out.cells=cells;out.cols=cols;out.rows=rows;
    if(is_struct(GN)){out.lights=w3g_kit_marks(k.lights,GN,GN.lights);out.flames=w3g_kit_marks(k.flames,GN,GN.flames);}
    else {
        for(var i=0;i+3<array_length(k.lights);i+=4)array_push(out.lights,[k.lights[i],k.lights[i+1],k.lights[i+2],k.lights[i+3]]);
        for(var i=0;i+3<array_length(k.flames);i+=4)array_push(out.flames,[k.flames[i],k.flames[i+1],k.flames[i+2],k.flames[i+3]]);
    }
    // what a world adds (build_kit.py): closures of the gates, the pieces of the places of a run, openings in the
    // ground, water below the floor, the ground of a world without slabs (atlas of its materials and map of their
    // cover; the atlas sprite need not fill its texture, so its uvs go into the numbers), the water map
    if(variable_struct_exists(k,"gates"))out.gates=k.gates;
    if(variable_struct_exists(k,"sites"))out.sites=k.sites;
    if(variable_struct_exists(k,"holes"))out.holes=k.holes;
    if(variable_struct_exists(k,"deep"))out.deep=k.deep;
    if(is_struct(GN)) { // a generated map: what lies in the boss block moves with it, the rest is left out
        var X=GN.src,ga=[],ho=[];
        for(var i=0;i<array_length(out.gates);i++){var c=out.gates[i];array_push(ga,[c[0],c[1],c[2]+GN.dx,c[3]+GN.dy,c[4]]);}
        for(var i=0;i<array_length(out.holes);i++){var h=out.holes[i];if(h[2]>X[0] && h[0]<X[2] && h[3]>X[1] && h[1]<X[3])array_push(ho,[h[0]+GN.dx,h[1]+GN.dy,h[2]+GN.dx,h[3]+GN.dy]);}
        out.gates=ga;out.holes=ho;
        if(array_length(out.deep)==5){var d=out.deep;out.deep=(d[2]>X[0] && d[0]<X[2] && d[3]>X[1] && d[1]<X[3]) ? [d[0]+GN.dx,d[1]+GN.dy,d[2]+GN.dx,d[3]+GN.dy,d[4]] : [];}
    }
    if(variable_struct_exists(k,"ground")) {
        var g=k.ground,at=w3_kit_texture(out,dir,g.atlas),mp=w3_kit_texture(out,dir,g.map);
        if(at!=-1 && mp!=-1 && is_struct(GN)){var gs=w3g_ground(out,dir,g,GN);array_push(out.sprites,gs);out.spr[$ "gen_ground"]=gs;mp=sprite_get_texture(gs,0);} // the painted map of the generated land
        if(at!=-1 && mp!=-1) {
            var uv=sprite_get_uvs(out.spr[$ g.atlas],0),ur=uv[2]-uv[0],vr=uv[3]-uv[1];
            var mv=sprite_get_uvs(is_struct(GN) ? out.spr[$ "gen_ground"] : out.spr[$ g.map],0);
            var gc=variable_struct_exists(g,"cols") ? g.cols : 1; // tiles in a grid of gc columns (build_kit.py)
            out.ground={atlas:at,map:mp,layers:g.layers,tile:g.tile,a0:uv[0]+g.gutter/g.w*ur,au:g.size/g.w*ur,a1:uv[1]+g.gutter/g.h*vr,av:g.size/g.h*vr,step:(g.size+2*g.gutter)/g.h*vr,
                ustep:(g.size+2*g.gutter)/g.w*ur,cols:gc,
                muv:[mv[0],mv[1],(mv[2]-mv[0])/w3_size(),(mv[3]-mv[1])/w3_size()]};
        }
    }
    if(variable_struct_exists(k,"water") && !is_struct(GN)) { // a generated map has no pools
        var wa=k.water,gf=dir+wa.grid;
        out.wmask=w3_kit_texture(out,dir,wa.mask);
        if(out.wmask!=-1){out.wspr=out.spr[$ wa.mask];var mv=sprite_get_uvs(out.wspr,0);out.wuv=[mv[0],mv[1],(mv[2]-mv[0])/w3_size(),(mv[3]-mv[1])/w3_size()];}
        if(file_exists(gf)){out.wgrid=buffer_load(gf);out.wcols=wa.cols;out.wrows=wa.rows;out.wcell=wa.cell;}
    }
    if(is_struct(GN))GN.kit=undefined; // the parsed file is not needed any more
    return out;
}
/// A piece of the kit placed while the level runs (the places of a run, run_progress_w3_build): it joins the lists of
/// the fixed placements, so it is drawn, culled and written to the depth pass like them. _dz: origin over the floor
/// (up is negative); _solid: radius that blocks feet for this run (the way field of the horde learns it); _sz: scale of
/// the height where it differs (the pillars of the kit are thin and keep their height).
function w3_kit_add(_name,_x,_y,_rot=0,_scale=1,_dz=0,_solid=0,_sz=undefined) {
    var W=global.w3,K=W.kit;if(!is_struct(K) || !variable_struct_exists(K.idx,_name))return false;
    var c=dcos(_rot),s=dsin(_rot),m=array_create(16,0),q=K.n,pc=K.idx[$ _name];
    m[0]=_scale*c;m[1]=-_scale*s;m[4]=_scale*s;m[5]=_scale*c;m[10]=is_undefined(_sz) ? _scale : _sz;m[12]=_x;m[13]=_y;m[14]=w3_floor_z(_x,_y)+_dz;m[15]=1;
    K.pm[q]=m;K.pp[q]=pc;K.pf[q]=K.flag[pc];K.px[q]=_x;K.py[q]=_y;K.n++;
    array_push(K.cells[clamp(floor(_y/W3_CELL),0,K.rows-1)*K.cols+clamp(floor(_x/W3_CELL),0,K.cols-1)],q);
    W.vis_frame=-1;
    if(_solid>0)w3_block_add(_x,_y,_solid);
    return true;
}
/// A round island that blocks feet for this run (a piece placed while the level runs); the way field of the horde
/// learns it.
function w3_block_add(_x,_y,_r) {
    var W=global.w3;array_push(W.blocks,[_x,_y,_r]);
    if(is_struct(W.nav)) {
        var N=W.nav,C=W3_NAV_CELL,nc=floor(_x/C),nr=floor(_y/C),d=ceil((_r+24)/C);
        for(var r=max(0,nr-d);r<=min(N.rows-1,nr+d);r++)for(var cc=max(0,nc-d);cc<=min(N.cols-1,nc+d);cc++)N.block[r*N.cols+cc]=w3_blocked((cc+.5)*C,(r+.5)*C,24);
        N.pc=-1;
    }
}
/// Fire of a placed piece: embers of a bowl and the flame of Codex, with its light [kind,x,y,height] (0 bowl, 1 candles)
/// at _lx (default: at the piece; -1: none, a neighbour carries the light of the place).
function w3_place_fire(_kind,_x,_y,_h,_lx=undefined) {
    var W=global.w3;if(is_undefined(_lx) || _lx>=0)array_push(W.lights,[_kind,is_undefined(_lx) ? _x : _lx,_y,_h]);
    if(_kind==0)array_push(W.bowls,[_x,_y,_h]);
    w3_pix_flame_add(_kind,_x,_y,_h);
}
function w3_kit_texture(_kit,_dir,_name) {
    if(_name=="" || !file_exists(_dir+_name))return -1;
    if(variable_struct_exists(_kit.tex,_name))return _kit.tex[$ _name];
    var sp=sprite_add(_dir+_name,1,false,false,0,0);array_push(_kit.sprites,sp);
    var t=sprite_get_texture(sp,0);_kit.tex[$ _name]=t;_kit.spr[$ _name]=sp;return t;
}
/// The grey materials of the plain floor plan model (0..6: rim, wall, plinth, pillar, rock, floor, hall floor) and the
/// tints over the limestone of what is built under the kit (7: ground under the joints of the slabs, 8: body of the hall).
function w3_material(_i) {
    static M=[make_color_rgb(70,72,78),make_color_rgb(150,146,134),make_color_rgb(128,122,112),make_color_rgb(176,170,156),
        make_color_rgb(92,94,98),make_color_rgb(54,82,92),make_color_rgb(122,112,98),
        make_color_rgb(84,90,100),make_color_rgb(215,210,200)];
    return M[clamp(_i,0,array_length(M)-1)];
}
function w3_vert(_vb,_x,_y,_z,_nx,_ny,_nz,_c,_u,_v) {vertex_position_3d(_vb,_x,_y,_z);vertex_normal(_vb,_nx,_ny,_nz);vertex_colour(_vb,_c,1);vertex_texcoord(_vb,_u,_v);}
/// Quad p[0..3] (x,y,z each) as two triangles; the limestone repeats every 512 units (96 texels a metre): floors take
/// x and y, walls the horizontal run and the height.
function w3_tri4(_vb,_p,_n,_c) {
    var k=1/512,ix=[0,3,6,0,6,9];
    for(var i=0;i<6;i++) {
        var o=ix[i],qx=_p[o],qy=_p[o+1],qz=_p[o+2],tu=abs(_n[2])>.5 ? qx*k : (abs(_n[1])>.5 ? qx*k : qy*k),tv=abs(_n[2])>.5 ? qy*k : qz*k;
        w3_vert(_vb,qx,qy,qz,_n[0],_n[1],_n[2],_c,tu,tv);
    }
}
function w3_quad_floor(_vb,_x0,_y0,_x1,_y1,_z,_c) {w3_tri4(_vb,[_x0,_y0,_z,_x1,_y0,_z,_x1,_y1,_z,_x0,_y1,_z],[0,0,-1],_c);}
/// Box standing on the floor: top at -height, four sides (no bottom).
function w3_box(_vb,_x0,_y0,_x1,_y1,_h,_c,_base=undefined) {
    var z0=is_undefined(_base) ? w3_floor_z((_x0+_x1)*.5,(_y0+_y1)*.5) : _base,z1=z0-_h;
    if(_h<=0)return;
    w3_tri4(_vb,[_x0,_y0,z1,_x1,_y0,z1,_x1,_y1,z1,_x0,_y1,z1],[0,0,-1],_c);
    w3_tri4(_vb,[_x0,_y1,z0,_x1,_y1,z0,_x1,_y1,z1,_x0,_y1,z1],[0,1,0],_c);   // south face (toward the camera)
    w3_tri4(_vb,[_x0,_y0,z0,_x1,_y0,z0,_x1,_y0,z1,_x0,_y0,z1],[0,-1,0],_c);  // north face
    w3_tri4(_vb,[_x0,_y0,z0,_x0,_y1,z0,_x0,_y1,z1,_x0,_y0,z1],[-1,0,0],_c);  // west face
    w3_tri4(_vb,[_x1,_y0,z0,_x1,_y1,z0,_x1,_y1,z1,_x1,_y0,z1],[1,0,0],_c);   // east face
}
function w3_cylinder(_vb,_x,_y,_r,_h,_c,_z0) {
    var n=16,z1=_z0-_h,k=1/512;
    for(var i=0;i<n;i++) {
        var a0=i/n*2*pi,a1=(i+1)/n*2*pi,c0=cos(a0),s0=sin(a0),c1=cos(a1),s1=sin(a1),cm=cos((a0+a1)*.5),sm=sin((a0+a1)*.5),u0=a0*_r*k,u1=a1*_r*k;
        w3_vert(_vb,_x+c0*_r,_y+s0*_r,_z0,cm,sm,0,_c,u0,_z0*k);w3_vert(_vb,_x+c1*_r,_y+s1*_r,_z0,cm,sm,0,_c,u1,_z0*k);w3_vert(_vb,_x+c1*_r,_y+s1*_r,z1,cm,sm,0,_c,u1,z1*k);
        w3_vert(_vb,_x+c0*_r,_y+s0*_r,_z0,cm,sm,0,_c,u0,_z0*k);w3_vert(_vb,_x+c1*_r,_y+s1*_r,z1,cm,sm,0,_c,u1,z1*k);w3_vert(_vb,_x+c0*_r,_y+s0*_r,z1,cm,sm,0,_c,u0,z1*k);
        w3_vert(_vb,_x,_y,z1,0,0,-1,_c,_x*k,_y*k);w3_vert(_vb,_x+c0*_r,_y+s0*_r,z1,0,0,-1,_c,(_x+c0*_r)*k,(_y+s0*_r)*k);w3_vert(_vb,_x+c1*_r,_y+s1*_r,z1,0,0,-1,_c,(_x+c1*_r)*k,(_y+s1*_r)*k);
    }
}
/// The instances of the kit in view this frame (both passes use the list): the cells of the grid under the visible
/// ground, with a margin for wide pieces and, to the south, for tall ones that reach into the picture from below.
function w3_visible() {
    var W=global.w3;if(W.vis_frame==W.frame)return;
    W.vis_frame=W.frame;
    var K=W.kit,C=W3_CELL,r=W.vr,l=r[0]-300,t=r[1]-300,rr=r[2]+300,bb=r[3]+440,cols=K.cols,rows=K.rows,vis=W.vis,n=0,px=K.px,py=K.py,cells=K.cells;
    var c0=clamp(floor(l/C),0,cols-1),c1=clamp(floor(rr/C),0,cols-1),r0=clamp(floor(t/C),0,rows-1),r1=clamp(floor(bb/C),0,rows-1);
    for(var cy=r0;cy<=r1;cy++)for(var cx=c0;cx<=c1;cx++) {
        var cell=cells[cy*cols+cx],m=array_length(cell);
        for(var i=0;i<m;i++){var q=cell[i],qx=px[q],qy=py[q];if(qx>l && qx<rr && qy>t && qy<bb){vis[n]=q;n++;}}
    }
    W.vis=vis;W.vis_n=n;
}
/// Geometry of the level: the built part, then every instance of the kit in view with its own matrix. _lit: the world
/// pass (sh_w3_world is set: the ground plane, textures, glow of corals and blossoms, foliage cut out by its alpha,
/// crowns and overhangs that fade around the hero, then the decals blended over the floor); otherwise the depth pass of
/// the pixel layer, which only needs what can hide a figure (flag 1; foliage never does).
function w3_world_submit(_lit) {
    var W=global.w3,K=W.kit;
    matrix_set(matrix_world,W.pid);if(W.vb!=-1)vertex_submit(W.vb,pr_trianglelist,_lit ? W.stone : -1);
    if(W.gate_vb!=-1)vertex_submit(W.gate_vb,pr_trianglelist,_lit ? W.stone : -1);
    if(!is_struct(K))return;
    w3_visible();
    var vis=W.vis,n=W.vis_n,pm=K.pm,pp=K.pp,pf=K.pf,pcs=K.pieces;
    if(!_lit) {
        for(var i=0;i<n;i++) {
            var q=vis[i];if(!(pf[q]&1))continue;
            var parts=pcs[pp[q]].opaque,m=array_length(parts);matrix_set(matrix_world,pm[q]);
            for(var j=0;j<m;j++)if(!parts[j].cut)vertex_submit(parts[j].vb,pr_trianglelist,-1);
        }
        matrix_set(matrix_world,W.pid);return;
    }
    var u=W.u,glow=false,cut=false,decals=false,fades=false;
    if(W.ground_vb!=-1) { // the ground: base material, then each layer over it by the map (the map lies in the glow stage)
        var G=K.ground;
        var mu=G.muv;shader_set_uniform_f(u.mode,1,0,1/G.tile,0);shader_set_uniform_f(u.gmap,mu[0],mu[1],mu[2],mu[3]);
        shader_set_uniform_f(u.gatlas,G.a0,G.au,G.a1,G.av);shader_set_uniform_f(u.gatlas2,G.step,G.layers,G.ustep,G.cols);
        texture_set_stage(u.glow,G.map);gpu_set_tex_repeat_ext(u.glow,false);
        vertex_submit(W.ground_vb,pr_trianglelist,G.atlas);
        shader_set_uniform_f(u.mode,0,0,0,0);texture_set_stage(u.glow,W.white);gpu_set_tex_repeat_ext(u.glow,true);
    }
    for(var pass=0;pass<2;pass++) { // pass 1: crowns and overhangs, faded around the hero (w3_fade_point)
        if(pass==1){if(!fades)break;var f=W.fade;shader_set_uniform_f(u.fade,f[0],f[1],f[2],f[3]);}
        for(var i=0;i<n;i++) {
            var q=vis[i];
            if(((pf[q]&2)!=0)!=(pass==1)){if(pass==0)fades=true;continue;}
            var pc=pcs[pp[q]],parts=pc.opaque,m=array_length(parts);matrix_set(matrix_world,pm[q]);
            if(array_length(pc.over)>0)decals=true;
            for(var j=0;j<m;j++) {
                var p=parts[j];
                if(p.lit){texture_set_stage(u.glow,p.glow);shader_set_uniform_f(u.part,0,W.glow);glow=true;}
                else if(glow){shader_set_uniform_f(u.part,0,0);glow=false;}
                if(p.cut!=cut){cut=p.cut;shader_set_uniform_f(u.mode,0,cut ? 1 : 0,0,0);}
                vertex_submit(p.vb,pr_trianglelist,p.tex);
            }
        }
    }
    if(cut){shader_set_uniform_f(u.mode,0,0,0,0);cut=false;}
    if(fades)shader_set_uniform_f(u.fade,0,0,0,0);
    if(decals) {
        // decals: blended over the floor, a hair toward the eye (they lie in the plane of the slabs), no depth written
        gpu_set_blendenable(true);gpu_set_blendmode_ext(bm_src_alpha,bm_inv_src_alpha);gpu_set_colorwriteenable(true,true,true,false);gpu_set_zwriteenable(false);
        shader_set_uniform_f(u.part,1,0);shader_set_uniform_f(u.sway,W.time,W.sway,.00003,0);
        for(var i=0;i<n;i++) {
            var q=vis[i],parts=pcs[pp[q]].over,m=array_length(parts);if(m==0)continue;
            matrix_set(matrix_world,pm[q]);
            for(var j=0;j<m;j++)vertex_submit(parts[j].vb,pr_trianglelist,parts[j].tex);
        }
        shader_set_uniform_f(u.sway,W.time,W.sway,0,0);
        gpu_set_blendenable(false);gpu_set_colorwriteenable(true,true,true,true);gpu_set_zwriteenable(true);
    }
    shader_set_uniform_f(u.part,0,0);
    matrix_set(matrix_world,W.pid);
}

/// Blocking test of the 3D level (the forest uses scenery_point_blocked): outside the walkable square, boxes, circles,
/// then what the run added (pieces of its places, closed gates). _scan: test every piece instead of the grid (tests
/// compare both).
function w3_blocked(_x,_y,_pad=0,_scan=false) {
    var L=w3_level(),w=L.walk;
    if(_x<w[0]+_pad || _y<w[1]+_pad || _x>w[2]-_pad || _y>w[3]-_pad)return true;
    // the grid (K61): only the pieces of the point's cell, the same answer as testing all of them below
    if(!_scan && _pad<=W3_BG_PAD && _pad>=0) {
        var G=w3_bgrid(),gc=floor(_x/W3_BG_CELL),gr=floor(_y/W3_BG_CELL);
        if(gc>=0 && gr>=0 && gc<G.cols && gr<G.rows) {
            var A=G.cell[gr*G.cols+gc];if(!is_array(A))return false;
            for(var i=0;i<array_length(A);i++){var e=A[i];
                if(e[0]==0){if(_x>e[1]-_pad && _x<e[3]+_pad && _y>e[2]-_pad && _y<e[4]+_pad)return true;}
                else {var rr=e[3]+_pad;if(sqr(_x-e[1])+sqr(_y-e[2])<rr*rr)return true;}}
            return false;
        }
    }
    var B=L.boxes;
    for(var i=0;i<array_length(B);i++){var e=B[i];if(_x>e[0]-_pad && _x<e[2]+_pad && _y>e[1]-_pad && _y<e[3]+_pad)return true;}
    var C=L.circles;
    for(var i=0;i<array_length(C);i++){var e=C[i],r=e[2]+_pad;if(sqr(_x-e[0])+sqr(_y-e[1])<r*r)return true;}
    if(variable_global_exists("w3") && is_struct(global.w3)) { // pieces placed in this run (w3_kit_add)
        var S=global.w3.blocks;
        for(var i=0;i<array_length(S);i++){var e=S[i],r=e[2]+_pad;if(sqr(_x-e[0])+sqr(_y-e[1])<r*r)return true;}
        var G=global.w3.block_boxes;
        for(var i=0;i<array_length(G);i++){var e=G[i];if(_x>e[0]-_pad && _x<e[2]+_pad && _y>e[1]-_pad && _y<e[3]+_pad)return true;}
    }
    return false;
}
/// Spatial index of w3_blocked (K61, at least 30 fps: the horde asked it about 280 times a frame, each time testing
/// every wall, pillar and placed piece, a third of the frame with 200 enemies). Every piece that blocks feet sits in the
/// cells its rectangle touches, grown by W3_BG_PAD; a test with a pad up to that needs only the pieces of its cell. The
/// walls and pillars of the level come in when the grid is built (per level and per world of a room), the pieces placed
/// in this run (w3.blocks) and the shut gates (w3.block_boxes) as they are added (both lists only ever grow).
#macro W3_BG_CELL 128
#macro W3_BG_PAD 32
function w3_bgrid() {
    var L=w3_level(),W=(variable_global_exists("w3") && is_struct(global.w3)) ? global.w3 : undefined;
    var G=variable_global_exists("w3_bg") ? global.w3_bg : undefined;
    if(!is_struct(G) || G.L!=L || G.W!=W) {
        var w=L.walk,cols=floor(max(1,w[2])/W3_BG_CELL)+1,rows=floor(max(1,w[3])/W3_BG_CELL)+1;
        G={L:L,W:W,cols:cols,rows:rows,cell:array_create(cols*rows,0),nb:0,ng:0};global.w3_bg=G;
        var B=L.boxes;for(var i=0;i<array_length(B);i++){var e=B[i];w3_bg_put(G,[0,e[0],e[1],e[2],e[3]],e[0],e[1],e[2],e[3]);}
        var C=L.circles;for(var i=0;i<array_length(C);i++){var e=C[i];w3_bg_put(G,[1,e[0],e[1],e[2]],e[0]-e[2],e[1]-e[2],e[0]+e[2],e[1]+e[2]);}
    }
    if(!is_undefined(W)) {
        var S=W.blocks;for(var i=G.nb;i<array_length(S);i++){var e=S[i];w3_bg_put(G,[1,e[0],e[1],e[2]],e[0]-e[2],e[1]-e[2],e[0]+e[2],e[1]+e[2]);}G.nb=array_length(S);
        var Q=W.block_boxes;for(var i=G.ng;i<array_length(Q);i++){var e=Q[i];w3_bg_put(G,[0,e[0],e[1],e[2],e[3]],e[0],e[1],e[2],e[3]);}G.ng=array_length(Q);
    }
    return G;
}
/// Puts piece _e into every cell its rectangle (_x0,_y0)-(_x1,_y1), grown by W3_BG_PAD, touches.
function w3_bg_put(_G,_e,_x0,_y0,_x1,_y1) {
    var c0=max(0,floor((_x0-W3_BG_PAD)/W3_BG_CELL)),c1=min(_G.cols-1,floor((_x1+W3_BG_PAD)/W3_BG_CELL));
    var r0=max(0,floor((_y0-W3_BG_PAD)/W3_BG_CELL)),r1=min(_G.rows-1,floor((_y1+W3_BG_PAD)/W3_BG_CELL));
    for(var r=r0;r<=r1;r++)for(var c=c0;c<=c1;c++){var k=r*_G.cols+c;if(!is_array(_G.cell[k]))_G.cell[k]=[];array_push(_G.cell[k],_e);}
}

// ---------------- Gates of the boss place ----------------
// The floor plan names the ways into the boss place (gates [x,y,width,side letter]). From minute 25 the course of the
// level leaves one of them open and closes the others, each one while it is out of view (dwp_gates_step, user order
// 06.12.2026). A closed gate blocks feet and the way field of the horde. What closes it comes from the kit: the two
// wings that stand open at the gate swing shut (sunken temple), or a piece "verschluss_a", "verschluss_b" or
// "verschluss_sued" stands in the opening (forest and temple, once their kits are delivered); a world without a kit
// shows a grey block.
/// Rectangle of the opening of gate _i, as thick as its wall.
function w3_gate_rect(_i,_pad=0) {
    var g=w3_level().gates[_i],hw=g[2]*.5+_pad,th=20+_pad;
    return (g[3]=="N" || g[3]=="S") ? [g[0]-hw,g[1]-th,g[0]+hw,g[1]+th] : [g[0]-th,g[1]-hw,g[0]+th,g[1]+hw];
}
function w3_gate_close(_i) {
    var W=global.w3,g=w3_level().gates[_i],K=W.kit,ns=(g[3]=="N" || g[3]=="S"),shown=false;
    if(array_contains(W.gates_shut,_i))return false;
    array_push(W.gates_shut,_i);
    var r=w3_gate_rect(_i);array_push(W.block_boxes,r);
    w3_nav_refresh(r[0],r[1],r[2],r[3]);
    if(is_struct(K))for(var j=0;j<array_length(K.gates);j++) { // the closure the placement of Codex names for this gate
        var c=K.gates[j];if(c[0]!=_i)continue;
        shown=w3_kit_add(K.names[c[1]],c[2],c[3],c[4]);
        break;
    }
    if(is_struct(K) && !shown) {
        // wings: they turn about their hinge (the end of the opening they stand at) into the line of the wall and take
        // the turn of the frame that stands in this gate
        var wl=variable_struct_exists(K.idx,"tor_fluegel_links") ? K.idx[$ "tor_fluegel_links"] : -1,wr=variable_struct_exists(K.idx,"tor_fluegel_rechts") ? K.idx[$ "tor_fluegel_rechts"] : -1;
        var fr=variable_struct_exists(K.idx,"tor_rahmen") ? K.idx[$ "tor_rahmen"] : -1,rot=undefined,n=K.n;
        if(fr>=0)for(var q=0;q<n;q++)if(K.pp[q]==fr && point_distance(K.px[q],K.py[q],g[0],g[1])<40){var m=K.pm[q];rot=darctan2(-m[1],m[0]);break;}
        if(!is_undefined(rot) && wl>=0 && wr>=0)for(var q=0;q<n;q++) {
            if((K.pp[q]!=wl && K.pp[q]!=wr) || point_distance(K.px[q],K.py[q],g[0],g[1])>g[2]*.5+100)continue;
            var hx=ns ? g[0]+sign(K.px[q]-g[0])*g[2]*.5 : g[0],hy=ns ? g[1] : g[1]+sign(K.py[q]-g[1])*g[2]*.5,half=point_distance(K.px[q],K.py[q],hx,hy),d=point_direction(hx,hy,g[0],g[1]);
            w3_kit_move(q,hx+lengthdir_x(half,d),hy+lengthdir_y(half,d),rot);shown=true;
        }
        if(!shown) {
            var name=(g[3]=="S" && variable_struct_exists(K.idx,"verschluss_sued")) ? "verschluss_sued" : (((_i mod 2)==1 && variable_struct_exists(K.idx,"verschluss_b")) ? "verschluss_b" : "verschluss_a");
            shown=w3_kit_add(name,g[0],g[1],g[3]=="N" ? 180 : (g[3]=="S" ? 0 : (g[3]=="O" ? 90 : 270)));
        }
    }
    if(!shown)w3_gate_model();
    return true;
}
/// Moves an instance of the kit (a wing of a gate): new place and turn; its scale and height stay.
function w3_kit_move(_q,_x,_y,_rot) {
    var W=global.w3,K=W.kit,m=K.pm[_q],sx=sqrt(m[0]*m[0]+m[1]*m[1]),sy=sqrt(m[4]*m[4]+m[5]*m[5]),c=dcos(_rot),s=dsin(_rot),C=W3_CELL;
    var a=clamp(floor(K.py[_q]/C),0,K.rows-1)*K.cols+clamp(floor(K.px[_q]/C),0,K.cols-1),b=clamp(floor(_y/C),0,K.rows-1)*K.cols+clamp(floor(_x/C),0,K.cols-1);
    m[0]=sx*c;m[1]=-sx*s;m[4]=sy*s;m[5]=sy*c;m[12]=_x;m[13]=_y;K.pm[_q]=m;K.px[_q]=_x;K.py[_q]=_y;
    if(a!=b){var la=K.cells[a],i=array_get_index(la,_q);if(i>=0)array_delete(la,i,1);K.cells[a]=la;array_push(K.cells[b],_q);}
    W.vis_frame=-1;
}
/// Grey model of the closed gates of a world without a kit (rebuilt when a gate closes), darker than the walls so
/// that closed reads at a glance. The one in the south stays low: it stands between the camera and the hero.
function w3_gate_model() {
    var W=global.w3,L=w3_level(),vb=vertex_create_buffer();
    if(W.gate_vb!=-1)vertex_delete_buffer(W.gate_vb);
    vertex_begin(vb,W.fmt);
    for(var i=0;i<array_length(W.gates_shut);i++){var k=W.gates_shut[i],r=w3_gate_rect(k);w3_box(vb,r[0],r[1],r[2],r[3],L.gates[k][3]=="S" ? 56 : 120,w3_material(7),0);}
    vertex_end(vb);vertex_freeze(vb);W.gate_vb=vb;
}

// ---------------- Way of the horde ----------------
// The forest only has small stones, where sliding along them is enough. The shrine has long walls with gates: an enemy
// that walks straight at the hero would hang at the wall of the hall. So the level keeps a field of steps toward the
// hero: breadth first from the hero's cell over the free cells of a grid of 64 units, inside a window around the hero,
// spread over a few frames and only rebuilt when the hero enters another cell. An enemy still walks straight at the
// hero; only while the ground ahead is blocked it follows the field for a moment (enemy_pursue, w3_nav_dir).
#macro W3_NAV_CELL 64
#macro W3_NAV_REACH 22     // cells around the hero that the field covers (enemies further away walk straight)
#macro W3_NAV_BUDGET 260   // cells per frame while the field is rebuilt
function w3_nav_init() {
    var C=W3_NAV_CELL,cols=ceil(room_width/C),rows=ceil(room_height/C),block=array_create(cols*rows,false);
    // a cell is closed when a foot with its margin cannot stand in its middle (walls are thinner than a cell: the
    // margin makes sure a wall always closes a row of cells)
    for(var r=0;r<rows;r++)for(var c=0;c<cols;c++)block[r*cols+c]=w3_blocked((c+.5)*C,(r+.5)*C,24);
    global.w3.nav={cols:cols,rows:rows,block:block,dist:array_create(cols*rows,-1),work:[],q:[],qi:0,qn:0,busy:false,pc:-1,pr:-1,oc:-1,orow:-1,dc:-1,dr:-1,c0:0,c1:0,r0:0,r1:0,builds:0}; // dc/dr: the cell the finished field leads to
    global.w3_nav_on=true;
}
/// The way field learns what changed in a rectangle (a closed gate).
function w3_nav_refresh(_x0,_y0,_x1,_y1) {
    var W=global.w3;if(!is_struct(W.nav))return;
    var N=W.nav,C=W3_NAV_CELL,c0=max(0,floor(_x0/C)-1),c1=min(N.cols-1,floor(_x1/C)+1),r0=max(0,floor(_y0/C)-1),r1=min(N.rows-1,floor(_y1/C)+1);
    for(var r=r0;r<=r1;r++)for(var c=c0;c<=c1;c++)N.block[r*N.cols+c]=w3_blocked((c+.5)*C,(r+.5)*C,24);
    N.pc=-1;
}
function w3_nav_step() {
    if(!instance_exists(ObjectPlayer))return;
    var N=global.w3.nav,C=W3_NAV_CELL,cols=N.cols,rows=N.rows;
    if(!N.busy) {
        var pc=clamp(floor(ObjectPlayer.x/C),0,cols-1),pr=clamp(floor((ObjectPlayer.y-6)/C),0,rows-1);
        if(pc==N.pc && pr==N.pr)return; // the hero still stands in the cell the field leads to
        N.pc=pc;N.pr=pr;N.oc=pc;N.orow=pr;N.c0=max(0,pc-W3_NAV_REACH);N.c1=min(cols-1,pc+W3_NAV_REACH);N.r0=max(0,pr-W3_NAV_REACH);N.r1=min(rows-1,pr+W3_NAV_REACH);
        N.work=array_create(cols*rows,-1);N.work[pr*cols+pc]=0;N.q[0]=pr*cols+pc;N.qi=0;N.qn=1;N.busy=true;
    }
    var work=N.work,block=N.block,q=N.q,qi=N.qi,qn=N.qn,c0=N.c0,c1=N.c1,r0=N.r0,r1=N.r1,left=W3_NAV_BUDGET;
    while(qi<qn && left>0) {
        var k=q[qi],c=k mod cols,r=k div cols,d=work[k]+1,n;qi++;left--;
        if(c>c0){n=k-1;if(work[n]<0 && !block[n]){work[n]=d;q[qn]=n;qn++;}}
        if(c<c1){n=k+1;if(work[n]<0 && !block[n]){work[n]=d;q[qn]=n;qn++;}}
        if(r>r0){n=k-cols;if(work[n]<0 && !block[n]){work[n]=d;q[qn]=n;qn++;}}
        if(r<r1){n=k+cols;if(work[n]<0 && !block[n]){work[n]=d;q[qn]=n;qn++;}}
    }
    N.qi=qi;N.qn=qn;N.q=q;N.work=work; // written back: safe with either array semantics of the project
    if(qi>=qn){N.dist=work;N.dc=N.oc;N.dr=N.orow;N.busy=false;N.builds++;}
}
/// enemy_pursue: the direction an enemy takes toward the hero. _dir is the straight one. Tested every fourth frame
/// per enemy; a step of the field holds for ten frames.
/// Straight while no detour is needed (the field counts as many steps as there are cells between them) and the
/// ground ahead is free. Once on the field an enemy stays on it until the line to the hero is free over the
/// cells, so it never turns back into the wall it is walking round (nav_dir<0: straight since the last test).
/// _k: frames this call stands for (2 for a far walker, enemy_step_k): its separation_phase moves in steps of _k.
function w3_nav_dir(_e,_dir,_k=1) {
    if(_e.nav_t>0){_e.nav_t-=_k;return _e.nav_dir;}
    var on=_e.nav_dir>=0;
    if((_e.separation_phase mod 4)>=_k)return on ? _e.nav_dir : _dir;
    var N=global.w3.nav,C=W3_NAV_CELL,cols=N.cols,rows=N.rows,c=clamp(floor(_e.x/C),0,cols-1),r=clamp(floor((_e.y-6)/C),0,rows-1);
    var dist=N.dist,block=N.block,own=dist[r*cols+c];
    if(own==0){_e.nav_dir=-1;return _dir;} // in the cell of the hero
    var direct=own<0 || own<=abs(c-N.dc)+abs(r-N.dr);
    if(direct && on && own>0) {
        var hx=ObjectPlayer.x,hy=ObjectPlayer.y-6,ex=_e.x,ey=_e.y-6,n=ceil(point_distance(ex,ey,hx,hy)/32),lc=c,lr=r;
        for(var i=1;i<n;i++) {
            var t=i/n,kc=clamp(floor(lerp(ex,hx,t)/C),0,cols-1),kr=clamp(floor(lerp(ey,hy,t)/C),0,rows-1);
            if(kc==lc && kr==lr)continue;
            if((block[kr*cols+kc] && dist[kr*cols+kc]!=0) || (kc!=lc && kr!=lr && (block[lr*cols+kc] || block[kr*cols+lc]))){direct=false;break;} // never across a corner
            lc=kc;lr=kr;
        }
    }
    if(direct) {
        var ax=_e.x+lengthdir_x(52,_dir),ay=_e.y-6+lengthdir_y(52,_dir);
        if(!w3_blocked(ax,ay,12) && !w3_blocked(ax+lengthdir_x(52,_dir),ay+lengthdir_y(52,_dir),12)){_e.nav_dir=-1;return _dir;}
    }
    var best=-1,bd=1000000;
    for(var j=-1;j<=1;j++)for(var i=-1;i<=1;i++) {
        if(i==0 && j==0)continue;
        var cc=c+i,rr=r+j;if(cc<0 || rr<0 || cc>=cols || rr>=rows)continue;
        var n=rr*cols+cc,d=dist[n];if(d<0)continue;
        if(i!=0 && j!=0){if(block[r*cols+cc] || block[rr*cols+c])continue;d+=.4;} // never across a corner
        if(d<bd){bd=d;best=n;}
    }
    if(best<0){_e.nav_dir=-1;return _dir;} // outside the field or walled in: straight on as before
    _e.nav_dir=point_direction(_e.x,_e.y-6,(best mod cols+.5)*C,(best div cols+.5)*C);_e.nav_t=10;
    return _e.nav_dir;
}

// ---------------- Shadows ----------------
// Moon shadows of walls, pillars and rocks as a map seen from above (1 texel = W3_SHADE_CELL units), built once and
// again when the surface is lost: every box and circle of the floor plan throws its outline along the moonlight onto
// the floor behind it (strong at the foot, weaker at the far end, soft edge; crossing shadows do not add up). The world
// shader takes the moonlight away there, so fire and spells still light a shadow (sh_w3_world). Only the ground swept
// by the edges that face away from the moon is shaded, not the footprint itself: under a wall it is hidden anyway, and
// where the kit shows open ground instead of the box of the floor plan (the low south rim of the forest) the footprint
// was a hard dark strip on that ground (visual-qa 11.12.2026).
#macro W3_SHADE_CELL 4
#macro W3_SHADOW_Y 1.45    // flat ground shadows are this much deeper than in 2D: the camera flattens them itself (0.79)
function w3_shade_build() {
    var W=global.w3,L=w3_level(),k=1/W3_SHADE_CELL,w=ceil(room_width*k),h=ceil(room_height*k),s=W.sun,ox=s[0]/max(.2,s[2]),oy=s[1]/max(.2,s[2]);
    var a=surface_create(w,h),b=surface_create(w,h),cn=c_white,cf=make_color_rgb(120,120,120);
    surface_set_target(a);draw_clear_alpha(make_color_rgb(0,255,0),1); // red: no shadow; green: water everywhere until a map says otherwise
    gpu_set_colorwriteenable(true,false,false,true);
    gpu_set_blendmode(bm_max);
    for(var i=0;i<array_length(L.boxes);i++) {
        var e=L.boxes[i],cx=(e[0]+e[2])*.5,cy=(e[1]+e[3])*.5,he=e[4]+w3_floor_z(cx+ox*e[4],cy+oy*e[4])-w3_floor_z(cx,cy); // height over the floor the shadow falls on
        if(he<=2)continue;
        var dx=ox*he,dy=oy*he,ax=dx>=0 ? e[0] : e[2],bx=dx>=0 ? e[2] : e[0],ay=dy>=0 ? e[1] : e[3],by=dy>=0 ? e[3] : e[1]; // bx, by: the edges facing away
        draw_primitive_begin(pr_trianglelist);
        var Q=[[bx,ay,bx,by],[ax,by,bx,by]]; // each far edge swept along the light: a quad from the edge (strong) to its shadow end (weaker)
        for(var q=0;q<2;q++){var p0x=Q[q][0],p0y=Q[q][1],p1x=Q[q][2],p1y=Q[q][3];
            draw_vertex_color(p0x*k,p0y*k,cn,1);draw_vertex_color(p1x*k,p1y*k,cn,1);draw_vertex_color((p1x+dx)*k,(p1y+dy)*k,cf,1);
            draw_vertex_color(p0x*k,p0y*k,cn,1);draw_vertex_color((p1x+dx)*k,(p1y+dy)*k,cf,1);draw_vertex_color((p0x+dx)*k,(p0y+dy)*k,cf,1);}
        draw_primitive_end();
    }
    for(var i=0;i<array_length(L.circles);i++) {
        var e=L.circles[i],he=e[3]+w3_floor_z(e[0]+ox*e[3],e[1]+oy*e[3])-w3_floor_z(e[0],e[1]);
        if(he<=2)continue;
        var dx=ox*he,dy=oy*he,n=20;
        draw_primitive_begin(pr_trianglelist);
        for(var j=0;j<n;j++) { // the half of the rim that looks along the light, each piece swept to the far end
            var a0=j/n*2*pi,a1=(j+1)/n*2*pi;if(cos((a0+a1)*.5)*dx+sin((a0+a1)*.5)*dy<0)continue;
            var x0=e[0]+cos(a0)*e[2],y0=e[1]+sin(a0)*e[2],x1=e[0]+cos(a1)*e[2],y1=e[1]+sin(a1)*e[2];
            draw_vertex_color(x0*k,y0*k,cn,1);draw_vertex_color(x1*k,y1*k,cn,1);draw_vertex_color((x1+dx)*k,(y1+dy)*k,cf,1);
            draw_vertex_color(x0*k,y0*k,cn,1);draw_vertex_color((x1+dx)*k,(y1+dy)*k,cf,1);draw_vertex_color((x0+dx)*k,(y0+dy)*k,cf,1);
        }
        draw_primitive_end();
    }
    // blue: the rooms without a roof (castle), where the light of the day is weaker (u_inner in sh_w3_world), out to the
    // outer faces of their walls (1 m), so the opening of a door in a high wall keeps the light of the room
    if(array_length(L.rooms)>0){gpu_set_colorwriteenable(false,false,true,false);draw_set_color(c_blue);for(var i=0;i<array_length(L.rooms);i++){var e=L.rooms[i];draw_rectangle((e[0]-48)*k,(e[1]-48)*k,(e[2]+48)*k,(e[3]+48)*k,false);}draw_set_color(c_white);}
    gpu_set_blendmode(bm_normal);
    // green: where the water lies, from the water map of the kit (a data texture, not an effect)
    var K=W.kit;
    if(is_struct(K) && K.wspr!=-1){gpu_set_colorwriteenable(false,true,false,false);draw_sprite_stretched(K.wspr,0,0,0,w3_size()*k,w3_size()*k);}
    gpu_set_colorwriteenable(true,true,true,true);surface_reset_target();
    gpu_set_blendenable(false);gpu_set_texfilter(true);fx_blur(a,b,1.4);gpu_set_blendenable(true);
    surface_free(b);W.shade=a;
}
/// Soft round shadow of the figures in the 3D level: white with a true falloff in alpha. Blending is off while it is
/// drawn, so the alpha lands as written (the soft sprite of the 2D effects carries almost none: GameMaker blends the
/// alpha of a surface with itself).
function w3_shadow_sprite() {
    var s=surface_create(64,64);surface_set_target(s);draw_clear_alpha(c_white,0);
    gpu_set_blendenable(false);draw_set_color(c_white);
    for(var i=32;i>=1;i--){var k=1-i/32;draw_set_alpha(k*k*(3-2*k));draw_circle(31.5,31.5,i,false);}
    draw_set_alpha(1);gpu_set_blendenable(true);surface_reset_target();
    var sp=sprite_create_from_surface(s,0,0,64,64,false,false,32,32);surface_free(s);
    return sp;
}
/// w3_draw_instances: the ground shadows of the horde in one go, flat on the floor and before any figure (enemy_draw
/// leaves its own out in the 3D level): one batch per floor height instead of one per enemy, and no shadow lies on the
/// body of a neighbour. The shadow leans away from the moon.
function w3_shadow_pass(_list) {
    var W=global.w3,sp=W.shadow_spr,cr=global.enemy_cull,col=W.shadow_col,a=w3_level().arena,n=array_length(_list);
    for(var pass=0;pass<2;pass++) {
        var m=array_create(16,0);m[0]=1;m[5]=1;m[15]=1;m[14]=(pass==0 ? 0 : -a[4])-.6;
        matrix_set(matrix_world,m);
        for(var i=0;i<n;i++) {
            var o=_list[i];if(!instance_exists(o) || o.object_index!=ObjectMonster)continue;
            var ex=o.x,ey=o.y;if(!(ex>cr.left && ex<cr.right && ey>cr.top && ey<cr.bottom))continue;
            if(((ex>=a[0] && ex<=a[2] && ey>=a[1] && ey<=a[3]) ? 1 : 0)!=pass)continue;
            if((variable_instance_exists(o,"boss_twin") && o.boss_twin) || (variable_instance_exists(o,"troom_dummy") && o.troom_dummy) || (variable_instance_exists(o,"boss_minion") && o.boss_minion))continue; // they draw their own
            var sc=o.monster_scale;draw_sprite_ext(sp,0,ex+3*sign(W.sun[0]),ey+3*sign(W.sun[1]),.62*sc,.23*W3_SHADOW_Y*sc,0,col,.68); // shifted a little away from the sun, as the shade map
        }
    }
}
/// A ground shadow a figure draws itself (fx_soft_shadow, master_shadow_draw: half width and half height as in 2D): in
/// the 3D level flat on the floor under its point instead of in the upright picture of the figure.
function w3_shadow_blob(_x,_y,_w,_h,_strength) {
    var W=global.w3,k=w3_keep();w3_ground(_x,_y);
    draw_sprite_ext(W.shadow_spr,0,_x+3*sign(W.sun[0]),_y+sign(W.sun[1]),_w*2.4/64,_h*W3_SHADOW_Y*2.4/64,0,W.shadow_col,min(.8,_strength*1.7));
    w3_back(k);
}

/// ObjectController Step: the pixel effects of the level (scripts/w3_pixfx: flames, rings on the water), the mist zone,
/// and embers that rise from the fire bowls in view (particle technique of the game, fx_particles). Visual random
/// numbers only.
function w3_step(_dt) {
    var W=global.w3,B=W.bowls;W.time+=_dt;W.ember-=_dt;
    w3_nav_step();w3_pix_step(_dt);
    // the mist of the closing level (scripts/world_progression): beyond its edge the world sinks into violet haze; the
    // edge follows the zone softly, the haze comes and goes in a good second
    var Z=W.zone,d=dwp_state(),act=d.phase!="open" && d.phase!="done";
    if(act){Z[0]=d.cx;Z[1]=d.cy;Z[2]=Z[3]<=0 ? d.zone_r : lerp(Z[2],d.zone_r,1-power(.03,_dt));}
    Z[3]=clamp(Z[3]+(act ? _dt : -_dt)/1.5,0,1);W.zone=Z;
    if(W.ember>0)return;
    W.ember=.07;var r=combat_view_rect(-60);
    for(var i=0;i<array_length(B);i++){var b=B[i];if(b[0]<r.left || b[0]>r.right || b[1]<r.top || b[1]>r.bottom+140)continue;
        fxp_add(b[0]+vfx_random_range(-9,9),b[1]-w3_lift(b[2])+vfx_random_range(-3,3),vfx_random_range(-7,7),vfx_random_range(-46,-22),vfx_random_range(.7,1.3),1,1+floor(vfx_random(2)),FXP_EMBER,FXP_EMIT,-8,.4,vfx_random(.3),.9);}
}
/// atmosphere_draw (sources of the light map): the lights of the level by kind. Fire breathes a little, corals and
/// blossoms glow slowly.
function w3_lights(_rect) {
    static R=[300,130,170,90,90,96],S=[.95,.5,.6,.42,.42,.4];
    var W=global.w3,Lg=W.lights,C=W.light_col,t=current_time,n=array_length(Lg),l=_rect.left-320,r=_rect.right+320,tp=_rect.top-320,bt=_rect.bottom+320;
    for(var i=0;i<n;i++) {
        var b=Lg[i],k=b[0];if(b[1]<l || b[1]>r || b[2]<tp || b[2]>bt)continue;
        atmosphere_source(b[1],b[2],R[k],C[k],k<3 ? S[k]+.08*sin(t/97+b[1])+.05*sin(t/41+b[2]) : S[k]*(1+.14*sin(t/1100+b[1]*.7)),_rect);
    }
    dwp_lights(_rect); // the boss place glows while it awakens (scripts/world_progression)
}
/// atmosphere_draw hands its finished light map over: the 3D world reads the lights of this frame from it (w3_present).
function w3_lm_set(_surf,_rect) {
    var W=global.w3,a=weather_ambient(),k=fx_level_profile().ambient_k*LIGHT_SCALE*LIGHT_STORE/255;
    W.lm={surf:_surf,x:_rect.left,y:_rect.top,w:_rect.right-_rect.left,h:_rect.bottom-_rect.top,frame:W.frame,amb:[color_get_red(a)*k,color_get_green(a)*k,color_get_blue(a)*k]};
}

/// ObjectPlayer Step: the camera follows the player; the logical 2D view (spawns, culling, targeting) becomes the
/// bounding box of the visible ground, which in perspective is a trapezoid (wider and deeper in the north).
function w3_camera_follow(_pl,_cam) {
    var W=global.w3,f=hydra_focus(_pl.x,_pl.y);f[0]+=global.gf_shake.x;f[1]+=global.gf_shake.y;W.fx=round(f[0]);W.fy=round(f[1]); // K76: the one screen shake (scripts/game_feel)
    W.basis=w3_basis(W.fx,W.fy);W.view=w3_view_matrix(W.fx,W.fy); // the hydra holds its arena in the picture (scripts/hydra_boss)
    var tl=w3_unproject(0,0),tr=w3_unproject(VIEW_W,0),bl=w3_unproject(0,VIEW_H),br=w3_unproject(VIEW_W,VIEW_H);
    var x0=min(tl[0],bl[0]),x1=max(tr[0],br[0]),y0=min(tl[1],tr[1]),y1=max(bl[1],br[1]);
    camera_set_view_size(_cam,round(x1-x0),round(y1-y0));camera_set_view_pos(_cam,round(x0),round(y0));
    W.vr=[x0,y0,x1,y1];
}

/// ObjectController Draw Begin: transparent pixel layer with the depth of the world, world instances drawn later by
/// w3_draw_instances as billboards (an invisible instance runs no draw event at all, so only objects with world
/// drawing are hidden: HUD, render and GUI objects stay visible).
function w3_layer_begin() {
    var W=global.w3;
    global.w3_draw=true;W.frame++;
    gpu_set_texfilter(false); // pixel art unfiltered; painted art filters itself (paint_begin)
    gpu_set_blendmode_ext_sepalpha(bm_src_alpha,bm_inv_src_alpha,bm_one,bm_inv_src_alpha); // true coverage in alpha (w3_blendmode)
    draw_clear_alpha(c_black,0);draw_clear_depth(1);
    matrix_set(matrix_view,W.view);matrix_set(matrix_projection,matrix_build_identity());matrix_set(matrix_world,matrix_build_identity());
    gpu_set_ztestenable(true);gpu_set_zwriteenable(true);gpu_set_cullmode(cull_noculling);
    gpu_set_colorwriteenable(false,false,false,false);
    w3_world_submit(false);
    hydra_fx_depth(); // the flood and the solid bodies of the hydra's attacks hide what stands behind them (scripts/hydra_fx)
    b3d_depth(); // the solid 3D bodies of other bosses' attacks (scripts/boss3d, the dragon)
    gpu_set_colorwriteenable(true,true,true,true);gpu_set_zwriteenable(false);
    W.hidden=[];
    w3_fade_point();
    with(ObjectPlayer)if(visible){visible=false;array_push(W.hidden,id);}
    with(ObjectMonster)if(visible){visible=false;array_push(W.hidden,id);}
    with(ObjectBossMonster)if(visible){visible=false;array_push(W.hidden,id);}
    with(ObjectFireball)if(visible){visible=false;array_push(W.hidden,id);}
    with(ObjectLightningball)if(visible){visible=false;array_push(W.hidden,id);}
    with(ObjectMagnetOrb)if(visible){visible=false;array_push(W.hidden,id);}
    with(ObjectRunPickup)if(visible){visible=false;array_push(W.hidden,id);}
    with(ObjectSkeletonRemains)if(visible){visible=false;array_push(W.hidden,id);}
    with(ObjectSwordHitbox)if(visible){visible=false;array_push(W.hidden,id);}
    with(ObjectChest)if(visible){visible=false;array_push(W.hidden,id);}
    with(ObjectElementParticle)if(visible){visible=false;array_push(W.hidden,id);}
    w3_ground();
}
/// Where crowns and overhangs fade this frame: the middle of the hero in clip space (w3_project, y up), the radius of the
/// clear spot in half heights of the picture and its strength; nothing fades without a hero.
function w3_fade_point() {
    var W=global.w3,f=W.fade;f[3]=0;
    if(instance_exists(ObjectPlayer)){var p=w3_project(ObjectPlayer.x,ObjectPlayer.y,w3_floor_z(ObjectPlayer.x,ObjectPlayer.y)-40);f[0]=p[0]/VIEW_W*2-1;f[1]=1-p[1]/VIEW_H*2;f[2]=.46;f[3]=.92;}
    W.fade=f;
}
/// ObjectController Draw (last in the Draw phase): every hidden instance as a billboard at its foot point, far ones
/// first (the 2D depth order), tested against the depth of walls and pillars; then the cool ambient of the shrine is
/// multiplied into the figures (self-luminous effects come after it in Draw End).
function w3_draw_instances() {
    var W=global.w3,list=W.hidden;
    matrix_set(matrix_view,W.view);matrix_set(matrix_projection,matrix_build_identity());
    gpu_set_ztestenable(true);gpu_set_zwriteenable(false);
    // north to south (depth -y) with the native sort of numbers (K61: the comparator function cost about 1.5 ms at 200
    // figures): a key of the depth to 1/256 px and the place in the list, so equal depths keep the order of the list
    var nk=array_length(list),keys=[];
    for(var i=0;i<nk;i++){var o=list[i];if(instance_exists(o))array_push(keys,floor(-o.depth*256)*65536+i);}
    array_sort(keys,true);
    var sorted=array_create(array_length(keys));for(var i=0;i<array_length(keys);i++){var kk=keys[i];sorted[i]=list[kk-floor(kk/65536)*65536];}
    W.hidden=sorted;list=sorted;
    w3_shadow_pass(list);
    w3_pix_under(); // rings on the water, banks of the mist (scripts/w3_pixfx)
    ground_fx_draw(); // impact marks, frost and the glow of the charges under the figures (scripts/render_fx)
    hydra_solid_draw(); // pool, necks, body and heads of the hydra write the depth before any figure (scripts/hydra_boss)
    var F=W.pix.flames,fn=array_length(F),fi=0; // flames stand between the figures north and south of them
    for(var i=0;i<array_length(list);i++) {
        var o=list[i];if(!instance_exists(o))continue;
        while(fi<fn && F[fi].y<=o.y){w3_pix_flame(F[fi]);fi++;}
        with(o) {
            w3_up(x,y);
            if(object_index==ObjectChest)paint_chest_draw(id); // the painted chest (scripts/painted_art)
            else if(object_index==ObjectElementParticle){if(sprite_index>=0)draw_self();}
            else event_perform(ev_draw,0);
        }
    }
    while(fi<fn){w3_pix_flame(F[fi]);fi++;}
    gpu_set_ztestenable(false);
    w3_ground();
    // the light map of the 2D light system lights the figures in Draw End (atmosphere_draw); without a running round
    // there is none, then the cool ambient is multiplied in here (colour channels only, the coverage stays)
    if(!global.round_active) {
        gpu_set_colorwriteenable(true,true,true,false);gpu_set_blendmode_ext(bm_dest_colour,bm_zero);
        draw_set_color(W.tint);draw_rectangle(W.fx-4000,W.fy-4000,W.fx+4000,W.fy+4000,false);draw_set_color(c_white);
        gpu_set_blendmode(bm_normal);gpu_set_colorwriteenable(true,true,true,true);
    }
}
/// ObjectController Draw End, first line: effects lie on the ground by default and are never hidden by walls (the
/// readability layer of 2D stays on top, G5).
function w3_effects_begin() {
    var W=global.w3;
    matrix_set(matrix_view,W.view);matrix_set(matrix_projection,matrix_build_identity());
    gpu_set_ztestenable(false);gpu_set_zwriteenable(false);w3_ground();
    global.w3_fx=true;
}
/// Readability layer (ObjectController Draw End, after the light, Leitbild G5): the part of the hero that a wall hides
/// shows as a flat, bright silhouette. Only the depth test is turned around, so nothing is drawn where the figure is
/// in plain view; the light does not dim it. A painted look is filtered (paint_begin).
function w3_hero_behind() {
    with(ObjectPlayer)if(variable_instance_exists(id,"fx_draw") && is_struct(fx_draw) && sprite_exists(fx_draw.spr)) {
        gpu_set_ztestenable(true);gpu_set_zfunc(cmpfunc_greater);gpu_set_fog(true,make_color_rgb(150,230,240),0,0);
        var pt=variable_instance_exists(id,"visual_size") && visual_size<1;if(pt)paint_begin();
        w3_up(x,y);draw_sprite_ext(fx_draw.spr,fx_draw.frame,fx_draw.x,fx_draw.y,fx_draw.xs,fx_draw.ys,0,c_white,.62);
        if(pt)paint_end();
        gpu_set_fog(false,c_white,0,0);gpu_set_zfunc(cmpfunc_lessequal);gpu_set_ztestenable(false);
        w3_ground();
    }
}
/// ObjectController Draw End, last line: instances visible again for the next step, matrices back to 2D for the GUI.
function w3_layer_end() {
    var W=global.w3,list=W.hidden;
    for(var i=0;i<array_length(list);i++)if(instance_exists(list[i]))list[i].visible=true;
    W.hidden=[];global.w3_draw=false;global.w3_fx=false;gpu_set_texfilter(false);
    gpu_set_blendmode_ext(bm_src_alpha,bm_inv_src_alpha);
    matrix_set(matrix_world,matrix_build_identity());
}

/// render_present (3D level): the world in full output resolution into its own surface (stone with the night basis and
/// the lights of the 2D light map, then the water surface), the depth of field over it (sh_w3_post), then the pixel
/// layer is laid over it by render_present (premultiplied: its colours were drawn over transparent black).
function w3_present(_dx,_dy,_dw,_dh) {
    static u=undefined;
    if(is_undefined(u)) {
        var a=sh_w3_world,b=sh_w3_water,c=sh_w3_post;
        u={cam:shader_get_uniform(a,"u_cam"),sun:shader_get_uniform(a,"u_sun"),sun_col:shader_get_uniform(a,"u_sun_col"),top:shader_get_uniform(a,"u_amb_top"),bot:shader_get_uniform(a,"u_amb_bot"),
            fog_col:shader_get_uniform(a,"u_fog_col"),fog:shader_get_uniform(a,"u_fog"),lm:shader_get_sampler_index(a,"u_lm"),lm_rect:shader_get_uniform(a,"u_lm_rect"),lm_amb:shader_get_uniform(a,"u_lm_amb"),
            water:shader_get_uniform(a,"u_water"),water_col:shader_get_uniform(a,"u_water_col"),depth:shader_get_uniform(a,"u_depth"),zone:shader_get_uniform(a,"u_zone"),zone_col:shader_get_uniform(a,"u_zone_col"),
            net:shader_get_sampler_index(a,"u_net"),net2:shader_get_sampler_index(a,"u_net2"),glow:shader_get_sampler_index(a,"u_glow"),part:shader_get_uniform(a,"u_part"),sway:shader_get_uniform(a,"u_sway"),net_k:shader_get_uniform(a,"u_net_k"),
            shade:shader_get_sampler_index(a,"u_shade"),shade_k:shader_get_uniform(a,"u_shade_k"),inner:shader_get_uniform(a,"u_inner"),inner_col:shader_get_uniform(a,"u_inner_col"),
            mode:shader_get_uniform(a,"u_mode"),gatlas:shader_get_uniform(a,"u_gatlas"),gatlas2:shader_get_uniform(a,"u_gatlas2"),gmap:shader_get_uniform(a,"u_gmap"),fade:shader_get_uniform(a,"u_fade"),screen:shader_get_uniform(a,"u_screen"),
            wmask:shader_get_uniform(b,"u_mask"),
            wzone:shader_get_uniform(b,"u_zone"),wzone_col:shader_get_uniform(b,"u_zone_col"),
            wcam:shader_get_uniform(b,"u_cam"),wsun:shader_get_uniform(b,"u_sun"),wsun_col:shader_get_uniform(b,"u_sun_col"),wsky:shader_get_uniform(b,"u_sky_col"),wfog_col:shader_get_uniform(b,"u_fog_col"),
            wfog:shader_get_uniform(b,"u_fog"),wlm:shader_get_sampler_index(b,"u_lm"),wlm_rect:shader_get_uniform(b,"u_lm_rect"),wlm_amb:shader_get_uniform(b,"u_lm_amb"),wwater:shader_get_uniform(b,"u_water"),
            wwater_col:shader_get_uniform(b,"u_water_col"),soft:shader_get_sampler_index(c,"u_soft"),dof:shader_get_uniform(c,"u_dof"),vig:shader_get_uniform(c,"u_vig")};
    }
    var W=global.w3;fx_init();W.u=u;
    if(!surface_exists(W.world) || !surface_exists(W.out) || !surface_exists(W.soft) || !surface_exists(W.soft2) || W.ww!=_dw || W.wh!=_dh) {
        if(surface_exists(W.world))surface_free(W.world);
        if(surface_exists(W.out))surface_free(W.out);
        if(surface_exists(W.soft))surface_free(W.soft);
        if(surface_exists(W.soft2))surface_free(W.soft2);
        W.world=surface_create(_dw,_dh);W.out=surface_create(_dw,_dh);W.ww=_dw;W.wh=_dh;
        W.soft=surface_create(max(1,_dw div 2),max(1,_dh div 2));W.soft2=surface_create(max(1,_dw div 2),max(1,_dh div 2));
    }
    var ov=matrix_get(matrix_view),op=matrix_get(matrix_projection),ow=matrix_get(matrix_world);
    if(!surface_exists(W.shade)){matrix_set(matrix_world,matrix_build_identity());w3_shade_build();}
    // the light map of this frame (none while no round runs: the night basis alone)
    var lm=W.lm,have=is_struct(lm) && lm.frame==W.frame && surface_exists(lm.surf),lt=have ? surface_get_texture(lm.surf) : W.white;
    var lx=have ? lm.x : 0,ly=have ? lm.y : 0,lw=have ? 1/lm.w : 0,lh=have ? 1/lm.h : 0,la=have ? lm.amb : [0,0,0];
    var f=W.fog_col,s;
    surface_set_target(W.world);
    draw_clear_alpha(make_color_rgb(f[0]*255,f[1]*255,f[2]*255),1);draw_clear_depth(1);
    matrix_set(matrix_view,W.view);matrix_set(matrix_projection,matrix_build_identity());matrix_set(matrix_world,matrix_build_identity());
    gpu_set_ztestenable(true);gpu_set_zwriteenable(true);gpu_set_cullmode(cull_noculling);
    gpu_set_blendenable(false); // alpha carries the distance for the depth of field
    shader_set(sh_w3_world);
    shader_set_uniform_f(u.cam,W.basis.cx,W.basis.cy,W.basis.cz);
    s=W.sun;shader_set_uniform_f(u.sun,s[0],s[1],s[2]);
    s=W.sun_col;shader_set_uniform_f(u.sun_col,s[0],s[1],s[2]);
    s=W.amb_top;shader_set_uniform_f(u.top,s[0],s[1],s[2]);
    s=W.amb_bot;shader_set_uniform_f(u.bot,s[0],s[1],s[2]);
    shader_set_uniform_f(u.fog_col,f[0],f[1],f[2]);shader_set_uniform_f(u.fog,W.fog[0],W.fog[1]);
    texture_set_stage(u.lm,lt);gpu_set_tex_filter_ext(u.lm,true);gpu_set_tex_repeat_ext(u.lm,false);
    shader_set_uniform_f(u.lm_rect,lx,ly,lw,lh);shader_set_uniform_f(u.lm_amb,la[0],la[1],la[2]);
    // the net of light: two neighbouring pictures of the loop of Codex, blended
    var nets=is_struct(W.kit) ? W.kit.net : [],nn=array_length(nets),nf=W.time*W.net_fps,n0=nn>0 ? floor(nf) mod nn : 0;
    texture_set_stage(u.net,nn>0 ? nets[n0] : W.white);gpu_set_tex_filter_ext(u.net,true);gpu_set_tex_repeat_ext(u.net,true);
    texture_set_stage(u.net2,nn>0 ? nets[(n0+1) mod nn] : W.white);gpu_set_tex_filter_ext(u.net2,true);gpu_set_tex_repeat_ext(u.net2,true);
    texture_set_stage(u.glow,W.white);gpu_set_tex_filter_ext(u.glow,true);gpu_set_tex_repeat_ext(u.glow,true);
    shader_set_uniform_f(u.part,0,0);shader_set_uniform_f(u.sway,W.time,W.sway,0,0);shader_set_uniform_f(u.net_k,frac(nf),1/W.net_size);
    texture_set_stage(u.shade,surface_get_texture(W.shade));gpu_set_tex_filter_ext(u.shade,true);gpu_set_tex_repeat_ext(u.shade,false);
    shader_set_uniform_f(u.shade_k,1/room_width,1/room_height,W.shade_k[0],W.shade_k[1]);shader_set_uniform_f(u.inner,W.inner[0],W.inner[1]);shader_set_uniform_f(u.inner_col,W.inner_col[0],W.inner_col[1],W.inner_col[2]);
    shader_set_uniform_f(u.water,W.water,W.time,W.nets,W.deep);
    s=W.water_col;shader_set_uniform_f(u.water_col,s[0],s[1],s[2]);
    shader_set_uniform_f(u.depth,W.depth[0],W.depth[1]);
    var z=W.zone,zc=W.mist_col;shader_set_uniform_f(u.zone,z[0],z[1],z[2],z[3]*W.mist);shader_set_uniform_f(u.zone_col,zc[0],zc[1],zc[2]);
    shader_set_uniform_f(u.mode,0,0,0,0);shader_set_uniform_f(u.fade,0,0,0,0);shader_set_uniform_f(u.screen,_dw,_dh);
    gpu_set_texrepeat(true);gpu_set_texfilter(true);
    w3_world_submit(true);
    shader_reset();
    // the water surface over it: blended, no depth written, the distance in alpha stays the one of the stone
    gpu_set_blendenable(true);gpu_set_blendmode_ext(bm_src_alpha,bm_inv_src_alpha);gpu_set_colorwriteenable(true,true,true,false);gpu_set_zwriteenable(false);
    shader_set(sh_w3_water);
    shader_set_uniform_f(u.wcam,W.basis.cx,W.basis.cy,W.basis.cz);
    s=W.sun;shader_set_uniform_f(u.wsun,s[0],s[1],s[2]);
    s=W.sun_col;shader_set_uniform_f(u.wsun_col,s[0],s[1],s[2]);
    s=W.sky_col;shader_set_uniform_f(u.wsky,s[0],s[1],s[2]);
    shader_set_uniform_f(u.wfog_col,f[0],f[1],f[2]);shader_set_uniform_f(u.wfog,W.fog[0],W.fog[1]);
    texture_set_stage(u.wlm,lt);gpu_set_tex_filter_ext(u.wlm,true);gpu_set_tex_repeat_ext(u.wlm,false);
    shader_set_uniform_f(u.wlm_rect,lx,ly,lw,lh);shader_set_uniform_f(u.wlm_amb,la[0],la[1],la[2]);
    shader_set_uniform_f(u.wwater,0,W.time,W.glint,W.cover);
    s=W.water_col;shader_set_uniform_f(u.wwater_col,s[0],s[1],s[2]);
    shader_set_uniform_f(u.wzone,z[0],z[1],z[2],z[3]*W.mist);shader_set_uniform_f(u.wzone_col,zc[0],zc[1],zc[2]);
    // a dry world has no surface; a world with a water map shows it only there (its mask is the base texture)
    var K=W.kit,mk=is_struct(K) && K.wmask!=-1,mu=mk ? K.wuv : [0,0,0,0];
    gpu_set_texrepeat(false); // the surface reaches past the room: the mask must not repeat its pools out there
    shader_set_uniform_f(u.wmask,mu[0],mu[1],mu[2],mu[3]);
    if(W.water>0)vertex_submit(W.water_vb,pr_trianglelist,mk ? K.wmask : W.white);
    if(W.deep_vb!=-1){shader_set_uniform_f(u.wmask,0,0,0,0);vertex_submit(W.deep_vb,pr_trianglelist,W.white);}
    shader_reset();
    hydra_fx_present(lt,lx,ly,lw,lh,la); // pool, flood and the 3D bodies of the hydra's attacks (scripts/hydra_fx)
    b3d_present(lt,lx,ly,lw,lh,la); // the 3D bodies of the dragon's attacks (scripts/boss3d, scripts/dragon3d)
    gpu_set_colorwriteenable(true,true,true,true);gpu_set_texrepeat(false);
    gpu_set_ztestenable(false);gpu_set_zwriteenable(false);
    surface_reset_target();
    // depth of field: a blurred copy at half size, mixed in by the distance in alpha; dark corners
    matrix_set(matrix_world,matrix_build_identity());
    gpu_set_blendenable(false);gpu_set_texfilter(true);
    // ("Effektqualitaet" Hoch only, and not in a crowd: fx_quality_flags)
    var dof=fx_quality_flags().dof;
    if(dof){fx_pass(W.soft,W.world);fx_blur(W.soft,W.soft2,1.2);fx_blur(W.soft,W.soft2,2.3);}
    surface_set_target(W.out);
    shader_set(sh_w3_post);
    texture_set_stage(u.soft,surface_get_texture(W.soft));gpu_set_tex_filter_ext(u.soft,true);
    shader_set_uniform_f(u.dof,(W3_DIST-W.depth[0])/(W.depth[1]-W.depth[0]),W.dof[0],W.dof[1],dof ? W.dof[2] : 0);
    shader_set_uniform_f(u.vig,W.vig[0],W.vig[1]);
    fx_post_set(sh_w3_post,global.fx.post,surface_get_texture(W.soft)); // shock rings, heat, colour shift, chromatic offset of this frame (scripts/render_fx)
    draw_surface(W.world,0,0);
    shader_reset();surface_reset_target();
    matrix_set(matrix_view,ov);matrix_set(matrix_projection,op);matrix_set(matrix_world,ow);
    draw_surface(W.out,_dx,_dy);
    gpu_set_blendenable(true);gpu_set_texfilter(false);
}

/// Picture of the 3D level as the player sees it (world plus the layer of figures and effects), for recordings and
/// tests. The world surface is the one of the last presented frame. _full: in the output resolution (slow to save);
/// otherwise in the size of the drawing surface (APP_W x APP_H).
function w3_capture(_file,_full=false) {
    var W=global.w3,w=_full ? max(APP_W,W.ww) : APP_W,h=_full ? max(APP_H,W.wh) : APP_H,s=surface_create(w,h);
    surface_set_target(s);draw_clear(c_black);
    gpu_set_texfilter(true);
    if(surface_exists(W.out))draw_surface_stretched(W.out,0,0,w,h);
    gpu_set_blendmode_ext(bm_one,bm_inv_src_alpha);gpu_set_texfilter(w!=APP_W);
    draw_surface_stretched(application_surface,0,0,w,h);gpu_set_texfilter(false);
    gpu_set_blendmode(bm_normal);surface_reset_target();
    surface_save(s,_file);surface_free(s);
}
