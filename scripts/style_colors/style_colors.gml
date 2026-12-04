/// Central colour system of the style rule set (docs/Design/Visuelles Leitbild & Animation.md 8.2; user order K46,
/// 03.12.2026). Every effect takes its colours from here: a ramp of four tones per element (core, light, body, shadow)
/// and an accent per side (own, enemy). The user chose version B "Sternlicht" on 04.12.2026 (blue-white lightning,
/// turquoise white own accent, magenta enemy accent); versions A and C are removed.
/// Elements: 0 steel (no element), 1 fire, 2 ice, 3 lightning, 4 arcane, 5 earth, 6 nature/poison, 7 holy light.
/// Side of the effects being drawn or spawned now (0 own, 1 enemy). Enemy passes (boss hazards, dragon, the cauldron)
/// set 1 for their duration and restore it (style_side_set returns the old side); vfx_palette and the particle
/// ramps read it, so a shared helper takes the colours of whoever calls it. A global value, not a function name.
global.style_side_id=0;
function style_side() {return variable_global_exists("style_side_id") ? global.style_side_id : 0;}
function style_side_set(_s) {var o=style_side();global.style_side_id=_s ? 1 : 0;return o;}
/// Accent of a side (0 own, 1 enemy): own effects carry it in core glints, sparks and ground light, enemy effects in
/// shadow, smoke and sparks. Own effects never use the enemy accent (rule 8.2).
function style_accent(_side) {return _side ? make_color_rgb(255,46,154) : make_color_rgb(200,255,246);} // magenta / turquoise white
/// Base ramp [core, light, body, shadow] of an element (no side applied).
function style_base(_el) {
    switch(clamp(_el,0,7)) {
        case 1:return [make_color_rgb(255,246,216),make_color_rgb(255,211,106),make_color_rgb(255,138,42),make_color_rgb(184,52,26)];
        case 2:return [make_color_rgb(244,254,255),make_color_rgb(191,243,255),make_color_rgb(95,200,240),make_color_rgb(42,111,176)];
        case 3:return [make_color_rgb(255,255,255),make_color_rgb(216,236,255),make_color_rgb(142,195,255),make_color_rgb(62,95,216)];
        case 4:return [make_color_rgb(255,240,255),make_color_rgb(231,184,255),make_color_rgb(176,112,255),make_color_rgb(90,42,168)];
        case 5:return [make_color_rgb(250,232,190),make_color_rgb(213,174,101),make_color_rgb(140,104,62),make_color_rgb(80,60,40)];
        case 6:return [make_color_rgb(242,255,216),make_color_rgb(184,242,122),make_color_rgb(108,203,58),make_color_rgb(46,122,42)];
        case 7:return [make_color_rgb(255,255,240),make_color_rgb(255,240,176),make_color_rgb(255,208,112),make_color_rgb(176,122,32)];
    }
    return [c_white,make_color_rgb(230,233,238),make_color_rgb(174,182,194),make_color_rgb(94,102,114)]; // steel
}
/// Ramp [core, light, body, shadow] of element _el for side _side (0 own, 1 enemy). Own: the light tone leans to the
/// own accent. Enemy: the shadow leans to the enemy accent. Cached.
function style_ramp(_el,_side=0) {
    static cache=array_create(16,undefined);
    var e=clamp(_el,0,7),s=_side ? 1 : 0,k=e*2+s;
    if(is_undefined(cache[k])){
        var r=style_base(e);
        if(s==0)r[1]=merge_color(r[1],style_accent(0),.3);
        else r[3]=merge_color(r[3],style_accent(1),.55);
        cache[k]=r;
    }
    return cache[k];
}
/// Class colour (only for the interface, companions and auras; attacks are steel or element, rule 8.2).
function style_class_color(_cls) {
    switch(_cls){case "Mage":return make_color_rgb(176,122,255);case "Ranger":return make_color_rgb(143,208,106);case "Samurai":return make_color_rgb(108,140,255);}
    return make_color_rgb(232,184,74); // Held (Sword)
}
/// Element of a Codex board row: rows are neutral, fire, ice, lightning (attack_fx).
/// Element of an effect kind (impacts, projectiles, status): fire, ice, lightning, arcane; arrows, blades and wands
/// without an element are steel (K40: the neutral hit).
function style_kind_element(_kind) {
    switch(_kind) {
        case "fire":case "burn":return 1;
        case "ice":case "slow":case "frost":return 2;
        case "lightning":case "shock":return 3;
        case "arcane":case "void":return 4;
        case "earth":return 5;
        case "poison":case "nature":case "wind":return 6;
        case "holy":case "light":return 7;
    }
    return 0;
}
function style_board_element(_row) {return _row<=0 ? 0 : (_row==1 ? 1 : (_row==2 ? 2 : 3));}
/// Recolours a painted board through the ramp of its element (gradient map on brightness, alpha kept), so one change
/// of the colour system reaches every Codex board. Call before the draw, style_ramp_end after it.
/// _tech (K46 Block 2): the gray technique sheets of Codex (24..255 in eight steps) take a four-step map with a dark
/// foot, so their dark gray stays dark: 24/48 dark shadow, 80 shadow to body, 112/152 body to light, 188 light, 224/255
/// light to core.
/// _el >= 100: the Haki ramp of element _el-100 (Visuelles Leitbild 8.9: black body, white core, the element only in the
/// thin light tone), used by the Haki ring of Codex on rank 9 (scripts/technique_fx).
/// In the full-resolution pass of the HD-2D probe (scripts/render_hd2d) the same ramp runs as sh_hd_ramp (soft contour).
function style_ramp_begin(_el,_side=0,_tech=false) {
    var sh=(hd2d_pass() && shader_is_compiled(sh_hd_ramp)) ? sh_hd_ramp : sh_fx_ramp;
    if(!shader_is_compiled(sh))return false;
    var r;if(_el>=100){var e=style_ramp(_el-100,_side);r=[c_white,e[1],merge_color(e[3],c_black,.78),c_black];}else r=style_ramp(_el,_side);
    return style_ramp_set(sh,r,_tech);
}
/// Sets a ramp shader (sh_fx_ramp, or sh_hd_ramp of the HD-2D probe) with the colours _r = [core, light, body, shadow];
/// uniform handles cached per shader.
function style_ramp_set(_sh,_r,_tech) {
    static U={};
    if(!shader_is_compiled(_sh))return false;
    var key=string(_sh);
    if(!variable_struct_exists(U,key))U[$ key]=[shader_get_uniform(_sh,"u_core"),shader_get_uniform(_sh,"u_light"),shader_get_uniform(_sh,"u_body"),shader_get_uniform(_sh,"u_shadow"),shader_get_uniform(_sh,"u_cut")];
    var u=U[$ key];
    shader_set(_sh);
    for(var i=0;i<4;i++)shader_set_uniform_f(u[i],color_get_red(_r[i])/255,color_get_green(_r[i])/255,color_get_blue(_r[i])/255);
    if(_tech)shader_set_uniform_f(u[4],.22,.5,.8,.3); else shader_set_uniform_f(u[4],0,0,0,0);
    return true;
}
function style_ramp_end(_on) {if(_on)shader_reset();}
/// Three tones [dark, middle, light] in the order of the old vfx_palette, cached per side. Callers must not
/// write into the returned array (shared).
function style_pal3(_el,_side=0) {
    static cache=array_create(16,undefined);
    var e=clamp(_el,0,7),s=_side ? 1 : 0,k=e*2+s;
    if(is_undefined(cache[k])){var r=style_ramp(e,s);cache[k]=[r[3],r[2],merge_color(r[1],r[0],.5)];}
    return cache[k];
}
/// Particle ramp from hot core to dark (fx_particles): core, light, body, shadow, shadow half dark.
function style_particle_ramp(_el,_side=0) {
    static cache=array_create(16,undefined);
    var e=clamp(_el,0,7),s=_side ? 1 : 0,k=e*2+s;
    if(is_undefined(cache[k])){var r=style_ramp(e,s);cache[k]=[r[0],r[1],r[2],r[3],merge_color(r[3],c_black,.5)];}
    return cache[k];
}
