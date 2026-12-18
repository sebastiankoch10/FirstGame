/// Technique sheets of Codex (K46, delivery of 04.12.2026; docs/Design/Techniken & Farben.md): gray sheets of eight
/// time columns and three rows (Stufe 1, 6, 9) in three layers, sprites spr_tech_<key>_<f|k|n> written by
/// tests/tools/vfx/import_techniques.py (one stored pixel = one art pixel, half the sheet: the order to Codex puts an
/// 80 px figure 160 px high into the cell). The game draws them 1:1 like the figures (Visuelles Leitbild 8.3: one art
/// pixel = one world unit; user 05.12.2026: nothing is scaled, a larger area is filled with pieces, tech_fill) and
/// colours the gray through the ramp of the element and the side that spawned them (sh_fx_ramp, scripts/style_colors).
/// Layers (Visuelles Leitbild 8.3): f ferne before the world light (takes the light like the ground), k kern and
/// n naehe after it (self-luminous); shells around the hero draw their far half behind the figure (tech_aura_draw).
/// Time (8.6): one-shot forms show column 3 in the damage frame; columns 1-2 are the build-up and play before it only
/// when the caller knows the hit in advance (_from 0 and a lead of tech_fx_lead).
global.tech_fx=[];
/// Row of a rank: Stufe 1 for ranks 1-5, Stufe 6 for 6-9. Since 05.12.2026 (user: Haki out, rank 9 not stronger) rank 9
/// shows the form of rank 6; the Stufe 9 rows of the sheets stay unused (bosses may still pass row 2 directly).
function tech_row(_rank) {return _rank>=6 ? 1 : 0;}
/// Sprite of a sheet layer, or -1 (layers without drawing are not imported). Cached per name.
function tech_sprite(_key,_layer) {
    static cache={};
    var n="spr_tech_"+_key+"_"+_layer;
    if(!variable_struct_exists(cache,n))cache[$ n]=asset_get_index(n);
    return cache[$ n];
}
/// Width of the form in its damage column (column 3) in art pixels, measured on the sheets of 04.12.2026
/// (import_techniques.py --report prints the sizes); used to fit a form into a hit area.
function tech_width(_key,_row) {
    static w={einschlag:[102,171,179],fall:[64,89,162],aura:[61,86,162],aura_bruch:[109],lichtsaeule:[55],wirbel:[111,153,162],
        flug:[80,103,162],kette:[99,93,162],flaeche:[113,152,165],beschwoerung:[116,141,162],vergehen:[88,113,145],staubkranz:[151],
        // second delivery (04.12.2026)
        ring_band:[256,256,256],welle_erde:[165,183,189],welle_eis:[139,172,172],ring_nova:[94,105,118],front_seite:[118,135,137],
        front_oben:[185,196,193],front_unten:[172,189,194],schlag_skelett:[46,56,64],schlag_hirsch:[71,84,112],aura_aufrecht:[86,95,104],
        aura_niedrig:[122,159,158]};
    if(!variable_struct_exists(w,_key))return 100;
    var a=w[$ _key];return a[clamp(_row,0,array_length(a)-1)];
}
/// How much area a point form covers in a hit area of _radius (Techniken & Farben 2.2: compact inside the hit area,
/// user 04.12.2026 "kleiner, kompakter"): 1 one piece, 2 three more round it, 3 six more (tech_fx_add lays them). Every
/// piece keeps the size Codex drew, own and hostile (user 05.12.2026: no effect is scaled to a radius; until then
/// hostile forms were drawn at this factor). Rings, shells, columns, fronts and shots stay one piece.
function tech_fill(_key,_row,_radius) {return clamp(floor(_radius*1.1/tech_width(_key,_row)+.25),1,3);}
/// Seconds from the spawn to the first frame of column 3 (the damage frame) when the form starts at column 1; _cols:
/// time columns of the sheet (8, the ignition of the reactions has 4).
function tech_fx_lead(_dur,_cols=8) {return _dur*2/_cols;}
/// Plays a one-shot technique. _el: element of the colour table (style_colors); _row: 0/1/2 (tech_row); _dur: seconds
/// for the eight columns; _from: first column (2 = start on the damage frame); _fill: area it covers (tech_fill: 1 one
/// piece, 2 and 3 a cluster of pieces round it, never a larger drawing); _turn: degrees in the screen plane; _side: 0 own, 1 enemy, -1 the
/// side of the pass that spawns it (boss attacks spawn in the step, so they pass 1).
/// _delay: seconds before it starts (a wave that runs on). _el may be an array [f, k, n]: one element per layer (the
/// reactions of two elements, Codex 05.12.2026: far and core carry the material, near the sparks of the second one).
/// Sheets of four columns play their four columns in _dur.
function tech_fx_add(_key,_x,_y,_el,_row,_dur=.5,_from=2,_fill=1,_alpha=1,_turn=0,_side=-1,_delay=0) {
    static rings={ring_nova:1,ring_band:1,staubkranz:1,welle_erde:1,welle_eis:1,aura:1,aura_bruch:1,aura_aufrecht:1,aura_niedrig:1,lichtsaeule:1,front_seite:1,front_oben:1,front_unten:1,kette:1,flug:1};
    var sp=tech_sprite(_key,"k");if(sp<0)sp=tech_sprite(_key,"f");if(sp<0)sp=tech_sprite(_key,"n");if(sp<0)return undefined;
    var cols=min(8,sprite_get_number(sp)),side=_side<0 ? style_side() : (_side ? 1 : 0);
    if(_fill>1 && !variable_struct_exists(rings,_key)){
        // one pixel size for every form (own 04.12.2026, hostile 05.12.2026): a point form that has to cover more area
        // becomes a cluster (3 pieces round it for 2, 6 for 3; on the ground, so flattened, a little later and fainter
        // than the middle one; hostile pieces follow faster, so all of them start inside the hit time)
        var n=_fill>=3 ? 6 : 3,d=tech_width(_key,_row)*(_fill>=3 ? .62 : .42),a0=vfx_hash(round(_x),round(_y))*360,gap=side==0 ? .04 : .02;
        for(var i=0;i<n;i++){var a=a0+i*360/n;tech_fx_add(_key,_x+lengthdir_x(d,a),_y+lengthdir_y(d*.7,a),_el,_row,_dur,_from,1,_alpha*.8,_turn,side,_delay+gap*(i+1));}
    }
    if(array_length(global.tech_fx)>=128)array_delete(global.tech_fx,0,1); // 64 until 06.12.2026 (hostile forms are clusters now)
    var f={key:_key,x:_x,y:_y,el:_el,side:side,row:_row,age:-max(0,_delay),dur:max(.05,_dur),from:clamp(_from,0,cols-1),cols:cols,alpha:_alpha,turn:_turn,mx:1,flip:true}; // mx -1: mirrored about its anchor; flip false: turned as it is (the bolts of the storm cloud, rx_strike)
    array_push(global.tech_fx,f);
    return f;
}
function tech_fx_step(_dt) {
    for(var i=array_length(global.tech_fx)-1;i>=0;i--) {
        var f=global.tech_fx[i];f.age+=_dt;
        if(f.age>=f.dur*(f.cols-f.from)/f.cols)array_delete(global.tech_fx,i,1);
    }
}
/// Frame of a sheet: row * 8 + column; one-row sheets (building blocks, reactions) always use their only row, sheets
/// of four columns (ignition, phases in and out) end on their fourth.
function tech_frame(_spr,_row,_col) {var n=sprite_get_number(_spr);return n>8 ? clamp(_row,0,2)*8+clamp(_col,0,7) : clamp(_col,0,n-1);}
/// Draws one layer of the running techniques of side _side (ObjectController Draw End: own ones f before the light, k
/// and n after it; enemy ones with the boss attacks in the readability layer, Kampf & Begegnungen 8).
function tech_fx_draw(_layer,_side=0) {
    var n=array_length(global.tech_fx);if(n==0)return;
    var li=_layer=="f" ? 0 : (_layer=="k" ? 1 : 2),w3=global.w3_fx; // 3D level: every form stands upright at its place (scripts/world3d)
    for(var i=0;i<n;i++) {
        var f=global.tech_fx[i];if(f.side!=_side || f.age<0)continue;
        var spr=tech_sprite(f.key,_layer);if(spr<0)continue;
        var col=f.from+floor(f.age/f.dur*f.cols);
        var on=style_ramp_any(is_array(f.el) ? f.el[li] : f.el,f.side); // element or matter (style_material)
        if(w3)w3_up(f.x,f.y);
        // a form turned to the left is mirrored vertically, so its upper edge stays up (as in tech_loop_draw)
        draw_sprite_ext(spr,tech_frame(spr,f.row,col),round(f.x),round(f.y),f.mx,(f.flip && f.turn>90 && f.turn<270) ? -1 : 1,f.turn,c_white,f.alpha);
        style_ramp_end(on);
    }
    if(w3)w3_ground();
}
/// A shell that holds (Dauerform): loops the eight columns of its row at about 10 images a second around a figure.
/// Called every frame while it holds: _back true draws the far half behind the figure (ObjectPlayer Draw), false the
/// core and the near half in front of it (after the light). _x, _y: the feet of the figure.
function tech_aura_draw(_key,_x,_y,_el,_row,_alpha,_back,_side=0,_t=-1) {
    tech_loop_draw(_key,_x,_y,_el,_row,_t,_alpha,_side,0,0,7,_back ? ["f"] : ["k","n"]);
}
/// Draws a running form at once (not through tech_fx): columns _c0.._c1 of its row as a loop at 10 images a second,
/// back and forth when _c1-_c0 < 7 (a flying body pulses between its full columns instead of jumping back), turned by
/// _turn degrees; _layers: which layers this call draws. A form turned to the left is mirrored vertically, so its upper
/// edge stays up (light from above, Visuelles Leitbild 8.4). Always in the size Codex drew (no size factor since
/// 06.12.2026).
function tech_loop_draw(_key,_x,_y,_el,_row,_t,_alpha,_side,_turn=0,_c0=0,_c1=7,_layers=["f","k","n"]) {
    var n=_c1-_c0+1,i=floor((_t<0 ? current_time/1000 : _t)*10),col;
    if(n>=8)col=_c0+(i mod n);else{var m=max(1,2*n-2),j=i mod m;col=_c0+(j<n ? j : m-j);}
    var ys=(_turn>90 && _turn<270) ? -1 : 1,on=style_ramp_begin(_el,_side,true),up=w3_fx_up(_x,_y);
    for(var l=0;l<array_length(_layers);l++){var spr=tech_sprite(_key,_layers[l]);if(spr>=0)draw_sprite_ext(spr,tech_frame(spr,_row,col),px_snap(_x),px_snap(_y),1,ys,_turn,c_white,_alpha);}
    style_ramp_end(on);w3_fx_end(up);
}
/// A projectile of the technique book (Flug, Techniken & Farben 2.1): the full columns 3-5 pulse while it flies, drawn
/// along its flight direction _dir (the sheets point right). _row: Stufe; enemy shots use Stufe 1 (row 0).
function tech_flug_draw(_x,_y,_el,_row,_dir,_t,_alpha=1,_side=1) {
    if(tech_sprite("flug","k")<0)return false;
    var d=((_dir mod 360)+360) mod 360;
    tech_loop_draw("flug",_x,_y,_el,_row,_t,_alpha,_side,d,2,4);
    return true;
}
/// Appearing (Beschwoerung) and vanishing (Vergehen) of companions, totems and clones (Techniken & Farben 2.11): the
/// burst stands over the figure, its damage column (the flash) in the moment the figure appears or goes.
function tech_summon(_x,_y,_el,_row,_vanish=false,_side=0) {
    var key=_vanish ? "vergehen" : "beschwoerung";
    return tech_fx_add(key,_x,_y-30,_el,_row,_vanish ? .5 : .6,_vanish ? 1 : 2,1,.85,0,_side);
}
/// Figures of the technique book (Codex formen, coloured, no ramp): spr_form_<name>_<state> with eight direction rows
/// (down, down-left, left, up-left, up, up-right, right, down-right) of 1-6 columns, feet on the origin, drawn 1:1.
function tech_form_sprite(_name,_state) {
    static cache={};
    var n="spr_form_"+_name+"_"+_state;
    if(!variable_struct_exists(cache,n))cache[$ n]=asset_get_index(n);
    return cache[$ n];
}
/// Direction (degrees) of a struct that moves (x, y): from its motion since the last frame, kept while it stands.
/// Sets _s.fmove > 0 while it moves (laufen) and keeps it a moment, so a short stop does not flicker.
function tech_form_dir(_s,_fallback=0) {
    if(!variable_struct_exists(_s,"fdx")){_s.fdx=_s.x;_s.fdy=_s.y;_s.fdir=_fallback;_s.fmove=0;}
    var dx=_s.x-_s.fdx,dy=_s.y-_s.fdy;
    if(dx*dx+dy*dy>.36){_s.fdir=point_direction(0,0,dx,dy);_s.fmove=.15;} else _s.fmove=max(0,_s.fmove-delta_time/1000000);
    _s.fdx=_s.x;_s.fdy=_s.y;
    return _s.fdir;
}
/// Draws a figure; false when its sheet is missing (the caller keeps its old drawing). _t: seconds in the state (loops
/// stehen, laufen at 10 images a second; tod stops on its last image); _col >= 0 forces a column (the strike pose).
/// Always in the size Codex drew (the sheets share one scale, standing height 72 px; no size factor since 06.12.2026).
/// _el >= 0 colours a gray figure through the ramp of that element (own side, with the dark foot of the technique sheets,
/// so its dark gray stays outline and shadow): the Eisgeist of the second delivery is drawn in gray steps like them.
function tech_form_draw(_name,_state,_x,_y,_dir,_t,_alpha=1,_col=-1,_el=-1) {
    var spr=tech_form_sprite(_name,_state);if(spr<0)return false;
    var cols=max(1,sprite_get_number(spr) div 8),row=((round((270-_dir)/45) mod 8)+8) mod 8;
    var c=_col>=0 ? min(_col,cols-1) : (_state=="tod" ? min(cols-1,floor(_t*6)) : floor(_t*(_state=="laufen" ? 10 : 5)) mod cols);
    var on=_el>=0 ? style_ramp_begin(_el,0,true) : false,up=w3_fx_up(_x,_y);
    var scale_k=(_name=="hirschgeist" || _name=="lichtfee") ? 1.16 : (_name=="moosgolem" ? 1.1 : 1);
    draw_sprite_ext(spr,row*cols+c,px_snap(_x),px_snap(_y),scale_k,scale_k,0,c_white,_alpha);
    style_ramp_end(on);w3_fx_end(up);
    return true;
}
/// Ring band (Techniken & Farben 2.6, second delivery): the band piece of Codex is tileable along x and starts at its
/// left foot. Upright slices of it stand on the circle of radius _r round (_cx, _cy), each takes the band at its arc
/// length (flowing by _flow art pixels a second), so one long motif runs round the ring instead of a row of equal caps.
/// The band is a side view: where the ring runs toward the viewer (left and right) it fades out, the ground of the hazard
/// shows the ring there (stacked slices read as cut cards, recordings 04.12.2026). Far to near; the far half is a little
/// darker (depth, Visuelles Leitbild 8.4). _a0.._a1: the part of the ring (degrees, lengthdir). One frame of the loop for
/// the whole ring, so the band stays continuous.
function tech_band_ring(_key,_cx,_cy,_r,_el,_row,_t,_alpha,_side,_a0=0,_a1=360,_flow=24) {
    if(_r<12 || _alpha<=0)return;
    var L=[tech_sprite(_key,"f"),tech_sprite(_key,"k"),tech_sprite(_key,"n")],spr=L[1]>=0 ? L[1] : L[0];if(spr<0)return;
    var oy=sprite_get_yoffset(spr),cw=sprite_get_width(spr),ch=sprite_get_height(spr),fr=tech_frame(spr,_row,floor(max(0,_t)*10) mod 8);
    // slices: about 16 px where the ring runs across the screen (they touch, the band stays seamless), about 4 px on the slopes (a
    // fine stair along the circle); they fade between 80 % and 60 % of a horizontal run and stop below it
    var v=combat_view_rect(),u0=_t*_flow,P=[],a=_a0,arc=0,rad=180/(pi*_r),guard=0;
    while(a<_a1 && guard<4000) {
        guard++;
        var px=_cx+lengthdir_x(_r,a),py=_cy+lengthdir_y(_r,a),sx=abs(lengthdir_y(1,a)),W=sx>.92 ? 16 : 4,fa=clamp((sx-.6)/.2,0,1);
        // outside the view or at a side: jump ahead (an arc cannot come closer faster than its length)
        var dx=max(v.left-32-px,px-v.right-32,0),dy=max(v.top-py,py-v.bottom-oy,0),d=max(dx,dy);
        if(d>32){a+=d*rad;arc+=d;continue;}
        if(fa<=0){a+=8*rad;arc+=8;continue;}
        // every slice reaches from its own point of the circle to the next one, so the slices tile (until 06.12.2026
        // a slice sat centred on its point: a 6 px crack where a wide slice met a narrow one, double cover on the other
        // side); the last one ends on _a1, so two halves of a ring meet without overlap
        var st=W/sx,a2=min(a+st*rad,_a1),px2=_cx+lengthdir_x(_r,a2),xl=round(min(px,px2)),w=round(max(px,px2))-xl;
        if(w>0)array_push(P,[_cy+lengthdir_y(_r,(a+a2)*.5),xl,floor(((arc+u0) mod cw+cw) mod cw),w,fa]);
        a+=st*rad;arc+=st;
    }
    var n=array_length(P);if(n==0)return;
    array_sort(P,function(_p,_q){return _p[0]-_q[0];});
    var on=style_ramp_begin(_el,_side,true),far=make_color_rgb(178,178,178),w3=global.w3_fx;
    if(w3)w3_camera_set();
    for(var l=0;l<3;l++){var s=L[l];if(s<0)continue;
        for(var i=0;i<n;i++){var p=P[i],W=p[3],c=p[0]<_cy ? far : c_white,y0=round(p[0])-oy,w1=min(W,cw-p[2]),al=_alpha*p[4];
            if(w3)w3_up(p[1]+W*.5,p[0],false); // 3D level: every slice stands on its own point of the circle
            draw_sprite_part_ext(s,fr,p[2],0,w1,ch,p[1],y0,1,1,c,al);
            if(w1<W)draw_sprite_part_ext(s,fr,0,0,W-w1,ch,p[1]+w1,y0,1,1,c,al);}}
    style_ramp_end(on);if(w3)w3_ground();
}
/// Crests that break out of the ground on a circle (Bodenwelle, second delivery): one-shot pieces of _key stand on the
/// circle of radius _r, about one per piece width, far before near and the far ones darker. Drawn every frame from the
/// age of the wave: _age seconds since the crest started, _dur for the eight columns, _from the first column (2 = it
/// starts on the contact column, the damage frame). Nothing outside 0.._dur.
function tech_crest_ring(_key,_cx,_cy,_r,_el,_row,_age,_dur,_alpha,_side,_from=0) {
    if(_age<0 || _alpha<=0)return;
    var col=_from+floor(_age/_dur*8);if(col>7)return;
    var w=tech_width(_key,_row),n=_r<8 ? 1 : clamp(round(2*pi*_r/(w*.8)),3,12),P=[]; // pieces about 0.8 of their width apart
    for(var i=0;i<n;i++){var a=i*360/n+90+180/n;array_push(P,[_cy+lengthdir_y(_r,a),_cx+lengthdir_x(_r,a)]);}
    array_sort(P,function(_p,_q){return _p[0]-_q[0];});
    var on=style_ramp_begin(_el,_side,true),far=make_color_rgb(170,170,170),w3=global.w3_fx;
    for(var i=0;i<n;i++){var p=P[i],c=(n>1 && p[0]<_cy-2) ? far : c_white;
        if(w3)w3_up(p[1],p[0]);
        for(var l=0;l<3;l++){var spr=tech_sprite(_key,["f","k","n"][l]);if(spr>=0)draw_sprite_ext(spr,tech_frame(spr,_row,col),round(p[1]),round(p[0]),1,1,0,c,_alpha);}}
    style_ramp_end(on);if(w3)w3_ground();
}
/// The same crests as one-shot forms (tech_fx) for a moment that no lasting effect draws (a reaction): at most eight
/// pieces round the circle, far before near, from the build-up column.
function tech_crest_burst(_key,_cx,_cy,_r,_el,_row,_dur=.55,_side=0,_delay=0) {
    var w=tech_width(_key,_row),n=clamp(round(2*pi*_r/(w*.62)),3,8),P=[];
    for(var i=0;i<n;i++){var a=i*360/n+90+180/n;array_push(P,[_cy+lengthdir_y(_r,a),_cx+lengthdir_x(_r,a)]);}
    array_sort(P,function(_p,_q){return _p[0]-_q[0];});
    for(var i=0;i<n;i++)tech_fx_add(_key,P[i][1],P[i][0],_el,_row,_dur,1,1,1,0,_side,_delay);
}
/// Crests along a line from (_x0, _y0) to (_x1, _y1) (Bodenwelle as a crack): pieces about 0.6 of their width apart,
/// each starting when the crack reaches it (_speed px a second); upright, drawn far before near.
function tech_crest_line(_key,_x0,_y0,_x1,_y1,_el,_row,_age,_dur,_alpha,_side,_speed=900) {
    if(_age<0 || _alpha<=0)return;
    var len=point_distance(_x0,_y0,_x1,_y1),w=tech_width(_key,_row),dx=abs(_x1-_x0)/max(1,len);
    // along a steep line the pieces overlap more (they stand behind each other), along a flat one they touch
    var n=max(1,round(len/(w*lerp(.3,.6,dx)))+1),P=[];
    for(var i=0;i<n;i++){var u=n==1 ? .5 : i/(n-1);array_push(P,[lerp(_y0,_y1,u),lerp(_x0,_x1,u),u*len/_speed]);}
    array_sort(P,function(_p,_q){return _p[0]-_q[0];});
    var on=style_ramp_begin(_el,_side,true),w3=global.w3_fx;
    for(var i=0;i<n;i++){var p=P[i],col=floor((_age-p[2])/_dur*8);if(col<0 || col>7)continue;
        if(w3)w3_up(p[1],p[0]);
        for(var l=0;l<3;l++){var spr=tech_sprite(_key,["f","k","n"][l]);if(spr>=0)draw_sprite_ext(spr,tech_frame(spr,_row,col),round(p[1]),round(p[0]),1,1,0,c_white,_alpha);}}
    style_ramp_end(on);if(w3)w3_ground();
}
/// Travelling front (Wandernde Front, second delivery): Codex drew three views, to the side (right; mirrored for left),
/// away (up) and toward the viewer (down); the height always points up the screen, nothing is turned. The front stands
/// at (_x, _y) moving along _dir and is _width wide across it: the side view stands three times across a front that runs
/// up the screen (far before near), the other views once. _t: seconds since it started, _run: seconds it travels. The
/// columns: 1-2 rise, 3-4 swing between contact and follow-through while it travels, 5-8 when it ends.
function tech_front_draw(_x,_y,_dir,_width,_el,_row,_t,_run,_alpha,_side,_col=c_white) {
    if(_t<0 || _alpha<=0)return;
    var c=dcos(_dir),side=abs(c)>=.6,key=side ? "front_seite" : (dsin(_dir)>0 ? "front_oben" : "front_unten");
    var col=_t<.16 ? floor(_t/.08) : (_t<_run ? 2 : 4+floor((_t-_run)/.08)),run=_t>=.16 && _t<_run;if(col>7)return;
    var xs=(side && c<0) ? -1 : 1,n=side ? 3 : 1,P=[];
    for(var i=0;i<n;i++){var off=n==1 ? 0 : (i-1)*_width/3;array_push(P,[_y+lengthdir_y(off,_dir+90),_x+lengthdir_x(off,_dir+90)]);}
    array_sort(P,function(_p,_q){return _p[0]-_q[0];}); // the far (upper) one first
    var on=style_ramp_begin(_el,_side,true),w3=global.w3_fx;
    // while it travels the copies swing between contact and follow-through out of step, so they are not one stamp
    for(var i=0;i<n;i++){var ci=run ? 2+((floor((_t-.16)*8)+i) mod 2) : col;
        if(w3)w3_up(P[i][1],P[i][0]);
        for(var l=0;l<3;l++){var spr=tech_sprite(key,["f","k","n"][l]);if(spr>=0)draw_sprite_ext(spr,tech_frame(spr,_row,ci),round(P[i][1]),round(P[i][0]),xs,1,0,_col,_alpha);}}
    style_ramp_end(on);if(w3)w3_ground();
}
