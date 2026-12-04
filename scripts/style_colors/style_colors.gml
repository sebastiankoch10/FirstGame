/// Central colour system of the style rule set (docs/Design/Visuelles Leitbild & Animation.md 8.2; user order K46,
/// 03.12.2026). Every effect takes its colours from here: a ramp of four tones per element (core, light, body, shadow)
/// and an accent per side (own, enemy). Three versions are offered until the user picks one: A "Sonne" (yellow
/// lightning), B "Sternlicht" (blue-white lightning, the look before K46), C "Arkan" (purple lightning, arcane turns
/// indigo). global.style_version_id selects the version; it is a global value, not a function name (AGENTS.md).
/// Elements: 0 steel (no element), 1 fire, 2 ice, 3 lightning, 4 arcane, 5 earth, 6 nature/poison, 7 holy light.
global.style_version_id=1;
function style_version() {return variable_global_exists("style_version_id") ? clamp(global.style_version_id,0,2) : 1;}
/// Side of the effects being drawn or spawned now (0 own, 1 enemy). Enemy passes (boss hazards, dragon, the cauldron)
/// set 1 for their duration and restore it (style_side_set returns the old side); vfx_palette and the particle
/// ramps read it, so a shared helper takes the colours of whoever calls it. A global value, not a function name.
global.style_side_id=0;
function style_side() {return variable_global_exists("style_side_id") ? global.style_side_id : 0;}
function style_side_set(_s) {var o=style_side();global.style_side_id=_s ? 1 : 0;return o;}
function style_version_name(_v=style_version()) {return ["A Sonne","B Sternlicht","C Arkan"][clamp(_v,0,2)];}
/// Accent of a side (0 own, 1 enemy): own effects carry it in core glints, sparks and ground light, enemy effects in
/// shadow, smoke and sparks. Own effects never use the enemy accent (rule 8.2).
function style_accent(_side,_v=style_version()) {
    static A=[[make_color_rgb(255,243,192),make_color_rgb(224,40,74)],    // A: white gold / crimson
              [make_color_rgb(200,255,246),make_color_rgb(255,46,154)],   // B: turquoise white / magenta
              [make_color_rgb(240,244,255),make_color_rgb(154,16,48)]];   // C: silver white / blood red
    return A[clamp(_v,0,2)][_side ? 1 : 0];
}
/// Base ramp [core, light, body, shadow] of an element in a version (no side applied).
function style_base(_el,_v) {
    switch(clamp(_el,0,7)) {
        case 1:return [make_color_rgb(255,246,216),make_color_rgb(255,211,106),make_color_rgb(255,138,42),make_color_rgb(184,52,26)];
        case 2:return [make_color_rgb(244,254,255),make_color_rgb(191,243,255),make_color_rgb(95,200,240),make_color_rgb(42,111,176)];
        case 3:switch(_v){
            case 0:return [make_color_rgb(255,255,240),make_color_rgb(255,242,122),make_color_rgb(255,210,31),make_color_rgb(192,138,0)];
            case 2:return [make_color_rgb(255,244,255),make_color_rgb(230,194,255),make_color_rgb(183,124,255),make_color_rgb(106,53,200)];
            default:return [make_color_rgb(255,255,255),make_color_rgb(216,236,255),make_color_rgb(142,195,255),make_color_rgb(62,95,216)];}
        case 4:return _v==2 ? [make_color_rgb(240,244,255),make_color_rgb(188,200,255),make_color_rgb(124,140,255),make_color_rgb(52,64,168)]
                            : [make_color_rgb(255,240,255),make_color_rgb(231,184,255),make_color_rgb(176,112,255),make_color_rgb(90,42,168)];
        case 5:return [make_color_rgb(250,232,190),make_color_rgb(213,174,101),make_color_rgb(140,104,62),make_color_rgb(80,60,40)];
        case 6:return [make_color_rgb(242,255,216),make_color_rgb(184,242,122),make_color_rgb(108,203,58),make_color_rgb(46,122,42)];
        case 7:return [make_color_rgb(255,255,240),make_color_rgb(255,240,176),make_color_rgb(255,208,112),make_color_rgb(176,122,32)];
    }
    return [c_white,make_color_rgb(230,233,238),make_color_rgb(174,182,194),make_color_rgb(94,102,114)]; // steel
}
/// Ramp [core, light, body, shadow] of element _el for side _side (0 own, 1 enemy) in the current version. Own: the
/// light tone leans to the own accent. Enemy: the shadow leans to the enemy accent. Cached per version.
function style_ramp(_el,_side=0,_v=style_version()) {
    static cache=array_create(48,undefined);
    var e=clamp(_el,0,7),s=_side ? 1 : 0,v=clamp(_v,0,2),k=(v*8+e)*2+s;
    if(is_undefined(cache[k])){
        var r=style_base(e,v);
        if(s==0)r[1]=merge_color(r[1],style_accent(0,v),.3);
        else r[3]=merge_color(r[3],style_accent(1,v),.55);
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
function style_board_element(_row) {return _row<=0 ? 0 : (_row==1 ? 1 : (_row==2 ? 2 : 3));}
/// Recolours a painted board through the ramp of its element (gradient map on brightness, alpha kept), so one change
/// of the colour system reaches every Codex board. Call before the draw, style_ramp_end after it.
function style_ramp_begin(_el,_side=0) {
    if(!shader_is_compiled(sh_fx_ramp))return false;
    var r=style_ramp(_el,_side);shader_set(sh_fx_ramp);
    static u=undefined;if(is_undefined(u))u=[shader_get_uniform(sh_fx_ramp,"u_core"),shader_get_uniform(sh_fx_ramp,"u_light"),shader_get_uniform(sh_fx_ramp,"u_body"),shader_get_uniform(sh_fx_ramp,"u_shadow")];
    for(var i=0;i<4;i++)shader_set_uniform_f(u[i],color_get_red(r[i])/255,color_get_green(r[i])/255,color_get_blue(r[i])/255);
    return true;
}
function style_ramp_end(_on) {if(_on)shader_reset();}
/// Three tones [dark, middle, light] in the order of the old vfx_palette, cached per version and side. Callers must not
/// write into the returned array (shared).
function style_pal3(_el,_side=0) {
    static cache=array_create(48,undefined);
    var e=clamp(_el,0,7),s=_side ? 1 : 0,v=style_version(),k=(v*8+e)*2+s;
    if(is_undefined(cache[k])){var r=style_ramp(e,s,v);cache[k]=[r[3],r[2],merge_color(r[1],r[0],.5)];}
    return cache[k];
}
/// Particle ramp from hot core to dark (fx_particles): core, light, body, shadow, shadow half dark.
function style_particle_ramp(_el,_side=0) {
    static cache=array_create(48,undefined);
    var e=clamp(_el,0,7),s=_side ? 1 : 0,v=style_version(),k=(v*8+e)*2+s;
    if(is_undefined(cache[k])){var r=style_ramp(e,s,v);cache[k]=[r[0],r[1],r[2],r[3],merge_color(r[3],c_black,.5)];}
    return cache[k];
}
