/// Technique sheets of Codex (K46, delivery of 04.12.2026; docs/Design/Techniken & Farben.md): gray sheets of eight
/// time columns and three rows (Stufe 1, 6, 9) in three layers, sprites spr_tech_<key>_<f|k|n> written by
/// tests/tools/vfx/import_techniques.py (one stored pixel = one art pixel, half the sheet: the order to Codex puts an
/// 80 px figure 160 px high into the cell). The game draws them 1:1 like the figures (Visuelles Leitbild 4.2: one art
/// pixel = one world unit) or at a whole multiple that fits the hit area (tech_fit), and colours the gray through the
/// ramp of the element and the side that spawned them (sh_fx_ramp, scripts/style_colors).
/// Layers (Visuelles Leitbild 8.3): f ferne before the world light (takes the light like the ground), k kern and
/// n naehe after it (self-luminous); shells around the hero draw their far half behind the figure (tech_aura_draw).
/// Time (8.6): one-shot forms show column 3 in the damage frame; columns 1-2 are the build-up and play before it only
/// when the caller knows the hit in advance (_from 0 and a lead of tech_fx_lead).
#macro TECH_SCALE 1
global.tech_fx=[];
/// Row of a rank: Stufe 1 for ranks 1-5, Stufe 6 for 6-8, Stufe 9 (with the Haki ring of Codex) for rank 9.
function tech_row(_rank) {return _rank>=9 ? 2 : (_rank>=6 ? 1 : 0);}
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
        flug:[80,103,162],kette:[99,93,162],flaeche:[113,152,165],beschwoerung:[116,141,162],vergehen:[88,113,145],haki:[162],staubkranz:[151]};
    if(!variable_struct_exists(w,_key))return 100;
    var a=w[$ _key];return a[clamp(_row,0,array_length(a)-1)];
}
/// Height of the anchor of a sheet in its 256 cell (lieferung.json of Codex: shells and chains 0.75, the impact 0.6, the
/// rest 0.5); a form laid over another one (the Haki ring) shifts by the difference so both share the cell.
function tech_anchor(_key) {return (_key=="aura" || _key=="aura_bruch" || _key=="kette") ? .75 : (_key=="einschlag" ? .6 : .5);}
/// Whole size factor (1-3) that makes the form about 55 % of the diameter of a hit area of _radius (Techniken & Farben
/// 2.2: compact inside the hit area, user 04.12.2026 "kleiner, kompakter"); whole factors keep whole art pixels.
function tech_fit(_key,_row,_radius) {return clamp(floor(_radius*1.1/tech_width(_key,_row)+.25),1,3);}
/// Seconds from the spawn to the first frame of column 3 (the damage frame) when the form starts at column 1.
function tech_fx_lead(_dur) {return _dur*2/8;}
/// Plays a one-shot technique. _el: element of the colour table (style_colors); _row: 0/1/2 (tech_row); _dur: seconds
/// for the eight columns; _from: first column (2 = start on the damage frame); _k: size factor (1 = as Codex drew it,
/// other whole multiples keep whole art pixels); _turn: degrees in the screen plane; _side: 0 own, 1 enemy, -1 the
/// side of the pass that spawns it (boss attacks spawn in the step, so they pass 1).
/// Own forms of Stufe 9 bring the Haki ring of Codex with them (Techniken & Farben 2, Visuelles Leitbild 8.9: rank 9 is
/// the Haki stage), in the Haki ramp of their element (black body, white core; style_ramp_begin with _el >= 100).
function tech_fx_add(_key,_x,_y,_el,_row,_dur=.5,_from=2,_k=1,_alpha=1,_turn=0,_side=-1) {
    if(tech_sprite(_key,"k")<0 && tech_sprite(_key,"f")<0 && tech_sprite(_key,"n")<0)return undefined;
    if(array_length(global.tech_fx)>=64)array_delete(global.tech_fx,0,1);
    var f={key:_key,x:_x,y:_y,el:_el,side:_side<0 ? style_side() : (_side ? 1 : 0),row:_row,age:0,dur:max(.05,_dur),from:clamp(_from,0,7),k:_k,alpha:_alpha,turn:_turn};
    array_push(global.tech_fx,f);
    if(_row>=2 && f.side==0 && _key!="haki" && _el<100)tech_fx_add("haki",_x,_y-(tech_anchor(_key)-.5)*256*TECH_SCALE*_k,100+_el,0,_dur,_from,max(1,round(_k*tech_width(_key,2)/tech_width("haki",0))),_alpha,0,0);
    return f;
}
function tech_fx_step(_dt) {
    for(var i=array_length(global.tech_fx)-1;i>=0;i--) {
        var f=global.tech_fx[i];f.age+=_dt;
        if(f.age>=f.dur*(8-f.from)/8)array_delete(global.tech_fx,i,1);
    }
}
/// Frame of a sheet: row * 8 + column; one-row sheets (building blocks) always use their only row.
function tech_frame(_spr,_row,_col) {return (sprite_get_number(_spr)>8 ? clamp(_row,0,2)*8 : 0)+clamp(_col,0,7);}
/// Draws one layer of the running techniques of side _side (ObjectController Draw End: own ones f before the light, k
/// and n after it; enemy ones with the boss attacks in the readability layer, Kampf & Begegnungen 8).
function tech_fx_draw(_layer,_side=0) {
    var n=array_length(global.tech_fx);if(n==0)return;
    for(var i=0;i<n;i++) {
        var f=global.tech_fx[i];if(f.side!=_side)continue;
        var spr=tech_sprite(f.key,_layer);if(spr<0)continue;
        var col=f.from+floor(f.age/f.dur*8),s=TECH_SCALE*f.k;
        var on=style_ramp_begin(f.el,f.side,true);
        draw_sprite_ext(spr,tech_frame(spr,f.row,col),round(f.x),round(f.y),s,s,f.turn,c_white,f.alpha);
        style_ramp_end(on);
    }
}
/// A shell that holds (Dauerform): loops the eight columns of its row at about 10 images a second around a figure.
/// Called every frame while it holds: _back true draws the far half behind the figure (ObjectPlayer Draw), false the
/// core and the near half in front of it (after the light). _x, _y: the feet of the figure.
function tech_aura_draw(_key,_x,_y,_el,_row,_alpha,_back,_side=0,_k=1,_t=-1) {
    tech_loop_draw(_key,_x,_y,_el,_row,_t,_alpha,_side,_k,0,0,7,_back ? ["f"] : ["k","n"]);
    if(_row>=2 && _side==0 && _el<100)tech_loop_draw("haki",_x,_y-(tech_anchor(_key)-.5)*256*TECH_SCALE*_k,100+_el,0,_t,_alpha*.8,0,_k,0,0,7,_back ? ["f"] : ["k","n"]);
}
/// Draws a running form at once (not through tech_fx): columns _c0.._c1 of its row as a loop at 10 images a second,
/// back and forth when _c1-_c0 < 7 (a flying body pulses between its full columns instead of jumping back), turned by
/// _turn degrees; _layers: which layers this call draws. A form turned to the left is mirrored vertically, so its upper
/// edge stays up (light from above, Visuelles Leitbild 8.4).
function tech_loop_draw(_key,_x,_y,_el,_row,_t,_alpha,_side,_k=1,_turn=0,_c0=0,_c1=7,_layers=["f","k","n"]) {
    var n=_c1-_c0+1,i=floor((_t<0 ? current_time/1000 : _t)*10),col;
    if(n>=8)col=_c0+(i mod n);else{var m=max(1,2*n-2),j=i mod m;col=_c0+(j<n ? j : m-j);}
    var s=TECH_SCALE*_k,ys=(_turn>90 && _turn<270) ? -s : s,on=style_ramp_begin(_el,_side,true);
    for(var l=0;l<array_length(_layers);l++){var spr=tech_sprite(_key,_layers[l]);if(spr>=0)draw_sprite_ext(spr,tech_frame(spr,_row,col),round(_x),round(_y),s,ys,_turn,c_white,_alpha);}
    style_ramp_end(on);
}
/// A projectile of the technique book (Flug, Techniken & Farben 2.1): the full columns 3-5 pulse while it flies, drawn
/// along its flight direction _dir (the sheets point right). _row: Stufe; enemy shots use Stufe 1 (row 0).
function tech_flug_draw(_x,_y,_el,_row,_dir,_t,_alpha=1,_side=1,_k=1) {
    if(tech_sprite("flug","k")<0)return false;
    var d=((_dir mod 360)+360) mod 360;
    tech_loop_draw("flug",_x,_y,_el,_row,_t,_alpha,_side,_k,d,2,4);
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
/// _k: size (1 = as drawn; the sheets share one scale, standing height 72 px).
function tech_form_draw(_name,_state,_x,_y,_dir,_t,_alpha=1,_k=1,_col=-1) {
    var spr=tech_form_sprite(_name,_state);if(spr<0)return false;
    var cols=max(1,sprite_get_number(spr) div 8),row=((round((270-_dir)/45) mod 8)+8) mod 8;
    var c=_col>=0 ? min(_col,cols-1) : (_state=="tod" ? min(cols-1,floor(_t*6)) : floor(_t*(_state=="laufen" ? 10 : 5)) mod cols);
    draw_sprite_ext(spr,row*cols+c,round(_x),round(_y),_k,_k,0,c_white,_alpha);
    return true;
}
