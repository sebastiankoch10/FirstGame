/// Painted art in the game (K66 delivery of Codex for the temple, in the campaign since K67, Visuelles Leitbild 4.5):
/// the Laubpavian as the horde of the temple (level 2, level_horde_art) and the painted poses, transitions, parts and
/// three-layer pieces of the court bosses Seidenkoenigin, Glasheilige and Aschebraut. Imported by
/// tests/tools/art/import_temple_art.py as spr_probe_* (texture group Probe_Tempel, the name of the delivery), drawn at
/// PAINT_K between paint_begin and paint_end (scripts/render_pipeline): on Full HD every picture appears 1:1.
#macro PAINT_K .5          // world units per image pixel of the painted art
#macro BABOON_ART 2.8      // art divisor of the Laubpavian: painted at the size of a warrior (monster scale 1.4 / PAINT_K)
#macro COURT_BETWEEN .09   // seconds a painted transition of a court boss is shown after a change of pose

/// Frame of the 8-frame strike of the Laubpavian for the time of the skeleton attack (master_skeleton_step): the hands
/// go up until the stroke (0.20 s), frame 4 lands with it (contact, the window of the hit lasts until 0.36 s), then it
/// rises again.
function baboon_attack_frame(_t) {
    if(_t<.20)return floor(_t/.05);
    if(_t<.28)return 4;
    if(_t<.36)return 5;
    return min(7,6+floor((_t-.36)/.18));
}
/// Painted sprites of a court boss, or undefined (court_init keeps the K64 pixel sprites then).
function court_paint_sprites(_id) {
    var b=asset_get_index("spr_probe_court_"+_id),p=asset_get_index("spr_probe_court_"+_id+"_parts"),f=asset_get_index("spr_probe_court_"+_id+"_fx");
    if(!sprite_exists(b) || !sprite_exists(p) || !sprite_exists(f) || sprite_get_number(b)!=8 || sprite_get_number(f)!=12)return undefined;
    return {body:b,parts:p,fx:f};
}
/// Body frame of a main pose with the painted transition: for COURT_BETWEEN seconds after a change of pose the
/// transition between the two neighbours is shown (transition n lies between pose n and n+1, the last one between 3
/// and 0, both ways). _cycle >= 0: a running pose cycle (the dance of the Aschebraut) shows pose and transition in turn.
function court_paint_frame(_C,_pose,_t,_cycle=-1) {
    if(_cycle>=0)return floor(_cycle) mod 8;
    if(!variable_struct_exists(_C,"pp")){_C.pp=_pose;_C.pt=-1;_C.pb=-1;}
    if(_pose!=_C.pp) {
        var a=_C.pp,b=_pose;
        _C.pb=((a+1) mod 4==b) ? a : (((b+1) mod 4==a) ? b : -1);
        _C.pt=_t;_C.pp=_pose;
    }
    if(_C.pb>=0 && _t-_C.pt<COURT_BETWEEN)return _C.pb*2+1;
    return _pose*2;
}
/// One effect piece in its three layers (far behind the core, slower; near in front, faster) at the same origin.
function court_paint_fx(_spr,_frame,_x,_y,_rot,_alpha,_side,_color) {
    var f=_frame mod 4,t=current_time/1000,s=_x*.013+_y*.017+f;
    var fx=sin(t*1.1+s)*1.5,fy=cos(t*.9+s),nx=sin(t*2.6+s*1.3)*2.6,ny=cos(t*2.2+s)*1.8;
    draw_sprite_ext(_spr,f,_x+fx,_y+fy,_side*PAINT_K,PAINT_K,_rot-4*sin(t*.7+s),_color,_alpha*.85);
    draw_sprite_ext(_spr,f+4,_x,_y,_side*PAINT_K,PAINT_K,_rot,_color,_alpha);
    draw_sprite_ext(_spr,f+8,_x+nx,_y+ny,_side*PAINT_K,PAINT_K,_rot+6*sin(t*1.9+s),_color,_alpha);
}
