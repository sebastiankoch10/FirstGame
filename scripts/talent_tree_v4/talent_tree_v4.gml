/// Talent tree as a star map (user choice 01.12.2026, concept "Talentbaum-Mix 1+3" of Codex:
/// FirstGame_ArtPack/ui/menu_style_tests_2026-11/talent_tree_mix_1_3_2026-12-01.png; docs/Design/Progression & Builds.md
/// "Oberflaeche"). The tree fills its dark field: a compass star in the middle, fine curved golden lines, small nodes as
/// plain pearls, medium nodes with their icon in a gold rim, large nodes with an ornate rim and four points. The layout is
/// radial: every area takes a quarter around the compass, deeper nodes lie further out. A layout taken over from the
/// editor (talent_layout_live) replaces the computed one for its class. Drawing and layout only; the talents themselves
/// (effects, costs, requirements, ranks) live in scripts/talents and are never changed here.
/// The second half of this file is the talent tree editor (tte_*): a separate draft mode of the title menu
/// (development builds) that edits layout data only and hands it over as text.

#macro TT4_SMALL 0
#macro TT4_MID 1
#macro TT4_BIG 2

function tt4_radius(_size) {return _size==TT4_BIG ? 20 : (_size==TT4_MID ? 13 : 6);}
/// Room a node keeps around it in the layout: the large ring with its points and the label below, the medium rim.
function tt4_clear(_size) {return _size==TT4_BIG ? 38 : (_size==TT4_MID ? 18 : 7);}
/// Nodes of a class tree: the general nodes and the ones of the class, in definition order.
function tt4_class_defs(_cls) {var defs=talent_definitions(),out=[];for(var i=0;i<array_length(defs);i++)if(defs[i].tree=="general" || defs[i].tree==_cls)array_push(out,defs[i]);return out;}
function tt4_def_size(_d) {return variable_struct_exists(_d,"big") ? TT4_BIG : (variable_struct_exists(_d,"mid") ? TT4_MID : TT4_SMALL);}
/// Layouts taken over from the editor, per class: {Klasse: {id: {x, y, s}}} with x/y from 0 to 1 over the tree field and
/// s the visual size. Empty until the user hands a draft over and it is taken into the game.
function talent_layout_live() {static L={};return L;}
/// Star-map layout of a class tree in the rectangle _x/_y/_w/_h: [{id, d, size, big, mid, area, depth, lane, x, y, r}].
/// big/mid keep the meaning of the talent (large nodes own the auto hits and the element ring); size is the look.
/// Since 03.12.2026 (user: "alle Sachen zu nah beieinander, unuebersichtlich"; the large nodes sat on top of each other
/// next to the compass) a radial tree like the concept of Codex: every area is a sector around the compass, as wide as
/// its branches need, turned toward its corner (Kampf upper left, Magie upper right, Bewegung lower left, Ueberleben lower
/// right). Each branch keeps its own angle range, the heaviest branch in the middle, so lines do not cross; along a
/// branch the nodes keep their size apart (tt4_clear) and every branch from the compass is stretched until it reaches
/// the rounded rectangle of the field. The chain of the four large nodes runs out into the Kampf corner.
function tt4_layout(_cls,_x,_y,_w,_h,_use_live=true) {
    var defs=tt4_class_defs(_cls),list=[],cx=_x+_w/2,cy=_y+_h/2,idx={},hub=52,step=10,pad=8,sq=3.2,rx=_w/2-26,ry=_h/2-26;
    for(var i=0;i<array_length(defs);i++){var d=defs[i];idx[$ d.id]=i;array_push(list,{id:d.id,d:d,size:tt4_def_size(d),big:variable_struct_exists(d,"big"),mid:variable_struct_exists(d,"mid"),area:talent_area(d.id),depth:0,lane:0,x:cx,y:cy,r:7,par:-1,kids:[],w:0,ang:0,dist:0});}
    var n=array_length(list),maxdep=0;
    // depth: the longest chain of requirements inside the area, whatever the definition order
    for(var pass=0;pass<n;pass++) {
        var changed=false;
        for(var i=0;i<n;i++){var a=list[i],dd=0;for(var k=0;k<array_length(a.d.req);k++){var q=a.d.req[k][0];if(variable_struct_exists(idx,q) && list[idx[$ q]].area==a.area)dd=max(dd,list[idx[$ q]].depth+1);}if(dd!=a.depth){a.depth=dd;changed=true;}}
        if(!changed)break;
    }
    // parent: the deepest requirement inside the area; the branch hangs from it
    for(var i=0;i<n;i++){var a=list[i];maxdep=max(maxdep,a.depth);for(var k=0;k<array_length(a.d.req);k++){var q=a.d.req[k][0];if(variable_struct_exists(idx,q)){var j=idx[$ q];if(list[j].area==a.area && list[j].depth==a.depth-1 && a.par<0)a.par=j;}}if(a.par>=0)array_push(list[a.par].kids,i);}
    // weight of a branch: its leaves (large and medium nodes count more), from the outside in
    var own=[1,1.6,2.6];
    for(var dp=maxdep;dp>=0;dp--)for(var i=0;i<n;i++)if(list[i].depth==dp){var a=list[i],s=0;for(var k=0;k<array_length(a.kids);k++)s+=list[a.kids[k]].w;a.w=max(own[a.size],s);}
    // sectors in turn around the compass, as wide as their weight, turned so each lies as near its corner as it can
    var areas=["magic","fight","move","survive"],target=[32,148,212,328],gap=12,tot=[0,0,0,0],W=0,roots=[[],[],[],[]];
    for(var i=0;i<n;i++)if(list[i].par<0)for(var a=0;a<4;a++)if(list[i].area==areas[a]){array_push(roots[a],i);tot[a]+=list[i].w;W+=list[i].w;}
    var span=[],best=-1,best_err=0;for(var a=0;a<4;a++)span[a]=(360-4*gap)*tot[a]/max(1,W);
    for(var s0=0;s0<360;s0+=2){var a0=s0,err=0;for(var a=0;a<4;a++){var dv=angle_difference(a0+span[a]/2,target[a]);err+=dv*dv;a0+=span[a]+gap;}if(best<0 || err<best_err){best=s0;best_err=err;}}
    var a0=best;
    for(var a=0;a<4;a++) {
        var rs=tt4_centre_order(list,roots[a]),lo=a0,x0=lo;
        for(var k=0;k<array_length(rs);k++) {
            var part=span[a]*list[rs[k]].w/max(.001,tot[a]);tt4_branch_angles(list,rs[k],x0,x0+part);tt4_branch_dist(list,rs[k],hub+step,step);x0+=part;
            // stretch the branch until its outermost node reaches the rounded rectangle of the field
            var mem=[rs[k]],qi=0;while(qi<array_length(mem)){var b=list[mem[qi]];for(var c=0;c<array_length(b.kids);c++)array_push(mem,b.kids[c]);qi++;}
            var kk=99;for(var m=0;m<array_length(mem);m++){var b=list[mem[m]],ux=dcos(b.ang),uy=dsin(b.ang),f=1/power(power(abs(ux),sq)+power(abs(uy),sq),1/sq),ext=point_distance(0,0,rx*ux*f,ry*uy*f);kk=min(kk,(ext-tt4_clear(b.size)-hub)/max(1,b.dist-hub));}
            kk=clamp(kk,.55,3.4);
            for(var m=0;m<array_length(mem);m++){var b=list[mem[m]],dd=hub+(b.dist-hub)*kk;b.x=cx+lengthdir_x(dd,b.ang);b.y=cy+lengthdir_y(dd,b.ang);b.lane=m;}
        }
        a0+=span[a]+gap;
    }
    // what is still too close is pushed apart; every orb stays inside the field and clear of the compass
    var lx0=_x+8,ly0=_y+22,lx1=_x+_w-8,ly1=_y+_h-22;
    for(var it=0;it<120;it++) {
        var moved=false;
        for(var i=0;i<n;i++)for(var j=i+1;j<n;j++) {
            var na=list[i],nb=list[j],need=tt4_clear(na.size)+tt4_clear(nb.size)+pad,dx=nb.x-na.x,dy=nb.y-na.y,dd=sqrt(dx*dx+dy*dy);
            if(dd>=need)continue;
            if(dd<.01){dx=1;dy=(i mod 2)*2-1;dd=sqrt(2);}
            var push=(need-dd)/2+.3;na.x-=dx/dd*push;na.y-=dy/dd*push;nb.x+=dx/dd*push;nb.y+=dy/dd*push;moved=true;
        }
        for(var i=0;i<n;i++) {
            var b=list[i],rr=tt4_clear(b.size)+2,dc=point_distance(cx,cy,b.x,b.y);
            if(dc<hub+rr){var ha=dc<.01 ? 90+i*37 : point_direction(cx,cy,b.x,b.y);b.x=cx+lengthdir_x(hub+rr,ha);b.y=cy+lengthdir_y(hub+rr,ha);}
            var rv=tt4_radius(b.size)+(b.size==TT4_BIG ? 12 : 2);b.x=clamp(b.x,lx0+rv,lx1-rv);b.y=clamp(b.y,ly0+rv,ly1-rv);
        }
        if(!moved)break;
    }
    for(var i=0;i<n;i++){list[i].x=round(list[i].x);list[i].y=round(list[i].y);}
    var live=talent_layout_live(),adopted=(_use_live && variable_struct_exists(live,_cls)) ? live[$ _cls] : undefined;
    for(var i=0;i<array_length(list);i++) {
        var n=list[i];
        if(is_struct(adopted) && variable_struct_exists(adopted,n.id)){var p=adopted[$ n.id];n.x=round(_x+p.x*_w);n.y=round(_y+p.y*_h);n.size=p.s;}
        n.r=tt4_radius(n.size);
    }
    return list;
}
/// Indices of _ids ordered with the heaviest branch in the middle and lighter ones outside (tt4_layout).
function tt4_centre_order(_list,_ids) {
    var srt=[];for(var i=0;i<array_length(_ids);i++)array_push(srt,_ids[i]);
    array_sort(srt,method({L:_list},function(_a,_b){return L[_b].w-L[_a].w;}));
    var out=[];for(var i=0;i<array_length(srt);i++){if((i mod 2)==0)array_push(out,srt[i]);else array_insert(out,0,srt[i]);}
    return out;
}
/// Angle of a node: the middle of its range; the children share the range by weight (tt4_layout).
function tt4_branch_angles(_list,_i,_lo,_hi) {
    var b=_list[_i];b.ang=(_lo+_hi)/2;if(array_length(b.kids)==0)return;
    b.kids=tt4_centre_order(_list,b.kids);var tw=0;for(var k=0;k<array_length(b.kids);k++)tw+=_list[b.kids[k]].w;
    var x0=_lo;for(var k=0;k<array_length(b.kids);k++){var part=(_hi-_lo)*_list[b.kids[k]].w/max(.001,tw);tt4_branch_angles(_list,b.kids[k],x0,x0+part);x0+=part;}
}
/// Distance from the compass along a branch: each node keeps its own room and that of its parent apart (tt4_clear).
function tt4_branch_dist(_list,_i,_base,_step) {
    var b=_list[_i];b.dist=_base+tt4_clear(b.size);
    for(var k=0;k<array_length(b.kids);k++)tt4_branch_dist(_list,b.kids[k],b.dist+tt4_clear(b.size)+_step,_step);
}
/// Dark star-map field (concept 3): deep blue, a lighter middle, still stars, faint chart rings, a thin gold frame.
function tt4_field_draw(_x,_y,_w,_h) {
    var cx=_x+_w/2,cy=_y+_h/2,t=current_time/1000;
    draw_set_alpha(1);draw_set_color(make_color_rgb(9,14,36));draw_rectangle(_x,_y,_x+_w,_y+_h,false);
    gpu_set_blendmode(bm_add);draw_set_alpha(.09);draw_set_color(make_color_rgb(40,70,160));draw_ellipse(_x+_w*.14,_y+_h*.08,_x+_w*.86,_y+_h*.92,false);
    draw_set_alpha(.07);draw_ellipse(_x+_w*.3,_y+_h*.24,_x+_w*.7,_y+_h*.76,false);gpu_set_blendmode(bm_normal);
    for(var i=0;i<150;i++) {
        var sx=round(_x+4+(vfx_hash(i,1)*.5+.5)*(_w-8)),sy=round(_y+4+(vfx_hash(i,2)*.5+.5)*(_h-8)),b=vfx_hash(i,3)*.5+.5,tw=.65+.35*sin(t*1.3+i);
        draw_set_alpha((.2+.6*b)*tw);draw_set_color(b>.85 ? c_white : make_color_rgb(140,165,225));draw_rectangle(sx,sy,sx+(b>.93 ? 1 : 0),sy+(b>.93 ? 1 : 0),false);
    }
    draw_set_color(make_color_rgb(80,100,170));
    for(var r=1;r<=3;r++){draw_set_alpha(.11);draw_ellipse(cx-_w*.15*r,cy-_h*.15*r,cx+_w*.15*r,cy+_h*.15*r,true);}
    draw_set_alpha(.06);draw_line(_x+8,cy,_x+_w-8,cy);draw_line(cx,_y+8,cx,_y+_h-8);
    draw_set_alpha(1);draw_set_color(mv3_col("gold"));draw_rectangle(_x,_y,_x+_w,_y+_h,true);
    draw_set_alpha(.45);draw_rectangle(_x+3,_y+3,_x+_w-3,_y+_h-3,true);draw_set_alpha(1);
}
/// Compass star in the middle of the tree: two gold rings, eight points (four long, four short), slowly turning.
function tt4_hub_draw(_cx,_cy) {
    var t=current_time/1000;
    gpu_set_blendmode(bm_add);draw_set_alpha(.16);draw_set_color(make_color_rgb(120,150,255));draw_circle(_cx,_cy,36,false);gpu_set_blendmode(bm_normal);
    draw_set_alpha(.75);draw_set_color(mv3_col("gold"));draw_circle(_cx,_cy,22,true);draw_circle(_cx,_cy,25,true);
    for(var k=0;k<8;k++) {
        var a=k*45+t*4,long=(k mod 2)==0,l=long ? 31 : 17,w=long ? 5 : 3;
        var tx=_cx+lengthdir_x(l,a),ty=_cy+lengthdir_y(l,a);
        draw_set_alpha(1);draw_set_color(long ? mv3_col("gold_light") : mv3_col("gold"));draw_triangle(_cx+lengthdir_x(w,a+90),_cy+lengthdir_y(w,a+90),tx,ty,_cx,_cy,false);
        draw_set_color(long ? make_color_rgb(196,146,66) : make_color_rgb(146,106,48));draw_triangle(_cx+lengthdir_x(w,a-90),_cy+lengthdir_y(w,a-90),tx,ty,_cx,_cy,false);
    }
    draw_set_color(c_white);draw_circle(_cx,_cy,3,false);draw_set_alpha(1);
}
/// Fine curved line between two nodes (concept 3), bowed away from the compass. _state 0 locked, 1 open, 2 learned,
/// 3 a guide line of the editor (dashed, faint).
function tt4_link_draw(_ax,_ay,_bx,_by,_state,_cx,_cy) {
    var mx=(_ax+_bx)/2,my=(_ay+_by)/2,len=point_distance(_ax,_ay,_bx,_by);if(len<1)return;
    var nx=-(_by-_ay)/len,ny=(_bx-_ax)/len,side=((mx-_cx)*nx+(my-_cy)*ny)>=0 ? 1 : -1,bend=min(26,len*.13)*side;
    var qx=mx+nx*bend,qy=my+ny*bend,seg=max(6,ceil(len/14)),px=_ax,py=_ay;
    var col=_state==2 ? mv3_col("gold_light") : (_state==1 ? mv3_col("gold") : (_state==3 ? make_color_rgb(150,170,220) : make_color_rgb(62,74,112)));
    draw_set_color(col);draw_set_alpha(_state==3 ? .4 : (_state==0 ? .75 : 1));
    for(var i=1;i<=seg;i++) {
        var u=i/seg,ex=sqr(1-u)*_ax+2*(1-u)*u*qx+sqr(u)*_bx,ey=sqr(1-u)*_ay+2*(1-u)*u*qy+sqr(u)*_by;
        if(_state!=3 || (i mod 2)==0){if(_state==2)draw_line_width(px,py,ex,ey,2);else draw_line(px,py,ex,ey);}
        px=ex;py=ey;
    }
    draw_set_alpha(1);
}
/// Distance from a point to the curved line of tt4_link_draw (clicks on editor guide lines).
function tt4_link_distance(_px,_py,_ax,_ay,_bx,_by,_cx,_cy) {
    var mx=(_ax+_bx)/2,my=(_ay+_by)/2,len=point_distance(_ax,_ay,_bx,_by);if(len<1)return point_distance(_px,_py,_ax,_ay);
    var nx=-(_by-_ay)/len,ny=(_bx-_ax)/len,side=((mx-_cx)*nx+(my-_cy)*ny)>=0 ? 1 : -1,bend=min(26,len*.13)*side,qx=mx+nx*bend,qy=my+ny*bend,best=100000;
    for(var i=0;i<=16;i++){var u=i/16,ex=sqr(1-u)*_ax+2*(1-u)*u*qx+sqr(u)*_bx,ey=sqr(1-u)*_ay+2*(1-u)*u*qy+sqr(u)*_by;best=min(best,point_distance(_px,_py,ex,ey));}
    return best;
}
/// One node. _state 0 locked, 1 open, 2 learned, 3 learned with an active element (_col). Small: a plain pearl;
/// medium: icon in a gold rim; large: ornate double rim with four points and a halo (concept 1).
function tt4_node_draw(_x,_y,_size,_state,_col,_icon,_focus,_frame=0) {
    var r=tt4_radius(_size),t=current_time/1000,gold=mv3_col("gold"),light=mv3_col("gold_light");
    if(_focus){gpu_set_blendmode(bm_add);draw_set_alpha(.28+.12*sin(t*5));draw_set_color(light);draw_circle(_x,_y,r+7,false);gpu_set_blendmode(bm_normal);draw_set_alpha(1);}
    draw_set_alpha(.6);draw_set_color(make_color_rgb(4,6,18));draw_circle(_x+1,_y+2,r+2,false);draw_set_alpha(1);
    if(_size==TT4_SMALL) {
        var base=_state==0 ? make_color_rgb(64,70,96) : (_state==1 ? make_color_rgb(176,186,210) : make_color_rgb(120,170,250));
        var hi=_state==0 ? make_color_rgb(104,110,136) : (_state==1 ? make_color_rgb(246,248,255) : make_color_rgb(226,240,255));
        draw_set_color(_state>=2 ? light : (_state==1 ? gold : make_color_rgb(80,86,112)));draw_circle(_x,_y,r+1,false);
        draw_set_color(base);draw_circle(_x,_y,r,false);draw_set_color(merge_color(base,hi,.5));draw_circle(_x-1,_y-1,r*.65,false);
        draw_set_color(hi);draw_circle(_x-r*.35,_y-r*.35,max(1,r*.28),false);
        if(_state>=2){gpu_set_blendmode(bm_add);draw_set_alpha(.25);draw_set_color(make_color_rgb(110,160,255));draw_circle(_x,_y,r+3,false);gpu_set_blendmode(bm_normal);draw_set_alpha(1);}
        return;
    }
    // medium and large nodes are round medallions (user 03.12.2026: the square pictures inside the round orbs looked
    // bad): the picture of the talent cut to a circle fills the orb, a gold rim holds it; locked ones are grey and dim
    var dull=make_color_rgb(98,94,86),rim=_state==0 ? dull : (_state==3 ? merge_color(_col,light,.35) : gold),hi=_state==0 ? make_color_rgb(128,124,116) : (_state==3 ? merge_color(_col,c_white,.55) : light);
    if(_state>=1){gpu_set_blendmode(bm_add);draw_set_alpha(_state>=2 ? (_size==TT4_BIG ? .3 : .22) : .12);draw_set_color(_state==3 ? _col : make_color_rgb(110,150,255));draw_circle(_x,_y,r+(_size==TT4_BIG ? 11 : 6),false);gpu_set_blendmode(bm_normal);draw_set_alpha(1);}
    if(_size==TT4_BIG) {
        // ornate outer ring with four points (concept 1): a fine ring, diamonds at the four main directions, studs between
        draw_set_color(make_color_rgb(10,14,32));draw_circle(_x,_y,r+6,false);
        draw_set_color(hi);draw_circle(_x,_y,r+6,true);
        for(var k=0;k<4;k++){var a=k*90;tt4_spike(_x+lengthdir_x(r+6,a),_y+lengthdir_y(r+6,a),a,6,3,hi,rim);}
        for(var k=0;k<4;k++){var a=45+k*90;draw_set_color(_state==0 ? make_color_rgb(70,70,80) : make_color_rgb(150,210,255));draw_circle(_x+lengthdir_x(r+6,a),_y+lengthdir_y(r+6,a),1.5,false);}
    }
    draw_set_color(rim);draw_circle(_x,_y,r+3,false);
    draw_set_color(merge_color(rim,c_black,.45));draw_circle(_x,_y,r+1,false);
    var body=_state==0 ? make_color_rgb(40,44,62) : (_state==3 ? merge_color(_col,c_black,.55) : make_color_rgb(22,36,86));
    draw_set_color(body);draw_circle(_x,_y,r,false);
    var ic=(_icon>=0 && sprite_exists(_icon)) ? tt4_round_icon(_icon,clamp(_frame,0,sprite_get_number(_icon)-1),_state==0) : -1;
    if(ic>=0){var k=2*r/sprite_get_width(ic);draw_sprite_ext(ic,0,_x,_y,k,k,0,_state==1 ? make_color_rgb(205,210,222) : c_white,_state==0 ? .8 : 1);}
    // glass: a soft light on the upper left, a thin bright edge inside the rim on learned nodes
    gpu_set_blendmode(bm_add);draw_set_alpha(_state==0 ? .05 : .12);draw_set_color(c_white);draw_circle(_x-r*.28,_y-r*.32,r*.42,false);gpu_set_blendmode(bm_normal);
    draw_set_alpha(1);if(_state>=2){draw_set_color(hi);draw_circle(_x,_y,r,true);}
    draw_set_color(merge_color(rim,c_white,.25));draw_circle(_x,_y,r+3,true);
}
/// A point of the large node's ring: a diamond pointing outwards along _dir, light side and dark side.
function tt4_spike(_x,_y,_dir,_len,_w,_light,_dark) {
    var tx=_x+lengthdir_x(_len,_dir),ty=_y+lengthdir_y(_len,_dir),bx=_x-lengthdir_x(_len*.45,_dir),by=_y-lengthdir_y(_len*.45,_dir);
    var lx=_x+lengthdir_x(_w,_dir+90),ly=_y+lengthdir_y(_w,_dir+90),rx=_x+lengthdir_x(_w,_dir-90),ry=_y+lengthdir_y(_w,_dir-90);
    draw_set_color(_light);draw_triangle(lx,ly,tx,ty,bx,by,false);draw_set_color(_dark);draw_triangle(rx,ry,tx,ty,bx,by,false);
}
/// Round medallion picture of a square talent icon (user 03.12.2026): the middle of the icon inside its painted frame,
/// cut to a circle, made once per icon and frame and kept as a sprite. _grey: a dim greyscale version for locked nodes.
/// Call outside other surface work or before it (talent_map_draw warms the cache before it draws its field).
function tt4_round_icon(_spr,_frame,_grey=false) {
    static cache={};
    var key=string(_spr)+":"+string(_frame)+(_grey ? ":g" : "");
    if(variable_struct_exists(cache,key) && sprite_exists(cache[$ key]))return cache[$ key];
    if(!sprite_exists(_spr))return -1;
    var D=52,R=D/2,s=surface_create(D,D);if(!surface_exists(s))return -1;
    var old=matrix_get(matrix_world);matrix_set(matrix_world,matrix_build_identity());
    gpu_push_state();gpu_set_colorwriteenable(true,true,true,true);gpu_set_blendmode(bm_normal);
    surface_set_target(s);draw_clear_alpha(c_black,0);
    var sw=sprite_get_width(_spr),sh=sprite_get_height(_spr),k=D/(min(sw,sh)*.8); // the inner 80 %: the painted frame stays outside
    draw_sprite_ext(_spr,_frame,R-(sw/2-sprite_get_xoffset(_spr))*k,R-(sh/2-sprite_get_yoffset(_spr))*k,k,k,0,c_white,1);
    gpu_set_blendmode_ext(bm_zero,bm_inv_src_alpha);draw_set_color(c_white);draw_set_alpha(1); // clear everything outside the circle
    draw_primitive_begin(pr_trianglestrip);
    for(var a=0;a<=48;a++){var ang=a*7.5;draw_vertex(R+lengthdir_x(R-.5,ang),R+lengthdir_y(R-.5,ang));draw_vertex(R+lengthdir_x(R*1.6,ang),R+lengthdir_y(R*1.6,ang));}
    draw_primitive_end();
    surface_reset_target();gpu_pop_state();matrix_set(matrix_world,old);
    if(_grey) {
        var b=buffer_create(D*D*4,buffer_fixed,1);buffer_get_surface(b,s,0);
        for(var i=0;i<D*D;i++){var o=i*4,v=round((buffer_peek(b,o,buffer_u8)*.11+buffer_peek(b,o+1,buffer_u8)*.59+buffer_peek(b,o+2,buffer_u8)*.3)*.6);buffer_poke(b,o,buffer_u8,v);buffer_poke(b,o+1,buffer_u8,v);buffer_poke(b,o+2,buffer_u8,v);}
        buffer_set_surface(b,s,0);buffer_delete(b);
    }
    var spr=sprite_create_from_surface(s,0,0,D,D,false,false,R,R);surface_free(s);
    cache[$ key]=spr;return spr;
}

// ================================================================ talent tree editor
/// Draft mode for the layout of the class trees (user order 01.12.2026, docs/Design/Progression & Builds.md
/// "Talentbaum-Editor"). Reached from the title menu in development builds ("Talentbaum-Entwurf"), clearly apart from the
/// real tree. It changes layout data only: position, visual size and the links the user chooses. Effects, costs,
/// requirements, progress and the live trees stay as they are. Drafts are saved apart from the game
/// (talent_layout_drafts.json in the save folder); "Uebergabe" builds a readable summary with structured data for the
/// next prompt to Claude Code and copies it to the clipboard on request (also written to talent_layout_handover.txt).
function tte_classes() {static c=["Sword","Mage","Ranger","Samurai"];return c;}
function tte_file() {return "talent_layout_drafts.json";}
function tte_state() {
    if(!variable_global_exists("tte") || !is_struct(global.tte))
        global.tte={cls:"Sword",open:"Sword",bar:0,search:"",search_on:false,filter:"",scroll:0,drafts:{},sel:"",drag:"",drag_list:false,drag_moved:false,
            press_x:0,press_y:0,note:"",note_time:0,dirty:false,handover:"",copied:false,reset_armed:0};
    return global.tte;
}
/// The canvas has the proportions of the tree field of the game (talent_menu_layout), so positions carry over.
function tte_canvas() {
    var gw=display_get_gui_width(),gh=display_get_gui_height(),aw=gw-342,ah=gh-52-64,L=talent_menu_layout(),ratio=L.fw/max(1,L.fh),w=aw,h=round(aw/ratio);
    if(h>ah){h=ah;w=round(ah*ratio);}
    return {x:330+round((aw-w)/2),y:52+round((ah-h)/2),w:w,h:h};
}
function tte_panel() {return {x:12,y:52,w:306,h:display_get_gui_height()-52-64};}
/// A new draft from the template layout: every node of the class once, at its place in the computed tree, all small,
/// no links (the requirement lines are only suggestions until the user picks them).
function tte_template(_cls) {
    var C=tte_canvas(),list=tt4_layout(_cls,C.x,C.y,C.w,C.h,false),nodes={};
    for(var i=0;i<array_length(list);i++)nodes[$ list[i].id]={x:(list[i].x-C.x)/C.w,y:(list[i].y-C.y)/C.h,s:TT4_SMALL};
    return {version:1,nodes:nodes,links:[]};
}
function tte_draft(_cls) {var S=tte_state();if(!variable_struct_exists(S.drafts,_cls))S.drafts[$ _cls]=tte_template(_cls);return S.drafts[$ _cls];}
/// Loaded drafts follow the talents of today: new nodes join at their template place, removed ones leave, links to
/// unknown nodes are dropped. Every node exists once (struct keys).
function tte_sanitize() {
    var S=tte_state(),cl=tte_classes();
    for(var c=0;c<array_length(cl);c++) {
        if(!variable_struct_exists(S.drafts,cl[c]))continue;
        var dr=S.drafts[$ cl[c]],tp=tte_template(cl[c]),ids=variable_struct_get_names(tp.nodes),have=variable_struct_get_names(dr.nodes);
        if(!variable_struct_exists(dr,"links") || !is_array(dr.links))dr.links=[];
        for(var i=0;i<array_length(ids);i++)if(!variable_struct_exists(dr.nodes,ids[i]))dr.nodes[$ ids[i]]=tp.nodes[$ ids[i]];
        for(var i=0;i<array_length(have);i++)if(!variable_struct_exists(tp.nodes,have[i]))variable_struct_remove(dr.nodes,have[i]);
        for(var i=array_length(dr.links)-1;i>=0;i--){var l=dr.links[i];if(!is_array(l) || array_length(l)<2 || (l[0]!="hub" && !variable_struct_exists(dr.nodes,l[0])) || (l[1]!="hub" && !variable_struct_exists(dr.nodes,l[1])))array_delete(dr.links,i,1);}
    }
}
/// Suggested lines of the template: the requirements inside the class tree, the first nodes of a path to the compass.
function tte_guides(_cls) {
    var defs=tt4_class_defs(_cls),out=[];
    for(var i=0;i<array_length(defs);i++){var d=defs[i],n=0;for(var k=0;k<array_length(d.req);k++){var q=talent_find(d.req[k][0]);if(is_struct(q) && (q.tree=="general" || q.tree==_cls)){array_push(out,[q.id,d.id]);n++;}}if(n==0)array_push(out,["hub",d.id]);}
    return out;
}
function tte_link_index(_dr,_a,_b) {for(var i=0;i<array_length(_dr.links);i++){var l=_dr.links[i];if((l[0]==_a && l[1]==_b) || (l[0]==_b && l[1]==_a))return i;}return -1;}
/// Toggles a real link; true when it now exists.
function tte_link_toggle(_dr,_a,_b) {if(_a==_b)return false;var i=tte_link_index(_dr,_a,_b);if(i>=0){array_delete(_dr.links,i,1);return false;}array_push(_dr.links,[_a,_b]);return true;}
function tte_pos(_dr,_id) {var C=tte_canvas();if(_id=="hub")return {x:C.x+C.w/2,y:C.y+C.h/2};var n=_dr.nodes[$ _id];return {x:C.x+n.x*C.w,y:C.y+n.y*C.h};}
function tte_size_name(_s) {return ["klein","mittel","gross"][clamp(_s,0,2)];}
function tte_click_sound() {fg_sfx("ui_place");} // short, dull, quiet; never on hover
function tte_note(_t) {var S=tte_state();S.note=_t;S.note_time=3;}
function tte_open() {var S=tte_state();tte_load();tte_draft(S.cls);S.handover="";S.sel="";S.drag="";S.search_on=false;keyboard_string="";}
/// Filters of the open bar: kinds, the values the nodes of the class carry, the areas. [key, label]
function tte_filters(_cls) {
    var defs=tt4_class_defs(_cls),L=talent_stat_labels(),out=[["auto","Auto-Hit"],["mech","Mechanik"]];
    for(var i=0;i<array_length(L);i++){var has=false;for(var j=0;j<array_length(defs) && !has;j++)if(variable_struct_exists(defs[j].fx,L[i][0]))has=true;if(has)array_push(out,[L[i][0],L[i][1]]);}
    array_push(out,["area:fight","Kampf"],["area:magic","Magie"],["area:move","Bewegung"],["area:survive","Ueberleben"]);
    return out;
}
function tte_filter_match(_d,_f) {
    if(_f=="auto")return variable_struct_exists(_d,"big");
    if(_f=="mech")return variable_struct_exists(_d,"mid");
    if(string_pos("area:",_f)==1)return talent_area(_d.id)==string_delete(_f,1,5);
    return variable_struct_exists(_d.fx,_f);
}
/// Nodes of a bar (visual size _size) in order: area by area, then as defined; search and filter applied.
function tte_bar_nodes(_cls,_size,_filtered=true) {
    var S=tte_state(),dr=tte_draft(_cls),defs=tt4_class_defs(_cls),out=[],areas=["fight","magic","move","survive"],q=string_lower(S.search);
    for(var a=0;a<4;a++)for(var i=0;i<array_length(defs);i++) {
        var d=defs[i];if(talent_area(d.id)!=areas[a])continue;
        var nd=dr.nodes[$ d.id];if(!is_struct(nd) || nd.s!=_size)continue;
        if(_filtered && q!="" && string_pos(q,string_lower(d.name))==0 && string_pos(q,string_lower(d.id))==0)continue;
        if(_filtered && S.filter!="" && !tte_filter_match(d,S.filter))continue;
        array_push(out,d);
    }
    return out;
}
/// Rows of the left panel (one geometry for drawing and clicks): class headers (one class open at a time), its three
/// bars (one open at a time) and, under the open bar, the search field, the filter chips and the node list.
function tte_panel_items() {
    var S=tte_state(),P=tte_panel(),cl=tte_classes(),out=[],yy=P.y+8,x0=P.x+8,w=P.w-16,bottom=P.y+P.h-8;
    for(var c=0;c<array_length(cl);c++) {
        array_push(out,{kind:"class",cls:cl[c],x:x0,y:yy,w:w,h:26});yy+=30;
        if(S.open!=cl[c])continue;
        for(var b=0;b<3;b++) {
            array_push(out,{kind:"bar",size:b,x:x0+8,y:yy,w:w-8,h:22});yy+=26;
            if(S.bar!=b)continue;
            array_push(out,{kind:"search",x:x0+8,y:yy,w:w-8,h:22});yy+=28;
            var fl=tte_filters(cl[c]),fx=x0+8;
            draw_set_font(-1);
            for(var i=0;i<array_length(fl);i++){var cw=round(string_width(fl[i][1])*.7)+12;if(fx+cw>x0+w){fx=x0+8;yy+=20;}array_push(out,{kind:"chip",key:fl[i][0],label:fl[i][1],x:fx,y:yy,w:cw,h:17});fx+=cw+4;}
            yy+=24;
            var nodes=tte_bar_nodes(cl[c],b),fit=floor((bottom-yy-(2-b)*26-(array_length(cl)-1-c)*30)/19);
            S.scroll=clamp(S.scroll,0,max(0,array_length(nodes)-fit));
            for(var i=S.scroll;i<array_length(nodes) && i<S.scroll+fit;i++){array_push(out,{kind:"node",id:nodes[i].id,d:nodes[i],x:x0+8,y:yy,w:w-8,h:18});yy+=19;}
            if(array_length(nodes)==0){array_push(out,{kind:"empty",x:x0+8,y:yy,w:w-8,h:18});yy+=19;}
            yy+=4;
        }
    }
    return out;
}
/// Buttons along the bottom: [key, label].
function tte_buttons() {
    var gh=display_get_gui_height(),gw=display_get_gui_width(),keys=[["new","Neu aus Vorlage"],["load","Laden"],["save","Speichern"],["hand","Uebergabe"],["back","Zurueck"],["s0","Klein"],["s1","Mittel"],["s2","Gross"]],out=[];
    for(var i=0;i<array_length(keys);i++){var bx=i<5 ? 12+i*132 : gw-12-(8-i)*92;array_push(out,{key:keys[i][0],label:keys[i][1],x:bx,y:gh-52,w:i<5 ? 124 : 84,h:34});}
    return out;
}
function tte_set_size(_s) {
    var S=tte_state();if(S.sel=="")return false;var dr=tte_draft(S.cls);if(!variable_struct_exists(dr.nodes,S.sel))return false;
    dr.nodes[$ S.sel].s=clamp(_s,0,2);S.dirty=true;tte_click_sound();return true;
}
/// Node of the draft under the point, the topmost (drawn last) first; "" when none.
function tte_node_at(_dr,_mx,_my) {
    var ids=variable_struct_get_names(_dr.nodes),best="",bd=100000;
    for(var i=0;i<array_length(ids);i++){var p=tte_pos(_dr,ids[i]),d=point_distance(_mx,_my,p.x,p.y);if(d<=tt4_radius(_dr.nodes[$ ids[i]].s)+5 && d<bd){bd=d;best=ids[i];}}
    return best;
}
function tte_save(_file=tte_file()) {
    var S=tte_state(),f=file_text_open_write(_file);if(f<0)return false;
    file_text_write_string(f,json_stringify({format:"firstgame-talent-layout-drafts",version:1,drafts:S.drafts}));file_text_close(f);
    S.dirty=false;return true;
}
function tte_load(_file=tte_file()) {
    if(!file_exists(_file))return false;
    var f=file_text_open_read(_file),s="";while(!file_text_eof(f)){s+=file_text_read_string(f);file_text_readln(f);}file_text_close(f);
    var ok=false;
    try{var data=json_parse(s);if(is_struct(data) && variable_struct_exists(data,"drafts") && is_struct(data.drafts)){var S=tte_state();S.drafts=data.drafts;tte_sanitize();S.dirty=false;ok=true;}}catch(_e){ok=false;}
    return ok;
}
/// Structured handover: every class with a draft. Positions from 0 to 1 over the tree field, the compass at 0.5 / 0.5.
function tte_handover_data() {
    var S=tte_state(),cl=tte_classes(),trees=[];
    for(var c=0;c<array_length(cl);c++) {
        if(!variable_struct_exists(S.drafts,cl[c]))continue;
        var dr=S.drafts[$ cl[c]],nodes=[],links=[];
        for(var s=2;s>=0;s--){var list=tte_bar_nodes(cl[c],s,false);for(var i=0;i<array_length(list);i++){var n=dr.nodes[$ list[i].id];array_push(nodes,{id:list[i].id,name:list[i].name,size:tte_size_name(n.s),x:round(n.x*1000)/1000,y:round(n.y*1000)/1000});}}
        for(var i=0;i<array_length(dr.links);i++)array_push(links,[dr.links[i][0],dr.links[i][1]]);
        var t={nodes:nodes,connections:links};t[$ "class"]=cl[c];array_push(trees,t);
    }
    return {format:"firstgame-talent-layout",version:1,created:date_datetime_string(date_current_datetime()),coordinates:"x und y von 0 bis 1 ueber die Baumflaeche, Kompass bei 0.5/0.5",trees:trees};
}
function tte_handover_text() {
    var data=tte_handover_data(),out="TALENTBAUM-ENTWURF - Uebergabe an Claude Code\nBitte dieses Layout in den Talentbaum uebernehmen (talent_layout_live). Nur Layout: Position, Groesse, Verbindungen.\nErstellt: "+data.created+"\n";
    for(var i=0;i<array_length(data.trees);i++) {
        var t=data.trees[i],cnt=[0,0,0],big="",mid="";
        for(var k=0;k<array_length(t.nodes);k++){var n=t.nodes[k];if(n.size=="gross"){cnt[2]++;big+=(big=="" ? "" : ", ")+n.name+" ("+n.id+")";}else if(n.size=="mittel"){cnt[1]++;mid+=(mid=="" ? "" : ", ")+n.name+" ("+n.id+")";}else cnt[0]++;}
        out+="\n"+review_class_name(t[$ "class"])+": "+string(array_length(t.nodes))+" Knoten ("+string(cnt[2])+" gross, "+string(cnt[1])+" mittel, "+string(cnt[0])+" klein), "+string(array_length(t.connections))+" Verbindungen\n";
        if(big!="")out+="  Gross: "+big+"\n";if(mid!="")out+="  Mittel: "+mid+"\n";
    }
    return out+"\nStrukturierte Daten (JSON):\n"+json_stringify(data)+"\n";
}

// ---------------------------------------------------------------- editor: step
function tte_step() {
    var S=tte_state(),mx=ui_mx(),my=ui_my(),C=tte_canvas(),dr=tte_draft(S.cls);
    var click=mouse_check_button_pressed(mb_left),held=mouse_check_button(mb_left),rel=mouse_check_button_released(mb_left);
    S.note_time=max(0,S.note_time-delta_time/1000000);S.reset_armed=max(0,S.reset_armed-delta_time/1000000);
    // handover window
    if(S.handover!="") {
        var gw=display_get_gui_width(),gh=display_get_gui_height(),bc={x:gw/2-250,y:gh-120,w:240,h:34},bx={x:gw/2+10,y:gh-120,w:240,h:34};
        if(keyboard_check_pressed(vk_escape)){S.handover="";fg_sfx("ui_back");return;}
        if(click && point_in_rectangle(mx,my,bc.x,bc.y,bc.x+bc.w,bc.y+bc.h)){clipboard_set_text(S.handover);S.copied=true;tte_click_sound();tte_note("In die Zwischenablage kopiert - im naechsten Prompt an Claude Code einfuegen.");}
        if(click && point_in_rectangle(mx,my,bx.x,bx.y,bx.x+bx.w,bx.y+bx.h)){S.handover="";fg_sfx("ui_back");}
        return;
    }
    // search field takes the keyboard while it is active
    if(S.search_on) {
        var typed=string_copy(keyboard_string,1,24);if(typed!=S.search){S.search=typed;S.scroll=0;}
        if(keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_escape) || (click && !point_in_rectangle(mx,my,tte_panel().x,tte_panel().y,tte_panel().x+tte_panel().w,tte_panel().y+tte_panel().h))){S.search_on=false;}
    } else {
        if(keyboard_check_pressed(vk_escape) && S.drag==""){fg_sfx("ui_back");menu_mode="main";menu_index=title_main_index("Talentbaum-Entwurf");return;}
        if(keyboard_check_pressed(ord("1")))tte_set_size(0);
        if(keyboard_check_pressed(ord("2")))tte_set_size(1);
        if(keyboard_check_pressed(ord("3")))tte_set_size(2);
    }
    var P=tte_panel();
    if(point_in_rectangle(mx,my,P.x,P.y,P.x+P.w,P.y+P.h)){if(mouse_wheel_down())S.scroll++;if(mouse_wheel_up())S.scroll=max(0,S.scroll-1);}
    // dragging (a node on the canvas or an entry of a bar)
    if(S.drag!="") {
        if(held) {
            if(point_distance(mx,my,S.press_x,S.press_y)>3)S.drag_moved=true;
            if(S.drag_moved && !S.drag_list && variable_struct_exists(dr.nodes,S.drag)){var n=dr.nodes[$ S.drag];n.x=clamp((mx-C.x)/C.w,.01,.99);n.y=clamp((my-C.y)/C.h,.01,.99);S.dirty=true;}
        }
        if(rel || !held) {
            if(S.drag_list && S.drag_moved && point_in_rectangle(mx,my,C.x,C.y,C.x+C.w,C.y+C.h) && variable_struct_exists(dr.nodes,S.drag)){var n=dr.nodes[$ S.drag];n.x=clamp((mx-C.x)/C.w,.01,.99);n.y=clamp((my-C.y)/C.h,.01,.99);S.dirty=true;tte_click_sound();}
            else if(!S.drag_list && S.drag_moved)tte_click_sound();
            S.drag="";S.drag_list=false;S.drag_moved=false;
        }
        return;
    }
    if(!click)return;
    // bottom buttons
    var bt=tte_buttons();
    for(var i=0;i<array_length(bt);i++) {
        var b=bt[i];if(!point_in_rectangle(mx,my,b.x,b.y,b.x+b.w,b.y+b.h))continue;
        switch(b.key) {
            case "new":if(S.reset_armed>0){S.drafts[$ S.cls]=tte_template(S.cls);S.sel="";S.dirty=true;S.reset_armed=0;tte_click_sound();tte_note("Neuer Entwurf aus der Vorlage: alle Knoten klein, keine Verbindungen.");}else{S.reset_armed=2.5;fg_sfx("ui_click");tte_note("Nochmal klicken: der Entwurf dieser Klasse beginnt neu.");}break;
            case "load":if(tte_load()){tte_draft(S.cls);S.sel="";fg_sfx("ui_click");tte_note("Entwuerfe geladen.");}else{fg_sfx("ui_back");tte_note("Noch kein gespeicherter Entwurf.");}break;
            case "save":if(tte_save()){fg_sfx("ui_click");tte_note("Gespeichert (getrennt vom Spiel): "+tte_file());}else{fg_sfx("ui_back");tte_note("Speichern fehlgeschlagen.");}break;
            case "hand":S.handover=tte_handover_text();S.copied=false;var hf=file_text_open_write("talent_layout_handover.txt");if(hf>=0){file_text_write_string(hf,S.handover);file_text_close(hf);}fg_sfx("ui_click");break;
            case "back":fg_sfx("ui_back");menu_mode="main";menu_index=title_main_index("Talentbaum-Entwurf");break;
            default:if(!tte_set_size(real(string_delete(b.key,1,1)))){fg_sfx("ui_back");tte_note("Erst einen Knoten auswaehlen.");}
        }
        return;
    }
    // left panel
    var items=tte_panel_items();
    for(var i=0;i<array_length(items);i++) {
        var it=items[i];if(!point_in_rectangle(mx,my,it.x,it.y,it.x+it.w,it.y+it.h))continue;
        switch(it.kind) {
            case "class":if(S.open==it.cls)S.open="";else{S.open=it.cls;S.cls=it.cls;tte_draft(it.cls);S.sel="";S.scroll=0;}fg_sfx("ui_click");break;
            case "bar":S.bar=S.bar==it.size ? -1 : it.size;S.scroll=0;fg_sfx("ui_click");break;
            case "search":S.search_on=true;keyboard_string=S.search;break;
            case "chip":S.filter=S.filter==it.key ? "" : it.key;S.scroll=0;fg_sfx("ui_click");break;
            case "node":S.sel=it.id;S.drag=it.id;S.drag_list=true;S.drag_moved=false;S.press_x=mx;S.press_y=my;tte_click_sound();break;
        }
        return;
    }
    // canvas: a node (Ctrl: link it with the selected one), else a guide line, else nothing
    if(!point_in_rectangle(mx,my,C.x,C.y,C.x+C.w,C.y+C.h))return;
    var hit=tte_node_at(dr,mx,my);
    if(hit!="") {
        if(keyboard_check(vk_control) && S.sel!="" && S.sel!=hit){var on=tte_link_toggle(dr,S.sel,hit);S.dirty=true;tte_click_sound();tte_note(on ? "Verbindung gesetzt." : "Verbindung entfernt.");return;}
        S.sel=hit;S.drag=hit;S.drag_list=false;S.drag_moved=false;S.press_x=mx;S.press_y=my;tte_click_sound();return;
    }
    var gd=tte_guides(S.cls),cx=C.x+C.w/2,cy=C.y+C.h/2;
    for(var i=0;i<array_length(gd);i++) {
        var a=tte_pos(dr,gd[i][0]),b=tte_pos(dr,gd[i][1]);
        if(tt4_link_distance(mx,my,a.x,a.y,b.x,b.y,cx,cy)<=5){var on=tte_link_toggle(dr,gd[i][0],gd[i][1]);S.dirty=true;tte_click_sound();tte_note(on ? "Vorschlag als Verbindung uebernommen." : "Verbindung entfernt.");return;}
    }
    for(var i=0;i<array_length(dr.links);i++) {
        var a=tte_pos(dr,dr.links[i][0]),b=tte_pos(dr,dr.links[i][1]);
        if(tt4_link_distance(mx,my,a.x,a.y,b.x,b.y,cx,cy)<=5){array_delete(dr.links,i,1);S.dirty=true;tte_click_sound();tte_note("Verbindung entfernt.");return;}
    }
    S.sel="";
}

// ---------------------------------------------------------------- editor: draw
function tte_draw() {
    var S=tte_state(),C=tte_canvas(),P=tte_panel(),dr=tte_draft(S.cls),gw=display_get_gui_width(),gh=display_get_gui_height(),mx=ui_mx(),my=ui_my();
    title_backdrop();draw_set_font(-1);
    mv3_text(gw/2,14,"TALENTBAUM-ENTWURF - "+review_class_name(S.cls)+(S.dirty ? "  (nicht gespeichert)" : ""),mv3_col("gold_light"),1.15,fa_center);
    mv3_text(gw/2,34,"Nur Layout: Position, Groesse, Verbindungen. Talente, Kosten und der Baum im Spiel bleiben unveraendert.",mv3_col("ivory"),.72,fa_center);
    // panel
    mv3_card(P.x,P.y,P.w,P.h);
    var items=tte_panel_items();
    for(var i=0;i<array_length(items);i++) {
        var it=items[i],hot=point_in_rectangle(mx,my,it.x,it.y,it.x+it.w,it.y+it.h);
        switch(it.kind) {
            case "class":mv3_button(it.x,it.y,it.w,it.h,(S.open==it.cls ? "v  " : ">  ")+review_class_name(it.cls)+(S.cls==it.cls ? "  (Flaeche)" : ""),S.cls==it.cls ? 2 : (hot ? 1 : 0),.85);break;
            case "bar":var cnt=array_length(tte_bar_nodes(S.cls,it.size,false));mv3_rect(it.x,it.y,it.w,it.h,S.bar==it.size ? mv3_col("navy") : mv3_col("navy_dark"),.9);mv3_line_rect(it.x,it.y,it.w,it.h,mv3_col("gold"));
                mv3_text(it.x+8,it.y+4,(S.bar==it.size ? "v  " : ">  ")+["Kleine Knoten","Mittlere Knoten","Grosse Knoten"][it.size]+"  ("+string(cnt)+")",mv3_col("ivory"),.8);break;
            case "search":mv3_rect(it.x,it.y,it.w,it.h,make_color_rgb(250,246,234));mv3_line_rect(it.x,it.y,it.w,it.h,S.search_on ? mv3_col("blue") : mv3_col("gold"));
                mv3_text(it.x+6,it.y+4,S.search=="" && !S.search_on ? "Suchen ..." : S.search+(S.search_on && (current_time div 400) mod 2==0 ? "|" : ""),S.search=="" && !S.search_on ? mv3_col("ink_soft") : mv3_col("ink"),.8);break;
            case "chip":var on=S.filter==it.key;mv3_rect(it.x,it.y,it.w,it.h,on ? mv3_col("blue") : make_color_rgb(236,228,206));mv3_line_rect(it.x,it.y,it.w,it.h,mv3_col("gold"));mv3_text(it.x+it.w/2,it.y+2,it.label,on ? c_white : mv3_col("ink"),.7,fa_center);break;
            case "node":var sel=S.sel==it.id;if(sel || hot)mv3_rect(it.x,it.y,it.w,it.h,sel ? mv3_col("gold_light") : make_color_rgb(236,228,206),.8);
                tt4_node_draw(it.x+9,it.y+9,TT4_SMALL,1,c_white,-1,false);mv3_text(it.x+22,it.y+2,it.d.name,mv3_col("ink"),.76);mv3_text(it.x+it.w-4,it.y+3,["Kampf","Magie","Bewegung","Ueberleben"][max(0,array_get_index(["fight","magic","move","survive"],talent_area(it.id)))],mv3_col("ink_soft"),.62,fa_right);break;
            case "empty":mv3_text(it.x+4,it.y+2,"Keine Treffer",mv3_col("ink_soft"),.76);break;
        }
    }
    // canvas: field, guide lines, real links, compass, nodes
    tt4_field_draw(C.x,C.y,C.w,C.h);
    var cx=C.x+C.w/2,cy=C.y+C.h/2,gd=tte_guides(S.cls);
    for(var i=0;i<array_length(gd);i++){if(tte_link_index(dr,gd[i][0],gd[i][1])>=0)continue;var a=tte_pos(dr,gd[i][0]),b=tte_pos(dr,gd[i][1]);tt4_link_draw(a.x,a.y,b.x,b.y,3,cx,cy);}
    for(var i=0;i<array_length(dr.links);i++){var a=tte_pos(dr,dr.links[i][0]),b=tte_pos(dr,dr.links[i][1]);tt4_link_draw(a.x,a.y,b.x,b.y,2,cx,cy);}
    tt4_hub_draw(cx,cy);
    var ids=variable_struct_get_names(dr.nodes),hover="";
    for(var i=0;i<array_length(ids);i++){var n=dr.nodes[$ ids[i]],p=tte_pos(dr,ids[i]),d=talent_find(ids[i]);if(!is_struct(d))continue;tt4_node_draw(round(p.x),round(p.y),n.s,1,c_white,n.s>0 ? tv3_icon(d) : -1,S.sel==ids[i],tv3_icon_frame(d));}
    if(S.drag=="")hover=tte_node_at(dr,mx,my);
    var tip=S.drag!="" ? S.drag : hover;
    if(tip!="" && variable_struct_exists(dr.nodes,tip)) {
        var d=talent_find(tip),n=dr.nodes[$ tip],p=tte_pos(dr,tip),txt=d.name+"  ("+tip+", "+tte_size_name(n.s)+")",tw=string_width(txt)*.8+16,bx=clamp(p.x+14,C.x+4,C.x+C.w-tw-4),by=clamp(p.y-34,C.y+4,C.y+C.h-26);
        mv3_rect(bx,by,tw,22,make_color_rgb(12,18,42),.95);mv3_line_rect(bx,by,tw,22,mv3_col("gold"));mv3_text(bx+8,by+4,txt,mv3_col("ivory"),.8);
    }
    if(S.drag!="" && S.drag_list && S.drag_moved){tt4_node_draw(mx,my,dr.nodes[$ S.drag].s,1,c_white,-1,true);}
    // buttons and hints
    var bt=tte_buttons();
    for(var i=0;i<array_length(bt);i++){var b=bt[i],on=string_pos("s",b.key)==1 && string_length(b.key)==2 && S.sel!="" && variable_struct_exists(dr.nodes,S.sel) && dr.nodes[$ S.sel].s==real(string_delete(b.key,1,1));
        mv3_button(b.x,b.y,b.w,b.h,b.key=="new" && S.reset_armed>0 ? "Wirklich neu?" : b.label,on ? 2 : (mv3_hover(b.x,b.y,b.w,b.h) ? 1 : 0),.85);}
    mv3_text(C.x+C.w,C.y+C.h+2,"Ziehen: verschieben   1/2/3: Groesse   Hilfslinie anklicken: Verbindung an/aus   Strg+Klick: eigene Verbindung",mv3_col("ivory"),.66,fa_right);
    if(S.note_time>0)mv3_text(gw/2,gh-74,S.note,mv3_col("gold_light"),.85,fa_center);
    // handover window
    if(S.handover!="") {
        draw_set_alpha(.75);draw_set_color(make_color_rgb(4,6,16));draw_rectangle(0,0,gw,gh,false);draw_set_alpha(1);
        var wx=gw/2-420,wy=60,ww=840,wh=gh-200;
        mv3_rect(wx,wy,ww,wh,make_color_rgb(12,18,42),.97);mv3_line_rect(wx,wy,ww,wh,mv3_col("gold"));
        mv3_text(wx+ww/2,wy+10,"UEBERGABE AN CLAUDE CODE",mv3_col("gold_light"),1.1,fa_center);
        var lines=string_split(S.handover,"\n"),yy=wy+40;
        for(var i=0;i<array_length(lines) && yy<wy+wh-24;i++){var row=lines[i];if(string_length(row)>120)row=string_copy(row,1,117)+"...";mv3_text(wx+16,yy,row,mv3_col("ivory"),.72);yy+=16;}
        var bc={x:gw/2-250,y:gh-120,w:240,h:34},bx2={x:gw/2+10,y:gh-120,w:240,h:34};
        mv3_button(bc.x,bc.y,bc.w,bc.h,S.copied ? "Kopiert!" : "In die Zwischenablage",S.copied ? 2 : (mv3_hover(bc.x,bc.y,bc.w,bc.h) ? 1 : 0),.9);
        mv3_button(bx2.x,bx2.y,bx2.w,bx2.h,"Schliessen",mv3_hover(bx2.x,bx2.y,bx2.w,bx2.h) ? 1 : 0,.9);
        mv3_text(gw/2,gh-80,S.copied ? "Kopiert. Im naechsten Prompt an Claude Code einfuegen. Auch gespeichert: talent_layout_handover.txt" : "Der Text steht auch in talent_layout_handover.txt im Speicherordner des Spiels.",mv3_col("gold_light"),.8,fa_center);
    }
    draw_set_alpha(1);draw_set_color(c_white);draw_set_halign(fa_left);draw_set_valign(fa_top);
}
