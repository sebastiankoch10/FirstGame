/// Fire vortex of the dragon's magma eruption (user 02.12.2026, screenshot "3 Magmaeruption" with a drawn spiral: "einen
/// Wirbel, mehr Effekte und Pixel auf verschiedenen Ebenen"). Three versions for the user to choose from
/// (global.magma_vortex_style 1-3):
///   1 fire tornado: one funnel per field, widening upward, four thick flame bands winding round it, embers orbiting
///     on it, sparks thrown from its crown, flames drawn inward on the ground;
///   2 flame spirals: several coils that screw upward like springs around the field (the user's sketch), of different
///     size, turning against each other, a flame at each tip, embers circling them;
///   3 maelstrom: the fire on the ground turns into a whirlpool of spiral arms; a column of a few hundred embers with
///     tails rises out of it on three depth layers, flame tongues riding it, ash drifting from its top.
/// Depth in every version: the far half of each turn is drawn first (thin, dark red, faint), then the glowing core, then
/// the near half (thick, bright, white-hot edge, short trails against the turn). The ground under a vortex carries less
/// flame carpet and more glowing crust (hzv_ground_density), so the column stands out. The vortex outlives the hit as a
/// picture: it stands on the field while it burns (the hit circle is unchanged), then lifts off and fades, so the
/// ground reads as safe again. Spawned at the ignition (hz_look_activate), drawn in ObjectController Draw End after the
/// boss hazards. Rotation runs on the vortex's own age (a phase from current_time breaks apart after long sessions).
#macro HZV_LIFT 1.1
function hzv_style() {return variable_global_exists("magma_vortex_style") ? clamp(global.magma_vortex_style,1,3) : 1;}
/// Share of the flame carpet on a field that carries a vortex (the column needs dark ground around it).
function hzv_ground_density() {return hzv_style()==3 ? 0 : .32;} // the maelstrom's arms are its whole carpet
function hzv_list() {if(!variable_global_exists("hz_vortices"))global.hz_vortices=[];return global.hz_vortices;}
function hzv_spawn(_owner,_x,_y,_r,_active,_seed) {
    var L=hzv_list();if(array_length(L)>=24)array_delete(L,0,1);
    array_push(L,{owner:_owner,x:_x,y:_y,r:_r,born:_owner.v2_clock,active:_active,seed:_seed,style:hzv_style()});
}
/// Alpha of a vortex element at a point: never over the dragon's body, faint over the figure (it stays readable, G5).
function hzv_alpha(_x,_y,_a) {
    if(_x>global.hz_brl && _x<global.hz_brr && _y>global.hz_brt && _y<global.hz_brb)return 0;
    if(_x>global.hz_prl-2 && _x<global.hz_prr+2 && _y>global.hz_prt-2 && _y<global.hz_prb+2)return _a*.3;
    return _a;
}
function hzv_px(_x,_y,_s,_col,_a) {vfx_px(_x-floor(_s/2),_y-floor(_s/2),_s,_col,hzv_alpha(_x,_y,_a));}
function hzv_seg(_ax,_ay,_bx,_by,_w,_col,_a) {var a=hzv_alpha((_ax+_bx)*.5,(_ay+_by)*.5,_a);if(a>0)vfx_pixel_line(_ax,_ay,_bx,_by,_w,_col,a);}
/// One segment of a flame band: far side thin and dark, near side thick with a bright core and a white-hot edge.
function hzv_band(_ax,_ay,_bx,_by,_near,_w,_pal,_a,_hot) {
    if(!_near){hzv_seg(_ax,_ay,_bx,_by,max(1,round(_w*.5)),_pal[0],_a*.6);return;}
    hzv_seg(_ax,_ay,_bx,_by,_w+2,_pal[0],_a*.75);hzv_seg(_ax,_ay,_bx,_by,_w,_pal[1],_a*.95);hzv_seg(_ax,_ay,_bx,_by,max(1,round(_w*.45)),_hot ? c_white : _pal[2],_a);
}
/// An ember with a short tail along its path (from the previous point of its orbit).
function hzv_ember(_x,_y,_px,_py,_s,_col,_tail,_a) {hzv_seg(_px,_py,_x,_y,max(1,_s-1),_tail,_a*.45);hzv_px(_x,_y,_s,_col,_a);}
function hzv_draw() {
    var L=hzv_list();if(array_length(L)==0)return;
    hz_act_budget(0); // figure rectangles of this frame
    var v=combat_view_rect(),t=current_time/1000,pal=vfx_palette(1),q=vfx_quality()==0 ? .55 : (vfx_quality()==1 ? .8 : 1);
    for(var i=array_length(L)-1;i>=0;i--) {
        var w=L[i];
        if(!instance_exists(w.owner)){array_delete(L,i,1);continue;}
        var age=w.owner.v2_clock-w.born;if(age>w.active+HZV_LIFT){array_delete(L,i,1);continue;}
        if(w.x<v.left-w.r-60 || w.x>v.right+w.r+60 || w.y<v.top-60 || w.y>v.bottom+300)continue;
        // rise in 0.2 s, burn, then lift off: the foot leaves the ground, the column stretches and fades
        var rise=clamp(age/.2,0,1),lift=clamp((age-w.active)/HZV_LIFT,0,1),fade=(1-lift*lift)*clamp(age/.05,0,1),up=110*lift*lift+30*lift;
        switch(w.style){case 2:hzv_spirals(w,age,t,rise,lift,fade,up,pal,q);break;case 3:hzv_maelstrom(w,age,t,rise,lift,fade,up,pal,q);break;default:hzv_tornado(w,age,t,rise,lift,fade,up,pal,q);}
    }
    draw_set_alpha(1);draw_set_color(c_white);gpu_set_blendmode(bm_normal);
}
/// Flames drawn inward on the ground along spiral arms (while the field burns).
function hzv_ground_swirl(_w,_age,_t,_fade,_pal,_q,_arms,_spin) {
    if(_age>_w.active+.3)return;
    var gk=_fade*clamp(1-(_age-_w.active)/.3,0,1),r=_w.r,n=round(10*_q);
    for(var arm=0;arm<_arms;arm++)for(var s=0;s<n;s++){var u=frac(s/n+_age*.8),rr=r*.94*(1-u),a=_age*_spin+arm*360/_arms+u*250+_w.seed;
        hz_act_flame(_w.x+lengthdir_x(rr,a),_w.y+lengthdir_y(rr*.55,a),(.55+1.2*(1-u))*gk,gk,_pal,u>.8,_t,u+arm*.37);}
}
/// Version 1: a funnel with four thick flame bands, orbiting embers and a crown of sparks.
function hzv_tornado(_w,_age,_t,_rise,_lift,_fade,_up,_pal,_q) {
    var x0=_w.x,y0=_w.y-_up,r=_w.r,H=(120+.45*r)*(.3+.7*_rise)*(1+.3*_lift),sd=_w.seed,spin=_age*330,arms=4,steps=round(64*_q),bend=r*(.16+.1*_lift),bp=_age*2.3+sd;
    hzv_ground_swirl(_w,_age,_t,_fade,_pal,_q,3,200);
    for(var pass=0;pass<2;pass++) {
        if(pass==1){gpu_set_blendmode(bm_add);for(var c=0;c<7;c++){var u=c/6;hz_soft_glow(x0+sin(bp+u*2.2)*bend*u,y0-H*u,lerp(r*.22,r*.7,u)*1.15,_pal[1],_fade*.2*(1-u*.35));}hz_soft_glow(x0,y0-8,r*.75,_pal[2],_fade*.28*(1-_lift));gpu_set_blendmode(bm_normal);}
        // the bands: 2.5 turns from the foot to the crown, a trail of two fainter copies behind each
        for(var arm=0;arm<arms;arm++)for(var tr=2;tr>=0;tr--) {
            var pxa=0,pya=0,dpa=0,ta=1-tr*.38;
            for(var s=0;s<=steps;s++){var u=s/steps,rad=lerp(r*.2,r*.7,power(u,.75)),a=spin-tr*9+u*900+arm*90+sd,dp=lengthdir_y(1,a);
                var px=x0+sin(bp+u*2.2)*bend*u+lengthdir_x(rad,a),py=y0-H*u+lengthdir_y(rad*.36,a);
                if(s>0 && ((dp+dpa)>=0)==(pass==1))hzv_band(pxa,pya,px,py,pass==1,tr==0 ? round(lerp(5,3,u)) : 2,_pal,_fade*ta*(u<.9 ? 1 : (1-u)/.1),u<.18 && tr==0);
                pxa=px;pya=py;dpa=dp;}
        }
        // embers orbiting on the funnel at their own heights and speeds (three sizes: far small, near large)
        for(var j=0;j<round(70*_q);j++){var h=vfx_hash(j,sd+5)*.5+.5,h2=vfx_hash(j,sd+9)*.5+.5,u=frac(h2+_age*(.25+.3*h)),rad=lerp(r*.2,r*.7,power(u,.75))*(1.05+.25*h),a=_age*(380+260*h)+h*360+u*300,dp=lengthdir_y(1,a);
            if((dp>=0)!=(pass==1))continue;
            var bx=x0+sin(bp+u*2.2)*bend*u,px=bx+lengthdir_x(rad,a),py=y0-H*u+lengthdir_y(rad*.36,a),pa=a-14,ppx=bx+lengthdir_x(rad,pa),ppy=y0-H*u+lengthdir_y(rad*.36,pa);
            if(pass==0)hzv_ember(px,py,ppx,ppy,1,_pal[0],_pal[0],_fade*.6);else hzv_ember(px,py,ppx,ppy,h>.7 ? 4 : (h>.35 ? 3 : 2),h>.8 ? c_white : _pal[2],_pal[1],_fade*sin(u*pi)*1.3);}
    }
    // crown: flames on the near rim, sparks thrown out and falling
    var rt=r*.7,ty=y0-H;x0+=sin(bp+2.2)*bend; // the crown sits on the bent top
    for(var j=0;j<round(9*_q);j++){var a=spin+j*40+sd;if(lengthdir_y(1,a)<0)continue;hz_act_flame(x0+lengthdir_x(rt,a),ty+lengthdir_y(rt*.36,a),.9*_fade,_fade,_pal,false,_t,j*.13);}
    for(var j=0;j<round(36*_q);j++){var h=vfx_hash(j,sd+7)*.5+.5,p=frac(_age*(.9+.8*h)+h),a=h*360+spin*.4,d=rt*(1+1.1*p),px=x0+lengthdir_x(d,a),py=ty-30*p+70*p*p+lengthdir_y(d*.36,a);
        hzv_ember(px,py,px-lengthdir_x(6,a),py+4,h>.7 ? 3 : 2,p<.4 ? _pal[2] : _pal[1],_pal[0],_fade*(1-p));}
}
/// Version 2: coils screwing upward around the field (the user's sketch), near ones larger and brighter.
function hzv_spirals(_w,_age,_t,_rise,_lift,_fade,_up,_pal,_q) {
    var r=_w.r,sd=_w.seed,count=6,coils=[];
    for(var c=0;c<count;c++){var h=vfx_hash(c,sd+3)*.5+.5,a=c*60+h*25+sd,d=r*(.42+.4*h);
        array_push(coils,{x:_w.x+lengthdir_x(d,a),y:_w.y+lengthdir_y(d*.55,a)-_up,h:h,dir:(c mod 2)==0 ? 1 : -1,hc:(95+75*h)*(.25+.75*_rise)*(1+.3*_lift),rc:10+9*h,turns:3+1.5*h,delay:h*.12});}
    array_sort(coils,function(a,b){return a.y-b.y;}); // far coils first, so nearer ones overlap them
    gpu_set_blendmode(bm_add);for(var c=0;c<count;c++){var o=coils[c];hz_soft_glow(o.x,o.y-o.hc*.45,o.rc*3.4,_pal[1],_fade*.22);hz_soft_glow(o.x,o.y-4,o.rc*2.2,_pal[2],_fade*.2*(1-_lift));}gpu_set_blendmode(bm_normal);
    for(var c=0;c<count;c++) {
        var o=coils[c],steps=round(90*_q),om=(420+260*o.h)*o.dir,near=o.y>_w.y-_up,grow=clamp((_age-o.delay)/.25,0,1);if(grow<=0)continue;
        for(var pass=0;pass<2;pass++)for(var tr=2;tr>=0;tr--){var pxa=0,pya=0,dpa=0,ta=1-tr*.38;
            for(var s=0;s<=steps;s++) {
                var u=s/steps*grow,a=u*o.turns*360+_age*om-tr*10*o.dir+o.h*360,rad=o.rc*(1+.45*u),sw=sin(u*3.1+_age*2.4+o.h*9)*7*u,dp=lengthdir_y(1,a);
                var px=o.x+lengthdir_x(rad,a)+sw,py=o.y-o.hc*u+lengthdir_y(rad*.36,a),al=_fade*ta*(u<.85 ? 1 : (1-u)/.15);
                if(s>0 && ((dp+dpa)>=0)==(pass==1))hzv_band(pxa,pya,px,py,pass==1,tr==0 ? (near ? 4 : 3) : 2,_pal,al,u<.2 && tr==0);
                pxa=px;pya=py;dpa=dp;
            }}
        // a flame at the tip, embers circling the coil
        hz_act_flame(o.x+sin(3.1+_age*2.4+o.h*9)*7,o.y-o.hc*grow,(.6+.5*o.h)*_fade,_fade,_pal,true,_t,o.h);
        for(var j=0;j<round(12*_q);j++){var h=vfx_hash(j,sd+c*11)*.5+.5,p=frac(_age*(.8+h)+h),a=_age*om*1.3+h*360,rr=o.rc*(1.5+1.6*h),px=o.x+lengthdir_x(rr,a),py=o.y-o.hc*(.1+.9*p)+lengthdir_y(rr*.36,a),ppx=o.x+lengthdir_x(rr,a-14*o.dir),ppy=py+3;
            hzv_ember(px,py,ppx,ppy,h>.7 ? 3 : 2,lengthdir_y(1,a)>0 ? _pal[2] : _pal[0],_pal[0],_fade*sin(p*pi));}
    }
}
/// Version 3: a whirlpool of flames on the ground, a rising column of embers with tails on three depth layers.
function hzv_maelstrom(_w,_age,_t,_rise,_lift,_fade,_up,_pal,_q) {
    var x0=_w.x,y0=_w.y-_up,r=_w.r,sd=_w.seed,H=(130+.4*r)*(.3+.7*_rise)*(1+.3*_lift);
    if(_age<_w.active+.3){gpu_set_blendmode(bm_add);hz_soft_glow(_w.x,_w.y-4,r*.42,_pal[2],_fade*.4);gpu_set_blendmode(bm_normal);}
    hzv_ground_swirl(_w,_age,_t,_fade,_pal,_q,6,150);
    var n=round(380*_q);
    for(var pass=0;pass<2;pass++) {
        if(pass==1){gpu_set_blendmode(bm_add);for(var c=0;c<6;c++){var u=c/5;hz_soft_glow(x0,y0-H*u,r*(.28+.32*u),_pal[1],_fade*.2);}gpu_set_blendmode(bm_normal);}
        for(var i=0;i<n;i++) {
            // each ember climbs a helix: wide at the foot, a waist, wider again at the top
            var h=vfx_hash(i,sd+17)*.5+.5,lyr=h<.4 ? 0 : (h<.75 ? 1 : 2),p=frac(_age*(.5+.22*lyr+.15*h)+vfx_hash(i,sd+19)*.5+.5);
            var rad=r*(.8*power(1-p,1.6)+.12+.32*p*p)*(.85+.3*lyr/2),a=h*720+_age*(250+110*lyr)+p*600,dp=lengthdir_y(1,a);if((dp>=0)!=(pass==1))continue;
            var px=x0+lengthdir_x(rad,a),py=y0-H*power(p,1.1)+lengthdir_y(rad*.38,a),pa=a-12-6*lyr,ppx=x0+lengthdir_x(rad,pa),ppy=y0-H*power(max(0,p-.02),1.1)+lengthdir_y(rad*.38,pa),al=_fade*min(1,sin(p*pi)*1.6);
            if(pass==0)hzv_ember(px,py,ppx,ppy,lyr==2 ? 2 : 1,lyr==0 ? _pal[0] : merge_color(_pal[0],_pal[1],.5),_pal[0],al*.65);
            else hzv_ember(px,py,ppx,ppy,lyr==2 ? 5 : (lyr==1 ? 3 : 2),lyr==2 ? (p<.35 ? c_white : _pal[2]) : (lyr==1 ? _pal[2] : _pal[1]),_pal[0],min(1,al*(.85+.15*lyr)));
        }
        // flame tongues riding the near side of the column
        if(pass==1)for(var j=0;j<round(18*_q);j++){var h=vfx_hash(j,sd+29)*.5+.5,p=frac(_age*(.55+.2*h)+h),rad=r*(.8*power(1-p,1.6)+.12+.32*p*p),a=h*360+_age*330+p*600;if(lengthdir_y(1,a)<.2)continue;
            hz_act_flame(x0+lengthdir_x(rad,a),y0-H*p+lengthdir_y(rad*.38,a),(.7+.6*h)*_fade*sin(p*pi),_fade,_pal,p<.25,_t,h);}
    }
    // ash and smoke leaving the top
    for(var j=0;j<round(30*_q);j++){var h=vfx_hash(j,sd+23)*.5+.5,p=frac(_age*(.35+.3*h)+h),a=h*360+_age*60,d=r*(.35+.9*p);
        hzv_px(x0+lengthdir_x(d,a),y0-H*(.95+.4*p)+lengthdir_y(d*.4,a),h>.6 ? 4 : 3,merge_color(make_color_rgb(58,48,44),_pal[0],.3*(1-p)),_fade*.65*(1-p));}
}
