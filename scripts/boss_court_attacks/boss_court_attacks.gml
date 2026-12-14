/// All attack shapes are native bv2 hazards. Only the choreography, materials and movement vary.
function court_mark(_b,_h,_style){
    if(_h.expired)return _h;
    var C=_b.court;
    _h.court_fx=_style;_h.court_el=C.def.el;_h.hit_once=true;_h.court_n=C.cast;
    _h.lead=min(C.warn,_h.warning);_h.travel=0;_h.cue=C.cue;
    return _h;
}
function court_line(_b,_x,_y,_ex,_ey,_w,_delay,_life,_style="lane"){
    return court_mark(_b,bv2_line(_b,_b.v2_profile.key,_x,_y,_ex,_ey,_w,_delay,_life,_b.court.dmg),_style);
}
function court_ray(_b,_x,_y,_ang,_len,_w,_delay,_life,_turn=0){
    var h=court_line(_b,_x,_y,_x+lengthdir_x(_len,_ang),_y+lengthdir_y(_len,_ang),_w,_delay,_life);
    if(_turn!=0){h.sweep_from=_ang;h.sweep_to=_ang+_turn;}
    return h;
}
function court_zone(_b,_x,_y,_r,_delay,_life,_style="bloom"){
    return court_mark(_b,bv2_zone(_b,_b.v2_profile.key,_x,_y,_r,_delay,_life,_b.court.dmg),_style);
}
function court_ring(_b,_x,_y,_r,_width,_delay,_life,_angle,_gap,_turn=0){
    var h=court_mark(_b,bv2_ring(_b,_b.v2_profile.key,_x,_y,_r,_r-_width,_delay,_life,_b.court.dmg),"ring");
    h.gap_angle=_angle;h.gap_width=_gap;h.rotate_speed=_turn;
    return h;
}
function court_shots(_b,_wait,_num,_delta,_dir,_vel,_curve=0,_at=undefined){
    var C=_b.court;
    array_push(C.flights,{at:C.start+C.warn+_wait,key:_b.v2_profile.key,dmg:C.dmg,count:_num,delta:_delta,dir:_dir,vel:_vel,bend:_curve,
        xx:is_array(_at)?_at[0]:C.ox,yy:is_array(_at)?_at[1]:C.oy-PLAYER_CORE_H});
}
/// Moving centers stay attached to their own picture through holds, overlaps and changes of frame rate.
function court_orbit(_b,_cx,_cy,_rx,_ry,_a,_turn,_r,_delay,_life,_style){
    var h=court_zone(_b,_cx+lengthdir_x(_rx,_a),_cy+lengthdir_y(_ry,_a),_r,_delay,_life,_style);
    h.travel=1;h.cx=_cx;h.cy=_cy;h.rx=_rx;h.ry=_ry;h.a0=_a;h.turn=_turn;
    return h;
}
function court_slide(_b,_x,_y,_tx,_ty,_r,_delay,_life,_style){
    var h=court_zone(_b,_x,_y,_r,_delay,_life,_style);
    h.travel=2;h.cx=_x;h.cy=_y;h.rx=_tx;h.ry=_ty;
    return h;
}
function court_hazard_step(_h){
    if(_h.travel==0)return;
    var p=clamp((_h.age-_h.warning)/_h.active,0,1),g=_h.g;
    if(_h.travel==1){
        var a=_h.a0+_h.turn*p;
        g.x=_h.cx+lengthdir_x(_h.rx,a);g.y=_h.cy+lengthdir_y(_h.ry,a);
    }else{
        if(_h.court_fx=="pendulum")p=.5-.5*dcos(360*p);
        g.x=lerp(_h.cx,_h.rx,p);g.y=lerp(_h.cy,_h.ry,p);
    }
}
function court_impact(_h){
    var C=_h.owner.court;
    if(_h.owner.v2_clock>=C.accent){
        C.accent=_h.owner.v2_clock+.14;
        fg_sfx(_h.court_fx=="thread" ? "w_bow_shot+w_arrow_hit" : _h.cue);
        light_pulse(_h.g.x,_h.g.y,175,style_ramp(_h.court_el,1)[1],.85,.22);
    }
}
/// Split surviving threads in place; both pieces inherit age, hit state and expiry.
function court_tear(_b,_x,_y){
    for(var i=array_length(global.bv2_hazards)-1;i>=0;i--){
        var h=global.bv2_hazards[i];
        if(h.owner!=_b || !variable_struct_exists(h,"court_fx") || h.court_fx!="thread" || h.expired)continue;
        var g=h.g,ux=dcos(g.angle),uy=-dsin(g.angle),dx=_x-g.x,dy=_y-g.y;
        var u=dx*ux+dy*uy,v=abs(dx*uy-dy*ux);
        if(v>100 || u< -80 || u>g.radius+80)continue;
        var lo=clamp(u-98,0,g.radius),hi=clamp(u+98,0,g.radius);
        if(g.radius-hi>2 && array_length(global.bv2_hazards)<128){
            var tail=variable_clone(h);tail.g.x=g.x+ux*hi;tail.g.y=g.y+uy*hi;tail.g.radius=g.radius-hi;
            tail.snap_start=_b.v2_clock;
            array_push(global.bv2_hazards,tail);
        }
        if(lo<=2)array_delete(global.bv2_hazards,i,1);
        else {g.radius=lo;h.snap_end=_b.v2_clock;}
    }
}
function court_motion(_b,_c,_t){
    var p=clamp(_t/_c.duration,0,1);
    if(_c.drop){
        var u=clamp((p-.38)/.62,0,1);
        _c.hop=sin(pi*u)*118;
        _b.x=lerp(_c.ox,_c.land[0],u);_b.y=lerp(_c.oy,_c.land[1],u);
        if(p>=1){court_tear(_b,_b.x,_b.y);_c.hop=0;}
    }else{
        var path=_c.path,n=array_length(path)-1,j=min(n-1,floor(p*n)),f=p*n-j;
        var xx=lerp(path[j][0],path[j+1][0],f),yy=lerp(path[j][1],path[j+1][1],f);
        if(!w3_on() || !w3_blocked(xx,yy,_b.body_radius)){_b.x=xx;_b.y=yy;}
    }
    if(p>=1)_c.run=false;
}
function court_thread(_b,_x,_y,_ex,_ey,_delay,_life){
    return court_line(_b,_x,_y,_ex,_ey,18,_delay,_life,"thread");
}
function court_silk(_b,_c,_n){
    var A=court_anchors(_b),xx=_c.tx,yy=_c.ty,w=_c.warn,ox=_c.ox,oy=_c.oy,a=_c.dir;
    switch(_n){
        case 1:
            var u=yy<(A[0][1]+A[2][1])*.5 ? 0 : 3,v=u==0 ? 2 : 1;
            court_thread(_b,A[u][0],A[u][1],A[v][0],A[v][1],w,8);break;
        case 2:
            for(var i=0;i<2;i++){
                var side=i==0 ? -1 : 1;
                court_line(_b,ox+side*42,oy,xx+side*34,yy,40,w+i*.74,.28,"fang");
            }break;
        case 3:
            _c.run=true;_c.drop=true;_c.duration=w;_c.land=court_destination(_b,xx,yy);
            if(_c.opening){
                _c.opening=false;
                court_thread(_b,_c.land[0]-260,_c.land[1],_c.land[0]+260,_c.land[1],w,3);
            }
            court_zone(_b,_c.land[0],_c.land[1],92,w,.42,"silk");break;
        case 4:
            court_shots(_b,0,7,17,a,220);court_shots(_b,.7,6,17,a,220);break;
        case 5:case 9:
            var num=_n==5 ? 3 : 5;
            for(var i=0;i<num;i++){
                var y0=yy+(i-(num-1)*.5)*105,gap=xx+(i mod 2==0 ? -65 : 65),delay=w+i*.46;
                if(_n==9 && i>=3)gap=xx+(i==3 ? 15 : -55);
                var life=_n==9 ? 3.8-i*.36 : 3.1-i*.4;
                court_thread(_b,xx-470,y0,gap-72,y0,delay,life);
                court_thread(_b,gap+72,y0,xx+470,y0,delay,life);
            }break;
        case 6:
            _c.path=[[ox,oy]];
            for(var i=1;i<=8;i++){
                var q=a+180+100*i/8,r=min(206,point_distance(ox,oy,xx,yy));
                array_push(_c.path,court_destination(_b,xx+lengthdir_x(r,q),yy+lengthdir_y(r,q)));
            }
            var endpt=_c.path[8];array_push(_c.path,[ox,oy]);_c.run=true;_c.duration=w*9/8;
            court_line(_b,endpt[0],endpt[1],ox,oy,32,w,.36,"thread");break;
        case 7:
            for(var i=0;i<2;i++){
                var src=A[i*2],dir=point_direction(src[0],src[1],xx,yy);
                court_slide(_b,xx-lengthdir_x(200,dir),yy-lengthdir_y(200,dir),xx+lengthdir_x(200,dir),yy+lengthdir_y(200,dir),32,w+i*.9,2.1,"pendulum");
            }break;
        case 8:court_ring(_b,ox,oy,221,104,w,1.65,a+120,110,110);break;
    }
}
/// Stained glass: shutters alternate, reflect and rotate. No hidden second beam in the safe lane.
function court_glass(_b,_c,_n){
    var xx=_c.tx,yy=_c.ty,w=_c.warn,ox=_c.ox,oy=_c.oy,a=_c.dir;
    switch(_n){
        case 1:for(var i=-1;i<=1;i++)court_ray(_b,ox,oy,a+36*i,1060,28,w,.55);break;
        case 2:
            for(var i=-1;i<=1;i+=2)court_shots(_b,(i+1)*.27,5,16,a-12*i,205,13*i,[ox+i*85,oy-38]);break;
        case 3:case 7:
            var count=_n==3 ? 6 : 8;
            for(var i=0;i<count;i++){
                var d=a+360*i/count;
                court_ray(_b,ox+lengthdir_x(97,d),oy+lengthdir_y(97,d),d,_n==3 ? 245 : 510,23,w,_n==3 ? 1.7 : 2.2,_n==3 ? 0 : -38);
            }break;
        case 4:
            court_line(_b,ox,oy,xx,yy,27,w,.55);
            for(var i=-1;i<=1;i+=2)court_ray(_b,xx,yy,a+48*i,560,26,w+.66,.71);break;
        case 5:
            for(var i=0;i<7;i++){
                var d=i*60+a,r=i==0 ? 0 : 168;
                court_zone(_b,xx+lengthdir_x(r,d),yy+lengthdir_y(r,d),54,w+i*.22,.44,"shard");
            }break;
        case 6:
            for(var i=-1;i<=1;i+=2)court_ray(_b,xx+i*315,yy-210,270+i*41,720,33,w,2,-i*70);break;
        case 8:case 9:
            for(var k=0;k<(_n==8 ? 2 : 3);k++)for(var i=-4;i<=4;i++){
                if(i==[1,-1,0][k])continue;
                var dx=xx+i*106,dy=yy+i*106;
                if(k==1 && _n==9)court_line(_b,xx-555,dy,xx+555,dy,47,w+k*.98,.57);
                else court_line(_b,dx,yy-490,dx,yy+490,47,w+k*.98,.57);
            }break;
    }
}
/// Stone moons: a launch starts at the end of the actual orbit, even in a combined cast.
function court_grave(_b,_c,_n){
    var xx=_c.tx,yy=_c.ty,w=_c.warn,ox=_c.ox,oy=_c.oy,a=_c.dir;
    switch(_n){
        case 1:case 6:case 9:
            var count=_n==1 ? 1 : (_n==6 ? 2 : 3);
            for(var i=0;i<count;i++){
                var q=a+120*i,rx=i==1 ? 148 : 258,ry=i==1 ? 235 : 148,turn=i==1 ? -300 : 300;
                court_orbit(_b,ox,oy,rx,ry,q,turn,34,w,3.35,"moon");
                if(_n==9){
                    var sx=ox+lengthdir_x(rx,q+turn),sy=oy+lengthdir_y(ry,q+turn),d=point_direction(sx,sy,xx,yy);
                    var launch=court_slide(_b,sx,sy,sx+lengthdir_x(730,d),sy+lengthdir_y(730,d),34,w+3.35,1.9,"moon");
                    launch.release=true;
                }
            }break;
        case 2:
            var sx=ox+lengthdir_x(118,a+90),sy=oy+lengthdir_y(118,a+90),d=point_direction(sx,sy,xx,yy);
            court_slide(_b,sx,sy,sx+lengthdir_x(840,d),sy+lengthdir_y(840,d),34,w,2.4,"moon");break;
        case 3:
            for(var i=0;i<3;i++)court_shots(_b,i*.42,9,40,a+14*i,192,9);break;
        case 4:
            court_ray(_b,ox,oy,a-35,850,28,w,2.3,88);
            court_ray(_b,ox,oy,a+145,850,28,w,2.3,88);break;
        case 5:
            court_zone(_b,xx,yy,94,w,.42,"crater");
            court_ring(_b,xx,yy,232,60,w+.81,.72,a,80);break;
        case 7:
            var h=court_ring(_b,xx,yy,366,44,w,2.1,a,100,-25);
            h.expand_from=366;h.expand_to=80;h.ring_width=44;
            court_zone(_b,xx,yy,69,w+1.07,.52,"crater");break;
        case 8:
            for(var i=-3;i<=4;i++)court_zone(_b,xx+lengthdir_x(84*i,a),yy+lengthdir_y(84*i,a),53,w+(i+3)*.29,.49,"crater");break;
    }
}
/// The bridal train ignites where the dancer has actually stepped. A blocked turn shortens the dance.
function court_dance(_b,_c,_mode){
    var path=[[_b.x,_b.y]],n=_mode==1 ? 1 : (_mode==5 ? 3 : 12);
    for(var i=1;i<=n;i++){
        var t=i/n,a=_c.dir+(_mode==5 ? (i mod 2==0 ? 95 : -75) : 360*t);
        var xx=_c.tx+lengthdir_x(165,a),yy=_c.ty+lengthdir_y(126,a);
        if(_mode==1){xx=_c.tx;yy=_c.ty;}
        var pos=court_destination(_b,xx,yy),prev=path[i-1];
        var len=point_distance(prev[0],prev[1],pos[0],pos[1]);
        if(w3_on())for(var j=1;j<=ceil(len/18);j++){
            var f=min(1,j*18/max(1,len));
            if(w3_blocked(lerp(prev[0],pos[0],f),lerp(prev[1],pos[1],f),_b.body_radius)){
                f=max(0,(j-1)*18/max(1,len));pos=[lerp(prev[0],pos[0],f),lerp(prev[1],pos[1],f)];break;
            }
        }
        array_push(path,pos);
        var h=court_line(_b,prev[0],prev[1],pos[0],pos[1],32,_c.warn+(i-1)*.17,1.05,"ash");
        h.trace_start=(i-1)*_c.warn*.78/n;h.trace_duration=_c.warn*.78/n;
    }
    _c.path=path;_c.run=true;_c.duration=_c.warn*.78;
}
function court_ash(_b,_c,_n){
    var xx=_c.tx,yy=_c.ty,w=_c.warn,ox=_c.ox,oy=_c.oy,a=_c.dir;
    switch(_n){
        case 1:case 5:case 9:court_dance(_b,_c,_n);break;
        case 2:
            court_ring(_b,ox,oy,213,76,w,1.7,a+60,108,115);break;
        case 3:
            for(var i=-1;i<=1;i+=2)court_shots(_b,(i+1)*.27,6,24,a,191,i*27);break;
        case 4:
            for(var i=-1;i<=1;i++){
                var sx=ox+lengthdir_x(i*115,a+90),sy=oy+lengthdir_y(i*115,a+90);
                court_ray(_b,sx,sy,a,905,43,w+abs(i)*.78,1.1);
            }break;
        case 6:
            for(var i=0;i<8;i++){
                var r=i*34,d=a+137*i;
                court_zone(_b,xx+lengthdir_x(r,d),yy+lengthdir_y(r,d),52,w+i*.26,.58,"rose");
            }break;
        case 7:
            court_zone(_b,xx,yy,78,w,.41,"rose");
            court_ring(_b,xx,yy,188,77,w+.8,.65,a+90,96);
            court_zone(_b,xx,yy,78,w+1.65,.4,"rose");break;
        case 8:
            for(var i=0;i<2;i++)court_ray(_b,ox,oy,a+180*i-55,490,32,w,2.8,158);break;
    }
}
/// Each sigil has its own voice (falling tears, straight rays, waves). The leader moves to the collar.
function court_masks(_b,_c,_n){
    var xx=_c.tx,yy=_c.ty,w=_c.warn,ox=_c.ox,oy=_c.oy,a=_c.dir;
    switch(_n){
        case 1:case 9:
            for(var i=-2;i<=2;i++)court_zone(_b,xx+lengthdir_x(96*i,a),yy+lengthdir_y(96*i,a),56,w+(i+2)*.28,.6,"tear");
            if(_n==9){
                for(var i=-1;i<=1;i+=2)court_ray(_b,ox+i*90,oy,a,920,38,w+1.65,.72);
                court_ring(_b,xx,yy,202,70,w+2.9,1.15,a,105,55);
            }break;
        case 2:for(var i=-1;i<=1;i++)court_ray(_b,ox,oy,a+i*27,880,30,w+abs(i)*.39,.46);break;
        case 3:case 6:
            for(var i=0;i<(_n==3 ? 1 : 2);i++){
                var h=court_ring(_b,ox,oy,112,30,w+i*1.12,1.87,a+80-i*132,100);
                h.expand_from=112;h.expand_to=527;h.ring_width=30;
            }break;
        case 4:for(var i=0;i<3;i++)court_shots(_b,i*.38,5,22,a-18+i*18,234,i*6);break;
        case 5:
            for(var i=-3;i<=3;i++)court_line(_b,xx+i*121,yy-480,xx+i*121,yy+480,48,w+(abs(i) mod 2)*.86,1.01);break;
        case 7:
            for(var i=-1;i<=1;i+=2)court_ray(_b,ox+i*95,oy,a+i*43,590,27,w,2,-i*77);break;
        case 8:
            for(var i=0;i<3;i++){
                var d=a+i*120;
                court_zone(_b,xx+lengthdir_x(128,d),yy+lengthdir_y(128,d),87,w+i*.52,.7,"seal");
            }
            court_zone(_b,xx,yy,84,w+1.68,.6,"seal");break;
    }
}
