/// Pixel parts are baked at native size. The two sides use the same anchored joints.
/// True for a painted sprite of a court boss (spr_probe_court_*), remembered per sprite.
function court_painted(_spr) {
    static m={};
    var k=string(_spr);
    if(!variable_struct_exists(m,k))m[$ k]=string_pos("spr_probe_court_",sprite_get_name(_spr))==1;
    return m[$ k];
}
function court_sprite(_spr,_frame,_x,_y,_rot,_alpha,_side=1,_color=c_white){
    if(court_painted(_spr)) { // the painted poses, parts and three-layer pieces (K66 delivery) at half size, filtered
        paint_begin();
        if(sprite_get_number(_spr)==12)probe_court_fx(_spr,_frame,_x,_y,_rot,_alpha,_side,_color);
        else draw_sprite_ext(_spr,_frame,_x,_y,_side*PROBE_K,PROBE_K,_rot,_color,_alpha);
        paint_end();
        return;
    }
    if(_side<0)draw_sprite_ext(_spr,_frame,px_snap(_x),px_snap(_y),-1,1,_rot,_color,_alpha);
    else draw_sprite_ext(_spr,_frame,px_snap(_x),px_snap(_y),1,1,_rot,_color,_alpha);
}
function court_legs(_b,_back,_xx,_yy,_pose,_alpha){
    var C=_b.court,t=_b.v2_clock;
    for(var side=-1;side<=1;side+=2)for(var j=0;j<2;j++){
        var k=j+(_back ? 0 : 2),cycle=C.walk+(k mod 2)*pi+side*pi*.5;
        var step_amp=clamp(_b.v2_move_speed/88,0,1),high=step_amp*max(0,sin(cycle));
        var lift=(_pose==1 && k>=2 ? 18 : 0)+high*14+sin(t*3+k)*2;
        if(C.cast==2 && k==3){
            var ahead=C.warn+(side<0 ? 0 : .74)-(t-C.start);
            if(ahead>0 && ahead<.78)lift+=29*sin(pi*ahead/.78);
        }
        var rootx=_xx+side*(24-4*k),rooty=_yy-57+k*4;
        var ang=[42,22,32,55][k]+lift*.7,reach=cos(cycle)*6*step_amp;
        var kx=rootx+side*lengthdir_x(64,ang),ky=rooty+lengthdir_y(64,ang);
        var lower=[46,32,17,5][k]+lift*.65+reach;
        var ex=kx+side*dsin(lower)*47,ey=ky+dcos(lower)*47;
        court_sprite(C.parts,1,(rootx+kx)*.5,(rooty+ky)*.5,side*(90+ang),_alpha,side);
        court_sprite(C.parts,0,ex-side*7,ey+1,side*lower,_alpha,side);
    }
}
function court_draw_actor(_b){
    var C=_b.court,kind=_b.v2_kind,t=_b.v2_clock,age=_b.v2_state_age;
    var dying=_b.v2_dying,fall=dying ? clamp(age/1.5,0,1) : 0,alpha=1-fall*fall;
    var winding=_b.boss_state=="windup",firing=_b.boss_state=="active";
    var p=winding ? clamp(age/_b.v2_warning,0,1) : 0;
    var pose=dying ? 3 : (_b.boss_state=="transition" ? 2 : (winding ? (p<.58 ? 1 : 2) : (firing ? 3 : 0)));
    var pulse=sin(t*2.7),lift=C.hop+p*9+4*pulse,xx=_b.x,yy=_b.y-lift+fall*28;
    var roll=sin(t*2)*2+C.face*(p*6-fall*32);
    if(kind=="silk"){
        yy-=23;
        if(C.cast==7 && C.hop>0){
            for(var i=0;i<16;i++)court_sprite(C.fx,3,xx+sin(t*3+i*.2)*2,yy-102-i*10,0,alpha*min(1,C.hop/25));
        }
        court_legs(_b,true,xx,yy,pose,alpha);
    }else if(kind=="glass"){
        yy-=14;
        court_sprite(C.parts,0,xx,yy-132,t*19,alpha);
        for(var s=-1;s<=1;s+=2)for(var i=0;i<5;i++){
            var a=37-i*22+sin(t*2.3+i*.7)*4+p*16,dist=100+(i mod 2)*22+p*35+fall*96;
            court_sprite(C.parts,i mod 2 ? 3 : 1,xx+s*lengthdir_x(dist,a),yy-88+lengthdir_y(dist,a),s*(90+a),alpha,s);
        }
    }else if(kind=="grave"){
        yy-=10;
        court_sprite(C.parts,0,xx,yy-75,-t*16,alpha);
        for(var i=0;i<3;i++){
            var a=t*57+120*i;
            court_sprite(C.parts,2,xx+lengthdir_x(94,a),yy-75+lengthdir_y(94,a),a,alpha);
        }
    }else if(kind=="ash"){
        yy-=6;
        if(C.run)pose=floor((t-C.start)*7) mod 4;
        var sway=sin(t*4.4)*14;
        court_sprite(C.parts,0,xx-C.face*54,yy-106+sway*.5,-C.face*(47+sway),alpha*.88,C.face);
    }else{
        yy-=6;pose=floor(t*(winding ? 5 : 2.4)) mod 4;
        var beat=t-C.start,lead=C.lead,last=C.last_lead;
        if(C.cast==9 && beat>C.warn+.6){
            var voice=beat<C.warn+1.9 ? 1 : 2;
            lead=voice;last=voice-1;beat-=C.warn+(voice==1 ? .6 : 1.9);
        }
        var f=clamp(beat*2.8,0,1);
        for(var j=0;j<3;j++){
            var u=(j-last+4) mod 3-1,v=(j-lead+4) mod 3-1,dx=lerp(u,v,f);
            var mx=xx+dx*(94+p*24),my=yy-137+abs(dx)*42+sin(t*3+j)*5-26*sin(pi*f)*(v==0 ? 1 : -1);
            court_sprite(C.parts,3,(mx+xx)*.5,yy-85,dx*77+p*14,alpha);
            court_sprite(C.parts,j,mx,my,-dx*17+sin(t*3)*6,alpha);
        }
    }
    court_sprite(C.body,variable_struct_exists(C,"painted") ? probe_court_frame(C,pose,t,(kind=="ash" && C.run) ? (t-C.start)*14 : -1) : pose,xx,yy,roll,alpha,C.face,_b.hurt_flash_timer>0 ? make_color_rgb(255,172,168) : c_white);
    if(kind=="silk")court_legs(_b,false,xx,yy,pose,alpha);
    if(kind=="ash")for(var i=0;i<3;i++){
        var a=t*112+i*120;
        court_sprite(C.parts,2,xx+lengthdir_x(75,a),yy-53+lengthdir_y(24,a),a,alpha);
    }
}
function court_draw_anchors(_b){
    if(_b.v2_kind!="silk" || _b.v2_dying)return;
    var C=_b.court;
    for(var i=0;i<array_length(C.anchors);i++){
        var q=C.anchors[i],up=w3_fx_up(q[0],q[1]);
        court_sprite(C.parts,2,q[0],q[1]-38,6*sin(_b.v2_clock*2+i),.96);
        w3_fx_end(up);
    }
}
/// Ground effects use the hazard geometry, never a separate timer or a UI marker.
function court_draw_hazard(_h,_pass){
    var active=_h.age>=_h.warning,remaining=_h.warning-_h.age;
    if((_pass==1 && active) || (_pass==2 && !active) || remaining>_h.lead || remaining<=-_h.active)return;
    var C=_h.owner.court,g=_h.g,style=_h.court_fx;
    var t=_h.age,p=clamp(1-remaining/max(.01,_h.lead),0,1),alpha=active ? 1 : .26+.46*p;
    var frame=style=="thread" ? 3 : (style=="fang" ? 0 : (C.def.id=="ash" ? 1 : (C.def.id=="glass" ? 3 : 2)));
    var fx=C.fx,hot=style_ramp(_h.court_el,1)[1];
    if(g.shape=="line"){
        var len=g.radius,ux=dcos(g.angle),uy=-dsin(g.angle);
        if(style=="ash" && !active){
            len*=clamp((t-_h.trace_start)/_h.trace_duration,0,1);
            if(len<1)return;
        }
        var silk=style=="thread",glass=C.def.id=="glass",n=ceil(len/(silk ? 9 : 13));
        var gold=C.def.id=="masks";
        var layers=max(1,ceil(g.width/(glass ? 10 : (gold ? 12 : 19))));
        var delay=glass && !active ? 1-p : 0;
        for(var i=0;i<n;i++){
            var u=(i+.5)/n,sag=silk ? (1-p)*sin(pi*u*4)*17 : 0;
            if(glass && !active && (i mod 4)*.17<delay-.46)continue;
            var xx=g.x+len*ux*u-uy*sag,yy=g.y+len*uy*u+ux*sag;
            for(var j=0;j<layers;j++){
                var spread=((j+.5)/layers-.5)*g.width;
                var angle=g.angle+90+(silk ? 0 : sin(i+t*13)*10)+(glass && j mod 2 ? 180 : 0);
                var tint=(style=="ash" && !active) ? make_color_rgb(144,148,148) : c_white;
                court_sprite(fx,frame,xx-uy*spread,yy+ux*spread,angle,alpha,1,tint);
            }
            if(!gold && active && i mod 3==floor(t*18) mod 3)court_sprite(fx,frame,xx,yy,g.angle+90,.62,1,hot);
            if(style=="ash" && !active && i mod 3==0)
                court_sprite(fx,3,xx,yy-5-5*sin(t*5+i),16*sin(i),p*p*.9);
        }
        if(gold && active){
            gpu_set_blendmode(bm_add);
            for(var i=0;i<n;i++){
                var d=(i+.5)*len/n;
                court_sprite(fx,0,g.x+ux*d,g.y+uy*d,g.angle+90,.74);
            }
            gpu_set_blendmode(bm_normal);
        }
        // Loose ends recoil along the surviving thread, never across the opening.
        if(silk)for(var j=0;j<2;j++){
            var key=j==0 ? "snap_start" : "snap_end";
            if(!variable_struct_exists(_h,key))continue;
            var age=_h.owner.v2_clock-_h[$ key],f=clamp(age/.48,0,1);
            if(f>=1)continue;
            for(var k=0;k<4;k++){
                var d=min(len,k*8+32*f),off=sin(f*pi*2+k*.5)*7*(1-f);
                if(j==1)d=len-d;
                court_sprite(fx,frame,g.x+ux*d-uy*off,g.y+uy*d+ux*off,g.angle,1-f);
            }
        }
        return;
    }
    if(style=="moon" || style=="pendulum"){
        if(active || !variable_struct_exists(_h,"release"))court_sprite(C.parts,style=="moon" ? 1 : 2,g.x,g.y,t*74,alpha);
        if(!active && _h.travel==2){
            for(var i=1;i<=5;i++)court_sprite(fx,frame,lerp(g.x,_h.rx,i*.08*p),lerp(g.y,_h.ry,i*.08*p),i*32,alpha*.65);
        }
        return;
    }
    var ring=g.shape=="ring",gap=ring ? _h.gap_width : 0,inner=ring ? g.inner : 0;
    var base=ring ? _h.gap_angle+_h.rotate_speed*max(0,t-_h.warning)+gap*.5 : t*37;
    var layers=max(1,ceil((g.radius-inner)/16));
    for(var j=0;j<layers;j++){
        var r=inner+(g.radius-inner)*(j+.5)/layers,n=ceil((360-gap)*pi/180*r/14);
        // Empty centers are reserved for actual rings. Later impacts have a faint, filled core.
        if(!active && ring && j>0 && j<layers-1 && j mod 2==1)continue;
        for(var i=0;i<n;i++){
            var a=base+(i+.5)*(360-gap)/n;
            var xx=g.x+lengthdir_x(r,a),yy=g.y+lengthdir_y(r,a);
            var rim=j==layers-1 || (ring && j==0);
            var opacity=rim ? (active ? 1 : .42+.5*p) : (active ? .85 : .14+.38*p);
            court_sprite(fx,frame,xx,yy,a+90+12*sin(i+t*9),opacity);
            if(active && rim && i mod 2==0)court_sprite(fx,frame,xx,yy,a+90,.54,1,hot);
        }
    }
    if(!ring){
        var part=style=="crater" ? 1 : (style=="shard" ? 3 : 2);
        court_sprite(C.parts,part,g.x,g.y-(1-p)*82,t*80,alpha);
    }
}
