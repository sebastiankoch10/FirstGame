/// Level 2 "Versunkener Schrein" in real 3D (user 05.12.2026, docs/Systeme/Welt 3D.md, DECISIONS 05.12.). Two layers:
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
global.w3_fx=false;    // true in its effect pass (Draw End): sheets, figures and texts set their own anchor

/// Is the 3D world of level 2 running in this room?
function w3_on() {return variable_global_exists("w3") && is_struct(global.w3) && global.w3.on && room==RoomShrine;}
/// Rooms of the 3D level (shadows, collision and enemies follow the forest rules there).
function w3_level_room() {return room==RoomShrine;}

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
/// Floor height under a point (the dry hall of the sanctuary lies 0.3 m higher; up = negative).
function w3_floor_z(_x,_y) {
    var a=w3_level2().arena;
    return (_x>=a[0] && _x<=a[2] && _y>=a[1] && _y<=a[3]) ? -a[4] : 0;
}

/// Upright: what is drawn next stands as a camera-facing billboard with its foot at (_x,_y). No-op outside the 3D level.
function w3_up(_x,_y,_cam=true) {
    if(!global.w3_draw)return;
    var W=global.w3;W.am=1;W.ax=_x;W.ay=_y;
    var b=W.basis,gz=w3_floor_z(_x,_y),dx=_x-b.cx,dy=_y-b.cy,dz=gz-b.cz,len=sqrt(dx*dx+dy*dy+dz*dz),t=1-W3_PULL/max(W3_PULL+1,len);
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
/// A flat 2D matrix (a turned ground board) on the floor of the 3D level under (_x,_y): the camera flattens it itself.
function w3_flat(_m,_x,_y) {
    var g=array_create(16,0);g[0]=1;g[5]=1;g[15]=1;g[14]=w3_floor_z(_x,_y)-.6;
    w3_camera_set();matrix_set(matrix_world,matrix_multiply(_m,g));
}
/// The 3D camera again (a draw that set and reset a surface target gets GameMaker's 2D camera back).
function w3_camera_set() {matrix_set(matrix_view,global.w3.view);matrix_set(matrix_projection,global.w3.pid);}

/// Called by ObjectController Create in every room: builds the world of the 3D level, or switches it off.
/// The kit pieces of Codex (pillars, broken pillars, arch, rocks, fire bowls) stand where the floor plan has their
/// element; walls, rim, plinths and the floor are built here and carry Codex' limestone. Without the kit files the
/// whole floor plan is built as a grey model.
function w3_room_start() {
    global.w3_draw=false;global.w3_fx=false;
    if(variable_global_exists("w3") && is_struct(global.w3))w3_free();
    global.w3=undefined;
    if(!w3_level_room())return;
    var L=w3_level2();
    vertex_format_begin();vertex_format_add_position_3d();vertex_format_add_normal();vertex_format_add_colour();vertex_format_add_texcoord();
    var fmt=vertex_format_end(),vb=vertex_create_buffer(),kit=w3_kit_load(fmt),use=is_struct(kit);
    var sf=surface_create(4,4);surface_set_target(sf);draw_clear(c_white);surface_reset_target();
    var wspr=sprite_create_from_surface(sf,0,0,4,4,false,false,0,0),white=sprite_get_texture(wspr,0);surface_free(sf);
    vertex_begin(vb,fmt);
    // floor: shallow water over old stone outside the hall, the dry hall 0.3 m higher (its box below)
    w3_quad_floor(vb,-600,-600,room_width+600,room_height+600,0,w3_material(use ? 12 : 5));
    var a=L.arena;w3_box(vb,a[0],a[1],a[2],a[3],a[4],w3_material(use ? 13 : 6),0);
    for(var i=0;i<array_length(L.boxes);i++){var e=L.boxes[i];if(e[7] || !use)w3_box(vb,e[0],e[1],e[2],e[3],e[4],w3_material(e[5]+(use ? 7 : 0)));}
    for(var i=0;i<array_length(L.circles);i++){var e=L.circles[i];if(e[6] || !use)w3_cylinder(vb,e[0],e[1],e[2],e[3],w3_material(e[4]+(use ? 7 : 0)),w3_floor_z(e[0],e[1]));}
    vertex_end(vb);vertex_freeze(vb);
    var props=[],lights=array_create(32,0),nl=0;
    if(use)for(var i=0;i<array_length(L.props);i++) {
        var q=L.props[i],pc=kit.pieces[$ q[0]];if(is_undefined(pc))continue;
        var z=w3_floor_z(q[1],q[2]);
        array_push(props,{parts:pc,m:matrix_build(q[1],q[2],z,0,0,q[5],q[3],q[3],q[4])});
        if(q[0]=="feuerschale" && nl<8){lights[nl*4]=q[1];lights[nl*4+1]=q[2];lights[nl*4+2]=z-72;lights[nl*4+3]=520;nl++;} // fire above the bowl (marker at 1.33 m)
    }
    var p=instance_exists(ObjectPlayer) ? ObjectPlayer : noone;
    var fx=p!=noone ? p.x : L.start[0],fy=p!=noone ? p.y : L.start[1];
    global.w3={on:true,fmt:fmt,vb:vb,kit:kit,props:props,white_spr:wspr,white:white,stone:use ? kit.stone : white,lights:lights,
        fx:fx,fy:fy,basis:w3_basis(fx,fy),view:w3_view_matrix(fx,fy),pid:matrix_build_identity(),
        hidden:[],world:-1,ww:0,wh:0,am:0,ax:0,ay:0,
        // light basis (stage 1): moon from the north-west above, cool sky and dark water below, a faint mist far away,
        // warm fire at the bowls of the gates
        sun:[.42,.55,.72],sun_col:[.5,.56,.7],amb_top:[.34,.4,.52],amb_bot:[.14,.18,.22],fog_col:[.07,.1,.14],fog:[1000,2800],
        fire_col:[1.25,.62,.22],tint:make_color_rgb(178,186,206)};
}
function w3_free() {
    var W=global.w3;
    vertex_delete_buffer(W.vb);vertex_format_delete(W.fmt);
    if(sprite_exists(W.white_spr))sprite_delete(W.white_spr);
    if(is_struct(W.kit)) {
        var names=variable_struct_get_names(W.kit.pieces);
        for(var i=0;i<array_length(names);i++){var pc=W.kit.pieces[$ names[i]];for(var j=0;j<array_length(pc);j++)vertex_delete_buffer(pc[j].vb);}
        for(var i=0;i<array_length(W.kit.sprites);i++)if(sprite_exists(W.kit.sprites[i]))sprite_delete(W.kit.sprites[i]);
    }
    if(surface_exists(W.world))surface_free(W.world);
}
/// Kit of Codex from the included files (tests/tools/world3d/build_level2_kit.py); undefined when they are missing.
function w3_kit_load(_fmt) {
    var dir=working_directory+"world3d/level2/",fn=dir+"kit.json";
    if(!file_exists(fn))return undefined;
    var b=buffer_load(fn),txt=buffer_read(b,buffer_text);buffer_delete(b);
    var k=json_parse(txt),out={pieces:{},sprites:[],tex:{},stone:-1},names=variable_struct_get_names(k.pieces);
    for(var i=0;i<array_length(names);i++) {
        var src=k.pieces[$ names[i]].parts,parts=[];
        for(var j=0;j<array_length(src);j++) {
            var f=dir+src[j].file;if(!file_exists(f))continue;
            var raw=buffer_load(f),pvb=vertex_create_buffer_from_buffer(raw,_fmt);buffer_delete(raw);vertex_freeze(pvb);
            array_push(parts,{vb:pvb,tex:w3_kit_texture(out,dir,src[j].texture)});
        }
        out.pieces[$ names[i]]=parts;
    }
    out.stone=w3_kit_texture(out,dir,k.stone);
    return out;
}
function w3_kit_texture(_kit,_dir,_name) {
    if(_name=="" || !file_exists(_dir+_name))return -1;
    if(variable_struct_exists(_kit.tex,_name))return _kit.tex[$ _name];
    var sp=sprite_add(_dir+_name,1,false,false,0,0);array_push(_kit.sprites,sp);
    var t=sprite_get_texture(sp,0);_kit.tex[$ _name]=t;return t;
}
/// Tints over the limestone (index 7..13: rim rock, wall, plinth, pillar drum, rock, floor under water, hall floor) and
/// the grey materials of the plain floor plan model (0..6) when the kit is missing.
function w3_material(_i) {
    static M=[make_color_rgb(70,72,78),make_color_rgb(150,146,134),make_color_rgb(128,122,112),make_color_rgb(176,170,156),
        make_color_rgb(92,94,98),make_color_rgb(54,82,92),make_color_rgb(122,112,98),
        make_color_rgb(120,126,136),make_color_rgb(235,232,226),make_color_rgb(215,210,200),make_color_rgb(240,238,232),
        make_color_rgb(170,172,176),make_color_rgb(104,150,160),make_color_rgb(226,214,198)];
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
/// Geometry of the level: the built part, then every kit piece at its place. _lit: with textures (world pass); the
/// depth pass of the pixel layer needs none.
function w3_world_submit(_lit) {
    var W=global.w3,P=W.props;
    matrix_set(matrix_world,W.pid);vertex_submit(W.vb,pr_trianglelist,_lit ? W.stone : -1);
    for(var i=0;i<array_length(P);i++) {
        var q=P[i],parts=q.parts;matrix_set(matrix_world,q.m);
        for(var j=0;j<array_length(parts);j++)vertex_submit(parts[j].vb,pr_trianglelist,_lit ? (parts[j].tex==-1 ? W.white : parts[j].tex) : -1);
    }
    matrix_set(matrix_world,W.pid);
}

/// Blocking test of the 3D level (the forest uses scenery_point_blocked): outside the walkable square, boxes, circles.
function w3_blocked(_x,_y,_pad=0) {
    var L=w3_level2(),w=L.walk;
    if(_x<w[0]+_pad || _y<w[1]+_pad || _x>w[2]-_pad || _y>w[3]-_pad)return true;
    var B=L.boxes;
    for(var i=0;i<array_length(B);i++){var e=B[i];if(_x>e[0]-_pad && _x<e[2]+_pad && _y>e[1]-_pad && _y<e[3]+_pad)return true;}
    var C=L.circles;
    for(var i=0;i<array_length(C);i++){var e=C[i],r=e[2]+_pad;if(sqr(_x-e[0])+sqr(_y-e[1])<r*r)return true;}
    return false;
}

/// ObjectPlayer Step: the camera follows the player; the logical 2D view (spawns, culling, targeting) becomes the
/// bounding box of the visible ground, which in perspective is a trapezoid (wider and deeper in the north).
function w3_camera_follow(_pl,_cam) {
    var W=global.w3;W.fx=round(_pl.x);W.fy=round(_pl.y);W.basis=w3_basis(W.fx,W.fy);W.view=w3_view_matrix(W.fx,W.fy);
    var tl=w3_unproject(0,0),tr=w3_unproject(VIEW_W,0),bl=w3_unproject(0,VIEW_H),br=w3_unproject(VIEW_W,VIEW_H);
    var x0=min(tl[0],bl[0]),x1=max(tr[0],br[0]),y0=min(tl[1],tr[1]),y1=max(bl[1],br[1]);
    camera_set_view_size(_cam,round(x1-x0),round(y1-y0));camera_set_view_pos(_cam,round(x0),round(y0));
}

/// ObjectController Draw Begin: transparent pixel layer with the depth of the world, world instances drawn later by
/// w3_draw_instances as billboards (an invisible instance runs no draw event at all, so only objects with world
/// drawing are hidden: HUD, render and GUI objects stay visible).
function w3_layer_begin() {
    var W=global.w3;
    global.w3_draw=true;
    draw_clear_alpha(c_black,0);draw_clear_depth(1);
    matrix_set(matrix_view,W.view);matrix_set(matrix_projection,matrix_build_identity());matrix_set(matrix_world,matrix_build_identity());
    gpu_set_ztestenable(true);gpu_set_zwriteenable(true);gpu_set_cullmode(cull_noculling);
    gpu_set_colorwriteenable(false,false,false,false);
    w3_world_submit(false);
    gpu_set_colorwriteenable(true,true,true,true);gpu_set_zwriteenable(false);
    W.hidden=[];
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
/// ObjectController Draw (last in the Draw phase): every hidden instance as a billboard at its foot point, far ones
/// first (the 2D depth order), tested against the depth of walls and pillars; then the cool ambient of the shrine is
/// multiplied into the figures (self-luminous effects come after it in Draw End).
function w3_draw_instances() {
    var W=global.w3,list=W.hidden;
    matrix_set(matrix_view,W.view);matrix_set(matrix_projection,matrix_build_identity());
    gpu_set_ztestenable(true);gpu_set_zwriteenable(false);
    array_sort(list,function(_a,_b){return instance_exists(_b) && instance_exists(_a) ? sign(_b.depth-_a.depth) : 0;});
    for(var i=0;i<array_length(list);i++) {
        var o=list[i];if(!instance_exists(o))continue;
        with(o) {
            w3_up(x,y);
            if(object_index==ObjectChest || object_index==ObjectElementParticle){if(sprite_index>=0)draw_self();}
            else event_perform(ev_draw,0);
        }
    }
    gpu_set_ztestenable(false);
    // ambient of the shrine on the figures: colour channels only, the layer's coverage (alpha) stays
    w3_ground();gpu_set_colorwriteenable(true,true,true,false);gpu_set_blendmode_ext(bm_dest_colour,bm_zero);
    draw_set_color(W.tint);draw_rectangle(W.fx-4000,W.fy-4000,W.fx+4000,W.fy+4000,false);draw_set_color(c_white);
    gpu_set_blendmode(bm_normal);gpu_set_colorwriteenable(true,true,true,true);
}
/// ObjectController Draw End, first line: effects lie on the ground by default and are never hidden by walls (the
/// readability layer of 2D stays on top, G5).
function w3_effects_begin() {
    var W=global.w3;
    matrix_set(matrix_view,W.view);matrix_set(matrix_projection,matrix_build_identity());
    gpu_set_ztestenable(false);gpu_set_zwriteenable(false);w3_ground();
    global.w3_fx=true;
}
/// ObjectController Draw End, last line: instances visible again for the next step, matrices back to 2D for the GUI.
function w3_layer_end() {
    var W=global.w3,list=W.hidden;
    for(var i=0;i<array_length(list);i++)if(instance_exists(list[i]))list[i].visible=true;
    W.hidden=[];global.w3_draw=false;global.w3_fx=false;
    matrix_set(matrix_world,matrix_build_identity());
}

/// render_present (3D level): the world in full output resolution into its own surface, then the pixel layer over it
/// (premultiplied: its colours were drawn over transparent black).
function w3_present(_dx,_dy,_dw,_dh) {
    var W=global.w3;
    if(!surface_exists(W.world) || W.ww!=_dw || W.wh!=_dh){if(surface_exists(W.world))surface_free(W.world);W.world=surface_create(_dw,_dh);W.ww=_dw;W.wh=_dh;}
    surface_set_target(W.world);
    var f=W.fog_col;draw_clear(make_color_rgb(f[0]*255,f[1]*255,f[2]*255));draw_clear_depth(1);
    var ov=matrix_get(matrix_view),op=matrix_get(matrix_projection),ow=matrix_get(matrix_world);
    matrix_set(matrix_view,W.view);matrix_set(matrix_projection,matrix_build_identity());matrix_set(matrix_world,matrix_build_identity());
    gpu_set_ztestenable(true);gpu_set_zwriteenable(true);gpu_set_cullmode(cull_noculling);
    shader_set(sh_w3_world);
    shader_set_uniform_f(shader_get_uniform(sh_w3_world,"u_cam"),W.basis.cx,W.basis.cy,W.basis.cz);
    var s=W.sun;shader_set_uniform_f(shader_get_uniform(sh_w3_world,"u_sun"),s[0],s[1],s[2]);
    s=W.sun_col;shader_set_uniform_f(shader_get_uniform(sh_w3_world,"u_sun_col"),s[0],s[1],s[2]);
    s=W.amb_top;shader_set_uniform_f(shader_get_uniform(sh_w3_world,"u_amb_top"),s[0],s[1],s[2]);
    s=W.amb_bot;shader_set_uniform_f(shader_get_uniform(sh_w3_world,"u_amb_bot"),s[0],s[1],s[2]);
    shader_set_uniform_f(shader_get_uniform(sh_w3_world,"u_fog_col"),f[0],f[1],f[2]);
    shader_set_uniform_f(shader_get_uniform(sh_w3_world,"u_fog"),W.fog[0],W.fog[1]);
    s=W.fire_col;var fl=.9+.1*sin(current_time*.011)+.05*sin(current_time*.023); // the fire breathes a little
    shader_set_uniform_f(shader_get_uniform(sh_w3_world,"u_fire_col"),s[0]*fl,s[1]*fl,s[2]*fl);
    shader_set_uniform_f_array(shader_get_uniform(sh_w3_world,"u_fire"),W.lights);
    gpu_set_texrepeat(true);gpu_set_texfilter(true);
    w3_world_submit(true);
    shader_reset();gpu_set_texrepeat(false);gpu_set_texfilter(false);
    gpu_set_ztestenable(false);gpu_set_zwriteenable(false);
    matrix_set(matrix_view,ov);matrix_set(matrix_projection,op);matrix_set(matrix_world,ow);
    surface_reset_target();
    draw_surface(W.world,_dx,_dy);
}

/// Picture of the 3D level as the player sees it (world plus pixel layer), for recordings and tests. The world surface
/// is the one of the last presented frame. _full: in the output resolution (slow to save); otherwise in the size of the
/// pixel layer, the world scaled down.
function w3_capture(_file,_full=false) {
    var W=global.w3,w=_full ? max(VIEW_W,W.ww) : VIEW_W,h=_full ? max(VIEW_H,W.wh) : VIEW_H,s=surface_create(w,h);
    surface_set_target(s);draw_clear(c_black);
    gpu_set_texfilter(true);
    if(surface_exists(W.world))draw_surface_stretched(W.world,0,0,w,h);
    gpu_set_blendmode_ext(bm_one,bm_inv_src_alpha);gpu_set_texfilter(false);
    draw_surface_stretched(application_surface,0,0,w,h);
    gpu_set_blendmode(bm_normal);surface_reset_target();
    surface_save(s,_file);surface_free(s);
}
