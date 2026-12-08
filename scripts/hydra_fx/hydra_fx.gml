/// 3D bodies of the hydra's attacks (user 07.12.2026: "alle Attacken sollen in 3D sein", Boss-Design E4): ice, water,
/// lightning, darkness and the flood are real bodies in the world. They are drawn in full output resolution with the
/// world (w3_present: lit by the moon, the ambient and the light map, mist with distance; shader sh_hydra_fx), and the
/// solid ones write their depth into the pixel layer first (w3_layer_begin), so a figure behind a column of water or a
/// crystal is hidden and one in front of it covers it. Nothing lies flat on the floor as a marking (Boss-Design B2): the
/// warning of an attack is a body too, pale and small (bubbles, a thin breath, a low swell), its hit is the strong body.
/// Bodies live in hyd.fx (hydra_fx_add) on the clock of the hydra; each kind knows its times. Unit meshes are built once
/// (hydra_fx_kit) and placed with a world matrix; the ring wave and the flood are built again when they change.
#macro HYDRA_FX_MAX 160

function hydra_fx_kit() {
    static K=undefined;
    if(is_struct(K))return K;
    vertex_format_begin();vertex_format_add_position_3d();vertex_format_add_normal();vertex_format_add_colour();vertex_format_add_texcoord();
    var f=vertex_format_end(),s=sh_hydra_fx;
    K={fmt:f,jet:hydra_fx_column(f,16),tube:hydra_fx_tube(f),spike:hydra_fx_spike(f),ball:hydra_fx_ball(f),fan:hydra_fx_fan(f),
        wall:vertex_create_buffer(),wall_frame:-1,wall_ok:false,flood:vertex_create_buffer(),flood_key:"",flood_ok:false,pool:vertex_create_buffer(),pool_key:"",time:0,
        c_ice:element_color(max(0,element_index("ice")),1),c_bolt:element_color(max(0,element_index("lightning")),1),c_dark:element_color(max(0,element_index("dark")),1),
        u:{cam:shader_get_uniform(s,"u_cam"),sun:shader_get_uniform(s,"u_sun"),sun_col:shader_get_uniform(s,"u_sun_col"),amb:shader_get_uniform(s,"u_amb"),
            fog_col:shader_get_uniform(s,"u_fog_col"),fog:shader_get_uniform(s,"u_fog"),lm:shader_get_sampler_index(s,"u_lm"),lm_rect:shader_get_uniform(s,"u_lm_rect"),
            lm_amb:shader_get_uniform(s,"u_lm_amb"),mode:shader_get_uniform(s,"u_mode"),roil:shader_get_uniform(s,"u_roil"),col:shader_get_uniform(s,"u_col"),glow:shader_get_uniform(s,"u_glow")}};
    return K;
}
function hydra_fx_v(_vb,_x,_y,_z,_nx,_ny,_nz,_u,_v,_a=1) {vertex_position_3d(_vb,_x,_y,_z);vertex_normal(_vb,_nx,_ny,_nz);vertex_colour(_vb,c_white,_a);vertex_texcoord(_vb,_u,_v);}
/// Two triangles of a quad from four vertices given as [x,y,z,nx,ny,nz,u,v,a].
function hydra_fx_quad(_vb,_p,_q,_r,_s) {
    var L=[_p,_q,_r,_p,_r,_s];
    for(var i=0;i<6;i++){var e=L[i];hydra_fx_v(_vb,e[0],e[1],e[2],e[3],e[4],e[5],e[6],e[7],e[8]);}
}

// ---------------- Unit meshes (built once) ----------------
/// Core of a jet of water, radius 1 and height 1, standing up from its foot (up is -z): it narrows towards a round tip
/// (a flared crown seen from the camera above becomes a closed cap; the foam that spills over is drawn as blobs, see
/// "column" in hydra_fx_bodies); texture v = height.
function hydra_fx_column(_f,_S) {
    // the profile is split three times per step: the roil of the shader moves every vertex, and a coarse ring would
    // show its straight edges as facets
    var Q=[[.8,0],[.78,.35],[.72,.7],[.62,.9],[.42,1],[0,1.04]],P=[],o=0,R=[];
    for(var k=0;k<array_length(Q)-1;k++)for(var e=0;e<3;e++)array_push(P,[lerp(Q[k][0],Q[k+1][0],e/3),lerp(Q[k][1],Q[k+1][1],e/3)]);
    array_push(P,Q[array_length(Q)-1]);var n=array_length(P);
    for(var k=0;k<n;k++) {
        var a=P[max(0,k-1)],b=P[min(n-1,k+1)],nr=b[1]-a[1],nh=-(b[0]-a[0]),l=max(.001,sqrt(nr*nr+nh*nh));nr/=l;nh/=l;
        var row=[];
        for(var j=0;j<=_S;j++){var ang=o+j/_S*2*pi,c=cos(ang),s=sin(ang);array_push(row,[c*P[k][0],s*P[k][0],-P[k][1],c*nr,s*nr,-nh,j/_S,min(1,P[k][1]),1]);}
        array_push(R,row);
    }
    var vb=vertex_create_buffer();vertex_begin(vb,_f);
    for(var k=0;k<n-1;k++)for(var j=0;j<_S;j++)hydra_fx_quad(vb,R[k][j],R[k][j+1],R[k+1][j+1],R[k+1][j]);
    vertex_end(vb);vertex_freeze(vb);return vb;
}
/// Tube of radius 1 along +x from 0 to 1 (beams, bolts, aiming breath); texture u = along, v = round.
function hydra_fx_tube(_f) {
    var S=10,N=10,vb=vertex_create_buffer();vertex_begin(vb,_f);
    for(var i=0;i<N;i++)for(var j=0;j<S;j++) {
        var a0=j/S*2*pi,a1=(j+1)/S*2*pi,x0=i/N,x1=(i+1)/N;
        hydra_fx_quad(vb,[x0,cos(a0),sin(a0),0,cos(a0),sin(a0),x0,j/S,1],[x0,cos(a1),sin(a1),0,cos(a1),sin(a1),x0,(j+1)/S,1],
            [x1,cos(a1),sin(a1),0,cos(a1),sin(a1),x1,(j+1)/S,1],[x1,cos(a0),sin(a0),0,cos(a0),sin(a0),x1,j/S,1]);
    }
    vertex_end(vb);vertex_freeze(vb);return vb;
}
/// Crystal of six faces: base radius 1 on the floor, tip 1 up.
function hydra_fx_spike(_f) {
    var S=6,vb=vertex_create_buffer();vertex_begin(vb,_f);
    for(var j=0;j<S;j++) {
        var a0=j/S*2*pi,a1=(j+1)/S*2*pi,am=(j+.5)/S*2*pi,nx=cos(am)*.88,ny=sin(am)*.88,nz=-.47;
        hydra_fx_quad(vb,[cos(a0),sin(a0),0,nx,ny,nz,j/S,0,1],[cos(a1),sin(a1),0,nx,ny,nz,(j+1)/S,0,1],[cos(a1)*.62,sin(a1)*.62,-.5,nx,ny,nz,(j+1)/S,.5,1],[cos(a0)*.62,sin(a0)*.62,-.5,nx,ny,nz,j/S,.5,1]);
        hydra_fx_v(vb,cos(a0)*.62,sin(a0)*.62,-.5,nx,ny,nz-.3,j/S,.5);hydra_fx_v(vb,cos(a1)*.62,sin(a1)*.62,-.5,nx,ny,nz-.3,(j+1)/S,.5);hydra_fx_v(vb,0,0,-1,0,0,-1,(j+.5)/S,1);
    }
    vertex_end(vb);vertex_freeze(vb);return vb;
}
/// Ball of radius 1; texture v = height (0 at the bottom, 1 at the top).
function hydra_fx_ball(_f) {
    var la=6,lo=10,vb=vertex_create_buffer(),P=[];vertex_begin(vb,_f);
    for(var i=0;i<=la;i++){var tt=i/la*pi,row=[];for(var j=0;j<=lo;j++){var ph=j/lo*2*pi,bx=sin(tt)*cos(ph),by=sin(tt)*sin(ph),bz=cos(tt);array_push(row,[bx,by,bz,bx,by,bz,j/lo,.5-.5*bz,1]);}array_push(P,row);}
    for(var i=0;i<la;i++)for(var j=0;j<lo;j++)hydra_fx_quad(vb,P[i][j],P[i][j+1],P[i+1][j+1],P[i+1][j]);
    vertex_end(vb);vertex_freeze(vb);return vb;
}
/// Sheet of mist: a sector of 45 degrees round +x, radius 1, flat; texture u = across the sector, colour alpha fades
/// at the middle and the rim.
function hydra_fx_fan(_f) {
    var A=8,Rn=5,vb=vertex_create_buffer(),P=[];vertex_begin(vb,_f);
    for(var i=0;i<=Rn;i++){var r=i/Rn,row=[],fa=clamp(r/.14,0,1)*clamp((1-r)/.3,0,1);for(var j=0;j<=A;j++){var ang=degtorad(-22.5+45*j/A);array_push(row,[cos(ang)*r,sin(ang)*r,0,0,0,-1,j/A,r,fa]);}array_push(P,row);}
    for(var i=0;i<Rn;i++)for(var j=0;j<A;j++)hydra_fx_quad(vb,P[i][j],P[i][j+1],P[i+1][j+1],P[i+1][j]);
    vertex_end(vb);vertex_freeze(vb);return vb;
}

// ---------------- Matrices ----------------
/// World matrix from the images of the three axes and an origin (GameMaker multiplies row vectors: rows x, y, z, move).
function hydra_fx_m(_ox,_oy,_oz,_ax,_ay,_az,_bx,_by,_bz,_cx,_cy,_cz) {return [_ax,_ay,_az,0,_bx,_by,_bz,0,_cx,_cy,_cz,0,_ox,_oy,_oz,1];}
/// Upright body with its foot at (_x,_y,_z): radii _rx/_ry, height _h, turned by _rot degrees round the vertical.
function hydra_fx_up(_x,_y,_z,_rx,_ry,_h,_rot=0) {var c=dcos(_rot),s=-dsin(_rot);return hydra_fx_m(_x,_y,_z,c*_rx,s*_rx,0,-s*_ry,c*_ry,0,0,0,_h);}
/// Tube from A to B with radius _r.
function hydra_fx_seg(_ax,_ay,_az,_bx,_by,_bz,_r) {
    var dx=_bx-_ax,dy=_by-_ay,dz=_bz-_az,sx=-dy,sy=dx,sl=sqrt(sx*sx+sy*sy);
    if(sl<.001){sx=1;sy=0;sl=1;}sx/=sl;sy/=sl;
    var ux=-dz*sy,uy=dz*sx,uz=dx*sy-dy*sx,ul=max(.001,sqrt(ux*ux+uy*uy+uz*uz));
    return hydra_fx_m(_ax,_ay,_az,dx,dy,dz,sx*_r,sy*_r,0,ux/ul*_r,uy/ul*_r,uz/ul*_r);
}

// ---------------- Bodies ----------------
/// A body joins the hydra's list. Fields: k (kind) and its times on the hydra's clock; see hydra_fx_bodies.
function hydra_fx_add(_b,_B) {
    var H=_b.hyd;if(array_length(H.fx)>=HYDRA_FX_MAX)array_delete(H.fx,0,1);
    if(!variable_struct_exists(_B,"seed"))_B.seed=(array_length(H.fx)*37+round(H.clock*61)) mod 997;
    array_push(H.fx,_B);return _B;
}
/// Drops bodies whose time is over (hydra_step).
function hydra_fx_step(_b) {
    var H=_b.hyd,t=H.clock;
    for(var i=array_length(H.fx)-1;i>=0;i--)if(t>H.fx[i].te)array_delete(H.fx,i,1);
}
/// Water drops (or sparks) thrown up from a point: _n drops with speed up to _v, radius up to _r.
function hydra_fx_splash(_b,_x,_y,_n,_v,_r,_energy=false,_el=0,_delay=0) {
    var H=_b.hyd,D=[],seed=(round(_x*7+_y*13)+round(H.clock*97)) mod 9973;
    for(var i=0;i<_n;i++){var a=(vfx_hash(i,seed)*.5+.5)*360,sp=_v*(.45+.55*abs(vfx_hash(i,seed+3))),up=_v*(.9+.8*abs(vfx_hash(i,seed+5)));
        array_push(D,[lengthdir_x(sp,a),lengthdir_y(sp,a)*.8,up,_r*(.45+.55*abs(vfx_hash(i,seed+9)))]);}
    return hydra_fx_add(_b,{k:"splash",x:_x,y:_y,ti:H.clock+_delay,te:H.clock+_delay+1.1,drops:D,energy:_energy,el:_el});
}
/// Height of the water in the hall (z, up is negative): the pool just over the floor, the flood up to 0.3 m over it.
function hydra_water_z(_H) {return _H.fz-max(1,14*_H.arena.rise+_H.arena.surge);}

/// The body owning the bodies (one hydra at a time).
function hydra_fx_owner() {with(ObjectBossMonster)if(variable_instance_exists(id,"hyd"))return id;return noone;}

/// w3_layer_begin (Draw Begin, depth pass of the pixel layer, colour writes off): the flood and the solid bodies.
function hydra_fx_depth() {
    var b=hydra_fx_owner();if(!instance_exists(b))return;
    var K=hydra_fx_kit(),H=b.hyd;K.time=H.clock;
    shader_set(sh_hydra_fx);
    if(H.arena.rise>.02 && hydra_fx_flood_build(K,b)){shader_set_uniform_f(K.u.roil,K.time,0,0,0);matrix_set(matrix_world,matrix_build_identity());vertex_submit(K.flood,pr_trianglelist,-1);}
    hydra_fx_bodies(K,b,0);
    shader_reset();matrix_set(matrix_world,matrix_build_identity());
}
/// w3_present, after the water of the level (full output resolution; the light map of this frame and its rectangle):
/// pool and flood, solid bodies with depth, water and mist blended, energy added. Leaves the blend state of the water pass.
function hydra_fx_present(_lt,_lx,_ly,_lw,_lh,_la) {
    var b=hydra_fx_owner();if(!instance_exists(b))return;
    var K=hydra_fx_kit(),u=K.u,W=global.w3,H=b.hyd,s;K.time=H.clock;
    shader_set(sh_hydra_fx);
    shader_set_uniform_f(u.cam,W.basis.cx,W.basis.cy,W.basis.cz);
    s=W.sun;shader_set_uniform_f(u.sun,s[0],s[1],s[2]);
    s=W.sun_col;shader_set_uniform_f(u.sun_col,s[0],s[1],s[2]);
    s=W.amb_top;shader_set_uniform_f(u.amb,s[0],s[1],s[2]);
    s=W.fog_col;shader_set_uniform_f(u.fog_col,s[0],s[1],s[2]);shader_set_uniform_f(u.fog,W.fog[0],W.fog[1]);
    texture_set_stage(u.lm,_lt);gpu_set_tex_filter_ext(u.lm,true);gpu_set_tex_repeat_ext(u.lm,false);
    shader_set_uniform_f(u.lm_rect,_lx,_ly,_lw,_lh);shader_set_uniform_f(u.lm_amb,_la[0],_la[1],_la[2]);
    gpu_set_cullmode(cull_noculling);gpu_set_ztestenable(true);
    gpu_set_blendenable(true);gpu_set_blendmode_ext(bm_src_alpha,bm_inv_src_alpha);gpu_set_colorwriteenable(true,true,true,false);gpu_set_zwriteenable(false);
    hydra_fx_surfaces(K,b);
    gpu_set_blendenable(false);gpu_set_zwriteenable(true);
    hydra_fx_bodies(K,b,1);
    gpu_set_blendenable(true);gpu_set_zwriteenable(false);
    hydra_fx_bodies(K,b,2);
    gpu_set_blendmode_ext(bm_src_alpha,bm_one);
    hydra_fx_bodies(K,b,3);
    gpu_set_blendmode_ext(bm_src_alpha,bm_inv_src_alpha);
    shader_reset();matrix_set(matrix_world,matrix_build_identity());
}
/// One unit mesh with its matrix and look: mode (sh_hydra_fx), colour and alpha, glow colour and strength, roil (vertices
/// move along the normal), seed, _fade: energy tubes the share of the length that fades out, water 1 = a closed jet.
function hydra_fx_put(_K,_vb,_m,_mode,_col,_a,_glow=c_black,_gs=0,_roil=0,_seed=0,_fade=0) {
    var u=_K.u;matrix_set(matrix_world,_m);
    shader_set_uniform_f(u.mode,_mode,_K.time,_fade,_seed);shader_set_uniform_f(u.roil,_K.time,_roil,_seed,0);
    shader_set_uniform_f(u.col,colour_get_red(_col)/255,colour_get_green(_col)/255,colour_get_blue(_col)/255,_a);
    shader_set_uniform_f(u.glow,colour_get_red(_glow)/255,colour_get_green(_glow)/255,colour_get_blue(_glow)/255,_gs);
    vertex_submit(_vb,pr_trianglelist,-1);
}
/// Pool and flood (blended, no depth): the pool shows while the flood is down, the flood rises round the arena.
function hydra_fx_surfaces(_K,_b) {
    var H=_b.hyd,c=hydra_config(),deep=make_color_rgb(34,64,74);
    if(H.arena.rise<.98) {
        var key=string(H.bx)+","+string(H.by)+","+string(H.arena.cy);
        if(_K.pool_key!=key){_K.pool_key=key;hydra_fx_pool_build(_K,H.bx,H.by,c.pool[0],c.pool[1],H.fz-1,H.arena.cy);}
        hydra_fx_put(_K,_K.pool,matrix_build_identity(),4,deep,1-H.arena.rise);
    }
    if(H.arena.rise>.02 && hydra_fx_flood_build(_K,_b))hydra_fx_put(_K,_K.flood,matrix_build_identity(),4,deep,clamp(H.arena.rise*3,0,1));
}
/// The pool: an ellipse of deep water, texture u = distance to its rim (foam on the rim). It ends at the diameter of the
/// arena (_ymax): south of it lies the dry floor of the half circle, the cut is a rim with foam too.
function hydra_fx_pool_build(_K,_x,_y,_rx,_ry,_z,_ymax) {
    var vb=_K.pool,S=48,ring=[0,.55,.8,.93,1];vertex_begin(vb,_K.fmt);
    var P=function(_px,_py,_pz,_d,_ym){return [_px,min(_py,_ym),_pz,0,0,-1,min(_d,max(0,_ym-_py)),0,1];};
    for(var i=0;i<array_length(ring)-1;i++)for(var j=0;j<S;j++) {
        var a0=j/S*2*pi,a1=(j+1)/S*2*pi,r0=ring[i],r1=ring[i+1],d0=(1-r0)*_ry,d1=(1-r1)*_ry;
        hydra_fx_quad(vb,P(_x+cos(a0)*_rx*r0,_y+sin(a0)*_ry*r0,_z,d0,_ymax),P(_x+cos(a1)*_rx*r0,_y+sin(a1)*_ry*r0,_z,d0,_ymax),
            P(_x+cos(a1)*_rx*r1,_y+sin(a1)*_ry*r1,_z,d1,_ymax),P(_x+cos(a0)*_rx*r1,_y+sin(a0)*_ry*r1,_z,d1,_ymax));
    }
    vertex_end(vb);
}
/// The flood: the floor of the hall (w3_level().arena) under deep water, except the half circle of the arena in front of
/// the pool. Texture u = distance from the arena (foam along its edge). Built again when radius or height change.
function hydra_fx_flood_build(_K,_b) {
    var H=_b.hyd,A=H.arena,z=hydra_water_z(H),r=max(0,A.r),key=string(round(r*2))+"|"+string(round(z*4));
    if(_K.flood_key==key)return _K.flood_ok;
    _K.flood_key=key;
    var L=w3_level().arena,x0=L[0],y0=L[1],x1=L[2],y1=L[3],cx=A.cx,cy=A.cy,vb=_K.flood;
    vertex_begin(vb,_K.fmt);
    // north of the diameter (the pool side): rows at the top, 30 north of the diameter and on it
    var xs=[x0,cx-r-40,cx-r,cx-r*.5,cx,cx+r*.5,cx+r,cx+r+40,x1],ys=[y0,cy-30,cy];
    for(var i=0;i<array_length(xs);i++)xs[i]=clamp(xs[i],x0,x1);
    for(var j=0;j<2;j++)for(var i=0;i<array_length(xs)-1;i++) {
        var xa=xs[i],xb=xs[i+1];if(xb-xa<.01)continue;
        hydra_fx_quad(vb,[xa,ys[j],z,0,0,-1,hydra_fx_flood_u(xa,ys[j],cx,cy,r),0,1],[xb,ys[j],z,0,0,-1,hydra_fx_flood_u(xb,ys[j],cx,cy,r),0,1],
            [xb,ys[j+1],z,0,0,-1,hydra_fx_flood_u(xb,ys[j+1],cx,cy,r),0,1],[xa,ys[j+1],z,0,0,-1,hydra_fx_flood_u(xa,ys[j+1],cx,cy,r),0,1]);
    }
    // south: from the arc out to the walls along rays from the middle; the rays to the two southern corners are added
    // so no outer edge cuts a corner off
    var ph=[],N=48;for(var i=0;i<=N;i++)array_push(ph,pi*i/N);
    array_push(ph,arctan2(y1-cy,x1-cx),arctan2(y1-cy,x0-cx));array_sort(ph,true);
    for(var i=0;i<array_length(ph)-1;i++) {
        var p0=ph[i],p1=ph[i+1];if(p1-p0<.0001)continue;
        var o0=hydra_fx_ray(cx,cy,p0,x0,x1,y1),o1=hydra_fx_ray(cx,cy,p1,x0,x1,y1);
        hydra_fx_quad(vb,[cx+cos(p0)*r,cy+sin(p0)*r,z,0,0,-1,0,0,1],[cx+cos(p1)*r,cy+sin(p1)*r,z,0,0,-1,0,0,1],[o1[0],o1[1],z,0,0,-1,max(0,o1[2]-r),0,1],[o0[0],o0[1],z,0,0,-1,max(0,o0[2]-r),0,1]);
    }
    vertex_end(vb);_K.flood_ok=true;
    return true;
}
function hydra_fx_flood_u(_x,_y,_cx,_cy,_r) {return sqrt(sqr(max(0,abs(_x-_cx)-_r))+sqr(max(0,_cy-_y)));}
/// Where the ray from (_cx,_cy) at angle _p (radians, y down) leaves the southern part of the hall: [x, y, length].
function hydra_fx_ray(_cx,_cy,_p,_x0,_x1,_y1) {
    var c=cos(_p),s=sin(_p),t=100000;
    if(c>.0001)t=min(t,(_x1-_cx)/c);
    if(c<-.0001)t=min(t,(_x0-_cx)/c);
    if(s>.0001)t=min(t,(_y1-_cy)/s);
    return [_cx+c*t,_cy+s*t,t];
}
/// The ring wave: half a ring south of the diameter at radius _r, height _h, the steep face towards the middle.
function hydra_fx_wall_build(_K,_cx,_cy,_r,_h,_z) {
    static Pr=[[-28,0],[-24,.55],[-14,.95],[-2,1],[10,.6],[24,.2],[32,0]];
    var vb=_K.wall,S=36,n=array_length(Pr),R=[];
    for(var k=0;k<n;k++) {
        var a=Pr[max(0,k-1)],b=Pr[min(n-1,k+1)],dr=b[0]-a[0],dh=(b[1]-a[1])*_h,nr=dh,nh=-dr,l=max(.001,sqrt(nr*nr+nh*nh));nr/=l;nh/=l;
        var row=[];
        for(var j=0;j<=S;j++){var p=pi*j/S,c=cos(p),s=sin(p),rr=max(0,_r+Pr[k][0]);array_push(row,[_cx+c*rr,_cy+s*rr,_z-Pr[k][1]*_h,-c*nr,-s*nr,-nh,j/S,Pr[k][1],1]);}
        array_push(R,row);
    }
    vertex_begin(vb,_K.fmt);
    for(var k=0;k<n-1;k++)for(var j=0;j<S;j++)hydra_fx_quad(vb,R[k][j],R[k][j+1],R[k+1][j+1],R[k+1][j]);
    vertex_end(vb);_K.wall_ok=true;
}

/// Every body of the hydra in one pass: 0 depth of the pixel layer (solid and water bodies), 1 solid lit, 2 water and
/// mist blended, 3 energy added. Times on the hydra's clock: ti impact, te end.
function hydra_fx_bodies(_K,_b,_pass) {
    var H=_b.hyd,t=H.clock,fz=H.fz,L=H.fx,n=array_length(L),A=H.arena;
    var ice=make_color_rgb(150,206,232),stone=make_color_rgb(112,104,96),water=make_color_rgb(44,88,104),dark=make_color_rgb(34,20,52);
    for(var i=0;i<n;i++) {
        var B=L[i],seed=B.seed;
        switch(B.k) {
            case "spikes": { // ice bursts from the floor, stands, breaks and sinks
                if(_pass>1)break;var a=t-B.ti;if(a<0)break;
                var gr=clamp(a/.09,0,1),sink=clamp((a-B.hold)/.3,0,1),gc=_K.c_ice;
                for(var j=0;j<array_length(B.sp);j++){var p=B.sp[j],hh=p[2]*gr*(1-sink*.92),rr=p[3]*(1-sink*.45);if(hh<1)continue;
                    hydra_fx_put(_K,_K.spike,hydra_fx_m(B.x+p[0],B.y+p[1],fz+2,rr,0,0,0,rr,0,-p[4]*hh,-p[5]*hh,hh),0,ice,1,gc,.55);}
                break;
            }
            case "bolt": { // lightning from high above to the floor point, flickering
                if(_pass!=3)break;var a=t-B.ti;if(a<0 || a>.42)break;
                var k=1-a/.42,gc=_K.c_bolt,sd=seed+floor(a/.05)*31,px=B.x,py=B.y,pz=fz-380;
                for(var j=1;j<=7;j++){var q=j/7,nx=j==7 ? B.x : B.x+vfx_hash(j,sd)*30,ny=j==7 ? B.y : B.y+vfx_hash(j,sd+1)*18,nz=lerp(fz-380,fz,q);
                    hydra_fx_put(_K,_K.tube,hydra_fx_seg(px,py,pz,nx,ny,nz,2.6),2,gc,k,gc,1.5,0,sd);
                    hydra_fx_put(_K,_K.tube,hydra_fx_seg(px,py,pz,nx,ny,nz,8),2,gc,k*.3,gc,.7,0,sd+3);px=nx;py=ny;pz=nz;}
                var gr=10+22*k;hydra_fx_put(_K,_K.ball,hydra_fx_m(B.x,B.y,fz-3,gr,0,0,0,gr*.8,0,0,0,gr*.45),2,gc,k*k*.45,gc,.9,0,sd);
                // the discharge runs over the floor to the edge of the struck area (radius 78): six forked arms, low
                for(var j=0;j<6;j++){var ang=j*60+25*vfx_hash(j,sd),qx=B.x,qy=B.y,qz=fz-2;
                    for(var q=1;q<=3;q++){var rr=q==3 ? 74+4*abs(vfx_hash(j,sd+7)) : (24+26*abs(vfx_hash(j+q,sd+5)))*q/3,aa=ang+28*vfx_hash(q,sd+j),nx=B.x+lengthdir_x(rr,aa),ny=B.y+lengthdir_y(rr,aa),nz=fz-2-3*abs(vfx_hash(q,j));
                        hydra_fx_put(_K,_K.tube,hydra_fx_seg(qx,qy,qz,nx,ny,nz,1.6),2,gc,k*(1-q*.18),gc,1.2,0,sd+j*5);qx=nx;qy=ny;qz=nz;}}
                break;
            }
            case "dark": { // darkness bursts: a low, boiling swell of black matter, thorns lash out of it and fall back
                if(_pass==2 || _pass==3)break;var a=t-B.ti;if(a<0)break;
                var e=clamp(a/.16,0,1),fall=clamp((a-.45)/.4,0,1),r=lerp(14,B.r,1-power(1-e,3))*(1-fall*.8),gc=_K.c_dark;
                if(r>2)hydra_fx_put(_K,_K.ball,hydra_fx_m(B.x,B.y,fz+4,r,0,0,0,r,0,0,0,r*.3*(1-fall*.6)),0,dark,1,gc,.16,7,seed); // a world circle, the camera foreshortens it
                for(var j=0;j<11;j++){var ang=j*32.7+seed+20*vfx_hash(j,seed+2),out=.35+.6*abs(vfx_hash(j,seed+4)),hh=(38+64*abs(vfx_hash(j,seed)))*e*(1-fall),rr=(3.5+4*abs(vfx_hash(j,seed+6)))*(1-fall*.5);if(hh<2)continue;
                    var lean=.35+.5*out;
                    hydra_fx_put(_K,_K.spike,hydra_fx_m(B.x+lengthdir_x(r*out,ang),B.y+lengthdir_y(r*out,ang),fz+3,rr,0,0,0,rr,0,-lengthdir_x(lean,ang)*hh,-lengthdir_y(lean,ang)*hh,hh),0,dark,1,gc,.35);}
                break;
            }
            case "splash": { // drops (or sparks) thrown up, falling back
                if(_pass!=(B.energy ? 3 : 2))break;var a=t-B.ti;if(a<0)break;
                var gc=B.energy ? element_color(B.el,1) : c_black;
                for(var j=0;j<array_length(B.drops);j++){var d=B.drops[j],hz=d[2]*a-450*a*a;if(hz<0)continue;var rr=d[3]*(1-a/1.1);if(rr<.6)continue;
                    hydra_fx_put(_K,_K.ball,hydra_fx_m(B.x+d[0]*a,B.y+d[1]*a,fz-hz,rr,0,0,0,rr,0,0,0,rr),B.energy ? 2 : 1,B.energy ? c_white : make_color_rgb(150,196,206),B.energy ? .9 : .85,gc,B.energy ? 1.4 : 0);}
                break;
            }
            case "column": { // a geyser or the burst of a cell: a bundle of jets shoots up, boils, collapses
                // three layers per jet: a clear core of water, foam blobs racing up along it and opening at the top, and
                // spray that breaks off and falls; from the camera above water reads by this motion, not by its outline
                if(_pass!=0 && _pass!=2)break;var a=t-B.ti;if(a<0)break;
                var foam=make_color_rgb(186,218,226);
                for(var j=0;j<array_length(B.jets);j++){var J=B.jets[j],aj=a-J[4];if(aj<0)continue; // jets [dx, dy, radius, height, delay]
                    var rise=1-power(1-clamp(aj/.12,0,1),3),fall=clamp((aj-B.hold)/.45,0,1),h=J[3]*rise*(1-fall*fall),w=1+.3*fall;if(h<3)continue;
                    var jx=B.x+J[0],jy=B.y+J[1],big=J[2]>=30;
                    hydra_fx_put(_K,_K.jet,hydra_fx_up(jx,jy,fz+3,J[2]*w,J[2]*w,h,j*37),1,water,.8-fall*.45,c_black,0,J[2]*.3,seed+j*13,1);
                    if(_pass!=2)continue;
                    if(j==0)hydra_fx_put(_K,_K.jet,hydra_fx_up(jx,jy,fz+3,J[2]*.45,J[2]*.45,h*1.06,0),1,make_color_rgb(150,196,206),.45*(1-fall),c_black,0,6,seed+5,1);
                    for(var q=0;q<(big ? 9 : 4);q++){var hs=abs(vfx_hash(q,j+seed)),ph=frac(aj*2.3+hs),ang=q*137.5+360*hs,rd=J[2]*(.15+.6*ph)*(.5+.5*abs(vfx_hash(q+3,j))),rr=J[2]*(.3+.28*ph),bz=h*(.06+.96*ph);
                        hydra_fx_put(_K,_K.ball,hydra_fx_m(jx+lengthdir_x(rd,ang),jy+lengthdir_y(rd,ang)*.8,fz+3-bz,rr,0,0,0,rr,0,0,0,rr*(1.7-.7*ph)),1,foam,.6*(1-ph*ph)*(1-fall),c_black,0,0,seed+q*7,1);}
                    // spray breaking off the top: drops thrown out and falling
                    if(h>20)for(var q=0;q<(big ? 6 : 3);q++){var ph=frac(aj*1.7+abs(vfx_hash(q,j+seed))),ang=q*(big ? 60 : 120)+vfx_hash(j,q)*40,rd=J[2]*(.8+1*ph),dz=h*(1+.1*abs(vfx_hash(q,j)))-ph*ph*h*.4,rr=(2.2+2*abs(vfx_hash(q+7,j)))*(1-ph*.6);
                        hydra_fx_put(_K,_K.ball,hydra_fx_m(jx+lengthdir_x(rd,ang),jy+lengthdir_y(rd,ang)*.8,fz+3-dz,rr,0,0,0,rr,0,0,0,rr),1,make_color_rgb(170,208,216),.75*(1-fall),c_black,0,0,0,1);}}
                break;
            }
            case "bubbles": { // the warning of a burst: bubbles (or motes of an element) rise out of the floor, more and more
                // every rim-th rises on the edge of the area (default every third, 0 none), so its border reads without a
                // mark on the floor (Boss-Design B2); fields: sz size, rim, el element (motes of its colour instead of water)
                var en=variable_struct_exists(B,"el");if(_pass!=(en ? 3 : 2))break;var a=t-B.t0;if(a<0 || t>B.ti)break;
                var pr=clamp(a/max(.1,B.ti-B.t0),0,1),m=round(B.n*(.3+.7*pr)),sz=variable_struct_exists(B,"sz") ? B.sz : 1,ec=en ? element_color(B.el,1) : c_black;
                var rk=variable_struct_exists(B,"rim") ? B.rim : 3;
                for(var j=0;j<m;j++){var per=.45+.3*abs(vfx_hash(j,seed)),ph=(a+abs(vfx_hash(j,seed+1))*per)/per,cyc=floor(ph),f=frac(ph),sd=seed+j*7+cyc*131,bx,by;
                    if(rk>0 && (j mod rk)==0) {
                        if(B.sq){var e=vfx_hash(sd,5),sd2=abs(vfx_hash(sd,6))<.5 ? -1 : 1;if(abs(vfx_hash(sd,7))<.5){bx=B.x+e*B.rx;by=B.y+sd2*B.ry;}else{bx=B.x+sd2*B.rx;by=B.y+e*B.ry;}}
                        else {var ang=(vfx_hash(sd,5)*.5+.5)*360,rr0=.9+.1*abs(vfx_hash(sd,6));bx=B.x+lengthdir_x(B.rx*rr0,ang);by=B.y+lengthdir_y(B.ry*rr0,ang);}
                    } else {
                        bx=B.x+vfx_hash(sd,3)*B.rx;by=B.y+vfx_hash(sd,4)*B.ry;
                        if(!B.sq && sqr((bx-B.x)/B.rx)+sqr((by-B.y)/B.ry)>1)continue;
                    }
                    if(variable_struct_exists(B,"clip") && (by<A.cy-8 || point_distance(A.cx,A.cy,bx,by)>A.r-6))continue; // cells at the edge: not over the flood
                    var rr=lerp(1.5,4.5+2*pr,f)*sz;
                    if(en)hydra_fx_put(_K,_K.ball,hydra_fx_m(bx,by,fz-f*26,rr*.6,0,0,0,rr*.6,0,0,0,rr*1.2),2,c_white,.8*(1-f),ec,1.3,0,sd);
                    else hydra_fx_put(_K,_K.ball,hydra_fx_m(bx,by,fz-f*22,rr,0,0,0,rr,0,0,0,rr),1,make_color_rgb(160,205,214),.8*(1-f*f),c_black,0,0,0);}
                break;
            }
            case "thread": { // the pale aim of a head: a thin breath from the mouth to where it will strike
                if(_pass!=3)break;if(t<B.t0 || t>B.te)break;var k=B.neck,nk=H.necks[k];if(!nk.alive)break; // up to te: no gap before the hit
                var pr=clamp((t-B.t0)/max(.1,B.ti-B.t0),0,1);
                hydra_fx_put(_K,_K.tube,hydra_fx_seg(nk.mx,nk.my,fz-nk.mh,B.x,B.y,fz-(is_undefined(B.h) ? 6 : B.h),1.4+1.2*pr),2,element_color(B.el,1),.1+.22*pr,element_color(B.el,1),.55,0,seed);
                break;
            }
            case "orb": { // energy gathers in an open mouth
                if(_pass!=3)break;if(t<B.t0)break;var k=B.neck,nk=H.necks[k];if(!nk.alive)break;
                var pr=clamp((t-B.t0)/max(.1,B.ti-B.t0),0,1),out=clamp((B.te-t)/.15,0,1),rr=(5+11*pr)*(1+.12*sin(t*40+seed))*out;
                hydra_fx_put(_K,_K.ball,hydra_fx_m(nk.mx,nk.my,fz-nk.mh,rr,0,0,0,rr,0,0,0,rr),2,c_white,.9*out,element_color(B.el,1),1.5,0,seed);
                break;
            }
            case "beam": { // the breath: a core and a sheath from the mouth across the arena
                if(_pass!=3)break;var a=t-B.ti;if(a<0 || t>B.te)break;var k=B.neck,nk=H.necks[k];if(!nk.alive)break;
                var kin=clamp(a/.06,0,1)*clamp((B.te-t)/.15,0,1),gc=element_color(B.el,1),ex=B.x1,ey=B.y1,ez=fz-24;
                hydra_fx_put(_K,_K.tube,hydra_fx_seg(nk.mx,nk.my,fz-nk.mh,ex,ey,ez,11*kin),2,c_white,kin,gc,1.8,0,seed,.22);
                hydra_fx_put(_K,_K.tube,hydra_fx_seg(nk.mx,nk.my,fz-nk.mh,ex,ey,ez,30*kin),2,c_white,.45*kin,gc,1,0,seed+11,.3);
                break;
            }
            case "wall": { // the ring wave: a low swell at the edge, then it rolls to the middle and breaks
                if(_pass!=0 && _pass!=2)break;
                var r,h,al=1;
                if(t<B.t0)break;
                if(t<B.ti){var pr=(t-B.t0)/max(.1,B.ti-B.t0);r=B.r0;h=6+18*pr;al=.75;}
                else if(t<B.ti+B.dur){var p=(t-B.ti)/B.dur;r=lerp(B.r0,B.r1,p);h=46;}
                else {var p=clamp((t-B.ti-B.dur)/.35,0,1);if(p>=1)break;r=B.r1-12*p;h=46*(1-p);al=1-p*.5;}
                if(_K.wall_frame!=global.w3.frame){_K.wall_frame=global.w3.frame;hydra_fx_wall_build(_K,A.cx,A.cy,r,h,fz+1);}
                if(_K.wall_ok)hydra_fx_put(_K,_K.wall,matrix_build_identity(),1,water,al,c_black,0,3,seed);
                break;
            }
            case "mist": { // the dark breath fills a quarter of the arena: low but clearly there first, then thick
                // the warning must show its sector from the start (Kampf & Begegnungen 5.0): about half the density of the
                // thick mist, which then only thickens and rises
                if(_pass!=2)break;if(t<B.t0)break;
                var warm=t<B.ti,out=clamp((B.te-t)/.4,0,1),pr=warm ? clamp((t-B.t0)/max(.1,B.ti-B.t0),0,1) : 1,layers=warm ? 3 : 5;
                var c=dcos(B.ang),s=-dsin(B.ang),S=A.r+40,gc=_K.c_dark;
                for(var j=0;j<layers;j++){var z=fz-(4+j*(warm ? 6 : 13)),al=(warm ? .32+.16*pr : .55)*out;
                    hydra_fx_put(_K,_K.fan,hydra_fx_m(A.cx,A.cy,z,c*S,s*S,0,-s*S,c*S,0,0,0,1),3,make_color_rgb(70,48,104),al,gc,warm ? .24 : .35,0,seed+j*7);}
                break;
            }
            case "shards": { // stone chips of the bite, thrown and tumbling
                if(_pass!=1)break;var a=t-B.ti;if(a<0)break;
                for(var j=0;j<array_length(B.drops);j++){var d=B.drops[j],hz=d[2]*a-520*a*a;if(hz<0)continue;var rr=d[3],tl=a*9+j;
                    hydra_fx_put(_K,_K.spike,hydra_fx_m(B.x+d[0]*a,B.y+d[1]*a,fz-hz,rr*cos(tl),rr*sin(tl),0,0,rr,0,rr*sin(tl)*.8,0,rr*1.6),0,stone,1,c_black,0);}
                break;
            }
        }
    }
}
