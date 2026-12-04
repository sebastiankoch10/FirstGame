/// Shared hazard rendering (Phase 2A, docs/Design/Kampf & Begegnungen.md "Telegraphs & Schadensgeometrie").
/// WYSIWYG: telegraph, active area, particles and damage all read the same geometry struct g (telegraph_make) that
/// telegraph_contains() tests. Shapes: circle, ring (optional gap), sector, line/rectangle (beam).
/// Telegraphs are queued and drawn sorted by time to impact (soonest on top, later ones as a faint preview).

// ---------------- Geometry helpers ----------------
function geo_is_line(_g) {return _g.shape=="line" || _g.shape=="rectangle";}
/// Field-wide checkerboard (Phase 2B): one hazard, cells anchored to world coordinates (origin g.x/g.y, cell size
/// g.radius, dangerous parity g.parity, arena g.bounds [l,t,r,b]). Logic covers the whole arena; only visible cells draw.
function geo_is_checker(_g) {return _g.shape=="checker";}
function geo_checker_cells(_g) {
    var fr=variable_global_exists("hz_frame") ? global.hz_frame : 0;
    if(variable_struct_exists(_g,"cells_frame") && _g.cells_frame==fr)return _g.cells; // once per frame (particles sample often)
    var v=combat_view_rect(),b=_g.bounds,c=_g.radius,out=[];
    var l=max(v.left,b[0]),t=max(v.top,b[1]),r=min(v.right,b[2]),bt=min(v.bottom,b[3]);
    for(var i=floor((l-_g.x)/c);i<=floor((r-_g.x)/c);i++)for(var j=floor((t-_g.y)/c);j<=floor((bt-_g.y)/c);j++)
        if(((i+j) mod 2+2) mod 2==_g.parity)array_push(out,[_g.x+i*c,_g.y+j*c]);
    _g.cells=out;_g.cells_frame=fr;return out;
}
function geo_checker_contains(_g,_x,_y) {
    var b=_g.bounds;if(_x<b[0] || _x>b[2] || _y<b[1] || _y>b[3])return false;
    var i=floor((_x-_g.x)/_g.radius),j=floor((_y-_g.y)/_g.radius);return ((i+j) mod 2+2) mod 2==_g.parity;
}
function geo_inner(_g) {return _g.shape=="ring" ? _g.inner : 0;}
/// Uniform point inside the shape for parameters u,v in [0,1).
function geo_sample(_g,_u,_v) {
    var sh=_g.shape; // perf 03.12.2026: shape tests inline (called hundreds of times per frame by the hazard pictures)
    if(sh=="checker"){var cells=geo_checker_cells(_g);if(array_length(cells)==0)return {x:-99999,y:-99999};var k=min(array_length(cells)-1,floor(_u*array_length(cells))),fu=frac(_u*array_length(cells));return {x:cells[k][0]+fu*_g.radius,y:cells[k][1]+_v*_g.radius};}
    if(sh=="line" || sh=="rectangle"){var al=_g.radius*_u,ac=(_v-.5)*_g.width;return {x:_g.x+lengthdir_x(al,_g.angle)+lengthdir_x(ac,_g.angle+90),y:_g.y+lengthdir_y(al,_g.angle)+lengthdir_y(ac,_g.angle+90)};}
    var r0=sh=="ring" ? _g.inner : 0,r=sqrt(lerp(r0*r0,_g.radius*_g.radius,_u)),a;
    if(sh=="sector")a=_g.angle-_g.span*.5+_g.span*_v;
    else if(sh=="ring" && variable_struct_exists(_g,"gap_width") && _g.gap_width>0)a=_g.gap_angle+_g.gap_width*.5+(360-_g.gap_width)*_v;
    else a=360*_v;
    return {x:_g.x+lengthdir_x(r,a),y:_g.y+lengthdir_y(r,a)};
}
function geo_area(_g) {
    if(geo_is_checker(_g))return array_length(geo_checker_cells(_g))*_g.radius*_g.radius;
    if(geo_is_line(_g))return _g.radius*_g.width;
    var a=pi*(_g.radius*_g.radius-sqr(geo_inner(_g)));
    if(_g.shape=="sector")a*=_g.span/360;
    if(_g.shape=="ring" && variable_struct_exists(_g,"gap_width"))a*=(360-_g.gap_width)/360;
    return a;
}
/// Angular range [start, span] covered by the shape (degrees, counter-clockwise).
function geo_arc(_g) {
    if(_g.shape=="sector")return [_g.angle-_g.span*.5,_g.span];
    if(_g.shape=="ring" && variable_struct_exists(_g,"gap_width") && _g.gap_width>0)return [_g.gap_angle+_g.gap_width*.5,360-_g.gap_width];
    return [0,360];
}
/// Filled band between radii r0..r1 over the shape's arc, or for lines the length range l0..l1 (one primitive batch).
function geo_fill_band(_g,_r0,_r1,_col,_alpha) {
    if(_r1<=_r0)return;
    draw_set_color(_col);draw_set_alpha(_alpha);
    if(geo_is_checker(_g)) {
        // countdown inside every cell: a centred square from _r0 to _r1 (fractions of the cell)
        var cells=geo_checker_cells(_g),c=_g.radius,o1=c*(1-_r1)*.5,o0=c*(1-_r0)*.5;
        for(var i=0;i<array_length(cells);i++) {
            var x0=cells[i][0],y0=cells[i][1];
            if(_r0<=0)draw_rectangle(x0+o1,y0+o1,x0+c-o1-1,y0+c-o1-1,false);
            else {draw_rectangle(x0+o1,y0+o1,x0+c-o1-1,y0+o0-1,false);draw_rectangle(x0+o1,y0+c-o0,x0+c-o1-1,y0+c-o1-1,false);draw_rectangle(x0+o1,y0+o0,x0+o0-1,y0+c-o0-1,false);draw_rectangle(x0+c-o0,y0+o0,x0+c-o1-1,y0+c-o0-1,false);}
        }
        return;
    }
    if(geo_is_line(_g)) {
        var nx=lengthdir_x(_g.width*.5,_g.angle+90),ny=lengthdir_y(_g.width*.5,_g.angle+90),ax=_g.x+lengthdir_x(_r0,_g.angle),ay=_g.y+lengthdir_y(_r0,_g.angle),bx=_g.x+lengthdir_x(_r1,_g.angle),by=_g.y+lengthdir_y(_r1,_g.angle);
        draw_primitive_begin(pr_trianglelist);
        draw_vertex(ax+nx,ay+ny);draw_vertex(bx+nx,by+ny);draw_vertex(bx-nx,by-ny);draw_vertex(ax+nx,ay+ny);draw_vertex(bx-nx,by-ny);draw_vertex(ax-nx,ay-ny);
        draw_primitive_end();return;
    }
    var arc=geo_arc(_g),steps=max(6,ceil(arc[1]/(_r1>200 ? 3 : 6)));
    // perf 03.12.2026: the end points of one step are the start points of the next (same angle), so each is computed once
    var gx=_g.x,gy=_g.y,a0=arc[0],sp=arc[1],full=_r0<=.5,ox=gx+lengthdir_x(_r1,a0),oy=gy+lengthdir_y(_r1,a0),ix=gx+lengthdir_x(_r0,a0),iy=gy+lengthdir_y(_r0,a0);
    draw_primitive_begin(pr_trianglelist);
    for(var i=0;i<steps;i++) {
        var b=a0+sp*(i+1)/steps,px=gx+lengthdir_x(_r1,b),py=gy+lengthdir_y(_r1,b);
        if(full){draw_vertex(gx,gy);draw_vertex(ox,oy);draw_vertex(px,py);}
        else {
            var jx=gx+lengthdir_x(_r0,b),jy=gy+lengthdir_y(_r0,b);
            draw_vertex(ix,iy);draw_vertex(ox,oy);draw_vertex(px,py);draw_vertex(ix,iy);draw_vertex(px,py);draw_vertex(jx,jy);
            ix=jx;iy=jy;
        }
        ox=px;oy=py;
    }
    draw_primitive_end();
}
/// Range of the shape along its fill axis: radius band for round shapes, length for lines.
function geo_extent(_g) {if(geo_is_checker(_g))return [0,1];return geo_is_line(_g) ? [0,_g.radius] : [geo_inner(_g),_g.radius];}
function geo_fill(_g,_col,_alpha) {var e=geo_extent(_g);geo_fill_band(_g,e[0],e[1],_col,_alpha);}
/// Element from a hazard kind or a colour (fallback for callers that only pass a colour).
function hz_element_of(_kind) {
    if(is_string(_kind)) {
        if(string_pos("ice",_kind)>0 || string_pos("frost",_kind)>0)return 2;
        if(string_pos("void",_kind)>0 || string_pos("arcane",_kind)>0 || string_pos("dual",_kind)>0)return 4;
        if(string_pos("lightning",_kind)>0 || string_pos("storm",_kind)>0)return 3;
        if(string_pos("swamp",_kind)>0 || string_pos("acid",_kind)>0 || string_pos("poison",_kind)>0)return (string_pos("roots",_kind)>0 || string_pos("stomp",_kind)>0 || string_pos("wave",_kind)>0 || string_pos("emerge",_kind)>0) ? 5 : 6;
        if(string_pos("slam",_kind)>0 || string_pos("charge",_kind)>0 || string_pos("thorn",_kind)>0)return 5; // a body that lands or rushes, thorns out of the ground (K46: they fell back to fire): earth and dust
        return 1;
    }
    var r=colour_get_red(_kind),g=colour_get_green(_kind),b=colour_get_blue(_kind);
    if(b>r && b>g)return r>g ? 4 : 2;
    if(g>r && g>=b)return 6;
    return 1;
}

/// Short crackling arcs inside the area (lightning), regenerated every 50 ms.
function hz_crackle(_g,_t,_k,_seed=0) {
    if(_k<=0 || vfx_quality()==0)return;
    var pal=vfx_palette(3),tick=floor(_t*20),n=clamp(round(geo_area(_g)/9000),2,10);
    for(var i=0;i<n;i++) {
        var u=vfx_hash(i,tick+_seed)*.5+.5,v=vfx_hash(i+31,tick+_seed)*.5+.5,p=geo_sample(_g,u,v),x0=p.x,y0=p.y,ang=vfx_hash(i+5,tick)*180;
        for(var s=0;s<3;s++){var x1=x0+lengthdir_x(5,ang+vfx_hash(s,tick+i)*60),y1=y0+lengthdir_y(5,ang+vfx_hash(s,tick+i)*60);
            if(!telegraph_contains(_g,x1,y1))break;vfx_pixel_line(x0,y0,x1,y1,1,s==0 ? pal[2] : pal[1],_k*(1-s*.25));x0=x1;y0=y1;}
    }
}

// ---------------- Telegraph (warning) ----------------
/// Test of the user (03.12.2026: "alle Gefahrenwarnungen ausschalten, dann kann ich besser entscheiden, wo man sie
/// braucht"): no warning of an enemy attack is drawn; timing, hit test and the picture of the attack itself stay. true
/// shows them again (tests that read the warning pixels set it, tests/class_dragon_harness.gml).
global.hazard_warnings_shown=false;
/// Queue an enemy warning; drawn by telegraph_flush() sorted by time to impact. _el: element (-1 = from colour).
/// Since 30.11.2026 there is no marker any more (user decision: all danger markings go): a warning without a look of
/// its own gets the precursor of its element and shape (hz_auto_look, scripts/hazard_looks).
function telegraph_draw(_g,_color,_el=-1,_look="",_extra=undefined) {
    if(!variable_global_exists("tg_queue"))global.tg_queue=[];
    if(_el==-1)_el=hz_element_of(_color);
    if(_look=="")_look=hz_auto_look(_g,_el);
    var c={shape:_g.shape,x:_g.x,y:_g.y,radius:_g.radius,angle:_g.angle,span:_g.span,width:_g.width,inner:_g.inner,elapsed:_g.elapsed,duration:_g.duration};
    if(variable_struct_exists(_g,"parity")){c.parity=_g.parity;c.bounds=_g.bounds;}
    if(variable_struct_exists(_g,"height"))c.height=_g.height;
    if(variable_struct_exists(_g,"gap_width")){c.gap_width=_g.gap_width;c.gap_angle=_g.gap_angle;}
    if(variable_struct_exists(_g,"dragon"))c.dragon=true; // the dragon's precursors carry no tint and no cracks (hz_pre_render; lost in this copy until 02.12.2026)
    array_push(global.tg_queue,{g:c,col:_color,el:_el,remain:max(0,_g.duration-_g.elapsed),look:_look,extra:_extra});
}
/// Draw all queued warnings: later impacts first and faint, the next impact last and fully readable (FFXIV-like
/// priority). Every warning is the precursor of its attack (hz_pre_render): no tint with a countdown, no outline.
function telegraph_flush() {
    // hazard elements drawn in the frame that just ended (perf metric): precursors plus active pictures
    var cap=hz_pre_cap(),frame=variable_global_exists("hz_frame") ? global.hz_frame : 0;
    global.hz_last=(variable_global_exists("hz_pre_left") ? cap-global.hz_pre_left+round(cap*.3)-global.hz_pre_left_late : 0)
        +((variable_global_exists("hz_act_frame") && global.hz_act_frame==frame) ? hz_act_cap()-global.hz_act_left : 0);
    global.hz_frame=frame+1;
    global.hz_pre_left=cap;global.hz_pre_left_late=round(cap*.3);global.hz_pre_later=false;hz_boss_rect(); // precursor elements per frame
    if(!variable_global_exists("tg_queue") || array_length(global.tg_queue)==0)return;
    if(!global.hazard_warnings_shown){global.tg_queue=[];return;} // warnings switched off (test of the user, 03.12.2026)
    var q=global.tg_queue,soon=999;
    for(var i=0;i<array_length(q);i++)soon=min(soon,q[i].remain);
    array_sort(q,function(_a,_b){return _b.remain-_a.remain;});
    // precursor looks ("Die Attacke ist die Warnung", scripts/hazard_looks) share the order: soonest on top, later dimmed
    for(var i=0;i<array_length(q);i++)hz_pre_render(q[i].g,q[i].col,q[i].el,q[i].remain>soon+.45,q[i].look,q[i].extra);
    global.tg_queue=[];draw_set_alpha(1);draw_set_color(c_white);
}
/// Precursors stay pale against the phase that hurts (user order 28.11.): HZ_PRE_K scales them (scripts/hazard_looks).
#macro HZ_PRE_K .82
/// Particles that circle a beam on all sides (order 28.11.): a helix around the beam axis. _front false draws the half
/// that passes behind the beam (dimmer, before the body), true the half in front of it (brighter, after the body).
/// They reach a little beyond the hit width on purpose: small, moving and loose, they read as part of the ability,
/// while the solid body between the edge lines stays the area that hurts.
function vfx_beam_orbit(_g,_len,_hw,_el,_fade,_seed,_front) {
    if(_fade<=0 || _len<60)return;
    // Strands of particles wind around the beam like a spiral: each strand is a chain of dots whose sideways position
    // follows a sine along the beam (the circle seen from the side) and whose depth follows the cosine. The dots travel
    // outward and the spiral turns.
    var pal=vfx_palette(_el),t=current_time/1000,ux=lengthdir_x(1,_g.angle),uy=lengthdir_y(1,_g.angle),nx=-uy,ny=ux,q=vfx_quality();
    var strands=q==0 ? 2 : 4,stepd=q==0 ? 10 : 6,rad=_hw+16,flow=frac(t*1.6)*stepd;
    if(!_front)gpu_set_blendmode(bm_add);
    for(var s=0;s<strands;s++)for(var d=18+flow;d<_len-10;d+=stepd) {
        var ph=d*.052-t*7+s*6.2832/strands+_seed,dep=cos(ph);
        if((dep>=0)!=_front)continue;
        var near=.5+.5*dep,off=sin(ph)*rad*(1+.12*sin(d*.021+t*3+s)),px=_g.x+ux*d+nx*off,py=_g.y+uy*d+ny*off; // near 1 = closest to the viewer
        var ends=clamp((d-18)/40,0,1)*clamp((_len-d)/60,0,1);
        if(_front){var big=near>.6;vfx_px(px-(big ? 1 : 0),py-(big ? 1 : 0),big ? 4 : 2,big ? merge_color(pal[2],c_white,.7) : pal[2],_fade*ends*(.8+.2*near));}
        else vfx_px(px,py,3,pal[1],_fade*ends*(.4+.4*near));
    }
    gpu_set_blendmode(bm_normal);draw_set_alpha(1);draw_set_color(c_white);
}

// ---------------- Beams and charges ----------------
/// Coherent beam stream over the exact line geometry g (x,y origin, angle, radius = length, width). Body layers flicker
/// inside the hit width; a 1-px boundary marks the sides; particles flow from the origin outward. Drawn only up to the
/// view edge (the hitbox may continue off screen). _age/_active on the hazard clock; after _active it dissipates.
function vfx_beam_stream(_g,_el,_age,_active,_seed=0) {
    if(_el==1 && FX_HD_HAZARDS){vfx_beam_fire_hd(_g,_age,_active,_seed);return;}
    var pal=vfx_palette(_el),t=current_time/1000,r=combat_view_rect(),vis=200,corners=[[r.left,r.top],[r.right,r.top],[r.left,r.bottom],[r.right,r.bottom]];
    for(var i=0;i<4;i++)vis=max(vis,(corners[i][0]-_g.x)*lengthdir_x(1,_g.angle)+(corners[i][1]-_g.y)*lengthdir_y(1,_g.angle)+40);
    var len=min(_g.radius,vis),fade=_age<=_active ? 1 : clamp(1-(_age-_active)/.25,0,1);if(fade<=0 || len<4)return;
    var hw=_g.width*.5*(.35+.65*fade),ux=lengthdir_x(1,_g.angle),uy=lengthdir_y(1,_g.angle),nx=-uy,ny=ux,seg=4,n=max(2,ceil(len/seg)),flash=clamp(1-_age/.1,0,1);
    if(_age<=_active)vfx_beam_orbit(_g,len,_g.width*.5,_el,fade,_seed,false); // half of the circling particles pass behind the beam
    var layers=[[1,pal[0],.85,.16],[.74,pal[1],.95,.12],[.4,merge_color(pal[2],pal[1],.3),1,.1],[.15,c_white,.9,.08]];
    for(var L=0;L<4;L++) {
        var wl=layers[L][0],amp=layers[L][3];draw_set_color(layers[L][1]);draw_set_alpha(layers[L][2]*fade);draw_primitive_begin(pr_trianglestrip);
        for(var i=0;i<=n;i++) {
            // smooth waves travelling outward (three wavelengths): licking flames instead of per-segment jitter
            var d=min(len,i*seg),grow=clamp(d/40,.4,1);
            var wave=.5*sin(d*.045-t*14+L*1.3+_seed)+.3*sin(d*.11-t*23+L*2.1)+.2*sin(d*.27-t*37+L);
            var w=hw*wl*grow*clamp(1-amp+amp*wave+flash*.25,.2,1),cx=_g.x+ux*d,cy=_g.y+uy*d;
            if(L==3)w*=clamp(1-d/(len*.55),0,1); // white-hot core only near the mouth
            var side=.5*sin(d*.06-t*11+L)*amp*hw*.25;   // slight lateral sway, always inside the hit width
            draw_vertex(cx+nx*(w+side),cy+ny*(w+side));draw_vertex(cx-nx*(w-side),cy-ny*(w-side));
        }
        draw_primitive_end();
    }
    // side boundaries exactly at the hit width (WYSIWYG), steady so the safe side is readable
    var bcol=merge_color(pal[0],c_black,.25);
    vfx_pixel_line(_g.x+nx*hw,_g.y+ny*hw,_g.x+ux*len+nx*hw,_g.y+uy*len+ny*hw,1,bcol,.9*fade);
    vfx_pixel_line(_g.x-nx*hw,_g.y-ny*hw,_g.x+ux*len-nx*hw,_g.y+uy*len-ny*hw,1,bcol,.9*fade);
    // flowing particles (embers / shards / sparks), always inside the width
    var cnt=min(140,round(len/9))*(vfx_quality()==0 ? .5 : 1);
    for(var i=0;i<cnt;i++) {
        var h1=vfx_hash(i,_seed+3)*.5+.5,h2=vfx_hash(i,_seed+9)*.5+.5,h3=vfx_hash(i,_seed+21)*.5+.5;
        var d=frac(h1+t*(1.1+h3*.9)*(380/max(200,len)))*len,ac=(h2-.5)*1.7*hw*.85,px=_g.x+ux*d+nx*ac,py=_g.y+uy*d+ny*ac;
        var col=d<len*.25 ? pal[2] : (h3>.5 ? pal[1] : pal[0]),sz=h3>.8 ? 2 : 1;
        draw_set_alpha(fade*(.55+.45*h3));draw_set_color(col);draw_rectangle(round(px),round(py),round(px)+sz-1,round(py)+sz-1,false);
    }
    // mouth flare: small, flickering
    var fl=hw*(.55+.08*sin(t*33));
    draw_set_alpha(.8*fade);draw_set_color(pal[1]);draw_circle(round(_g.x),round(_g.y),max(3,fl),false);
    draw_set_color(pal[2]);draw_circle(round(_g.x),round(_g.y),max(2,fl*.55),false);
    draw_set_alpha(1);draw_set_color(c_white);
    if(_age<=_active)vfx_beam_orbit(_g,len,_g.width*.5,_el,fade,_seed,true);
}
/// Graphics overhaul (26.11. Ergänzung): danger surfaces may be redesigned in the HD-2D style. Fire beams first (showcase);
/// false shows the previous stream for an A/B comparison.
#macro FX_HD_HAZARDS true
/// Fire beam in the HD-2D style over the exact line geometry (WYSIWYG, G15):
/// - the full hit width carries a clear warm tint (semi-transparent, the fire light on the ground shows through);
/// - no edge lines and no disc at the mouth since 29.11.2026 (review picture 3): the flames carry the form;
/// - inside: licking flame tongues (noise along the beam, never wider than the hit width), a white-hot flickering core,
///   hot spots that race outward; at the mouth a flare with short pixel rays.
/// Glow, heat shimmer, ground light and sparks come from fx_attacks (world layer and FXP_TOP).
function vfx_beam_fire_hd(_g,_age,_active,_seed=0) {
    var t=current_time/1000,len=fx_beam_visible_len(_g.x,_g.y,_g.angle,_g.radius),fade=_age<=_active ? 1 : clamp(1-(_age-_active)/.25,0,1);
    if(fade<=0 || len<4)return;
    // after the active time it dissipates like the previous stream: shrinks to 35 % width, turns grey, loses its edges
    var dis=_age>_active,hw=_g.width*.5*(dis ? .35+.65*fade : 1),ux=lengthdir_x(1,_g.angle),uy=lengthdir_y(1,_g.angle),nx=-uy,ny=ux,seg=4,n=max(2,ceil(len/seg)),flash=dis ? 0 : clamp(1-_age/.1,0,1);
    var ramp=fxp_ramp(1),deep=merge_color(style_ramp(1,style_side())[3],c_black,.2); // deepest layer: shadow of the fire ramp (enemy accent, style_colors)
    if(!dis)vfx_beam_orbit(_g,len,_g.width*.5,1,fade,_seed,false); // half of the circling particles pass behind the beam
    if(dis){var gr=c_gray;ramp=[merge_color(ramp[0],gr,.6),merge_color(ramp[1],gr,.6),merge_color(ramp[2],gr,.6),merge_color(ramp[3],gr,.6),merge_color(ramp[4],gr,.6)];deep=merge_color(deep,gr,.6);}
    // 1) the whole hit width: warm tint, a little stronger in the first frames
    //    it opens from the mouth like the flames (35 % of the width at the origin, full after 36 px): no box starts
    //    beside the head before the fire begins (review picture 3, 29.11.2026)
    draw_set_color(deep);draw_set_alpha((.5+.25*flash)*fade);draw_primitive_begin(pr_trianglestrip);
    for(var tq=0;tq<=4;tq++){var td=tq<4 ? min(len,tq*12) : len,tw=hw*clamp(td/36,.35,1);draw_vertex(_g.x+ux*td+nx*tw,_g.y+uy*td+ny*tw);draw_vertex(_g.x+ux*td-nx*tw,_g.y+uy*td-ny*tw);}
    draw_primitive_end();
    // 2) flame tongues: three layers whose width wavers with travelling noise, always inside the hit width
    var layers=[[.95,ramp[3],.8],[.66,ramp[2],.9],[.38,ramp[1],.95]];
    for(var L=0;L<3;L++) {
        var wl=layers[L][0];draw_set_color(layers[L][1]);draw_set_alpha(layers[L][2]*fade);draw_primitive_begin(pr_trianglestrip);
        for(var i=0;i<=n;i++) {
            var d=min(len,i*seg),grow=clamp(d/36,.35,1);
            // the outer layer never drops below ~86 % of the hit width and the inner ones stay fuller (density pass 28.11.):
            // the tongues overlap into one body, no dark gaps open between them
            var lo=L==0 ? .86 : (L==1 ? .52 : .34); // inner layers waver far more (29.11.2026): licking tongues instead of straight bands
            var w1=lo+(1-lo)*(.5+.5*sin(d*.07-t*17+L*1.9+_seed))*(.6+.4*sin(d*.19-t*29+L*.7));
            var w2=lo+(1-lo)*(.5+.5*sin(d*.07-t*17+L*1.9+_seed+2.1))*(.6+.4*sin(d*.23-t*31+L*1.3));
            var cx=_g.x+ux*d,cy=_g.y+uy*d,wa=hw*wl*grow*min(1,w1+flash*.3),wb=hw*wl*grow*min(1,w2+flash*.3);
            draw_vertex(cx+nx*wa,cy+ny*wa);draw_vertex(cx-nx*wb,cy-ny*wb);
        }
        draw_primitive_end();
    }
    // 2b) flame licks along both edges, inside the hit width, leaning back against the flow
    if(!dis)for(var d=10+frac(t*3)*14;d<len-8;d+=14) {
        for(var sd=-1;sd<=1;sd+=2) {
            var hsh=vfx_hash(floor(d/14)+sd*7,_seed+floor(t*9))*.5+.5;if(hsh<.6)continue; // irregular: no regular pattern along the beam
            var ex=_g.x+ux*(d+hsh*9)+nx*hw*sd*.98,ey=_g.y+uy*(d+hsh*9)+ny*hw*sd*.98,tip=hw*(.18+.2*hsh);
            draw_set_color(ramp[2]);draw_set_alpha(.7*fade);
            draw_triangle(ex,ey,ex+ux*6,ey+uy*6,ex-ux*(4+6*hsh)-nx*tip*sd,ey-uy*(4+6*hsh)-ny*tip*sd,false);
        }
    }
    // 3) white-hot core: flickering, strongest near the mouth
    var cw=max(1,round(hw*.16*(1+.25*sin(t*41))));
    draw_set_color(ramp[0]);draw_set_alpha(.95*fade);draw_line_width(round(_g.x),round(_g.y),round(_g.x+ux*len*.7),round(_g.y+uy*len*.7),cw);
    // 4) hot spots racing outward: dense and gathered towards the centre line (density pass 28.11.: one every 6 px
    //    instead of 16, offsets from two hashes so most lie near the core), each drawn as a short streak along the flow
    var cnt=min(110,round(len/6))*(vfx_quality()==0 ? .4 : (vfx_quality()==1 ? .7 : 1));
    for(var i=0;i<cnt;i++) {
        var h1=vfx_hash(i,_seed+3)*.5+.5,h2=vfx_hash(i,_seed+9)*.5+.5,h3=vfx_hash(i,_seed+17)*.5+.5,d=frac(h1+t*(1.6+h2))*len,o=(h2+h3-1)*hw*.82;
        var px=round(_g.x+ux*d+nx*o),py=round(_g.y+uy*d+ny*o),s=h2>.7 ? 2 : 1,tx=round(px-ux*3),ty=round(py-uy*3);
        draw_set_alpha(fade*(1-d/len*.6));draw_set_color(d<len*.3 ? ramp[0] : ramp[1]);draw_rectangle(px,py,px+s-1,py+s-1,false);
        draw_set_alpha(fade*(1-d/len*.6)*.6);draw_rectangle(tx,ty,tx+s-1,ty+s-1,false);
    }
    // 5) no edge lines (user order 29.11.2026, review picture 3): the fire itself shows its reach
    if(dis){draw_set_alpha(1);draw_set_color(c_white);return;} // no flare once it no longer hurts
    // 6) mouth flare: soft light without a disc and short rays that only point along the fire
    var fl=hw*(.6+.1*sin(t*33)),fx0=_g.x+ux*hw*.5,fy0=_g.y+uy*hw*.5;
    gpu_set_blendmode(bm_add);hz_soft_glow(fx0,fy0,fl*2.6,ramp[2],.5*fade);hz_soft_glow(fx0,fy0,fl*1.3,ramp[0],.6*fade);gpu_set_blendmode(bm_normal);
    for(var k=0;k<5;k++){var a=_g.angle+(k-2)*24+sin(t*19+k*2.3)*7,r0=fl*.5,r1=fl*(1.5+.35*sin(t*23+k));vfx_pixel_line(_g.x+lengthdir_x(r0,a),_g.y+lengthdir_y(r0,a),_g.x+lengthdir_x(r1,a),_g.y+lengthdir_y(r1,a),1,ramp[1],.8*fade);}
    draw_set_alpha(1);draw_set_color(c_white);
    vfx_beam_orbit(_g,len,_g.width*.5,1,fade,_seed,true);
}
/// Energy gathering at an origin (mouth, hand, staff): particles converge, the core grows and brightens with p (0..1).
/// Reusable for every element (fire embers, ice motes, arcane sparks, lightning crackle).
function vfx_charge(_x,_y,_p,_el,_radius=60,_seed=0) {
    if(_p<=0)return;
    var pal=vfx_palette(_el),t=current_time/1000,n=vfx_quality()==0 ? 10 : 22,x0=round(_x),y0=round(_y);
    for(var i=0;i<n;i++) {
        var h1=vfx_hash(i,_seed+2)*.5+.5,h2=vfx_hash(i,_seed+5)*.5+.5,life=frac(t*(1.4+h2)+h1),a=h1*360+t*40*(h2-.5);
        var d=_radius*(1-life)*(.5+.5*h2),px=x0+lengthdir_x(d,a),py=y0+lengthdir_y(d,a);
        draw_set_alpha(_p*(.3+.7*life));draw_set_color(life>.7 ? pal[2] : pal[1]);
        if(_el==3 && h2>.6)vfx_pixel_line(px,py,px+lengthdir_x(3,a+90),py+lengthdir_y(3,a+90),1,pal[2],_p*life);
        else draw_rectangle(round(px),round(py),round(px)+(h2>.75 ? 1 : 0),round(py)+(h2>.75 ? 1 : 0),false);
    }
    var core=2+7*_p+sin(t*24)*_p;
    draw_set_alpha(.35*_p);draw_set_color(pal[0]);draw_circle(x0,y0,core*1.9,false);
    draw_set_alpha(.8*_p);draw_set_color(pal[1]);draw_circle(x0,y0,core,false);
    draw_set_alpha(_p);draw_set_color(pal[2]);draw_circle(x0,y0,max(1,core*.45),false);
    if(vfx_quality()>0)vfx_glow_disc(x0,y0,core*3,pal[1],.15*_p);
    draw_set_alpha(1);draw_set_color(c_white);
}
