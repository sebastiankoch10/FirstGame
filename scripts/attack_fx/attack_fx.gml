/// Effects of the auto hits and discharges after Codex's boards (03.12.2026; user order 02.12.: "fuer alle Auto-Hits und
/// die grossen Kombo-Dinger coole eigene Animationen, und die sollen alle so 3D aussehen"). Sprites
/// spr_fx_atk_<class>_<key> (import: tests/tools/vfx/import_attack_fx.py): 24 frames, element row (neutral, fire, ice,
/// lightning) x six moments, stored at half their size and drawn at exactly 2 without filtering: the boards are painted,
/// not pixel art, and stand on the pixel grid as art pixels of 2 x 2 world pixels like the Behemoth (Visuelles Leitbild
/// 7.3, Qualitaetsstandard Q1). Visual only: no damage, drawn in class_effects_draw like every hit look.
/// How an effect stands in the world (field mode):
///   "ground"  lies on the ground and points along the attack (a thrown chain, arrows, a lance): turned in the ground
///             plane (unsquash, rotate, squash by ATTACK_FX_GROUND), so every direction keeps its perspective. The
///             boards show one direction; the turn gives all of them, not only eight.
///   "side"    seen from the side (a swing, a slash, a wave): mirrored to the side the attack goes and tilted up to
///             35 degrees toward an attack up or down.
///   "round"   stands on its spot (a ring, a crater, a pillar): mirrored to the side only.
/// Placement (field at): "self" at the figure, moved `off` px along the attack; "target" on the hit's target.
/// Boards that could not be used (no transparent background) are missing from the table; those hits keep their drawn
/// look (auto_hit_flourish_fx).
#macro ATTACK_FX_STORE .5   // stored size; drawn at 1 / STORE = 2 (whole art pixels)
#macro ATTACK_FX_GROUND .8
#macro ATTACK_FX_ALPHA .9    // enemies stay readable under a bright board (G5)
#macro ATTACK_FX_HIT_ALPHA .4 // melee hits: much calmer, the weapon must stay visible (user 04.12.2026)
#macro ATTACK_FX_HIT_SCALE .85
function attack_fx_table() {
    static t={
        Sword_1:{spr:"hit1",mode:"side",at:"self",off:44,dur:.36},Sword_2:{spr:"hit2",mode:"side",at:"self",off:44,dur:.36},
        Sword_3:{spr:"hit3",mode:"round",at:"self",off:100,dur:.5},Sword_4:{spr:"hit4",mode:"round",at:"self",off:0,dur:.45},
        Sword_5:{spr:"hit5",mode:"ground",at:"self",off:6,dur:.5},Sword_6:{spr:"hit6",mode:"round",at:"self",off:0,dur:.55},
        Sword_7:{spr:"hit7",mode:"round",at:"self",off:0,dur:.55},Sword_8:{spr:"hit8",mode:"side",at:"self",off:20,dur:.45},
        Sword_9:{spr:"hit9",mode:"side",at:"self",off:70,dur:.6},Sword_dis:{spr:"dis",mode:"round",at:"self",off:0,dur:1},
        Sword_flaw:{spr:"flaw",mode:"round",at:"self",off:0,dur:.8},
        Mage_1:{spr:"hit1",mode:"ground",at:"self",off:18,dur:.3},Mage_2:{spr:"hit2",mode:"side",at:"self",off:50,dur:.42},
        Mage_3:{spr:"hit3",mode:"round",at:"target",off:0,dur:.65},Mage_4:{spr:"hit4",mode:"round",at:"target",off:0,dur:.7},
        Mage_5:{spr:"hit5",mode:"ground",at:"self",off:16,dur:.45},Mage_6:{spr:"hit6",mode:"round",at:"target",off:0,dur:.8},
        Mage_7:{spr:"hit7",mode:"ground",at:"self",off:16,dur:.5},Mage_8:{spr:"hit8",mode:"round",at:"target",off:0,dur:.6},
        Mage_dis:{spr:"dis",mode:"side",at:"self",off:30,dur:.7},Mage_flaw:{spr:"flaw",mode:"round",at:"self",off:0,dur:1},
        Ranger_1:{spr:"hit1",mode:"ground",at:"self",off:16,dur:.3},Ranger_2:{spr:"hit2",mode:"ground",at:"self",off:16,dur:.32},
        Ranger_3:{spr:"hit3",mode:"ground",at:"self",off:16,dur:.36},Ranger_5:{spr:"hit5",mode:"ground",at:"self",off:16,dur:.4},
        Ranger_6:{spr:"hit6",mode:"round",at:"target",off:0,dur:.7},Ranger_7:{spr:"hit7",mode:"ground",at:"self",off:16,dur:.45},
        Ranger_8:{spr:"hit8",mode:"ground",at:"self",off:16,dur:.45},Ranger_9:{spr:"hit9",mode:"round",at:"target",off:0,dur:.7},
        Ranger_flaw:{spr:"flaw",mode:"side",at:"self",off:30,dur:1},
        Samurai_1:{spr:"hit1",mode:"side",at:"self",off:40,dur:.34},Samurai_2:{spr:"hit2",mode:"ground",at:"self",off:10,dur:.34},
        Samurai_3:{spr:"hit3",mode:"side",at:"self",off:40,dur:.36},Samurai_4:{spr:"hit4",mode:"side",at:"self",off:44,dur:.38},
        Samurai_5:{spr:"hit5",mode:"ground",at:"self",off:10,dur:.42},Samurai_6:{spr:"hit6",mode:"side",at:"self",off:40,dur:.45},
        Samurai_7:{spr:"hit7",mode:"ground",at:"self",off:10,dur:.45},Samurai_8:{spr:"hit8",mode:"side",at:"self",off:44,dur:.42},
        Samurai_9:{spr:"hit9",mode:"side",at:"self",off:60,dur:.5},Samurai_dis:{spr:"dis",mode:"ground",at:"self",off:10,dur:.8}
    };
    return t;
}
function attack_fx_class_prefix(_cls) {return _cls=="Mage" ? "mage" : (_cls=="Ranger" ? "ranger" : (_cls=="Samurai" ? "samurai" : "sword"));}
/// The table entry of class _cls and key _key (1-9, "dis", "flaw"), or undefined.
function attack_fx_def(_cls,_key) {var t=attack_fx_table(),n=_cls+"_"+string(_key);return variable_struct_exists(t,n) ? t[$ n] : undefined;}
function attack_fx_has(_cls,_key) {
    var d=attack_fx_def(_cls,_key);
    return !is_undefined(d) && sprite_exists(asset_get_index("spr_fx_atk_"+attack_fx_class_prefix(_cls)+"_"+d.spr));
}
/// Effect struct for class_effects (kind "hit_codex"), or undefined. _x,_y: the figure's chest; _tx,_ty: the target;
/// _el: element of the hit (-1 plain, 0 fire, 1 ice, 2 lightning) = row of the board.
function attack_fx_make(_cls,_key,_x,_y,_tx,_ty,_dir,_el) {
    var d=attack_fx_def(_cls,_key);if(is_undefined(d))return undefined;
    var spr=asset_get_index("spr_fx_atk_"+attack_fx_class_prefix(_cls)+"_"+d.spr);if(!sprite_exists(spr))return undefined;
    var px=d.at=="target" ? _tx : _x+lengthdir_x(d.off,_dir),py=d.at=="target" ? _ty : _y+lengthdir_y(d.off,_dir);
    var c=lengthdir_x(1,_dir);
    return {kind:"hit_codex",x:px,y:py,sx:0,sy:0,damage:0,radius:0,duration:d.dur,age:0,ticks:0,angle:_dir,span:0,k:0,
            spr:spr,mode:d.mode,row:clamp(_el+1,0,3),side:c<0 ? -1 : 1,soft:(_cls=="Sword" || _cls=="Samurai") && _key!="dis" && _key!="flaw"};
}
/// World matrix of a ground effect at (_x,_y) turned to _dir, scale _s: unsquash, rotate, squash. The sign of
/// GameMaker's z rotation is read once from matrix_transform_vertex, so +x of the board always points along _dir.
function attack_fx_ground_matrix(_x,_y,_dir,_s,_flat=false) {
    static turn=undefined;
    if(is_undefined(turn)){var v=matrix_transform_vertex(matrix_build(0,0,0,0,0,90,1,1,1),1,0,0);turn=v[1]<0 ? 1 : -1;}
    var k=ATTACK_FX_GROUND; // _flat (3D level): no squash, the board lies on the real floor and the camera flattens it
    return matrix_multiply(matrix_multiply(matrix_build(0,0,0,0,0,0,_s,_s/k,1),matrix_build(0,0,0,0,0,turn*_dir,1,1,1)),matrix_build(_x,_y,0,0,0,0,1,_flat ? 1 : k,1));
}
/// Draws one effect of attack_fx_make at progress _p (0..1).
function attack_fx_draw(_f,_p) {
    if(!sprite_exists(_f.spr))return;
    var soft=variable_struct_exists(_f,"soft") && _f.soft,fr=_f.row*6+clamp(floor(_p*6),0,5),s=(soft ? ATTACK_FX_HIT_SCALE : 1)/ATTACK_FX_STORE,a=(soft ? ATTACK_FX_HIT_ALPHA : ATTACK_FX_ALPHA)*(_p>.85 ? clamp((1-_p)/.15,0,1) : 1);
    // element rows take the colours of the central table (K46, rule 8.2); the neutral row keeps Codex's own steel, dust
    // and earth tones
    var rs=_f.row>0 && style_ramp_begin(style_board_element(_f.row),0);
    if(_f.mode=="ground") {
        var keep=w3_keep(); // 3D level (scripts/world3d): the board on the real floor, then back to the anchor of the pass
        if(is_undefined(keep))matrix_set(matrix_world,attack_fx_ground_matrix(_f.x,_f.y,_f.angle,s));
        else w3_flat(attack_fx_ground_matrix(_f.x,_f.y,_f.angle,s,true),_f.x,_f.y);
        draw_sprite_ext(_f.spr,fr,0,0,1,1,0,c_white,a);
        if(is_undefined(keep))matrix_set(matrix_world,matrix_build_identity());else w3_back(keep);
    } else {
        var tilt=0,up=w3_fx_up(_f.x,_f.y);
        if(_f.mode=="side")tilt=clamp(angle_difference(_f.angle,_f.side>0 ? 0 : 180),-35,35);
        draw_sprite_ext(_f.spr,fr,round(_f.x),round(_f.y),s*_f.side,s,tilt,c_white,a);
        w3_fx_end(up);
    }
    style_ramp_end(rs);
}
/// Board effect of the discharge of the combo charge (_flawless false) or the flawless discharge, if there is one.
function attack_fx_discharge(_pl,_cls,_el,_flawless,_dir,_target) {
    var tx=instance_exists(_target) ? _target.x : _pl.x+lengthdir_x(120,_dir),ty=instance_exists(_target) ? _target.y-10 : _pl.y-10+lengthdir_y(120,_dir);
    var f=attack_fx_make(_cls,_flawless ? "flaw" : "dis",_pl.x,_pl.y-16,tx,ty,_dir,_el);if(!is_struct(f))return;
    if(!variable_global_exists("class_effects"))global.class_effects=[];
    if(array_length(global.class_effects)<48)array_push(global.class_effects,f);
}
