/// Morning star of the hero in look C (Aschenpilger, K65). The body holds only the grip (Codex delivery 13.12.2026);
/// chain and ball are simulated here and drawn with the figure, filtered like it (paint_begin). Render only: hits,
/// reach and timing stay those of the hero (scripts/master_combat); the ball is pulled through the struck sector and
/// lands on the contact frame of the pose, the spin (hits 4-6) circles it around him. A rope of ALT_LINKS links from the
/// grip ring (alt_grip, measured by tests/tools/characters/import_alternates.py) to the ball, in ground coordinates
/// (x, y, height), Verlet with gravity and floor friction; drawn in the plane of the figure with the floor foreshortened
/// like the 3D camera. Parts north of the figure are drawn before it, the rest after it; while the grip ring is hidden
/// in the pose the first link stays behind it.
#macro ALT_LINKS 5
#macro ALT_LINK_LEN 6      // world units per link: a chain of 30 (the figure stands 84)
#macro ALT_BALL_R 6        // the ball's body over the floor (its spikes reach 11)
#macro ALT_GRAVITY 620     // world units per s^2 (84 units are 1.8 m, so 9.8 m/s^2 is about 460; a little heavier reads better)
#macro ALT_REACH 38        // from the hip to the ball in a swing: arm and chain
/// Grip ring of the current body frame in ground coordinates [x, y, height, visible] (call in the player).
function alt_flail_grip() {
    var act=visual_alt_action,dir=visual_alt_dir,fr=visual_frame_index,m=visual_mirror;
    if(hp<=0){var d=player_drawn_direction(player_visual_direction(facing_direction));act="death";dir=d.dir;m=d.mirror;fr=min(7,floor((current_time-death_time)/120));}
    var a=alt_grip(act,dir,fr);if(is_undefined(a))a=[-24,-92,0];
    var k=ALT_SCALE*player_scale,o=player_step_ox(visual_sprite_index,fr); // K77: walk/run frames stand on the body
    return [x+(a[0]+o)*k*m,y,-a[1]*k+jump_height,a[2]];
}
function alt_flail_reset() {
    var g=alt_flail_grip(),n=ALT_LINKS+1;
    flail={px:array_create(n,g[0]),py:array_create(n,g[1]),pz:array_create(n,0),qx:array_create(n,g[0]),qy:array_create(n,g[1]),qz:array_create(n,0),roll:0,vis:g[3],side:1};
    for(var i=0;i<n;i++){var h=max(i==n-1 ? ALT_BALL_R : 1,g[2]-i*ALT_LINK_LEN);flail.py[i]=g[1]+i*.5;flail.qy[i]=flail.py[i];flail.pz[i]=h;flail.qz[i]=h;}
}
/// Where the swing pulls the ball now: [x, y, height, pull per second], or undefined (the ball only hangs and drags).
/// Single hits (1-3, 7-9): from behind his shoulder (wind-up, frames 0-2) through the attack direction (blow, frame 3)
/// into the follow-through, alternating sides; the spin: round and round at hip height.
function alt_flail_drive() {
    if(hp<=0 || attack_timer<=0 || visual_hit<=0)return undefined;
    var n=max(1,sprite_get_number(visual_sprite_index)),u=clamp(visual_frame_index/n,0,1),a=attack_direction;
    if(visual_hit>=4 && visual_hit<=6) {
        var t=(attack_duration-attack_timer)/max(1,attack_duration);
        var ang=a+flail.side*(-180+360*t);
        return [x+lengthdir_x(ALT_REACH+4,ang),y+lengthdir_y(ALT_REACH+4,ang),24,22];
    }
    var c=max(1,alt_contact(visual_actor,visual_alt_action)),uc=(c+.5)/n,ang,h,k;
    if(u<uc){var q=u/uc;q=q*q*(3-2*q);ang=a+flail.side*lerp(-150,0,q);h=lerp(46,14,q);k=lerp(10,26,q);}
    else{var q=(u-uc)/max(.01,1-uc);ang=a+flail.side*lerp(0,55,q);h=ALT_BALL_R;k=lerp(18,3,q);}
    return [x+lengthdir_x(ALT_REACH,ang),y+lengthdir_y(ALT_REACH,ang),h,k];
}
/// ObjectPlayer Step, after the body frame is chosen.
function alt_flail_step() {
    if(!variable_instance_exists(id,"flail") || !is_struct(flail))alt_flail_reset();
    var F=flail,n=ALT_LINKS+1,g=alt_flail_grip(),dt=clamp(delta_time/1000000,0,.05);
    if(!variable_instance_exists(id,"flail_hit"))flail_hit=0;
    if(attack_hit!=flail_hit && attack_timer>0){flail_hit=attack_hit;F.side=-F.side;} // each new hit swings from the other side
    if(attack_timer<=0)flail_hit=0;
    F.vis=g[3];
    if(point_distance(F.px[n-1],F.py[n-1],g[0],g[1])>ALT_LINKS*ALT_LINK_LEN*3){alt_flail_reset();return;} // a jump of the figure: hang it again
    if(dt<=0)return;
    var drive=alt_flail_drive(),sub=2,h=dt/sub,g2=ALT_GRAVITY*h*h;
    for(var s=0;s<sub;s++) {
        for(var i=1;i<n;i++) {
            var fh=i==n-1 ? ALT_BALL_R : 1,damp=F.pz[i]<=fh+.5 ? .8 : .995; // floor friction
            var vx=(F.px[i]-F.qx[i])*damp,vy=(F.py[i]-F.qy[i])*damp,vz=(F.pz[i]-F.qz[i])*.995;
            F.qx[i]=F.px[i];F.qy[i]=F.py[i];F.qz[i]=F.pz[i];
            F.px[i]+=vx;F.py[i]+=vy;F.pz[i]+=vz-g2;
        }
        if(is_array(drive)){var b=n-1,bk=1-exp(-drive[3]*h);F.px[b]+=(drive[0]-F.px[b])*bk;F.py[b]+=(drive[1]-F.py[b])*bk;F.pz[b]+=(drive[2]-F.pz[b])*bk;}
        F.px[0]=g[0];F.py[0]=g[1];F.pz[0]=g[2];F.qx[0]=g[0];F.qy[0]=g[1];F.qz[0]=g[2];
        repeat(6) {
            for(var i=0;i<n-1;i++) {
                var dx=F.px[i+1]-F.px[i],dy=F.py[i+1]-F.py[i],dz=F.pz[i+1]-F.pz[i],d=sqrt(dx*dx+dy*dy+dz*dz);
                if(d<=ALT_LINK_LEN)continue; // a chain: only too long is corrected, it may hang slack
                var e=(d-ALT_LINK_LEN)/d,wa=i==0 ? 0 : (i+1==n-1 ? .8 : .5),wb=1-wa; // the heavy ball moves least
                F.px[i]+=dx*e*wa;F.py[i]+=dy*e*wa;F.pz[i]+=dz*e*wa;
                F.px[i+1]-=dx*e*wb;F.py[i+1]-=dy*e*wb;F.pz[i+1]-=dz*e*wb;
            }
            for(var i=1;i<n;i++){var fh=i==n-1 ? ALT_BALL_R : 1;if(F.pz[i]<fh)F.pz[i]=fh;}
        }
    }
    var b=n-1;F.roll+=point_distance(F.px[b],F.py[b],F.qx[b],F.qy[b])*sub/(pi*2*ALT_BALL_R)*8; // frames of the rolling ball
}
/// Draws the parts north of the figure (_front false) or the rest (true), in the plane of the figure (call in the
/// player, inside its billboard, ObjectPlayer Draw).
function alt_flail_draw(_front) {
    if(!variable_instance_exists(id,"flail") || !is_struct(flail))return;
    var F=flail,n=ALT_LINKS+1,gk=w3_on() ? dsin(W3_PITCH) : 1,k=ALT_SCALE*player_scale;
    var lf=spr_alt_flail_link_flat,le=spr_alt_flail_link_edge,bs=spr_alt_flail_ball;
    for(var i=0;i<n-1;i++) {
        var my=(F.py[i]+F.py[i+1])*.5,front=my>=y-1;
        if(i==0 && !F.vis)front=false; // the grip ring is hidden in this pose: the chain leaves behind the body
        if(front!=_front)continue;
        var x0=F.px[i],y0=y+(F.py[i]-y)*gk-F.pz[i],x1=F.px[i+1],y1=y+(F.py[i+1]-y)*gk-F.pz[i+1];
        draw_sprite_ext((i mod 2)==0 ? lf : le,0,(x0+x1)*.5,(y0+y1)*.5,k,k,point_direction(x0,y0,x1,y1),c_white,1);
    }
    var b=n-1;
    if((F.py[b]>=y-1)==_front)draw_sprite_ext(bs,floor(F.roll) mod sprite_get_number(bs),F.px[b],y+(F.py[b]-y)*gk-F.pz[b],k,k,0,c_white,1);
}
