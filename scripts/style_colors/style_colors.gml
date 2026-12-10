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
function style_ramp_begin(_el,_side=0,_tech=false) {
    var sh=sh_fx_ramp;
    if(!shader_is_compiled(sh))return false;
    var r=style_ramp(_el,_side);
    // own effects grow quieter while many enemy shots fly around the hero (Leitbild G5, bullet hell 09.12.2026): core and
    // light sink towards the body, body and shadow darken, up to a third (global.bp_quiet, scripts/bullet_patterns)
    if(_side==0 && variable_global_exists("bp_quiet") && global.bp_quiet>.02 && !global.game_paused){var q=global.bp_quiet*.35;
        r=[merge_color(r[0],r[2],q),merge_color(r[1],r[2],q),merge_color(r[2],c_black,q*.6),merge_color(r[3],c_black,q*.6)];}
    return style_ramp_set(sh,r,_tech);
}
/// Sets a ramp shader (sh_fx_ramp) with the colours _r = [core, light, body, shadow];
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
/// Ramps of matter [core, light, body, shadow] for forms that Codex draws as dark masses (reactions, 05.12.2026): the
/// element ramps are made for energy and turn a storm cloud, the void, black soul fire or the crust over magma into a
/// bright flat colour. Here the dark grey levels stay dark and only the bright ones (cracks, tears, fissures) glow.
/// No side accent (matter, not light). _el of rx_sheet_draw and tech_fx_add takes these names.
function style_material(_name) {
    static M={
        storm:[make_color_rgb(216,236,255),make_color_rgb(126,146,184),make_color_rgb(58,66,92),make_color_rgb(26,30,46)],     // dark blue-grey cloud, pale electric fissures
        steam:[make_color_rgb(228,234,240),make_color_rgb(192,202,214),make_color_rgb(138,150,166),make_color_rgb(82,94,112)],   // cool grey, takes the world light (drawn at 0.75)
        crust:[make_color_rgb(255,232,150),make_color_rgb(255,150,48),make_color_rgb(92,60,42),make_color_rgb(40,26,20)],      // dark rock, glowing cracks
        void:[make_color_rgb(250,236,255),make_color_rgb(176,112,255),make_color_rgb(54,26,92),make_color_rgb(18,10,30)],      // near black violet, white tears
        voidspark:[make_color_rgb(255,255,255),make_color_rgb(142,195,255),make_color_rgb(54,26,92),make_color_rgb(18,10,30)], // the void with lightning edges
        soulfire:[make_color_rgb(250,236,255),make_color_rgb(196,140,255),make_color_rgb(64,24,96),make_color_rgb(20,8,28)],   // black flame with pale tears
        soulember:[make_color_rgb(255,226,196),make_color_rgb(255,120,60),make_color_rgb(64,24,96),make_color_rgb(20,8,28)],   // black flame with fire glints
        // 3D level 2 (scripts/w3_pixfx): rings on the shallow water and the banks of the violet mist of the closing level
        water:[make_color_rgb(236,252,255),make_color_rgb(170,226,236),make_color_rgb(96,168,190),make_color_rgb(44,96,124)],
        mist:[make_color_rgb(176,160,206),make_color_rgb(132,112,170),make_color_rgb(92,74,128),make_color_rgb(58,44,88)]
    };
    return M[$ _name];
}
/// Ramp of an element (vfx index) or of a matter (name of style_material) for the technique sheets.
function style_ramp_any(_el,_side=0) {return is_string(_el) ? style_ramp_set(sh_fx_ramp,style_material(_el),true) : style_ramp_begin(_el,_side,true);}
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
