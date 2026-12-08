/// The hydra of the sunken temple (user 07.12.2026, docs/Design/Boss-Design.md E4): a main boss of its own, drawn by the
/// agent (tests/tools/bosses/build_hydra.py, scripts/hydra_data). Body and heads are pixel sprites of an own Blender
/// model. Every neck is a lit tube drawn straight into the pixel layer of the 3D level (shader sh_hydra_neck: bands,
/// colours and ink of the sprites): it stretches like the dragon's neck (springs towards a target, a curve from the water
/// to the head) and has real height in the world, so a figure stands in front of a neck or behind it.
/// Lives only in the sunken temple (w3 key "schrein"): pool and body at the boss point of the hall, the heads in front of
/// it; while it lives the camera holds body, necks and the half circle in front of the pool in one picture.
/// Part 1 (07.12.2026): the figure. The heads look at the player and breathe. Part 2 (07.12.2026): the arena (the flood
/// round the half circle) and eight mechanics as 3D bodies with sounds (scripts/hydra_attacks, scripts/hydra_fx).
/// Hooks: boss_v2_init (hydra_init), boss_encounter_step (hydra_step), w3_draw_instances (hydra_solid_draw: pool, necks,
/// body and heads write the depth before any figure), boss_encounter_draw (hydra_glow_draw, after the light),
/// combat_body_distance and boss_parts_collide (hit shapes in dp.shapes, like the dragon's), w3_camera_follow
/// (hydra_focus), boss_spawn and the test mode (hydra_world_ok, hydra_test_place).

/// Layout and motion: first values of the agent, in world units, heights above the floor.
function hydra_config() {
    static c={
        pool:[310,112],                 // half axes of the pool round the boss point
        body_dy:-46,                    // waterline of the body, north of the boss point
        cam_dy:150,                     // the camera looks this far south of the boss point while the hydra lives
        arena_dy:60,arena_r:320,        // middle of the arena's diameter south of the boss point, its radius (part 2)
        wade:26,contact_tick:.6,        // how far the hero gets into the water, a hit of the water every so many seconds
        board:[94.08,93.7,36],          // checker cells lie on the floor tiles of the hall (saalfliese 1.96 x 1.95 m): width,
                                        // depth, a row of cell middles this far south of the arena's diameter; a column at cx
        roots:[[-150,38],[0,52],[150,38],[-262,22],[262,22]],                       // where the necks leave the water
        rest:[[-215,108,150],[0,128,176],[215,108,150],[-320,80,128],[320,80,128]], // resting head: dx, dy, height
        elements:["ice","lightning","dark","ice","lightning"],
        heads:3,                        // heads 4 and 5 grow during the fight (part 3)
        r0:23,                          // tube radius at the water; at the head the neck stub of the sprite (hydra_parts_data)
        sides:10,segs:18,
        stiff:6,                        // springs of a resting head (1/s)
        reach:560,                      // a bite reaches this far from the root of its neck
        hit_head:40,hit_neck:22,        // hit circles on the ground
        death:2.4                       // seconds of the death: the necks sink, the body dives
    };
    return c;
}
/// The hydra's world: the sunken temple in 3D.
function hydra_world_ok() {return w3_on() && w3_level_key()=="schrein";}

/// boss_v2_init, kind "hydra": the parts at the boss point of the hall. The heads rise out of the water.
function hydra_init(_b) {
    var c=hydra_config(),bp=w3_on() ? w3_level().boss : [_b.x,_b.y],fz=w3_on() ? w3_floor_z(bp[0],bp[1]) : 0;
    var H={bx:bp[0],by:bp[1],fz:fz,clock:0,necks:[],frame:0};
    for(var i=0;i<array_length(c.roots);i++) {
        var r=c.roots[i],t=c.rest[i];
        array_push(H.necks,{rx:H.bx+r[0],ry:H.by+r[1],hx:H.bx+t[0],hy:H.by+t[1]-30,hh:t[2]-110,vx:0,vy:0,vh:0,yaw:270,vyaw:0,
            open:false,el:max(0,element_index(c.elements[i])),elk:c.elements[i],alive:i<c.heads,act:undefined,mx:0,my:0,mh:0,fr:hydra_frame(270),wet:false,fall:-1,fall_at:[0,0,270],grow:-1});
    }
    hydra_arena_init(H);
    _b.v2_unlocked=array_length(hydra_abilities());_b.v2_order=[1,2,3,4,5,6,7,8,9]; // the end boss shows every attack
    _b.hyd=H;_b.x=H.bx;_b.y=H.by;_b.depth=-_b.y;
    _b.dp={active:true,shapes:[]}; // hit shapes of heads and necks (combat_body_distance, boss_parts_collide)
    _b.body_radius=170;_b.visual_height=110;_b.mask_index=boss_body_mask(170,110); // the body in the pool
    global.hydra_cam={owner:_b.id,room:room,x:H.bx,y:H.by+c.cam_dy,k:0};
    hydra_layout(_b);
}

/// boss_encounter_step, every state: heads, necks and hit shapes. Dying, the necks sink and the body dives.
function hydra_step(_b,_dt) {
    if(!variable_instance_exists(_b,"hyd") || global.game_paused)return;
    var H=_b.hyd,c=hydra_config(),pl=instance_exists(ObjectPlayer) ? ObjectPlayer.id : noone,dying=_b.v2_dying,n=array_length(H.necks);
    H.clock+=_dt;_b.x=H.bx;_b.y=H.by; // spells that pull or push leave it in its pool
    if(dying && (is_struct(H.atk) || array_length(H.ev)>0))hydra_attack_clear(_b);
    hydra_attack_step(_b);hydra_arena_step(_b,_dt);hydra_fx_step(_b); // attacks, flood and bodies (scripts/hydra_attacks, hydra_fx)
    // the storm flood (the written fight's lift, scripts/dragon_ultimate): every head dives, the body sinks, out of reach
    var air=variable_instance_exists(_b,"ult") && is_struct(_b.ult) && _b.ult.air;
    H.dive=clamp(H.dive+(air ? _dt/1.2 : -_dt/1.4),0,1);
    for(var i=0;i<n;i++) {
        var k=H.necks[i];if(!k.alive)continue;
        var r=c.rest[i],ph=H.clock+i*1.9,open=false,s=c.stiff;
        var tx=H.bx+r[0]+9*sin(ph*1.1),ty=H.by+r[1]+5*sin(ph*.8),th=r[2]+10*sin(ph*1.6);
        var yaw=instance_exists(pl) ? point_direction(k.hx,k.hy,pl.x,pl.y) : 270;
        // under water a head goes into the pool beside its root (the resting heads hover over the arena: sinking in
        // place would lay them on its floor)
        var px=k.rx+(r[0]>0 ? 20 : -20),py=k.ry-14;
        if(dying){th=-80;s=2.2;k.act=undefined;open=true;tx=px;ty=py;}
        else if(k.fall>=0) { // a head falls (hydra_heads): the neck goes limp, the head sinks with open jaws, then it is gone
            var fa=H.clock-k.fall,F=k.fall_at;tx=px;ty=py;th=-95;s=1.7;open=true;yaw=F[2]+40*min(1,fa);
            if(fa>=2.2){k.alive=false;k.fall=-1;k.act=undefined;}
        }
        else if(air || H.clock<k.grow){th=-90;s=2.6;tx=px;ty=py;} // dived, or a new head still under water
        else if(is_struct(k.act)) {
            var p=k.act.type=="bite" ? hydra_pose_heavy(k,H.clock,pl) : hydra_pose_keys(k,H.clock,[tx,ty,th,yaw]);
            if(is_struct(p)){tx=p.x;ty=p.y;th=p.h;yaw=p.yaw;open=p.open;s=p.stiff;}
            if(H.clock>=k.act.te)k.act=undefined;
        }
        hydra_spring(k,tx,ty,th,yaw,s,_dt);k.open=open;
        // a head that breaks the waterline, diving or coming up, throws up water right there (a little hysteresis)
        // (coming up, a little in front of the head, so the head does not hide the first drops)
        var wl=H.fz-hydra_water_z(H);if(k.wet ? k.hh>wl+4 : k.hh<wl-4){k.wet=!k.wet;var o=k.wet ? 0 : 16;
            hydra_fx_splash(_b,k.hx+lengthdir_x(o,k.yaw),k.hy+lengthdir_y(o,k.yaw),24,abs(k.vh)>150 ? 260 : 200,8);}
        // rotation frame with a little hysteresis: a head that turns slowly does not flick between two frames
        var st=360/hydra_parts_data().steps;if(abs(angle_difference(k.yaw,k.fr*st))>st*.7)k.fr=hydra_frame(k.yaw);
    }
    H.frame=dying ? min(5,floor(_b.v2_state_age/c.death*6)) : (H.dive>.01 ? min(5,floor(H.dive*6)) : (floor(H.clock*3.2) mod 4)); // the dive: spr_hydra_body_dive
    hydra_layout(_b);
}
/// Critically damped springs for the head (position, height, facing), sub-stepped so a fast strike stays stable.
function hydra_spring(_k,_tx,_ty,_th,_yaw,_s,_dt) {
    var n=_s>12 ? 3 : 1,h=min(_dt,.05)/n,sy=max(_s,9);
    repeat(n) {
        _k.vx+=(_s*_s*(_tx-_k.hx)-2*_s*_k.vx)*h;_k.hx+=_k.vx*h;
        _k.vy+=(_s*_s*(_ty-_k.hy)-2*_s*_k.vy)*h;_k.hy+=_k.vy*h;
        _k.vh+=(_s*_s*(_th-_k.hh)-2*_s*_k.vh)*h;_k.hh+=_k.vh*h;
        _k.vyaw+=(sy*sy*angle_difference(_yaw,_k.yaw)-2*sy*_k.vyaw)*h;_k.yaw+=_k.vyaw*h;
    }
}
/// Rotation frame of the head sprites for a facing (0 = east, counter-clockwise like point_direction).
function hydra_frame(_yaw) {var n=hydra_parts_data().steps;return ((round(_yaw/(360/n)) mod n)+n) mod n;}

/// Control points of a neck (cubic curve, world coordinates, z down): it leaves the water upright below the surface and
/// enters the back of the head nearly level (from a little above); the more it is stretched, the straighter it runs.
function hydra_curve(_k,_fz) {
    var x0=_k.rx,y0=_k.ry,z0=_fz+30,x3=_k.hx,y3=_k.hy,z3=_fz-_k.hh;
    var L=point_distance_3d(x0,y0,z0,x3,y3,z3),dip=15*(1-clamp((L-170)/260,0,1));
    var cx=dcos(_k.yaw)*dcos(dip),cy=-dsin(_k.yaw)*dcos(dip),cz=dsin(dip); // tangent at the head: forward and down
    return [x0,y0,z0,x0,y0,z0-L*.5,x3-cx*L*.38,y3-cy*L*.38,z3-cz*L*.38,x3,y3,z3];
}
function hydra_bez(_c,_t,_i) {var u=1-_t;return u*u*u*_c[_i]+3*u*u*_t*_c[_i+3]+3*u*_t*_t*_c[_i+6]+_t*_t*_t*_c[_i+9];}

/// Mouths in the world (for the attacks of part 2) and the hit shapes on the ground: head and two points of each neck.
function hydra_layout(_b) {
    var H=_b.hyd,c=hydra_config(),D=hydra_parts_data(),sh=[];
    for(var i=0;i<array_length(H.necks);i++) {
        var k=H.necks[i];if(!k.alive)continue;
        var m=k.open ? D.mouth3d_open[k.fr] : D.mouth3d_closed[k.fr];
        k.mx=k.hx+m[0];k.my=k.hy-m[1];k.mh=k.hh+m[2];
        if(k.hh<20)continue; // under water
        array_push(sh,[k.hx+m[0]*.45,k.hy-m[1]*.45,c.hit_head]);
        var C=hydra_curve(k,H.fz);for(var t=.45;t<.9;t+=.3)array_push(sh,[hydra_bez(C,t,0),hydra_bez(C,t,1),c.hit_neck]);
    }
    _b.dp.shapes=sh;_b.dp.active=!_b.v2_dying && array_length(sh)>0;
}

/// One neck into the strip of all necks: rings along the curve (parallel transported, so the tube does not twist), the
/// belly on the side that faces forward at the root and down at the head (red of the vertex colour), the length along
/// the neck and the plates round it as texture coordinates. Returns false once a vertex was written.
function hydra_tube(_vb,_k,_fz,_first) {
    static ring=[],cs=[],sn=[];
    var c=hydra_config(),S=c.segs,N=c.sides,C=hydra_curve(_k,_fz),r1=hydra_parts_data().neck_radius;
    if(array_length(cs)!=N+1){cs=array_create(N+1);sn=array_create(N+1);for(var j=0;j<=N;j++){cs[j]=cos(j/N*2*pi);sn[j]=sin(j/N*2*pi);}}
    var P=array_create((S+1)*3);
    for(var i=0;i<=S;i++){var t=i/S;P[i*3]=hydra_bez(C,t,0);P[i*3+1]=hydra_bez(C,t,1);P[i*3+2]=hydra_bez(C,t,2);}
    var fx=dcos(_k.yaw),fy=-dsin(_k.yaw),ux=fx,uy=fy,uz=0,acc=0,w=(N+1)*8;
    if(array_length(ring)<(S+1)*w)ring=array_create((S+1)*w);
    for(var i=0;i<=S;i++) {
        var a=max(0,i-1),b=min(S,i+1),tx=P[b*3]-P[a*3],ty=P[b*3+1]-P[a*3+1],tz=P[b*3+2]-P[a*3+2],tl=max(.001,sqrt(tx*tx+ty*ty+tz*tz));
        tx/=tl;ty/=tl;tz/=tl;
        if(i>0)acc+=point_distance_3d(P[i*3-3],P[i*3-2],P[i*3-1],P[i*3],P[i*3+1],P[i*3+2]);
        var d=ux*tx+uy*ty+uz*tz;ux-=d*tx;uy-=d*ty;uz-=d*tz;var ul=max(.001,sqrt(ux*ux+uy*uy+uz*uz));ux/=ul;uy/=ul;uz/=ul;
        var vx=ty*uz-tz*uy,vy=tz*ux-tx*uz,vz=tx*uy-ty*ux;
        var bx=fx,by=fy,bz=1;d=bx*tx+by*ty+bz*tz;bx-=d*tx;by-=d*ty;bz-=d*tz;var bl=max(.001,sqrt(bx*bx+by*by+bz*bz));bx/=bl;by/=bl;bz/=bl;
        var r=lerp(c.r0,r1,power(i/S,.8))*(i>S*.8 ? lerp(1,.8,(i/S-.8)/.2) : 1),o=i*w;
        if(i>0 && i<S) { // a tight bend thins the neck instead of folding the tube through itself
            var e1x=P[i*3]-P[a*3],e1y=P[i*3+1]-P[a*3+1],e1z=P[i*3+2]-P[a*3+2],e2x=P[b*3]-P[i*3],e2y=P[b*3+1]-P[i*3+1],e2z=P[b*3+2]-P[i*3+2];
            var l1=max(.001,sqrt(e1x*e1x+e1y*e1y+e1z*e1z)),l2=max(.001,sqrt(e2x*e2x+e2y*e2y+e2z*e2z));
            var ang=arccos(clamp((e1x*e2x+e1y*e2y+e1z*e2z)/(l1*l2),-1,1));if(ang>.001)r=min(r,max(.9*.5*(l1+l2)/ang,r*.55));
        }
        for(var j=0;j<=N;j++) {
            var nx=ux*cs[j]+vx*sn[j],ny=uy*cs[j]+vy*sn[j],nz=uz*cs[j]+vz*sn[j];
            ring[o]=P[i*3]+nx*r;ring[o+1]=P[i*3+1]+ny*r;ring[o+2]=P[i*3+2]+nz*r;ring[o+3]=nx;ring[o+4]=ny;ring[o+5]=nz;
            ring[o+6]=round(clamp(.5+.5*(nx*bx+ny*by+nz*bz),0,1)*255);ring[o+7]=acc/64;o+=8;
        }
    }
    // one triangle strip for all necks: a band per segment, joined by repeated vertices (degenerate triangles)
    for(var i=0;i<S;i++) {
        for(var j=0;j<=N;j++) {
            for(var e=0;e<2;e++) {
                var o=(i+e)*w+j*8,rep=(!_first && j==0 && e==0) ? 2 : 1;
                repeat(rep){vertex_position_3d(_vb,ring[o],ring[o+1],ring[o+2]);vertex_normal(_vb,ring[o+3],ring[o+4],ring[o+5]);vertex_colour(_vb,ring[o+6],1);vertex_texcoord(_vb,ring[o+7],j/N*9);}
                _first=false;
            }
        }
        var o=(i+1)*w+N*8;vertex_position_3d(_vb,ring[o],ring[o+1],ring[o+2]);vertex_normal(_vb,ring[o+3],ring[o+4],ring[o+5]);vertex_colour(_vb,ring[o+6],1);vertex_texcoord(_vb,ring[o+7],9);
    }
    return _first;
}

/// w3_draw_instances, before any figure (scripts/world3d): pool, body, heads and necks of every hydra. They write the
/// depth of the pixel layer, so every figure after them is in front of a neck or hidden by it.
function hydra_solid_draw() {with(ObjectBossMonster)if(variable_instance_exists(id,"hyd"))hydra_figure_draw(id);}
function hydra_figure_draw(_b) {
    static fmt=undefined,vbs=[],u=undefined,ramps=undefined;
    if(is_undefined(fmt)) {
        vertex_format_begin();vertex_format_add_position_3d();vertex_format_add_normal();vertex_format_add_colour();vertex_format_add_texcoord();
        fmt=vertex_format_end();
        var s=sh_hydra_neck;
        u={hull:shader_get_uniform(s,"u_hull"),sun0:shader_get_uniform(s,"u_sun0"),sun1:shader_get_uniform(s,"u_sun1"),edges:shader_get_uniform(s,"u_edges"),
           amb:shader_get_uniform(s,"u_amb"),water:shader_get_uniform(s,"u_water"),arena:shader_get_uniform(s,"u_arena"),ink:shader_get_uniform(s,"u_ink"),flash:shader_get_uniform(s,"u_flash"),
           scale:shader_get_uniform(s,"u_scale"),scale_seam:shader_get_uniform(s,"u_scale_seam"),belly:shader_get_uniform(s,"u_belly"),belly_seam:shader_get_uniform(s,"u_belly_seam")};
        var D=hydra_parts_data(),norm=function(_a){var o=array_create(array_length(_a));for(var i=0;i<array_length(_a);i++)o[i]=_a[i]/255;return o;};
        ramps={scale:norm(D.ramp_scale),scale_seam:norm(D.ramp_scale_seam),belly:norm(D.ramp_belly),belly_seam:norm(D.ramp_belly_seam),ink:norm(D.ink)};
    }
    var H=_b.hyd,c=hydra_config(),D=hydra_parts_data(),flash=_b.hurt_flash_timer>0,n=array_length(H.necks);
    hydra_pool_draw(_b);
    // body and heads first: pixel sprites, alpha-tested so their opaque pixels write the depth. The necks are tested
    // against them: the end of a neck vanishes in its head, a neck in front of the body covers it.
    var col=flash ? make_color_rgb(255,214,196) : c_white,bx=H.bx,by=H.by+c.body_dy,spr=_b.v2_dying ? spr_hydra_body_death : (H.dive>.01 ? spr_hydra_body_dive : spr_hydra_body_idle);
    gpu_set_alphatestenable(true);gpu_set_alphatestref(60);
    // what lies below the waterline: seen dimly through the water (drawn nearer the camera so the floor does not hide
    // it, no depth); the body over it is cut by the floor at the waterline
    w3_up(bx,by,true,H.fz,160);draw_sprite_ext(spr,H.frame,bx,by,1,1,0,make_color_rgb(120,170,172),.35);
    gpu_set_alphatestref(100);gpu_set_zwriteenable(true);
    // the body lies a step darker than the heads, low in the water behind them
    w3_up(bx,by,true,H.fz);draw_sprite_ext(spr,H.frame,bx,by,1,1,0,flash ? make_color_rgb(208,177,163) : make_color_rgb(208,214,216),1);
    for(var i=0;i<n;i++) {
        var k=H.necks[i];if(!k.alive)continue;
        var hs=k.open ? spr_hydra_head_open : spr_hydra_head_closed,rows=hydra_head_rows(H,k,hs);if(rows<=0)continue;
        w3_up(k.hx,k.hy,true,H.fz-k.hh);hydra_head_sprite(hs,k,rows,col,1);
    }
    gpu_set_alphatestenable(false);
    // necks, one buffer each, the farthest first
    while(array_length(vbs)<n)array_push(vbs,vertex_create_buffer());
    var B=global.w3.basis,order=[];
    for(var i=0;i<n;i++) {
        var k=H.necks[i];if(!k.alive)continue;
        vertex_begin(vbs[i],fmt);hydra_tube(vbs[i],k,H.fz,true);vertex_end(vbs[i]);
        var C=hydra_curve(k,H.fz);array_push(order,[(hydra_bez(C,.5,1)-B.cy)*B.fy+(hydra_bez(C,.5,2)-B.cz)*B.fz,i]);
    }
    if(array_length(order)>0) {
        array_sort(order,function(_p,_q){return _q[0]-_p[0];});
        var sn=D.suns;
        matrix_set(matrix_world,matrix_build_identity());
        shader_set(sh_hydra_neck);
        shader_set_uniform_f(u.sun0,sn[0],sn[1],sn[2],sn[3]);shader_set_uniform_f(u.sun1,sn[4],sn[5],sn[6],sn[7]);
        shader_set_uniform_f(u.edges,D.bands[0],D.bands[1],D.bands[2],D.bands[3]);shader_set_uniform_f(u.amb,D.ambient);
        var A=H.arena;shader_set_uniform_f(u.water,hydra_water_z(H)+1,H.fz+1,0,0);shader_set_uniform_f(u.arena,A.cx,A.cy,A.r,A.rise>.02 ? 1 : 0); // necks end at the water (pool or flood), over the arena at its floor
        shader_set_uniform_f(u.flash,1,.84,.77,flash ? 1 : 0); // hit tint
        shader_set_uniform_f_array(u.scale,ramps.scale);shader_set_uniform_f_array(u.scale_seam,ramps.scale_seam);
        shader_set_uniform_f_array(u.belly,ramps.belly);shader_set_uniform_f_array(u.belly_seam,ramps.belly_seam);
        for(var j=0;j<array_length(order);j++) {
            var v=vbs[order[j][1]];
            // the ink hull (pushed out along the normals, a little away from the camera) writes no depth: it shows only
            // round its neck, over what lies behind, and never inside a neck where a bend folds the tube
            gpu_set_zwriteenable(false);
            shader_set_uniform_f(u.hull,B.fx*2,B.fy*2,B.fz*2,1.35);shader_set_uniform_f(u.ink,ramps.ink[0],ramps.ink[1],ramps.ink[2],1);
            vertex_submit(v,pr_trianglestrip,-1);
            gpu_set_zwriteenable(true);
            shader_set_uniform_f(u.hull,0,0,0,0);shader_set_uniform_f(u.ink,0,0,0,0);
            vertex_submit(v,pr_trianglestrip,-1);
        }
        shader_reset();
    }
    gpu_set_zwriteenable(false);
    w3_ground();
}
/// Rows of a head sprite (from its top) above the water: over the pool or the flood the waterline cuts the head, so it
/// sinks into the water and comes up out of it; over the dry floor of the arena it stays whole. 0: under water.
function hydra_head_rows(_H,_k,_spr) {
    var sh=sprite_get_height(_spr),A=_H.arena;
    if(_k.hy>=A.cy && (A.rise<=.02 || point_distance(A.cx,A.cy,_k.hx,_k.hy)<=A.r))return _k.hh>=8 ? sh : 0;
    var a=w3_project(_k.hx,_k.hy,_H.fz-_k.hh),w=w3_project(_k.hx,_k.hy,hydra_water_z(_H));
    return clamp(round(sprite_get_yoffset(_spr)+w[1]-a[1]),0,sh);
}
/// A head sprite (after w3_up at the head), whole or its upper _rows.
function hydra_head_sprite(_spr,_k,_rows,_col,_alpha) {
    if(_rows>=sprite_get_height(_spr)){draw_sprite_ext(_spr,_k.fr,_k.hx,_k.hy,1,1,0,_col,_alpha);return;}
    draw_sprite_part_ext(_spr,_k.fr,0,0,sprite_get_width(_spr),_rows,_k.hx-sprite_get_xoffset(_spr),_k.hy-sprite_get_yoffset(_spr),1,1,_col,_alpha);
}
/// Rings on the water where the necks leave it (pixel layer). The water itself, pool and flood, is drawn with the world
/// in full resolution (hydra_fx_surfaces).
function hydra_pool_draw(_b) {
    var H=_b.hyd,c=hydra_config(),m=array_create(16,0);
    m[0]=1;m[5]=1;m[10]=1;m[15]=1;m[14]=hydra_water_z(H)-.6;w3_camera_set();matrix_set(matrix_world,m);draw_set_circle_precision(64);
    for(var i=0;i<array_length(H.necks);i++) {
        var k=H.necks[i];if(!k.alive)continue;
        var q=frac((H.clock+i*.53)/1.7),r=c.r0+5+28*q;
        draw_set_alpha(.6*(1-q));draw_set_color(make_color_rgb(70,118,116));draw_circle(k.rx,k.ry,r,true);
    }
    draw_set_alpha(1);draw_set_color(c_white);draw_set_circle_precision(24);
}
/// boss_encounter_draw (ObjectController Draw End, after the light): eyes and throats glow in the element of each head.
function hydra_glow_draw(_b) {
    if(!variable_instance_exists(_b,"hyd") || _b.v2_dying)return;
    var H=_b.hyd;
    gpu_set_ztestenable(true);
    for(var i=0;i<array_length(H.necks);i++) {
        var k=H.necks[i];if(!k.alive)continue;
        var spr=k.open ? spr_hydra_glow_open : spr_hydra_glow_closed,ec=element_color(k.el,1),rows=hydra_head_rows(H,k,spr);if(rows<=0)continue;
        w3_up(k.hx,k.hy,true,H.fz-k.hh);
        hydra_head_sprite(spr,k,rows,ec,.9); // eyes and throat in the colour of the element (not lit)
        if(k.open){gpu_set_blendmode(bm_add);hydra_head_sprite(spr,k,rows,ec,.3);gpu_set_blendmode(bm_normal);} // open jaws glow
    }
    gpu_set_ztestenable(false);
    w3_ground();
}

/// w3_camera_follow: focus of the 3D camera. While a hydra lives the camera eases to the point south of its pool, so
/// body, necks and the half circle in front of the pool stay in one picture; after its death it eases back to the hero.
function hydra_focus(_x,_y) {
    if(!variable_global_exists("hydra_cam") || !is_struct(global.hydra_cam))return [_x,_y];
    var C=global.hydra_cam;
    if(C.room!=room){global.hydra_cam=undefined;return [_x,_y];}
    var on=instance_exists(C.owner) && !C.owner.v2_dying,dt=global.game_paused ? 0 : min(delta_time/1000000,.1);
    C.k=clamp(C.k+(on ? dt : -dt)/1.2,0,1);
    if(!on && C.k<=0){global.hydra_cam=undefined;return [_x,_y];}
    var e=C.k*C.k*(3-2*C.k);
    return [lerp(_x,C.x,e),lerp(_y,C.y,e)];
}
/// Test mode and test room: the hero stands in front of the pool and the camera is there at once.
function hydra_test_place(_b) {
    if(!instance_exists(_b) || !variable_instance_exists(_b,"hyd") || !instance_exists(ObjectPlayer))return;
    var H=_b.hyd;
    with(ObjectPlayer){x=H.bx;y=H.by+260;xprevious=x;yprevious=y;}
    if(variable_global_exists("hydra_cam") && is_struct(global.hydra_cam))global.hydra_cam.k=1;
}
