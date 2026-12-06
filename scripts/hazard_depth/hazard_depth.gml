/// Depth effects of the dragon's attacks (user 02.12.2026: "so stelle ich mir das bei allen Sachen vor ... wenn ich sage,
/// dass ich was 3D will, mit mehr Ebenen, meine ich sowas"; reference: the fire tornado of the magma eruption).
/// Every effect here is built in depth instead of one flat layer: a far layer (small, dark, faint, slow), a glowing core
/// and a near layer (large, bright, white-hot edge, short trails), pixels of several sizes with height above the ground.
/// The hit geometry of every attack stays exactly as it is; these are pictures on top of it.
///   - fire tornado (hzd_tornado): the magma eruption (one per field, lifts off after the hit, hzd_spawn / hzd_draw) and
///     the roaming tornados of the fire whirl in phase 1 (moving hazards "dragon_twister", hzd_twister_*);
///   - earth wave (hzd_earth_wave): the slam's expanding ring as a crest of earth with height, clods and dust, no fire;
///   - flying breath (hzd_breath): the fire arc and the split breath: flames fly through the air on crossing paths.
/// Building blocks (user 02.12.2026: "diesen Effekt will ich fuer ganz viele Attacken ... anpassen mit Farbe, Muster";
/// for now only the dragon): hzd_tornado and hzd_stream take a palette (hzd_palette: fire, wind, void, earth) and
/// options for their pattern. Used by the magma eruption, the roaming tornados, the breath, the closing fire rings
/// (hzd_ring_flow), the falling meteors (hzd_meteor_trail), the burning cells of the meteor board (hzd_cell_embers) and
/// the wind and void shots (hzd_bullet_fx).
/// Rotation and motion run on the effect's own age (a phase from current_time breaks apart after long sessions).
#macro HZD_LIFT 1.1
/// Colours of a building block: [deep, mid, bright].
function hzd_palette(_name) {
    switch(_name) {
        case "wind":return [make_color_rgb(38,104,112),make_color_rgb(130,225,211),make_color_rgb(228,255,250)];
        case "void":return style_pal3(4,1);
        case "earth":return style_pal3(5,1);
    }
    return style_pal3(1,1); // enemy fire (central colour table, K46)
}
function hzd_list() {if(!variable_global_exists("hz_vortices"))global.hz_vortices=[];return global.hz_vortices;}
/// Share of the flame carpet on a field that carries a tornado (the column needs dark ground around it).
function hzd_ground_density() {return .32;}
function hzd_spawn(_owner,_x,_y,_r,_active,_seed) {
    var L=hzd_list();if(array_length(L)>=24)array_delete(L,0,1);
    array_push(L,{owner:_owner,x:_x,y:_y,r:_r,born:_owner.v2_clock,active:_active,seed:_seed});
}
/// Alpha of an element at a point: faint over the figure (it stays readable, Leitbild G5), never over the dragon's body
/// unless the effect leaves the dragon itself (global.hzd_mask_boss false: the breath at the mouth).
function hzd_alpha(_x,_y,_a) {
    if((!variable_global_exists("hzd_mask_boss") || global.hzd_mask_boss) && _x>global.hz_brl && _x<global.hz_brr && _y>global.hz_brt && _y<global.hz_brb)return 0;
    if(_x>global.hz_prl-2 && _x<global.hz_prr+2 && _y>global.hz_prt-2 && _y<global.hz_prb+2)return _a*.3;
    return _a;
}
function hzd_px(_x,_y,_s,_col,_a) {vfx_px(_x-floor(_s/2),_y-floor(_s/2),_s,_col,hzd_alpha(_x,_y,_a));}
function hzd_seg(_ax,_ay,_bx,_by,_w,_col,_a) {var a=hzd_alpha((_ax+_bx)*.5,(_ay+_by)*.5,_a);if(a>0)vfx_pixel_line(_ax,_ay,_bx,_by,_w,_col,a);}
/// One stroke of vfx_pixel_line on already rounded end points (_a > 0); the hot paths below call it directly.
function hzd_stroke(_ax,_ay,_bx,_by,_w,_col,_a) {
    draw_set_color(_col);draw_set_alpha(min(1,_a));
    if(_ax==_bx && _ay==_by){var h=floor(_w/2);draw_rectangle(_ax-h,_ay-h,_ax-h+_w-1,_ay-h+_w-1,false);}
    else if(_w<=1)draw_line(_ax,_ay,_bx,_by);else draw_line_width(_ax,_ay,_bx,_by,_w);
}
/// One segment of a flame band: far side thin and dark, near side thick with a bright core and a white-hot edge.
/// Perf 03.12.2026: the mask (hzd_alpha) is the same for the three strokes, so it is taken once (same picture).
function hzd_band(_ax,_ay,_bx,_by,_near,_w,_pal,_a,_hot) {
    var a=hzd_alpha((_ax+_bx)*.5,(_ay+_by)*.5,_a);if(a<=0)return;
    var ax=round(_ax),ay=round(_ay),bx=round(_bx),by=round(_by);
    if(!_near){hzd_stroke(ax,ay,bx,by,max(1,round(_w*.5)),_pal[0],a*.6);return;}
    hzd_stroke(ax,ay,bx,by,_w+2,_pal[0],a*.75);hzd_stroke(ax,ay,bx,by,_w,_pal[1],a*.95);hzd_stroke(ax,ay,bx,by,max(1,round(_w*.45)),_hot ? c_white : _pal[2],a);
}
/// A particle with a short tail along its path (from its previous point).
function hzd_ember(_x,_y,_px,_py,_s,_col,_tail,_a) {
    var at=hzd_alpha((_px+_x)*.5,(_py+_y)*.5,_a*.45);if(at>0)hzd_stroke(round(_px),round(_py),round(_x),round(_y),max(1,_s-1),_tail,at);
    var ah=hzd_alpha(_x,_y,_a);if(ah>0){var px=round(_x-floor(_s/2)),py=round(_y-floor(_s/2));draw_set_color(_col);draw_set_alpha(min(1,ah));draw_rectangle(px,py,px+_s-1,py+_s-1,false);}
}
function hzd_quality() {return vfx_quality()==0 ? .55 : (vfx_quality()==1 ? .8 : 1);}

// ---------------------------------------------------------------- fire tornado
/// Flames drawn inward on the ground along spiral arms around (_x, _y) within _r.
function hzd_ground_swirl(_x,_y,_r,_age,_k,_pal,_q,_arms,_spin,_seed) {
    if(_k<=0)return;
    var t=current_time/1000,n=round(10*_q);
    for(var arm=0;arm<_arms;arm++)for(var s=0;s<n;s++){var u=frac(s/n+_age*.8),rr=_r*.94*(1-u),a=_age*_spin+arm*360/_arms+u*250+_seed;
        hz_act_flame(_x+lengthdir_x(rr,a),_y+lengthdir_y(rr*.55,a),(.55+1.2*(1-u))*_k*min(1,_r/90),_k,_pal,u>.8,t,u+arm*.37);}
}
/// A funnel at (_x, _y) of base radius _r and height _H: four thick flame bands winding round it, embers orbiting on
/// it on three sizes, a crown of flames and thrown sparks; it bends and sways along its height.
/// _el >= 0 (K46 Block 4): the whirl sheet of the technique book in that element instead of the drawn bands (they
/// read as a wire spring, Techniken & Farben 2.7), always in the size Codex drew (user 05.12.2026: nothing is scaled;
/// the tall whirl for the large fields is ordered from Codex, wirbel_gross).
function hzd_tornado(_x,_y,_r,_H,_age,_lift,_fade,_seed,_pal,_q,_flames=true,_el=-1) {
    if(_el>=0 && tech_sprite("wirbel","k")>=0 && _r>=24){
        var wr=_r>=70 ? 1 : 0,ws=style_side();
        tech_aura_draw("wirbel",_x,_y,_el,wr,_fade,true,ws,_age+_seed*.01);tech_aura_draw("wirbel",_x,_y,_el,wr,_fade,false,ws,_age+_seed*.01);
        return;
    }
    var x0=_x,y0=_y,r=_r,H=_H,sd=_seed,spin=_age*330,arms=4,steps=round(64*_q),bend=r*(.16+.1*_lift),bp=_age*2.3+sd,t=current_time/1000;
    var trails=_r<30 ? 1 : 3; // small funnels (cauldron wall, gravity well): the fainter copies lie 1-2 px apart, unseen (perf 02.12.2026)
    // Perf 03.12.2026: the points of the bands and embers are the same in both passes (far half, then near half), so
    // they are computed once into scratch arrays; the passes draw the same segments in the same order as before.
    static UX=[];static UY=[];static UR=[];static UW=[];static UA=[];static BX=[];static BY=[];static BD=[];static EX=[];static EY=[];static EPX=[];static EPY=[];static EH=[];static EU=[];static EN=[];
    for(var s=0;s<=steps;s++){var u=s/steps;UX[s]=x0+sin(bp+u*2.2)*bend*u;UY[s]=y0-H*u;UR[s]=lerp(r*.2,r*.7,power(u,.75));UW[s]=round(lerp(5,3,u));UA[s]=u<.9 ? 1 : (1-u)/.1;}
    var m=0;
    for(var arm=0;arm<arms;arm++)for(var tr=trails-1;tr>=0;tr--)for(var s=0;s<=steps;s++){var a=spin-tr*9+s/steps*900+arm*90+sd,c=dcos(a),sn=dsin(a);BX[m]=UX[s]+UR[s]*c;BY[m]=UY[s]-UR[s]*.36*sn;BD[m]=-sn;m++;}
    var ne=round(70*_q);
    for(var j=0;j<ne;j++){var h=vfx_hash(j,sd+5)*.5+.5,h2=vfx_hash(j,sd+9)*.5+.5,u=frac(h2+_age*(.25+.3*h)),rad=lerp(r*.2,r*.7,power(u,.75))*(1.05+.25*h),a=_age*(380+260*h)+h*360+u*300;
        var bx=x0+sin(bp+u*2.2)*bend*u,by=y0-H*u;EX[j]=bx+lengthdir_x(rad,a);EY[j]=by+lengthdir_y(rad*.36,a);EPX[j]=bx+lengthdir_x(rad,a-14);EPY[j]=by+lengthdir_y(rad*.36,a-14);EH[j]=h;EU[j]=u;EN[j]=lengthdir_y(1,a)>=0;}
    for(var pass=0;pass<2;pass++) {
        var near=pass==1;
        if(near){gpu_set_blendmode(bm_add);for(var c=0;c<7;c++){var u=c/6;hz_soft_glow(x0+sin(bp+u*2.2)*bend*u,y0-H*u,lerp(r*.22,r*.7,u)*1.15,_pal[1],_fade*.2*(1-u*.35));}hz_soft_glow(x0,y0-8,r*.75,_pal[2],_fade*.28*(1-_lift));gpu_set_blendmode(bm_normal);}
        // the bands: 2.5 turns from the foot to the crown, a trail of two fainter copies behind each
        m=0;
        for(var arm=0;arm<arms;arm++)for(var tr=trails-1;tr>=0;tr--) {
            var ta=1-tr*.38;
            for(var s=0;s<=steps;s++){if(s>0 && ((BD[m]+BD[m-1])>=0)==near)hzd_band(BX[m-1],BY[m-1],BX[m],BY[m],near,tr==0 ? UW[s] : 2,_pal,_fade*ta*UA[s],s/steps<.18 && tr==0);m++;}
        }
        // embers orbiting on the funnel at their own heights and speeds (far small, near large)
        for(var j=0;j<ne;j++){if(EN[j]!=near)continue;var h=EH[j];
            if(!near)hzd_ember(EX[j],EY[j],EPX[j],EPY[j],1,_pal[0],_pal[0],_fade*.6);else hzd_ember(EX[j],EY[j],EPX[j],EPY[j],h>.7 ? 4 : (h>.35 ? 3 : 2),h>.8 ? c_white : _pal[2],_pal[1],_fade*sin(EU[j]*pi)*1.3);}
    }
    // crown: flames on the near rim, sparks thrown out and falling
    var rt=r*.7,ty=y0-H;x0+=sin(bp+2.2)*bend; // the crown sits on the bent top
    for(var j=0;j<round(9*_q);j++){var a=spin+j*40+sd;if(lengthdir_y(1,a)<0)continue;var fx=x0+lengthdir_x(rt,a),fy=ty+lengthdir_y(rt*.36,a);if(_flames)hz_act_flame(fx,fy,.9*_fade*min(1,r/90),_fade,_pal,false,t,j*.13);else hzd_px(fx,fy-2,2,_pal[2],_fade);}
    for(var j=0;j<round(36*_q);j++){var h=vfx_hash(j,sd+7)*.5+.5,p=frac(_age*(.9+.8*h)+h),a=h*360+spin*.4,d=rt*(1+1.1*p),px=x0+lengthdir_x(d,a),py=ty-30*p+70*p*p+lengthdir_y(d*.36,a);
        hzd_ember(px,py,px-lengthdir_x(6,a),py+4,h>.7 ? 3 : 2,p<.4 ? _pal[2] : _pal[1],_pal[0],_fade*(1-p));}
}
/// Tornados of the magma eruption: they stand on the field while it burns (hit circle unchanged), then lift off and
/// fade, so the ground below reads as safe again. Drawn in ObjectController Draw End after the boss hazards.
function hzd_draw() {
    var L=hzd_list();if(array_length(L)==0)return;
    hz_act_budget(0); // figure rectangles of this frame
    var v=combat_view_rect(),pal=vfx_palette(1),q=hzd_quality();global.hzd_mask_boss=true;
    for(var i=array_length(L)-1;i>=0;i--) {
        var w=L[i];
        if(!instance_exists(w.owner)){array_delete(L,i,1);continue;}
        var age=w.owner.v2_clock-w.born;if(age>w.active+HZD_LIFT){array_delete(L,i,1);continue;}
        if(w.x<v.left-w.r-60 || w.x>v.right+w.r+60 || w.y<v.top-60 || w.y>v.bottom+300)continue;
        var rise=clamp(age/.2,0,1),lift=clamp((age-w.active)/HZD_LIFT,0,1),fade=(1-lift*lift)*clamp(age/.05,0,1),up=110*lift*lift+30*lift;
        if(age<w.active+.3)hzd_ground_swirl(w.x,w.y,w.r,age,fade*clamp(1-(age-w.active)/.3,0,1),pal,q,3,200,w.seed);
        hzd_tornado(w.x,w.y-up,w.r,(120+.45*w.r)*(.3+.7*rise)*(1+.3*lift),age,lift,fade,w.seed,pal,q,true,1);
    }
    draw_set_alpha(1);draw_set_color(c_white);gpu_set_blendmode(bm_normal);
}
/// Roaming tornado of the fire whirl (phase 1): announcement: embers spiral up and a small funnel forms on the spot.
function hzd_twister_warning(_h) {
    hz_act_budget(0);global.hzd_mask_boss=true;
    var g=_h.g,p=clamp(_h.age/max(.001,_h.warning),0,1),pal=vfx_palette(1),q=hzd_quality(),sd=round(g.x*.37+g.y*.71);
    hzd_ground_swirl(g.x,g.y,g.radius,_h.age,.35+.5*p,pal,q*.6,3,240,sd);
    hzd_tornado(g.x,g.y,g.radius*1.8*(.4+.6*p),185*p*p,_h.age,0,.25+.6*p,sd,pal,q*.7,true,1);
    draw_set_alpha(1);draw_set_color(c_white);gpu_set_blendmode(bm_normal);
}
/// Roaming tornado while it hits: the full funnel over its moving hit circle, flames drawn into its foot.
function hzd_twister_active(_h,_age) {
    var k=hz_act_fade(_age,_h.active);if(k<=0)return;
    hz_act_budget(0);global.hzd_mask_boss=true;
    var g=_h.g,pal=vfx_palette(1),q=hzd_quality(),sd=round(_h.birth_clock*13)+round(g.radius),lift=clamp((_age-_h.active)/.3,0,1),wa=_age+_h.warning;
    gpu_set_blendmode(bm_add);hz_soft_glow(g.x,g.y-4,g.radius*1.5,pal[1],k*.3);gpu_set_blendmode(bm_normal);
    hzd_ground_swirl(g.x,g.y,g.radius,wa,k,pal,q,3,240,sd);
    hzd_tornado(g.x,g.y-40*lift,g.radius*1.8,185*(1+.3*lift),wa,lift,k,sd,pal,q,true,1);
    draw_set_alpha(1);draw_set_color(c_white);gpu_set_blendmode(bm_normal);
}

// ---------------------------------------------------------------- earth wave
/// The slam's expanding ring as a wave of earth (user: "nur mit Erdpartikeln, so ne Welle"): a rolling crest of clods
/// with height runs along the hit band, dark at its foot and lit on top, the far half thin behind, the near half large
/// in front (also in front of the dragon's feet); dust billows along its foot, clods are thrown over the crest and fall
/// behind it, pebbles hop ahead, rubble and settling dust stay on the churned ground. No fire, no flat fill.
/// Technique "Welle/Ring" (K46 technique book): _pal [dark, mid, lit, top, hi, dust] gives another material (the frost
/// nova draws it in ice, 04.12.2026), _hk scales the height of the crest and the burst at the centre (1 = the dragon).
function hzd_earth_wave(_ring,_age,_active,_seed,_pal=undefined,_hk=1) {
    var k=hz_act_fade(_age,_active);if(k<=0)return;
    hz_act_budget(0);
    var cx=_ring.x,cy=_ring.y,r1=_ring.radius,r0=geo_inner(_ring),rc=lerp(r0,r1,.62),t=current_time/1000,v=combat_view_rect(),q=hzd_quality();
    // lit earth on dark forest ground: the colours carry the light, the shadow on the ground carries the height
    var dark=make_color_rgb(60,45,31),mid=make_color_rgb(120,92,60),lit=make_color_rgb(170,136,92),top=make_color_rgb(210,178,126),hi=make_color_rgb(240,216,168),dust=make_color_rgb(150,128,98),shade=make_color_rgb(16,11,8);
    if(is_array(_pal)){dark=_pal[0];mid=_pal[1];lit=_pal[2];top=_pal[3];hi=_pal[4];dust=_pal[5];}
    var m=clamp(round(rc*2*pi/4*q),30,480),ch=(64+.1*rc)*(1-.25*_age/max(.01,_active))*_hk;
    // the burst of rock at the dragon's feet when it strikes
    global.hzd_mask_boss=false;
    if(_age<.45){var bq=_age/.45;for(var j=0;j<round(22*q);j++){var h=vfx_hash(j,_seed+61)*.5+.5,a=j*16+h*15,d=(30+80*h)*bq*_hk,z=sin(bq*pi)*(45+60*h)*_hk;
        if(lengthdir_y(1,a)>0)hzd_px(cx+lengthdir_x(d,a),cy+lengthdir_y(d*.7,a)-z,h>.6 ? 5 : 4,h>.5 ? lit : mid,1-bq*.5);}}
    for(var pass=0;pass<2;pass++) {
        global.hzd_mask_boss=pass==0; // the far half lies behind the dragon, the near half in front of its feet
        // dust billowing along the foot of the crest (soft volume, behind the clods)
        draw_set_color(dust);
        for(var j=0;j<m;j+=3){var a=j*360/m,dn=lengthdir_y(1,a);if((dn>=0)!=(pass==1))continue;var h=vfx_hash(j,_seed+71)*.5+.5,gx=cx+lengthdir_x(rc-6,a),gy=cy+lengthdir_y(rc-6,a);
            if(gx<v.left-30 || gx>v.right+30 || gy<v.top-30 || gy>v.bottom+50)continue;var rr=(7+9*h)*(.8+.2*sin(t*5+j));
            draw_set_alpha(hzd_alpha(gx,gy,k*(pass==1 ? .3 : .18)));draw_circle(gx,gy-rr*.6,rr,false);}
        // the wave's shadow on the ground in front of it, a soft dust shimmer along it ...
        if(pass==1){var psx=0,psy=0,f0=true;for(var j=0;j<=m;j+=2){var a=j*360/m;if(lengthdir_y(1,a)<0){f0=true;continue;}var roll=.42+.58*(.5+.5*sin(a*.11+_age*13)),sx=cx+lengthdir_x(rc+6+ch*roll*.3,a),sy=cy+lengthdir_y(rc+6+ch*roll*.3,a)+3;if(!f0)hzd_seg(psx,psy,sx,sy,7,shade,k*.45);psx=sx;psy=sy;f0=false;}}
        gpu_set_blendmode(bm_add);for(var j=0;j<m;j+=6){var a=j*360/m,dn=lengthdir_y(1,a);if((dn>=0)!=(pass==1))continue;var roll=.42+.58*(.5+.5*sin(a*.11+_age*13));hz_soft_glow(cx+lengthdir_x(rc,a),cy+lengthdir_y(rc,a)-ch*roll*.5,ch*.55,dust,k*.12);}gpu_set_blendmode(bm_normal);
        // ... a continuous mound of earth along the band (the body of the wave) ...
        var pmx=0,pmy=0,pmh=0,first=true;
        for(var j=0;j<=m;j+=2){var a=j*360/m,dn=lengthdir_y(1,a);if((dn>=0)!=(pass==1)){first=true;continue;}
            var roll=.42+.58*(.5+.5*sin(a*.11+_age*13)),hj=ch*roll,mx=cx+lengthdir_x(rc,a),my=cy+lengthdir_y(rc,a);
            if(!first){var lw=[9,8,6,4],lh=[.1,.3,.52,.72],lc=[dark,mid,lit,top];for(var b=0;b<4;b++){var le=pmh*.4*lh[b]*lh[b],lf=hj*.4*lh[b]*lh[b];hzd_seg(pmx+lengthdir_x(le,a-360/m*2),pmy-pmh*lh[b]+lengthdir_y(le,a-360/m*2),mx+lengthdir_x(lf,a),my-hj*lh[b]+lengthdir_y(lf,a),pass==1 ? lw[b] : max(2,lw[b]-4),lc[b],k*(pass==1 ? .95 : .45));}}
            pmx=mx;pmy=my;pmh=hj;first=false;}
        // ... and a loose mass of clods of every size over it, thicker and lit toward the leaning crest
        for(var j=0;j<m*2;j++) {
            var a=j*180/m+vfx_hash(j,_seed)*1.6,dn=lengthdir_y(1,a);if((dn>=0)!=(pass==1))continue;
            var h=vfx_hash(j,_seed+3)*.5+.5,h2=vfx_hash(j,_seed+13)*.5+.5,h3=vfx_hash(j,_seed+17)*.5+.5,roll=.42+.58*(.5+.5*sin(a*.11+_age*13+h*.6)),hj=ch*roll*(.85+.3*h);
            var u=power(h2,.7),lean=hj*.4*u*u,rr=rc+(h3-.5)*14+lean,gx=cx+lengthdir_x(rr,a),gy=cy+lengthdir_y(rr,a)-hj*u;
            if(gx<v.left-24 || gx>v.right+24 || gy<v.top-40 || gy>v.bottom+70)continue;
            var s=pass==1 ? (u>.8 ? 3+round(3*h3) : 4+round(4*h3)) : 2+round(2*h3),col=u>.9 ? (h3>.6 ? hi : top) : (u>.65 ? lit : (u>.3 ? mid : dark));
            hzd_px(gx+sin(_age*20+j)*.8*u,gy,s,col,k*(pass==1 ? 1 : .6));
            // spray of earth over the breaking crest
            if(pass==1 && h2>.75){var sp=frac(_age*3+h3),sz=hj*(1+.35*sp),sl=hj*.4+10*sp,sx=cx+lengthdir_x(rc+sl,a),sy=cy+lengthdir_y(rc+sl,a)-sz;hzd_px(sx,sy,2+round(2*h),h>.5 ? hi : top,k*(1-sp));}
        }
        for(var j=0;j<m;j++) {
            var a=j*360/m+vfx_hash(j,_seed)*1.2,dn=lengthdir_y(1,a);if((dn>=0)!=(pass==1))continue;
            var gx=cx+lengthdir_x(rc,a),gy=cy+lengthdir_y(rc,a);
            if(gx<v.left-24 || gx>v.right+24 || gy<v.top-10 || gy>v.bottom+70)continue;
            var h=vfx_hash(j,_seed+3)*.5+.5,roll=.42+.58*(.5+.5*sin(a*.11+_age*13+h*.6)),hj=ch*roll*(.85+.3*h);
            // clods thrown over the crest, falling behind it
            if(h>.6){var p=frac(t*1.3+h*3),d=rc-40*p,z=hj+(44+36*h)*sin(p*pi),px=cx+lengthdir_x(d,a),py=cy+lengthdir_y(d,a)-z,pp=max(0,p-.08),ppx=cx+lengthdir_x(rc-40*pp,a),ppy=cy+lengthdir_y(rc-40*pp,a)-(hj+(44+36*h)*sin(pp*pi));
                hzd_ember(px,py,ppx,ppy,pass==1 ? 4 : 2,pass==1 ? lit : mid,dark,k*(pass==1 ? 1 : .6));}
            // pebbles hopping ahead of the front (near half only)
            if(pass==1 && h<.22){var p=frac(t*2.3+h*7),d=r1+4+18*p,z=14*sin(p*pi);hzd_px(cx+lengthdir_x(d,a),cy+lengthdir_y(d,a)-z,3,mid,k*(1-p));}
        }
    }
    // churned ground behind the crest: rubble and settling dust
    global.hzd_mask_boss=true;
    for(var j=0;j<round(m*.5);j++){var h=vfx_hash(j,_seed+11)*.5+.5,a=j*720/m+h*20,d=max(0,r0-6-60*h),gx=cx+lengthdir_x(d,a),gy=cy+lengthdir_y(d,a);
        if(gx<v.left || gx>v.right || gy<v.top || gy>v.bottom+20)continue;
        hzd_px(gx,gy,h>.6 ? 4 : 3,h>.5 ? dark : mid,k*.75);
        var p=frac(t*.7+h*5);hzd_px(gx+6*sin(t+j),gy-10-34*p,h>.7 ? 5 : 4,dust,k*.3*(1-p));}
    draw_set_alpha(1);draw_set_color(c_white);
}

// ---------------------------------------------------------------- flying stream (building block)
/// Stream of particles from (_ox, _oy) along _a0 within _span over _R: every particle flies on its own path that crosses
/// the others, arcs above the ground, on three depth layers (far small and dim, near large and bright), hot at the
/// source and cooling toward the end, with a short tail. _o (all optional): n particles, lift (arc height), speed,
/// size, cross (0 straight .. 1 fully crossing), flames (fire tongues on the near layer).
function hzd_stream(_ox,_oy,_a0,_span,_R,_age,_k,_seed,_pal,_o) {
    var n=variable_struct_exists(_o,"n") ? _o.n : 150,lf=variable_struct_exists(_o,"lift") ? _o.lift : 1,sp=variable_struct_exists(_o,"speed") ? _o.speed : 1;
    var sz=variable_struct_exists(_o,"size") ? _o.size : 1,cr=variable_struct_exists(_o,"cross") ? _o.cross : 1,fl=variable_struct_exists(_o,"flames") && _o.flames,t=current_time/1000;
    var ev=variable_struct_exists(_o,"even") && _o.even; // even: colour by particle, fade in and out (streams laid end to end)
    static HH=[];for(var i=0;i<n;i++)HH[i]=vfx_hash(i,_seed+41)*.5+.5; // perf 03.12.2026: the layer of a particle is decided once
    for(var lyr=0;lyr<3;lyr++)for(var i=0;i<n;i++) {
        var h=HH[i],ly=h<.35 ? 0 : (h<.72 ? 1 : 2);if(ly!=lyr)continue;
        var h1=vfx_hash(i,_seed+43)*.5+.5,h2=vfx_hash(i,_seed+47)*.5+.5,h3=vfx_hash(i,_seed+53)*.5+.5,p=frac(_age*(.85+.75*h2)*sp+h3);
        var b1=(h1-.5)*_span*.92,b2=lerp(b1,(h2-.5)*_span*.92,cr),aa=_a0+lerp(b1,b2,p),d=_R*.97*p,z=(10+44*h3)*lf*sin(p*pi)*(.55+.25*lyr);
        var px=_ox+lengthdir_x(d,aa),py=_oy+lengthdir_y(d,aa)-z,pp=max(0,p-.05),pa=_a0+lerp(b1,b2,pp),pz=(10+44*h3)*lf*sin(pp*pi)*(.55+.25*lyr);
        var ppx=_ox+lengthdir_x(_R*.97*pp,pa),ppy=_oy+lengthdir_y(_R*.97*pp,pa)-pz,s=round(((lyr==0 ? 2 : (lyr==1 ? 4 : 5))+4*p*(lyr>0))*sz);
        var col=ev ? (h1<.3 ? _pal[2] : (h1<.88 ? _pal[1] : _pal[0])) : (p<.12 ? c_white : (p<.35 ? _pal[2] : (p<.72 ? _pal[1] : _pal[0]))),al=_k*(ev ? min(1,p/.15) : 1)*(p<.85 ? 1 : (1-p)/.15)*(lyr==0 ? .55 : (lyr==1 ? .82 : 1));
        hzd_ember(px,py,ppx,ppy,max(1,s),col,lyr==2 ? _pal[1] : _pal[0],al);
        if(fl && lyr==2 && h3>.45)hz_act_flame(px,py+4,(.6+.9*p)*_k,al,_pal,p<.2,t,h);
    }
}
/// Glutwind along a lane (user 02.12.2026 evening: "beim Feueratem kommt so richtig Glutwind mit ... diesen Effekt
/// moechte ich bei so gut wie allen Attacken"; the twins' board "komplett voll"): streams of the breath's blowing
/// particles fill the whole lane on three depth layers, fire or ice, in the direction of the pass. The lane is cut
/// into pieces anchored to the world (they do not slide with the camera); only pieces on screen are drawn. _calm: the
/// burning trail after the pass (slower, half as dense, no flame tongues). Visual only: the hit rectangle stays.
function hzd_lane_wind(_g,_age,_active,_el,_seed,_calm=false) {
    var k=hz_act_fade(_age,_active);if(k<=0)return;
    hz_act_budget(0);
    var v=combat_view_rect(-48),a=_g.angle,ux=lengthdir_x(1,a),uy=lengthdir_y(1,a),nx=lengthdir_x(1,a+90),ny=lengthdir_y(1,a+90),w=_g.width;
    var qx=[v.left,v.right,v.left,v.right],qy=[v.top,v.top,v.bottom,v.bottom],t0=_g.radius,t1=0,n0=99999,n1=-99999;
    for(var c=0;c<4;c++){var dx=qx[c]-_g.x,dy=qy[c]-_g.y,d=dx*ux+dy*uy,e=dx*nx+dy*ny;t0=min(t0,d);t1=max(t1,d);n0=min(n0,e);n1=max(n1,e);}
    if(n1<-w*.5 || n0>w*.5)return; // the lane runs beside the screen
    var piece=240,c0=max(0,floor(t0/piece)),c1=min(ceil(_g.radius/piece)-1,floor(t1/piece));if(c1<c0)return;
    var pal=_el==2 ? vfx_palette(2) : vfx_palette(1),q=hzd_quality(),rows=max(2,round(w/40)),n=max(4,round((_calm ? 10 : 24)*q));
    for(var c=c0;c<=c1;c++)for(var j=0;j<rows;j++) {
        var off=((j+.5)/rows-.5)*w*.78,ox=_g.x+ux*c*piece+nx*off,oy=_g.y+uy*c*piece+ny*off,R=min(piece*1.12,_g.radius-c*piece);
        hzd_stream(ox,oy,a,3,R,_age*(_calm ? .45 : .9)+j*.37+c*.21,k*(_calm ? .7 : 1),_seed+c*31+j*17,pal,{n:n,lift:_calm ? .35 : .55,speed:_calm ? .7 : 1.3,size:.6,cross:.3,flames:!_calm && _el!=2,even:true});
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Fire breath that flies (user: "beim Flammenatem kann man die ja auch quer durcheinander"): the stream block over the
/// arc or the cone with fire tongues on the near layer; the ground under it burns (the hit sector, unchanged).
function hzd_breath(_g,_age,_active,_seed) {
    var k=hz_act_fade(_age,_active);if(k<=0)return;
    hz_act_budget(0);global.hzd_mask_boss=false;
    var pal=vfx_palette(1),q=hzd_quality(),R=_g.radius,a0=_g.angle;
    gpu_set_blendmode(bm_add);for(var c=0;c<5;c++){var d=R*(.12+.2*c);hz_soft_glow(_g.x+lengthdir_x(d,a0),_g.y+lengthdir_y(d,a0)-12,24+R*.07*c,pal[1],k*.18);}hz_soft_glow(_g.x,_g.y,34,pal[2],k*.5);gpu_set_blendmode(bm_normal);
    hzd_stream(_g.x,_g.y,a0,_g.span,R,_age,k,_seed,pal,{n:round(200*q*clamp(R/360,.7,1.7)),flames:true});
    global.hzd_mask_boss=true;draw_set_alpha(1);draw_set_color(c_white);
}

// ---------------------------------------------------------------- more attacks of the dragon (02.12.2026)
/// Closing fire ring: flames and embers race round the band on arcs (the ring's own fire sea lies under it); the far
/// half small and dim, the near half large; nothing in the ring's opening.
function hzd_ring_flow(_h,_g,_age,_active,_seed) {
    var k=hz_act_fade(_age,_active);if(k<=0)return;
    hz_act_budget(0);global.hzd_mask_boss=true;
    var pal=vfx_palette(1),q=hzd_quality(),r1=_g.radius,r0=geo_inner(_g),n=round(clamp(r1*2*pi/7,40,420)*q),v=combat_view_rect();
    var gw=variable_struct_exists(_h,"gap_width") ? _h.gap_width : 0,ga=variable_struct_exists(_h,"gap_angle") ? _h.gap_angle : 0;
    for(var pass=0;pass<2;pass++)for(var i=0;i<n;i++) {
        var h=vfx_hash(i,_seed+3)*.5+.5,h2=vfx_hash(i,_seed+7)*.5+.5,dir=(i mod 2)==0 ? 1 : -1,a=h*360+_age*(60+50*h2)*dir;
        if(gw>0 && abs(angle_difference(a,ga))<gw*.5+3)continue;
        var dn=lengthdir_y(1,a);if((dn>=0)!=(pass==1))continue;
        var rr=lerp(r0+2,r1-2,h2),p=frac(_age*(1.2+h)+h2),z=(6+22*h)*sin(p*pi),px=_g.x+lengthdir_x(rr,a),py=_g.y+lengthdir_y(rr,a)-z;
        if(px<v.left-10 || px>v.right+10 || py<v.top-30 || py>v.bottom+20)continue;
        var pa=a-dir*4,ppx=_g.x+lengthdir_x(rr,pa),ppy=_g.y+lengthdir_y(rr,pa)-(6+22*h)*sin(max(0,p-.08)*pi);
        if(pass==0)hzd_ember(px,py,ppx,ppy,1,pal[0],pal[0],k*.55);
        else hzd_ember(px,py,ppx,ppy,h>.7 ? 4 : (h>.35 ? 3 : 2),p<.3 ? pal[2] : pal[1],pal[0],k*sin(p*pi)*1.2);
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Tail of a falling meteor (rain and board): fire streams back along its path, near particles large and bright, far
/// ones small and dim, smoke at the end.
function hzd_meteor_trail(_rx,_ry,_ux,_uy,_seed) {
    hz_act_budget(0);global.hzd_mask_boss=true;
    var pal=vfx_palette(1),n=round(26*hzd_quality()),t=current_time/1000;
    for(var lyr=0;lyr<3;lyr++)for(var i=0;i<n;i++) {
        var h=vfx_hash(i,_seed+5)*.5+.5,ly=h<.35 ? 0 : (h<.72 ? 1 : 2);if(ly!=lyr)continue;
        var q=frac(t*(2.2+h)+vfx_hash(i,_seed+9)*.5+.5),d=8+(70+60*h)*q,side=vfx_hash(i,_seed+13)*(4+10*q);
        var px=_rx-_ux*d-_uy*side,py=_ry-_uy*d+_ux*side,col=q<.25 ? pal[2] : (q<.6 ? pal[1] : (q<.85 ? pal[0] : make_color_rgb(70,56,50)));
        hzd_ember(px,py,px+_ux*5,py+_uy*5,ly==2 ? 4 : (ly==1 ? 3 : 2),col,pal[0],(1-q)*(ly==0 ? .5 : .9));
    }
}
/// Burning cells of the meteor board: embers rise from every cell in small turning columns.
function hzd_cell_embers(_g,_age,_active,_seed) {
    var k=hz_act_fade(_age,_active);if(k<=0)return;
    hz_act_budget(0);global.hzd_mask_boss=true;
    var pal=vfx_palette(1),cells=geo_checker_cells(_g),cs=_g.radius,v=combat_view_rect(),q=hzd_quality();
    for(var c=0;c<array_length(cells);c++) {
        var mx=cells[c][0]+cs*.5,my=cells[c][1]+cs*.5;if(mx<v.left-cs || mx>v.right+cs || my<v.top-cs || my>v.bottom+cs)continue;
        for(var i=0;i<round(10*q);i++){var h=vfx_hash(i,_seed+c*7)*.5+.5,p=frac(_age*(.7+.5*h)+h),a=h*360+_age*300+p*240,rr=cs*(.12+.22*(1-p)),px=mx+lengthdir_x(rr,a),py=my-8-70*p+lengthdir_y(rr*.4,a);
            hzd_ember(px,py,px,py+5,lengthdir_y(1,a)>0 ? 3 : 2,p<.3 ? pal[2] : pal[1],pal[0],k*sin(p*pi));}
    }
}
/// Shots of the wing storm and the void: wind shots turn as small whirlwinds, void orbs pull a layered tail.
function hzd_bullet_fx(_b) {
    hz_act_budget(0);global.hzd_mask_boss=true;
    if(_b.wind){hzd_tornado(_b.x,_b.y+12,15,46,_b.age,0,.9,17,hzd_palette("wind"),.45,false);return;}
    var pal=hzd_palette("void"),n=round(14*hzd_quality()),t=current_time/1000,ux=lengthdir_x(1,point_direction(0,0,_b.vx,_b.vy)),uy=lengthdir_y(1,point_direction(0,0,_b.vx,_b.vy));
    for(var i=0;i<n;i++){var h=vfx_hash(i,17)*.5+.5,q=frac(t*(2.4+h)+h),d=6+(30+26*h)*q,side=vfx_hash(i,23)*(3+8*q);
        var px=_b.x-ux*d-uy*side,py=_b.y-uy*d+ux*side;hzd_ember(px,py,px+ux*4,py+uy*4,h>.6 ? 3 : 2,q<.3 ? pal[2] : (q<.7 ? pal[1] : pal[0]),pal[0],(1-q)*.85);}
    draw_set_alpha(1);draw_set_color(c_white);
}
/// Announcement of the slam (user 02.12.2026: "beim Erdstoss immer noch zu viel Gefahrenwarnung"): no circle on the
/// ground; dust and pebbles gather at the dragon's feet as it rears up.
function hzd_slam_warning(_h) {
    hz_act_budget(0);global.hzd_mask_boss=false;
    var o=_h.ring_origin,p=clamp(_h.age/max(.001,_h.warning),0,1),earth=hzd_palette("earth"),t=current_time/1000,n=round(18*hzd_quality()*p);
    for(var i=0;i<n;i++){var h=vfx_hash(i,31)*.5+.5,a=h*360+t*40,d=30+40*h,q=frac(t*(1.2+h)+h),px=o.x+lengthdir_x(d,a),py=o.y+lengthdir_y(d*.5,a)-14*q*p;
        if(lengthdir_y(1,a)<0)continue;hzd_px(px,py,h>.6 ? 3 : 2,h>.5 ? earth[1] : earth[0],p*(1-q)*.8);}
    global.hzd_mask_boss=true;draw_set_alpha(1);draw_set_color(c_white);
}
