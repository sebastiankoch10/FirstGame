/// World post-processing helpers (Grafik-Overhaul 26.11., docs/Design/Visuelles Leitbild & Animation.md 4.3 and 7).
/// The post pass of the 2D forest (fx_post_world: glow, heat shimmer, shock rings, chromatic offset, grading,
/// vignette) went on 17.12.2026 with its shaders sh_fx_bright and sh_fx_composite: it ran only without the 3D world.
/// The 3D level has its own pass (w3_present, sh_w3_post: depth of field, vignette) and takes fx_pass and fx_blur from
/// here. Since 17.12.2026 the 3D level draws fx_shock, fx_heat_line, fx_scene_tint and fx_aberration again: fx_post_build
/// puts them on the screen, fx_post_layer shades the pixel layer, sh_w3_post the 3D world.
/// Scaled by "Effektqualitaet" (fx_quality_flags) and "Lichtblitze: Reduziert" (fx_flash_k) like everything new.
#macro FX_MAX_SHOCKS 4

function fx_init() {
    if(variable_global_exists("fx") && is_struct(global.fx))return;
    global.fx={world:-1,half:-1,soft:-1,soft2:-1,q1:-1,q2:-1,e1:-1,e2:-1,heat:-1,black:-1,keep:-1,soft_sprite:-1,
        shocks:[],heats:[],tint:{col:c_white,k:0,life:0,total:1},ca:{k:0,life:0,total:1},
        metrics:{ms:0,active:false,shocks:0,heat:0},off:false,time:0,post:undefined};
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
    f.heats=[]; // pushed while drawing, read by fx_post_build in the same frame; emptied here for the next one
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

/// Screen state of the four post effects in the 3D level (user 17.12.2026): shock rings (fx_shock), heat shimmer
/// (fx_heat_line), scene colour shift (fx_scene_tint) and chromatic offset (fx_aberration). Built once per frame by
/// fx_post_layer (Draw End) and read again by the 3D world pass (w3_present, sh_w3_post), so ground, figures and effects
/// move together. Positions are art pixels of the layer (w3_project); the heat mask is half the layer size.
function fx_post_build() {
    fx_init();var f=global.fx,qf=fx_quality_flags(),W=VIEW_W,H=VIEW_H,n=0;
    var P={active:false,shock:array_create(FX_MAX_SHOCKS*4,0),squash:1,tint:[1,1,1,0],heat_amp:0,ca:0,heat:-1,time:f.time};
    f.post=P;
    if(!w3_on())return P;
    for(var i=0;i<array_length(f.shocks) && n<FX_MAX_SHOCKS;i++) {
        var s=f.shocks[i],p=1-s.life/s.total,e=1-power(1-p,2.2),z=w3_floor_z(s.x,s.y),a=w3_project(s.x,s.y,z);
        if(a[2]<=1 || a[0]<-W*.25 || a[0]>W*1.25 || a[1]<-H*.25 || a[1]>H*1.25)continue;
        var sc=max(.01,w3_project(s.x+1,s.y,z)[0]-a[0]); // art pixels per world unit at the ring's depth
        if(n==0)P.squash=clamp(abs(w3_project(s.x,s.y+1,z)[1]-a[1])/sc,.2,1); // a ring on the ground is flatter on screen
        P.shock[n*4]=a[0]/W;P.shock[n*4+1]=a[1]/H;P.shock[n*4+2]=max(1,s.radius*e*sc);P.shock[n*4+3]=s.strength*(1-p);n++;
    }
    if(qf.heat && array_length(f.heats)>0) {
        var hs=fx_surface("heat",W div 2,H div 2),spr=fx_soft_sprite(),mw=matrix_get(matrix_world);
        matrix_set(matrix_world,matrix_build_identity());
        surface_set_target(hs);draw_clear(c_black);gpu_set_blendmode(bm_add);
        for(var i=0;i<array_length(f.heats);i++) {
            var h=f.heats[i],a=w3_project(h.x1,h.y1,w3_floor_z(h.x1,h.y1)),b=w3_project(h.x2,h.y2,w3_floor_z(h.x2,h.y2));
            if(a[2]<=1 || b[2]<=1 || !sprite_exists(spr))continue;
            var sc=max(.01,w3_project(h.x1+1,h.y1,w3_floor_z(h.x1,h.y1))[0]-a[0]),w=h.w*sc,len=point_distance(a[0],a[1],b[0],b[1]);
            draw_sprite_ext(spr,0,(a[0]+b[0])*.25,(a[1]+b[1])*.25,(len+w)*.5/64,w*.5/64,point_direction(a[0],a[1],b[0],b[1]),c_red,clamp(h.k,0,1));
        }
        gpu_set_blendmode(bm_normal);surface_reset_target();matrix_set(matrix_world,mw);
        P.heat=hs;P.heat_amp=2.2;
    }
    var tk=f.tint.k*power(f.tint.life/max(.001,f.tint.total),1.6);
    P.tint=[color_get_red(f.tint.col)/255,color_get_green(f.tint.col)/255,color_get_blue(f.tint.col)/255,clamp(tk,0,.6)];
    P.ca=qf.ca ? f.ca.k*(f.ca.life/max(.001,f.ca.total)) : 0;
    P.active=n>0 || P.heat_amp>0 || P.tint[3]>.002 || P.ca>.01;
    f.metrics.shocks=n;f.metrics.heat=array_length(f.heats);
    return P;
}
/// Hands the post state _P (fx_post_build; undefined = nothing active) to the bound shader _sh (sh_fx_layer or
/// sh_w3_post). _fallback: any texture for the heat sampler while no heat mask exists (its amplitude is then 0).
function fx_post_set(_sh,_P,_fallback) {
    static U={};
    var key=string(_sh);
    if(!variable_struct_exists(U,key))U[$ key]={heat:shader_get_sampler_index(_sh,"u_heat"),res:shader_get_uniform(_sh,"u_res"),time:shader_get_uniform(_sh,"u_time"),
        tint:shader_get_uniform(_sh,"u_tint"),fx:shader_get_uniform(_sh,"u_fx"),shock:shader_get_uniform(_sh,"u_shock"),shock_w:shader_get_uniform(_sh,"u_shock_w")};
    var u=U[$ key],P=is_struct(_P) ? _P : {shock:array_create(FX_MAX_SHOCKS*4,0),squash:1,tint:[1,1,1,0],heat_amp:0,ca:0,heat:-1,time:0};
    var hot=P.heat_amp>0 && surface_exists(P.heat);
    texture_set_stage(u.heat,hot ? surface_get_texture(P.heat) : _fallback);gpu_set_tex_filter_ext(u.heat,true);
    shader_set_uniform_f(u.res,VIEW_W,VIEW_H);shader_set_uniform_f(u.time,P.time);
    shader_set_uniform_f(u.tint,P.tint[0],P.tint[1],P.tint[2],P.tint[3]);
    shader_set_uniform_f(u.fx,hot ? P.heat_amp : 0,P.ca);
    shader_set_uniform_f_array(u.shock,P.shock);shader_set_uniform_f(u.shock_w,7,P.squash);
}
/// Pixel layer pass of the four post effects (3D level, user 17.12.2026). Called in ObjectController Draw End after the
/// world effects and before the readability layer, so warnings stay untouched; runs only in frames with an active
/// effect. The layer is copied raw (surface_copy), shaded into a second surface and copied back.
function fx_post_layer() {
    var P=fx_post_build(),f=global.fx;f.metrics.active=false;
    if(!P.active || f.off || !shader_is_compiled(sh_fx_layer) || !surface_exists(application_surface))return;
    var stamp=get_timer(),sw=surface_get_width(application_surface),sh=surface_get_height(application_surface);
    var A=fx_surface("layer",sw,sh),B=fx_surface("layer2",sw,sh),mw=matrix_get(matrix_world);
    surface_copy(A,0,0,application_surface);
    matrix_set(matrix_world,matrix_build_identity());
    surface_set_target(B);draw_clear_alpha(c_black,0);gpu_set_blendenable(false);gpu_set_texfilter(false);draw_set_alpha(1);draw_set_color(c_white);
    shader_set(sh_fx_layer);fx_post_set(sh_fx_layer,P,surface_get_texture(A));
    draw_surface(A,0,0);
    shader_reset();gpu_set_blendenable(true);surface_reset_target();matrix_set(matrix_world,mw);
    surface_copy(application_surface,0,0,B);
    f.metrics.active=true;f.metrics.ms=(get_timer()-stamp)/1000;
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
