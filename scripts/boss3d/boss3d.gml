/// Shared layer of 3D bodies for boss attacks (Boss-Design E2a, user 10.12.2026: "wie bei der Hydra als echte
/// 3D-Koerper"; built 11.12.2026). Unit meshes are built once (b3d_kit) and placed with a world matrix; shader sh_boss3d
/// shades them as solid stone, self-lit streams of fire or energy, smoke and dust, clear air or glowing crust. They are
/// drawn in full output resolution with the world (w3_present: moon, ambient, light map, mist), and the solid ones write
/// their depth into the pixel layer first (w3_layer_begin), so a figure behind a rock is hidden.
/// The hydra keeps its own shader for water (scripts/hydra_fx) and takes its meshes and matrices from here.
/// Users: the dragon (scripts/dragon3d). Passes: 0 depth of the pixel layer, 1 solid lit, 2 blended, 3 added.


function b3d_kit() {
    static K=undefined;
    if(is_struct(K))return K;
    vertex_format_begin();vertex_format_add_position_3d();vertex_format_add_normal();vertex_format_add_colour();vertex_format_add_texcoord();
    var f=vertex_format_end(),s=sh_boss3d;
    K={fmt:f,column:b3d_column_mesh(f,16),tube:b3d_tube_mesh(f,10,10),stream:b3d_tube_mesh(f,28,12),spike:b3d_spike_mesh(f),ball:b3d_ball_mesh(f),fan:b3d_fan_mesh(f),
        cyl:b3d_cyl_mesh(f,40,6,0),funnel:b3d_cyl_mesh(f,28,10,1),wind_a:b3d_cyl_mesh(f,40,6,2),wind_b:b3d_cyl_mesh(f,40,6,3),cone:b3d_cone_mesh(f),patch:b3d_patch_mesh(f),patch_sq:b3d_patch_mesh(f,true),
        arcs:{},sectors:{},bands:{},ramp:undefined,band_in:0,time:0,turb:1,pulse:1,
        u:{cam:shader_get_uniform(s,"u_cam"),sun:shader_get_uniform(s,"u_sun"),sun_col:shader_get_uniform(s,"u_sun_col"),amb:shader_get_uniform(s,"u_amb"),
            fog_col:shader_get_uniform(s,"u_fog_col"),fog:shader_get_uniform(s,"u_fog"),lm:shader_get_sampler_index(s,"u_lm"),lm_rect:shader_get_uniform(s,"u_lm_rect"),
            lm_amb:shader_get_uniform(s,"u_lm_amb"),mode:shader_get_uniform(s,"u_mode"),roil:shader_get_uniform(s,"u_roil"),col:shader_get_uniform(s,"u_col"),glow:shader_get_uniform(s,"u_glow"),
            shape:shader_get_uniform(s,"u_shape"),band:shader_get_uniform(s,"u_band"),hero:shader_get_uniform(s,"u_hero"),r0:shader_get_uniform(s,"u_r0"),r1:shader_get_uniform(s,"u_r1"),r2:shader_get_uniform(s,"u_r2"),r3:shader_get_uniform(s,"u_r3")}};
    return K;
}
function b3d_v(_vb,_x,_y,_z,_nx,_ny,_nz,_u,_v,_a=1) {vertex_position_3d(_vb,_x,_y,_z);vertex_normal(_vb,_nx,_ny,_nz);vertex_colour(_vb,c_white,_a);vertex_texcoord(_vb,_u,_v);}
/// Two triangles of a quad from four vertices given as [x,y,z,nx,ny,nz,u,v,a].
function b3d_quad(_vb,_p,_q,_r,_s) {
    var L=[_p,_q,_r,_p,_r,_s];
    for(var i=0;i<6;i++){var e=L[i];b3d_v(_vb,e[0],e[1],e[2],e[3],e[4],e[5],e[6],e[7],e[8]);}
}

// ---------------- Unit meshes (built once) ----------------
/// Core of a jet, radius 1 and height 1, standing up from its foot (up is -z): it narrows towards a round tip; texture
/// v = height. The profile is split three times per step, so the roil of the shader shows no facets.
function b3d_column_mesh(_f,_S) {
    var Q=[[.8,0],[.78,.35],[.72,.7],[.62,.9],[.42,1],[0,1.04]],P=[],R=[];
    for(var k=0;k<array_length(Q)-1;k++)for(var e=0;e<3;e++)array_push(P,[lerp(Q[k][0],Q[k+1][0],e/3),lerp(Q[k][1],Q[k+1][1],e/3)]);
    array_push(P,Q[array_length(Q)-1]);var n=array_length(P);
    for(var k=0;k<n;k++) {
        var a=P[max(0,k-1)],b=P[min(n-1,k+1)],nr=b[1]-a[1],nh=-(b[0]-a[0]),l=max(.001,sqrt(nr*nr+nh*nh));nr/=l;nh/=l;
        var row=[];
        for(var j=0;j<=_S;j++){var ang=j/_S*2*pi,c=cos(ang),s=sin(ang);array_push(row,[c*P[k][0],s*P[k][0],-P[k][1],c*nr,s*nr,-nh,j/_S,min(1,P[k][1]),1]);}
        array_push(R,row);
    }
    var vb=vertex_create_buffer();vertex_begin(vb,_f);
    for(var k=0;k<n-1;k++)for(var j=0;j<_S;j++)b3d_quad(vb,R[k][j],R[k][j+1],R[k+1][j+1],R[k+1][j]);
    vertex_end(vb);vertex_freeze(vb);return vb;
}
/// Tube of radius 1 along +x from 0 to 1 (_N steps along, _S round); texture u = along, v = round.
function b3d_tube_mesh(_f,_N,_S) {
    var vb=vertex_create_buffer();vertex_begin(vb,_f);
    for(var i=0;i<_N;i++)for(var j=0;j<_S;j++) {
        var a0=j/_S*2*pi,a1=(j+1)/_S*2*pi,x0=i/_N,x1=(i+1)/_N;
        b3d_quad(vb,[x0,cos(a0),sin(a0),0,cos(a0),sin(a0),x0,j/_S,1],[x0,cos(a1),sin(a1),0,cos(a1),sin(a1),x0,(j+1)/_S,1],
            [x1,cos(a1),sin(a1),0,cos(a1),sin(a1),x1,(j+1)/_S,1],[x1,cos(a0),sin(a0),0,cos(a0),sin(a0),x1,j/_S,1]);
    }
    vertex_end(vb);vertex_freeze(vb);return vb;
}
/// Crystal or shard of six faces: base radius 1 on the floor, tip 1 up.
function b3d_spike_mesh(_f) {
    var S=6,vb=vertex_create_buffer();vertex_begin(vb,_f);
    for(var j=0;j<S;j++) {
        var a0=j/S*2*pi,a1=(j+1)/S*2*pi,am=(j+.5)/S*2*pi,nx=cos(am)*.88,ny=sin(am)*.88,nz=-.47;
        b3d_quad(vb,[cos(a0),sin(a0),0,nx,ny,nz,j/S,0,1],[cos(a1),sin(a1),0,nx,ny,nz,(j+1)/S,0,1],[cos(a1)*.62,sin(a1)*.62,-.5,nx,ny,nz,(j+1)/S,.5,1],[cos(a0)*.62,sin(a0)*.62,-.5,nx,ny,nz,j/S,.5,1]);
        b3d_v(vb,cos(a0)*.62,sin(a0)*.62,-.5,nx,ny,nz-.3,j/S,.5);b3d_v(vb,cos(a1)*.62,sin(a1)*.62,-.5,nx,ny,nz-.3,(j+1)/S,.5);b3d_v(vb,0,0,-1,0,0,-1,(j+.5)/S,1);
    }
    vertex_end(vb);vertex_freeze(vb);return vb;
}
/// Ball of radius 1; texture v = height (0 at the bottom, 1 at the top), u = round.
function b3d_ball_mesh(_f) {
    var la=6,lo=10,vb=vertex_create_buffer(),P=[];vertex_begin(vb,_f);
    for(var i=0;i<=la;i++){var tt=i/la*pi,row=[];for(var j=0;j<=lo;j++){var ph=j/lo*2*pi,bx=sin(tt)*cos(ph),by=sin(tt)*sin(ph),bz=cos(tt);array_push(row,[bx,by,bz,bx,by,bz,j/lo,.5-.5*bz,1]);}array_push(P,row);}
    for(var i=0;i<la;i++)for(var j=0;j<lo;j++)b3d_quad(vb,P[i][j],P[i][j+1],P[i+1][j+1],P[i+1][j]);
    vertex_end(vb);vertex_freeze(vb);return vb;
}
/// Sheet of mist: a sector of 45 degrees round +x, radius 1, flat; colour alpha fades at the middle and the rim.
function b3d_fan_mesh(_f) {
    var A=8,Rn=5,vb=vertex_create_buffer(),P=[];vertex_begin(vb,_f);
    for(var i=0;i<=Rn;i++){var r=i/Rn,row=[],fa=clamp(r/.14,0,1)*clamp((1-r)/.3,0,1);for(var j=0;j<=A;j++){var ang=degtorad(-22.5+45*j/A);array_push(row,[cos(ang)*r,sin(ang)*r,0,0,0,-1,j/A,r,fa]);}array_push(P,row);}
    for(var i=0;i<Rn;i++)for(var j=0;j<A;j++)b3d_quad(vb,P[i][j],P[i][j+1],P[i+1][j+1],P[i+1][j]);
    vertex_end(vb);vertex_freeze(vb);return vb;
}
/// Open cylinder of radius 1 standing up from z 0 to -1 (walls, rings, the cage); texture u = round, v = height.
/// _twist 1: a funnel (radius grows towards the top) whose texture u winds once round on the way up, so the streaks of a
/// tornado run as a spiral. 2 and 3: a straight wall whose texture winds one way or the other, two of them over each
/// other read as streams twined into each other.
function b3d_cyl_mesh(_f,_S,_H,_twist) {
    var vb=vertex_create_buffer(),R=[],fun=_twist==1,wd=[0,.85,.5,-.5][_twist];vertex_begin(vb,_f);
    for(var k=0;k<=_H;k++){var h=k/_H,rad=fun ? .16+.84*power(h,1.35) : 1,dr=fun ? .84*1.35*power(max(h,.01),.35) : 0,row=[];
        for(var j=0;j<=_S;j++){var a=j/_S*2*pi,c=cos(a),s=sin(a),nl=sqrt(1+dr*dr);array_push(row,[c*rad,s*rad,-h,c/nl,s/nl,dr/nl,j/_S+h*wd,h,1]);}
        array_push(R,row);}
    for(var k=0;k<_H;k++)for(var j=0;j<_S;j++)b3d_quad(vb,R[k][j],R[k][j+1],R[k+1][j+1],R[k+1][j]);
    vertex_end(vb);vertex_freeze(vb);return vb;
}
/// Field of low flames: 22 tongues round the rim of the unit disc and 9 inside, each narrowing to its tip, of different
/// heights (up to 1, up is -z). Texture v = height share (the streaks rise), u differs per tongue (its own noise). One
/// draw call for a burning area; the world matrix scales the disc (radius) and the height on their own.
function b3d_patch_mesh(_f,_square=false) {
    var vb=vertex_create_buffer(),T=[],S=6,H=4;vertex_begin(vb,_f);
    if(_square) { // a square field (the cells of a board): tongues along its four edges, a few inside
        for(var i=0;i<28;i++){var t=(i+.5+.35*vfx_hash(i,3))/28*4,sd=floor(t),u=frac(t)*2-1,e=.9+.05*vfx_hash(i,5),Q=[[u,-e],[e,u],[-u,e],[-e,-u]],P=Q[sd mod 4];array_push(T,[P[0],P[1],.08,.6+.4*abs(vfx_hash(i,7))]);}
        for(var i=0;i<9;i++)array_push(T,[((i mod 3)-1)*.5+.12*vfx_hash(i,9),(floor(i/3)-1)*.5+.12*vfx_hash(i,13),.07,.4+.35*abs(vfx_hash(i,11))]);
    } else {
    for(var i=0;i<22;i++){var a=(i+.5*vfx_hash(i,3))/22*2*pi,r=.9+.08*vfx_hash(i,5);array_push(T,[cos(a)*r,sin(a)*r,.085,.6+.4*abs(vfx_hash(i,7))]);}
    for(var i=0;i<9;i++){var a=i*2.39996+.4,r=.72*sqrt((i+.6)/9);array_push(T,[cos(a)*r,sin(a)*r,.07,.4+.35*abs(vfx_hash(i,11))]);}
    }
    for(var t=0;t<array_length(T);t++) {
        var e=T[t],R=[];
        for(var k=0;k<=H;k++){var h=k/H,rad=e[2]*power(1-h,.75)+.004,row=[];for(var j=0;j<=S;j++){var a=j/S*2*pi,c=cos(a),s=sin(a);array_push(row,[e[0]+c*rad,e[1]+s*rad,-h*e[3],c,s,-.35,j/S+t*.37,h,1]);}array_push(R,row);}
        for(var k=0;k<H;k++)for(var j=0;j<S;j++)b3d_quad(vb,R[k][j],R[k][j+1],R[k+1][j+1],R[k+1][j]);
    }
    vertex_end(vb);vertex_freeze(vb);return vb;
}
/// Cone along +x from its tip (0) to radius 1 at x 1; texture u = along, v = round.
function b3d_cone_mesh(_f) {
    var N=14,S=12,vb=vertex_create_buffer();vertex_begin(vb,_f);
    for(var i=0;i<N;i++)for(var j=0;j<S;j++) {
        var a0=j/S*2*pi,a1=(j+1)/S*2*pi,x0=i/N,x1=(i+1)/N,k=.7071;
        b3d_quad(vb,[x0,cos(a0)*x0,sin(a0)*x0,-k,cos(a0)*k,sin(a0)*k,x0,j/S,1],[x0,cos(a1)*x0,sin(a1)*x0,-k,cos(a1)*k,sin(a1)*k,x0,(j+1)/S,1],
            [x1,cos(a1)*x1,sin(a1)*x1,-k,cos(a1)*k,sin(a1)*k,x1,(j+1)/S,1],[x1,cos(a0)*x1,sin(a0)*x1,-k,cos(a0)*k,sin(a0)*k,x1,j/S,1]);
    }
    vertex_end(vb);vertex_freeze(vb);return vb;
}
/// Wall on an arc of _span degrees round +x (radius 1, height 1, up -z), both ends fade; cached per span. Texture u =
/// along the arc, v = height. For rings with an opening and for the band of a cage.
function b3d_arc(_K,_span) {
    var key=string(round(_span));if(variable_struct_exists(_K.arcs,key))return _K.arcs[$ key];
    var S=max(6,round(_span/6)),H=5,vb=vertex_create_buffer(),R=[];vertex_begin(vb,_K.fmt);
    for(var k=0;k<=H;k++){var h=k/H,row=[];for(var j=0;j<=S;j++){var q=j/S,a=degtorad(-_span*.5+_span*q),c=cos(a),s=sin(a),fa=_span>=359 ? 1 : clamp(min(q,1-q)/.05,0,1);array_push(row,[c,s,-h,c,s,0,q,h,fa]);}array_push(R,row);}
    for(var k=0;k<H;k++)for(var j=0;j<S;j++)b3d_quad(vb,R[k][j],R[k][j+1],R[k+1][j+1],R[k+1][j]);
    vertex_end(vb);vertex_freeze(vb);_K.arcs[$ key]=vb;return vb;
}
/// Flat sector sheet of _span degrees round +x, radius 1, lying on z 0 (normal up); texture u = radius (flow outward),
/// v = across; alpha fades at the apex and the sides. Cached per span.
function b3d_sector(_K,_span) {
    var key=string(round(_span));if(variable_struct_exists(_K.sectors,key))return _K.sectors[$ key];
    var A=max(4,round(_span/5)),Rn=8,vb=vertex_create_buffer(),P=[];vertex_begin(vb,_K.fmt);
    for(var i=0;i<=Rn;i++){var r=i/Rn,row=[];for(var j=0;j<=A;j++){var q=j/A,ang=degtorad(-_span*.5+_span*q),fa=clamp(r/.08,0,1)*clamp(min(q,1-q)/.06,0,1);array_push(row,[cos(ang)*r,sin(ang)*r,0,0,0,-1,r,q,fa]);}array_push(P,row);}
    for(var i=0;i<Rn;i++)for(var j=0;j<A;j++)b3d_quad(vb,P[i][j],P[i][j+1],P[i+1][j+1],P[i+1][j]);
    vertex_end(vb);vertex_freeze(vb);_K.sectors[$ key]=vb;return vb;
}

/// Flat ring band over an arc of _span degrees round +x, lying on z 0 (normal up): every vertex sits on the unit circle,
/// texture v 0 on the inner edge and 1 on the outer; the shader pulls the inner edge in to the ratio given to b3d_put
/// (_inner), so one mesh serves every band width. u = along the arc (fire streams round the ring). Both edges and the ends
/// of an open band fade. Cached per span.
function b3d_band(_K,_span) {
    var key=string(round(_span));if(variable_struct_exists(_K.bands,key))return _K.bands[$ key];
    var S=max(8,round(_span/4)),V=[0,.14,.86,1],A=[.25,1,1,.25],vb=vertex_create_buffer(),P=[];vertex_begin(vb,_K.fmt);
    for(var i=0;i<4;i++){var row=[];for(var j=0;j<=S;j++){var q=j/S,ang=degtorad(-_span*.5+_span*q),fa=A[i]*(_span>=359 ? 1 : clamp(min(q,1-q)/.04,0,1));array_push(row,[cos(ang),sin(ang),0,0,0,-1,q*_span/90,V[i],fa]);}array_push(P,row);}
    for(var i=0;i<3;i++)for(var j=0;j<S;j++)b3d_quad(vb,P[i][j],P[i][j+1],P[i+1][j+1],P[i+1][j]);
    vertex_end(vb);vertex_freeze(vb);_K.bands[$ key]=vb;return vb;
}

// ---------------- Matrices ----------------
/// World matrix from the images of the three axes and an origin (GameMaker multiplies row vectors: rows x, y, z, move).
function b3d_m(_ox,_oy,_oz,_ax,_ay,_az,_bx,_by,_bz,_cx,_cy,_cz) {return [_ax,_ay,_az,0,_bx,_by,_bz,0,_cx,_cy,_cz,0,_ox,_oy,_oz,1];}
/// Upright body with its foot at (_x,_y,_z): radii _rx/_ry, height _h, turned by _rot degrees round the vertical.
function b3d_up(_x,_y,_z,_rx,_ry,_h,_rot=0) {var c=dcos(_rot),s=-dsin(_rot);return b3d_m(_x,_y,_z,c*_rx,s*_rx,0,-s*_ry,c*_ry,0,0,0,_h);}
/// Tube from A to B with radius _r (or _r across and _rv up, for flat streams).
function b3d_seg(_ax,_ay,_az,_bx,_by,_bz,_r,_rv=undefined) {
    var dx=_bx-_ax,dy=_by-_ay,dz=_bz-_az,sx=-dy,sy=dx,sl=sqrt(sx*sx+sy*sy),rv=is_undefined(_rv) ? _r : _rv;
    if(sl<.001){sx=1;sy=0;sl=1;}sx/=sl;sy/=sl;
    var ux=-dz*sy,uy=dz*sx,uz=dx*sy-dy*sx,ul=max(.001,sqrt(ux*ux+uy*uy+uz*uz));
    return b3d_m(_ax,_ay,_az,dx,dy,dz,sx*_r,sy*_r,0,ux/ul*rv,uy/ul*rv,uz/ul*rv);
}
/// Flat body lying on the floor at (_x,_y,_z), turned to _ang (degrees, the 2D direction), radius _r (a sector sheet).
function b3d_flat(_x,_y,_z,_r,_ang) {var c=dcos(_ang),s=-dsin(_ang);return b3d_m(_x,_y,_z,c*_r,s*_r,0,-s*_r,c*_r,0,0,0,1);}

/// Where a point of a figure's picture stands in the world: the figure is a billboard with its foot at (_fx,_fy)
/// (w3_up), the point lies at (_px,_py) of the 2D picture. A body that starts there starts where the picture shows it
/// (the dragon's mouth). Returns [x, y, z].
function b3d_fig(_fx,_fy,_px,_py) {
    var b=global.w3.basis,gz=w3_floor_z(_fx,_fy),dx=_fx-b.cx,dy=_fy-b.cy,dz=gz-b.cz,len=sqrt(dx*dx+dy*dy+dz*dz),t=1-W3_PULL/max(W3_PULL+1,len);
    var px=b.cx+dx*t,py=b.cy+dy*t,pz=b.cz+dz*t,s=((py-b.cy)*b.fy+(pz-b.cz)*b.fz)*dtan(W3_FOV*.5)/(VIEW_H*.5);
    return [px+s*(_px-_fx),py-s*b.uy*(_py-_fy),pz-s*b.uz*(_py-_fy)];
}

// ---------------- Drawing ----------------
/// Ramp of a stream: [core, light, body, shadow]; set only when it changes.
function b3d_ramp(_K,_r) {
    if(_K.ramp==_r)return;_K.ramp=_r;var u=_K.u;
    shader_set_uniform_f(u.r0,colour_get_red(_r[0])/255,colour_get_green(_r[0])/255,colour_get_blue(_r[0])/255);
    shader_set_uniform_f(u.r1,colour_get_red(_r[1])/255,colour_get_green(_r[1])/255,colour_get_blue(_r[1])/255);
    shader_set_uniform_f(u.r2,colour_get_red(_r[2])/255,colour_get_green(_r[2])/255,colour_get_blue(_r[2])/255);
    shader_set_uniform_f(u.r3,colour_get_red(_r[3])/255,colour_get_green(_r[3])/255,colour_get_blue(_r[3])/255);
}
/// One unit mesh with its matrix and look. mode (sh_boss3d) 0 solid, 1 stream, 2 smoke, 3 air, 4 crust; _a alpha;
/// _heat heat of a stream or density of smoke; _soft softness of the silhouette; _fade share of a tube's end that fades;
/// _flow of the streaks (0 along u, 1 up v, 2 up in the world); _roil (world units) and _roll (speed of bulges along u);
/// _inner the inner ratio of a ring band (b3d_band; 0 for every other mesh).
function b3d_put(_K,_vb,_m,_mode,_col,_a,_heat=1,_soft=.35,_fade=0,_flow=0,_roil=0,_roll=0,_seed=0,_glow=c_black,_gs=0,_sc=1,_inner=0) {
    var u=_K.u;matrix_set(matrix_world,_m);
    if(_inner!=_K.band_in){_K.band_in=_inner;shader_set_uniform_f(u.band,_inner,0,0,0);}
    shader_set_uniform_f(u.mode,_mode,_K.time,_flow,_seed);shader_set_uniform_f(u.roil,_K.time,_roil*_K.turb,_seed,_roll); // turb, pulse: a boss lets all its bodies boil (the dragon's Himmelsbrand)
    shader_set_uniform_f(u.col,colour_get_red(_col)/255,colour_get_green(_col)/255,colour_get_blue(_col)/255,_a);
    shader_set_uniform_f(u.glow,colour_get_red(_glow)/255,colour_get_green(_glow)/255,colour_get_blue(_glow)/255,_gs);
    shader_set_uniform_f(u.shape,_fade,_heat*_K.pulse,_soft,_sc);
    vertex_submit(_vb,pr_trianglelist,-1);
}
/// Is any boss drawing 3D bodies this frame (only the dragon so far)? Asked in the depth pass of the pixel layer and in
/// w3_present, which runs after the pixel layer (global.w3_draw is false there), so it asks for the 3D level.
function b3d_any() {return w3_on() && dragon3d_owner()!=noone;}
/// w3_layer_begin (Draw Begin, depth pass of the pixel layer, colour writes off): the solid bodies.
function b3d_depth() {
    if(!b3d_any())return;
    var K=b3d_kit();K.ramp=undefined;
    shader_set(sh_boss3d);K.band_in=0;shader_set_uniform_f(K.u.band,0,0,0,0);shader_set_uniform_f(K.u.hero,0,0,0,0);
    dragon3d_draw(K,0);
    shader_reset();matrix_set(matrix_world,matrix_build_identity());
}
/// w3_present, after the water and the hydra (full output resolution; the light map of this frame and its rectangle):
/// solid bodies with depth, smoke and air blended, fire and energy added. Leaves the blend state of the water pass.
function b3d_present(_lt,_lx,_ly,_lw,_lh,_la) {
    if(!b3d_any())return;
    var K=b3d_kit(),u=K.u,W=global.w3,s;K.ramp=undefined;
    dragon3d_frame(); // advances the clock of the bodies, notices finished attacks (their decay)
    shader_set(sh_boss3d);K.band_in=0;shader_set_uniform_f(u.band,0,0,0,0);
    shader_set_uniform_f(u.cam,W.basis.cx,W.basis.cy,W.basis.cz);
    if(instance_exists(ObjectPlayer)){var pl=ObjectPlayer,H=b3d_fig(pl.x,pl.y,pl.x,pl.y-PLAYER_CORE_H);shader_set_uniform_f(u.hero,H[0],H[1],H[2],44);}else shader_set_uniform_f(u.hero,0,0,0,0);
    s=W.sun;shader_set_uniform_f(u.sun,s[0],s[1],s[2]);
    s=W.sun_col;shader_set_uniform_f(u.sun_col,s[0],s[1],s[2]);
    s=W.amb_top;shader_set_uniform_f(u.amb,s[0],s[1],s[2]);
    s=W.fog_col;shader_set_uniform_f(u.fog_col,s[0],s[1],s[2]);shader_set_uniform_f(u.fog,W.fog[0],W.fog[1]);
    texture_set_stage(u.lm,_lt);gpu_set_tex_filter_ext(u.lm,true);gpu_set_tex_repeat_ext(u.lm,false);
    shader_set_uniform_f(u.lm_rect,_lx,_ly,_lw,_lh);shader_set_uniform_f(u.lm_amb,_la[0],_la[1],_la[2]);
    gpu_set_cullmode(cull_noculling);gpu_set_ztestenable(true);
    gpu_set_blendenable(false);gpu_set_zwriteenable(true);gpu_set_colorwriteenable(true,true,true,false);
    dragon3d_draw(K,1);
    gpu_set_blendenable(true);gpu_set_zwriteenable(false);gpu_set_blendmode_ext(bm_src_alpha,bm_inv_src_alpha);
    dragon3d_draw(K,2);
    gpu_set_blendmode_ext(bm_src_alpha,bm_one);
    dragon3d_draw(K,3);
    gpu_set_blendmode_ext(bm_src_alpha,bm_inv_src_alpha);
    shader_reset();matrix_set(matrix_world,matrix_build_identity());
}
