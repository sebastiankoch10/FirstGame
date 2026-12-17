/// World post-processing helpers (Grafik-Overhaul 26.11., docs/Design/Visuelles Leitbild & Animation.md 4.3 and 7).
/// The post pass of the 2D forest (fx_post_world: glow, heat shimmer, shock rings, chromatic offset, grading,
/// vignette) went on 17.12.2026 with its shaders sh_fx_bright and sh_fx_composite: it ran only without the 3D world.
/// The 3D level has its own pass (w3_present, sh_w3_post: depth of field, vignette) and takes fx_pass and fx_blur from
/// here. fx_shock, fx_heat_line, fx_scene_tint and fx_aberration still collect their effects, but the 3D level draws
/// none of them (docs/Bugs & Ideen.md "Reste des 2D-Walds").
/// Scaled by "Effektqualitaet" (fx_quality_flags) and "Lichtblitze: Reduziert" (fx_flash_k) like everything new.
#macro FX_MAX_SHOCKS 4

function fx_init() {
    if(variable_global_exists("fx") && is_struct(global.fx))return;
    global.fx={world:-1,half:-1,soft:-1,soft2:-1,q1:-1,q2:-1,e1:-1,e2:-1,heat:-1,black:-1,keep:-1,soft_sprite:-1,
        shocks:[],heats:[],tint:{col:c_white,k:0,life:0,total:1},ca:{k:0,life:0,total:1},
        metrics:{ms:0,active:false,shocks:0,heat:0},off:false,time:0};
}
/// What the current "Effektqualitaet" allows: Niedrig = grading and vignette only, Mittel = plus glow (near) and heat
/// shimmer, Hoch = everything (wide glow, depth of field, chromatic offset).
function fx_quality_flags() {
    var q=vfx_quality();
    // horde relief: with more than 110 enemies the edge blur and the wide glow pause (six fewer passes per frame;
    // a crowded screen also reads better without blur). Measured with the perf suite (horde, horde_coins).
    var crowd=instance_number(ObjectMonster)>110;
    return {bloom:q>=1,wide:q>=2 && !crowd,dof:q>=2 && !crowd,heat:q>=1,ca:q>=2};
}
/// Strength factor for flashing effects (scene colour shift, chromatic offset, glare); "Lichtblitze: Reduziert" = 35 %.
function fx_flash_k() {return light_flash_reduced() ? .35 : 1;}
/// Colour grading and lens per level. lift/gain are colour tints of shadows and highlights; ambient_k scales the
/// ambient light (the overbright light model needs a darker base so light sources can stand out).
function fx_level_profile() {
    static neutral={lift:[0,0,0],gamma:[1,1,1],gain:[1,1,1],sat:1,contrast:1,vig:.3,vig_r:.5,
        bloom:{thr:.7,knee:.2,gain:1,near:.8,wide:.4},dof:{band:.3,ramp:.2,k:0},ambient_k:1,tint_shadow:c_black};
    return neutral; // the grade of the 2D forest went with it (09.12.2026); the 3D level grades in its own post pass
}
/// Soft round sprite (radial gradient) for heat masks and haze; created once.
function fx_soft_sprite() {
    fx_init();
    if(sprite_exists(global.fx.soft_sprite))return global.fx.soft_sprite;
    var s=surface_create(64,64);if(!surface_exists(s))return -1;
    var mv=matrix_get(matrix_view),mp=matrix_get(matrix_projection);
    surface_set_target(s);draw_clear_alpha(c_black,0);
    for(var i=32;i>=1;i--){var k=1-i/32;draw_set_alpha(k*k*.14);draw_set_color(c_white);draw_circle(32,32,i,false);}
    draw_set_alpha(1);surface_reset_target();matrix_set(matrix_view,mv);matrix_set(matrix_projection,mp);
    global.fx.soft_sprite=sprite_create_from_surface(s,0,0,64,64,false,false,32,32);surface_free(s);
    return global.fx.soft_sprite;
}

// ---------------- events from gameplay effects (visual only) ----------------
/// Expanding shock ring that pushes pixels outward (impacts, stomps). _strength in pixels of displacement.
function fx_shock(_x,_y,_radius,_strength=3,_duration=.35) {
    fx_init();if(!fx_quality_flags().heat)return;
    if(array_length(global.fx.shocks)>=FX_MAX_SHOCKS)array_delete(global.fx.shocks,0,1);
    array_push(global.fx.shocks,{x:_x,y:_y,radius:_radius,strength:_strength,life:_duration,total:_duration});
}
/// Heat shimmer along a line for this frame (fire breath, fire fields). _k 0..1.
function fx_heat_line(_x1,_y1,_x2,_y2,_width,_k=1) {fx_init();array_push(global.fx.heats,{x1:_x1,y1:_y1,x2:_x2,y2:_y2,w:_width,k:_k});}
function fx_heat_disc(_x,_y,_r,_k=1) {fx_heat_line(_x,_y,_x,_y,_r*2,_k);}
/// Whole-scene colour shift for very strong attacks (reference: the scene briefly takes the attack colour).
function fx_scene_tint(_col,_k,_duration=.3) {
    fx_init();var k=_k*fx_flash_k();
    if(k>=global.fx.tint.k*(global.fx.tint.life/max(.001,global.fx.tint.total))){global.fx.tint={col:_col,k:k,life:_duration,total:_duration};}
}
/// Short chromatic offset of the world (heavy impacts). _px offset at the screen corner.
function fx_aberration(_px,_duration=.18) {
    fx_init();var k=_px*fx_flash_k();
    if(k>=global.fx.ca.k*(global.fx.ca.life/max(.001,global.fx.ca.total)))global.fx.ca={k:k,life:_duration,total:_duration};
}
function fx_step(_dt) {
    fx_init();var f=global.fx;f.time+=_dt;
    for(var i=array_length(f.shocks)-1;i>=0;i--){f.shocks[i].life-=_dt;if(f.shocks[i].life<=0)array_delete(f.shocks,i,1);}
    f.tint.life=max(0,f.tint.life-_dt);f.ca.life=max(0,f.ca.life-_dt);
    f.heats=[]; // the 2D post pass used to empty them after drawing; nothing reads them in the 3D level (17.12.2026)
}

// ---------------- post pass ----------------
function fx_surface(_name,_w,_h) {
    var s=global.fx[$ _name];
    if(!surface_exists(s) || surface_get_width(s)!=_w || surface_get_height(s)!=_h){if(surface_exists(s))surface_free(s);s=surface_create(_w,_h);global.fx[$ _name]=s;}
    return s;
}
/// Full-surface pass: draws _src into _dst (size of _dst) with the current shader.
function fx_pass(_dst,_src) {
    surface_set_target(_dst);draw_surface_stretched(_src,0,0,surface_get_width(_dst),surface_get_height(_dst));surface_reset_target();
}
function fx_blur(_a,_b,_spread) {
    static u=shader_get_uniform(sh_fx_blur,"u_dir");
    var w=surface_get_width(_a),h=surface_get_height(_a);
    shader_set(sh_fx_blur);
    shader_set_uniform_f(u,_spread/w,0);fx_pass(_b,_a);
    shader_set_uniform_f(u,0,_spread/h);fx_pass(_a,_b);
    shader_reset();
}

/// Ground pass (Visuelles Leitbild 8.4 "Zeichenreihenfolge", visual-qa 09.12.2026): what lies on the floor around the
/// figures is drawn under every one of them, before the world light: w3_draw_instances after the shadows, on the floor
/// and, like every effect, not hidden by walls.
function ground_fx_draw() {
    var w3=w3_on(),fx0=global.w3_fx;
    if(w3){global.w3_fx=true;gpu_set_ztestenable(false);w3_ground();}
    combo_glow_draw(); // glow of the charges around the hero's feet (scripts/combo_charges), before the 2D mask clears the alpha
    fm_ground_draw(); // fields, rings and lines of the forms on the floor, under the figures (scripts/forms, K54)
    heavy_ground_draw(); // impact marks and frost of the Samurai's heavy hits, last: it clears the alpha (scripts/samurai_heavy)
    if(w3){global.w3_fx=fx0;gpu_set_ztestenable(true);w3_ground();}
}
