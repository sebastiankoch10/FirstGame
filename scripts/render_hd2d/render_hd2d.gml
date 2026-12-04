/// HD-2D probe (user order 04.12.2026, a trial only; docs/Systeme/Rendering & Pixelraster.md, Roadmap): figures and
/// world stay pixel art in 960x540 and are scaled up as in the pixel game (render_present); light glow, bloom, fog,
/// depth of field and four own effects (Feuerball impact, Frostnova, Kettenblitz, Klingenwirbel) are drawn at the full
/// output resolution, soft and off the pixel grid. Switch: options "Darstellung" and the test room menu; default
/// "Pixel", never saved. Visuelles Leitbild 4.2 and "eine Pixelgroesse" (04.12.2026) stay in force until the user decides.
/// Order in the probe: the readability layer (warnings, dangers, damage numbers; ObjectController Draw End) goes into a
/// surface of its own (hd2d_read_begin / _end), so no full-resolution pass blurs or covers it. hd2d_present composes:
/// world (scaled) -> own effects -> light glow -> bloom -> fog -> depth of field -> readability layer -> window.
/// Hit areas, values and timing are untouched: only where and how things are drawn changes.

/// State of the probe (created on first use): on, the effect queue of this frame, surfaces, a forced output size for
/// captures and measurements (force_w/h; 0 = the window), capture paths and the CPU time of the last composition.
function hd2d() {
    if(!variable_global_exists("hd2d_state") || !is_struct(global.hd2d_state))
        global.hd2d_state={on:false,pass:false,queue:[],read_ok:false,surf:{},force_w:0,force_h:0,cap:"",cap_pixel:"",ms:0,
            px:0,py:0,s:1,cx:0,cy:0,ow:0,oh:0};
    return global.hd2d_state;
}
function hd2d_on() {return variable_global_exists("hd2d_state") && is_struct(global.hd2d_state) && global.hd2d_state.on;}
/// True while the full-resolution pass draws (effects then use the soft ramp, unrounded positions, thinner lines).
function hd2d_pass() {return variable_global_exists("hd2d_state") && is_struct(global.hd2d_state) && global.hd2d_state.pass;}
function hd2d_ready() {
    return shader_is_compiled(sh_hd_ramp) && shader_is_compiled(sh_hd_dof) && shader_is_compiled(sh_hd_fog) && shader_is_compiled(sh_hd_read)
        && shader_is_compiled(sh_fx_bright) && shader_is_compiled(sh_fx_blur);
}
/// Switches the probe; false when the shaders are missing (the game stays in pixel mode).
function hd2d_set(_on) {
    var S=hd2d();if(_on && !hd2d_ready()){S.on=false;return false;}
    // switching off frees the surfaces of the probe (about 60 MB at 1080p)
    if(!_on){var n=variable_struct_get_names(S.surf);for(var i=0;i<array_length(n);i++)if(surface_exists(S.surf[$ n[i]]))surface_free(S.surf[$ n[i]]);S.surf={};}
    S.on=_on;S.queue=[];S.read_ok=false;return true;
}
function hd2d_label() {return hd2d_on() ? "HD-2D-Probe" : "Pixel";}
function hd2d_surface(_name,_w,_h) {
    var S=hd2d(),s=variable_struct_exists(S.surf,_name) ? S.surf[$ _name] : -1;
    _w=max(1,round(_w));_h=max(1,round(_h));
    if(!surface_exists(s) || surface_get_width(s)!=_w || surface_get_height(s)!=_h){if(surface_exists(s))surface_free(s);s=surface_create(_w,_h);S.surf[$ _name]=s;}
    return s;
}

// ---------------------------------------------------------------- the world pass (ObjectController Draw End)
/// Before the readability layer: in the probe it is drawn into its own transparent surface with the world camera.
function hd2d_read_begin() {
    var S=hd2d();S.read_ok=false;
    if(!S.on || !surface_exists(application_surface))return;
    var rs=hd2d_surface("read",VIEW_W,VIEW_H);
    surface_set_target(rs);draw_clear_alpha(c_black,0);camera_apply(view_camera[0]);
    S.read_ok=true;
}
function hd2d_read_end() {
    if(!hd2d().read_ok)return;
    surface_reset_target();camera_apply(view_camera[0]);
}
/// An own effect the probe draws at full resolution: queues the call (function and arguments) for hd2d_present and
/// returns true, so the world pass skips it. False outside the probe and inside the full-resolution pass.
function hd2d_defer(_fn,_args) {
    if(!hd2d_on() || hd2d_pass())return false;
    var S=global.hd2d_state;if(array_length(S.queue)<256)array_push(S.queue,{fn:_fn,args:_args});
    return true;
}
/// Technique sheets of the four probe effects (own side): the Feuerball impact (and every own Einschlag), the crackle
/// of Kettenblitz, the ice crests of Frostnova.
function hd2d_tech_key(_key) {return _key=="einschlag" || _key=="kette" || _key=="welle_eis";}
/// Line width factor of the full-resolution pass: lines keep their look but lose the coarse world pixel.
function hd2d_line_k() {return hd2d_pass() ? .6 : 1;}
/// A position for drawing: whole world pixels in the world pass, unrounded (sub-pixel) in the full-resolution pass.
function hd2d_px(_v) {return hd2d_pass() ? _v : round(_v);}

// ---------------------------------------------------------------- full-resolution effects
/// Running own technique forms of the probe keys at full resolution (tech_fx_draw skips them in the world pass).
function hd2d_tech_fx_draw() {
    var n=array_length(global.tech_fx),L=["f","k","n"];
    for(var i=0;i<n;i++) {
        var f=global.tech_fx[i];if(f.side!=0 || f.age<0 || !hd2d_tech_key(f.key))continue;
        var col=f.from+floor(f.age/f.dur*8),s=TECH_SCALE*f.k,on=style_ramp_begin(f.el,0,true);
        // the far layer takes no world light here (drawn after it), so it stays a little fainter
        for(var l=0;l<3;l++){var spr=tech_sprite(f.key,L[l]);if(spr>=0)draw_sprite_ext(spr,tech_frame(spr,f.row,col),f.x,f.y,s,(f.turn>90 && f.turn<270) ? -s : s,f.turn,c_white,f.alpha*(l==0 ? .75 : 1));}
        style_ramp_end(on);
    }
}
/// Klingenwirbel in the probe: the blade orbit of Codex (techniken/klingenwirbel, eight phases a turn) around the hero,
/// scaled smoothly to the radius of the ability (the blades of the sheet circle at about 62 art pixels, the middle of the
/// orbit 5 px below the origin; it is placed on the middle of the hit circle, pl.y-10) and turned with the blades.
/// Colours: the wind tones of the pixel blades (hzd_palette "wind"). The sheet shows two blades (four from Stufe 6),
/// the ability has three: the open decision of 04.12.2026 stays, the probe only shows the technique.
function hd2d_whirl_draw(_x,_y,_r,_ang,_lv) {
    var spr=tech_sprite("klingenwirbel","n");if(spr<0)return;
    var k=_r/62,row=tech_row(_lv),a=((_ang mod 360)+360) mod 360,col=floor(a/45) mod 8,P=hzd_palette("wind");
    var on=hd2d_ramp_begin([P[2],merge_color(P[1],P[2],.4),P[1],P[0]]),L=["f","k","n"];
    for(var l=0;l<3;l++){var s2=tech_sprite("klingenwirbel",L[l]);if(s2>=0)draw_sprite_ext(s2,tech_frame(s2,row,col),_x,_y-15,k,k,0,c_white,l==0 ? .7 : 1);}
    style_ramp_end(on);
}
/// The soft ramp with given colours [core, light, body, shadow] (sheets without an element of the colour table).
function hd2d_ramp_begin(_r) {
    if(!shader_is_compiled(sh_hd_ramp))return false;
    return style_ramp_set(sh_hd_ramp,_r,true);
}

// ---------------------------------------------------------------- composition (ObjectRender Post-Draw)
/// Composes the probe into an output surface of the window size (or force_w/h) and draws it to the window. Returns
/// false when the probe cannot compose this frame (no world pass yet, menus): render_present then draws as usual.
function hd2d_present() {
    var S=hd2d();
    if(!S.on || !S.read_ok || !surface_exists(application_surface) || !instance_exists(ObjectPlayer)){S.queue=[];S.read_ok=false;return false;}
    var stamp=get_timer(),ww=max(1,window_get_width()),wh=max(1,window_get_height());
    var OW=S.force_w>0 ? S.force_w : ww,OH=S.force_h>0 ? S.force_h : wh;
    var out=hd2d_compose(OW,OH,true);
    // to the window (1:1 when the output has the window size)
    draw_clear(c_black);gpu_set_blendenable(false);gpu_set_texfilter(OW!=ww || OH!=wh);
    var k=min(ww/OW,wh/OH),w2=OW*k,h2=OH*k;draw_surface_stretched(out,(ww-w2)*.5,(wh-h2)*.5,w2,h2);
    gpu_set_texfilter(false);gpu_set_blendenable(true);
    if(S.cap!=""){surface_save(out,S.cap);S.cap="";}
    S.queue=[];S.read_ok=false;S.ms=(get_timer()-stamp)/1000;
    global.render_info={scale:S.s,mode:"HD-2D-Probe "+(abs(S.s-round(S.s))<.001 ? "ganzzahlig" : "sharp-bilinear"),x:S.px,y:S.py,w:VIEW_W*S.s,h:VIEW_H*S.s,ow:OW,oh:OH};
    return true;
}
/// The pixel picture at output size _w x _h exactly as render_present scales it (captures for the comparison).
function hd2d_pixel_capture(_w,_h,_path) {
    var out=hd2d_compose(_w,_h,false);surface_save(out,_path);
}
/// Builds the output surface: world scaled like render_present (whole factor nearest, else sharp-bilinear), then in the
/// probe the full-resolution passes. Returns the surface.
function hd2d_compose(_OW,_OH,_hd) {
    var S=hd2d(),sw=VIEW_W,sh=VIEW_H,s=min(_OW/sw,_OH/sh),dw=round(sw*s),dh=round(sh*s),dx=(_OW-dw) div 2,dy=(_OH-dh) div 2,whole=abs(s-round(s))<.001;
    S.s=dw/sw;S.px=dx;S.py=dy;S.ow=_OW;S.oh=_OH;
    var out=hd2d_surface(_hd ? "out" : "pix",_OW,_OH);
    var mw=matrix_get(matrix_world);matrix_set(matrix_world,matrix_build_identity());
    surface_set_target(out);draw_clear(c_black);gpu_set_blendenable(false);gpu_set_texfilter(false);
    if(whole || s<1){if(s<1)gpu_set_texfilter(true);draw_surface_stretched(application_surface,dx,dy,dw,dh);}
    else {
        var n=ceil(s),pre=hd2d_surface("pre",sw*n,sh*n);surface_reset_target();
        surface_set_target(pre);draw_surface_ext(application_surface,0,0,n,n,0,c_white,1);surface_reset_target();
        surface_set_target(out);gpu_set_texfilter(true);draw_surface_stretched(pre,dx,dy,dw,dh);
    }
    gpu_set_texfilter(false);gpu_set_blendenable(true);surface_reset_target();
    if(_hd)out=hd2d_layers(out,_OW,_OH,dx,dy,dw,dh);
    matrix_set(matrix_world,mw);
    return out;
}
/// The full-resolution layers on top of the scaled world; returns the finished surface. The game's quality rules hold
/// (fx_quality_flags: no glow on Niedrig, no wide glow and no depth of field above 110 enemies).
function hd2d_layers(_out,_OW,_OH,_dx,_dy,_dw,_dh) {
    static ub=shader_get_uniform(sh_fx_bright,"u_src_texel");
    static ut=shader_get_uniform(sh_fx_bright,"u_thresh");
    static ud={dof:shader_get_uniform(sh_hd_dof,"u_dof"),rect:shader_get_uniform(sh_hd_dof,"u_rect"),soft:shader_get_sampler_index(sh_hd_dof,"u_soft"),keep:shader_get_sampler_index(sh_hd_dof,"u_keep")};
    static uf={res:shader_get_uniform(sh_hd_fog,"u_res"),cam:shader_get_uniform(sh_hd_fog,"u_cam"),time:shader_get_uniform(sh_hd_fog,"u_time"),col:shader_get_uniform(sh_hd_fog,"u_col"),rect:shader_get_uniform(sh_hd_fog,"u_rect")};
    var S=hd2d(),cam=view_camera[0],cx=camera_get_view_x(cam),cy=camera_get_view_y(cam),s=_dw/VIEW_W,prof=fx_level_profile(),qf=fx_quality_flags();
    S.cx=cx;S.cy=cy;fx_init();
    var black=hd2d_surface("black",4,4);surface_set_target(black);draw_clear(c_black);surface_reset_target();
    var keep=(is_struct(global.fx) && surface_exists(global.fx.keep)) ? global.fx.keep : black;
    // 1. own effects at full resolution: world -> output transform, soft filtering, the queued calls
    surface_set_target(_out);
    matrix_set(matrix_world,matrix_multiply(matrix_multiply(matrix_build(-cx,-cy,0,0,0,0,1,1,1),matrix_build(0,0,0,0,0,0,s,s,1)),matrix_build(_dx,_dy,0,0,0,0,1,1,1)));
    gpu_set_texfilter(true);S.pass=true;
    hd2d_tech_fx_draw();
    for(var i=0;i<array_length(S.queue);i++){var q=S.queue[i];script_execute_ext(q.fn,q.args);}
    S.pass=false;gpu_set_blendmode(bm_normal);draw_set_alpha(1);draw_set_color(c_white);
    matrix_set(matrix_world,matrix_build_identity());surface_reset_target();
    // 2. glow from the composed picture (4x and 8x smaller, blurred), as the world pass does it today
    gpu_set_blendenable(false);gpu_set_texfilter(true);
    var q1=-1,e1=-1;
    if(qf.bloom) {
        q1=hd2d_surface("q1",_OW/4,_OH/4);var q2=hd2d_surface("q2",_OW/4,_OH/4);
        shader_set(sh_fx_bright);shader_set_uniform_f(ub,1/_OW,1/_OH);shader_set_uniform_f(ut,prof.bloom.thr,prof.bloom.knee,prof.bloom.gain);fx_pass(q1,_out);shader_reset();
        fx_blur(q1,q2,2);fx_blur(q1,q2,2);
        if(qf.wide){e1=hd2d_surface("e1",_OW/8,_OH/8);var e2=hd2d_surface("e2",_OW/8,_OH/8);fx_pass(e1,q1);fx_blur(e1,e2,2.4);fx_blur(e1,e2,2.4);}
    }
    // 3. soft light: a halo around strong light sources from the light map of the world (half the world size)
    var lg=-1;
    if(instance_exists(ObjectController) && surface_exists(ObjectController.light_surface)) {
        var ls=ObjectController.light_surface,l1=hd2d_surface("l1",surface_get_width(ls)/2,surface_get_height(ls)/2),l2=hd2d_surface("l2",surface_get_width(ls)/2,surface_get_height(ls)/2);
        shader_set(sh_fx_bright);shader_set_uniform_f(ub,1/surface_get_width(ls),1/surface_get_height(ls));shader_set_uniform_f(ut,.55,.2,1);fx_pass(l1,ls);shader_reset();
        fx_blur(l1,l2,1.6);fx_blur(l1,l2,1.6);lg=l1;
    }
    // 4. fog and haze: drifting value noise in world space, thicker towards the top and bottom (half size, bilinear)
    var fg=hd2d_surface("fog",_OW/2,_OH/2);
    surface_set_target(fg);draw_clear_alpha(c_black,0);shader_set(sh_hd_fog);
    shader_set_uniform_f(uf.res,surface_get_width(fg),surface_get_height(fg));shader_set_uniform_f(uf.cam,cx,cy);shader_set_uniform_f(uf.time,current_time/1000);
    shader_set_uniform_f(uf.col,150/255,176/255,196/255,.14);
    shader_set_uniform_f(uf.rect,_dx/_OW,_dy/_OH,_dw/_OW,_dh/_OH);
    draw_surface_stretched(black,0,0,surface_get_width(fg),surface_get_height(fg));shader_reset();surface_reset_target();
    // glow, light and fog onto the picture
    surface_set_target(_out);gpu_set_blendenable(true);gpu_set_blendmode(bm_add);
    if(q1>=0)draw_surface_stretched_ext(q1,0,0,_OW,_OH,c_white,prof.bloom.near);
    if(e1>=0)draw_surface_stretched_ext(e1,0,0,_OW,_OH,c_white,prof.bloom.wide);
    if(lg>=0)draw_surface_stretched_ext(lg,_dx,_dy,_dw,_dh,c_white,.12);
    gpu_set_blendmode(bm_normal);draw_surface_stretched(fg,0,0,_OW,_OH);
    surface_reset_target();
    // 5. colour grading of the level after the own effects (the world pass skips it in the probe), so they take it as today
    var gr=hd2d_surface("grade",_OW,_OH);gpu_set_blendenable(false);
    hd2d_grade(_out,gr,_OW,_OH,keep,black);
    // 6. depth of field: top and bottom blurred into the picture (miniature look); enemies and bosses stay sharp (keep)
    var fin=hd2d_surface("fin",_OW,_OH),d1=black;
    if(qf.dof){d1=hd2d_surface("d1",_OW/4,_OH/4);var d2=hd2d_surface("d2",_OW/4,_OH/4);fx_pass(d1,gr);fx_blur(d1,d2,1.8);fx_blur(d1,d2,1.8);}
    var py=instance_exists(ObjectPlayer) ? ((ObjectPlayer.y-18-cy)*s+_dy)/_OH : .5;
    surface_set_target(fin);shader_set(sh_hd_dof);
    texture_set_stage(ud.soft,surface_get_texture(d1));texture_set_stage(ud.keep,surface_get_texture(keep));gpu_set_tex_filter_ext(ud.soft,true);gpu_set_tex_filter_ext(ud.keep,true);
    shader_set_uniform_f(ud.dof,clamp(py,.3,.7),.2,.25,qf.dof ? .75 : 0);shader_set_uniform_f(ud.rect,_dx/_OW,_dy/_OH,_dw/_OW,_dh/_OH);
    draw_surface(gr,0,0);shader_reset();surface_reset_target();
    // 7. the readability layer on top, scaled like the world (whole factor nearest, otherwise sharp-bilinear through a
    // nearest copy at the next whole factor); premultiplied, sh_hd_read restores the coverage of translucent warnings
    var rs=hd2d_surface("read",VIEW_W,VIEW_H),soft=abs(s-round(s))>=.001;
    if(soft && s>1){var n=ceil(s),rp=hd2d_surface("rpre",VIEW_W*n,VIEW_H*n);gpu_set_blendenable(false);gpu_set_texfilter(false);surface_set_target(rp);draw_surface_ext(rs,0,0,n,n,0,c_white,1);surface_reset_target();rs=rp;}
    surface_set_target(fin);gpu_set_blendenable(true);gpu_set_blendmode_ext(bm_one,bm_inv_src_alpha);gpu_set_texfilter(soft);shader_set(sh_hd_read);
    draw_surface_stretched(rs,_dx,_dy,_dw,_dh);
    shader_reset();gpu_set_blendmode(bm_normal);gpu_set_texfilter(false);surface_reset_target();
    return fin;
}
/// The colour grading of the level (lift, gamma, gain, saturation, contrast, scene tint, vignette) at full resolution:
/// sh_fx_composite of render_fx without glow, blur and distortion (black textures, strengths 0).
function hd2d_grade(_src,_dst,_W,_H,_keep,_black) {
    static u={res:shader_get_uniform(sh_fx_composite,"u_res"),time:shader_get_uniform(sh_fx_composite,"u_time"),bk:shader_get_uniform(sh_fx_composite,"u_bloom_k"),
        lift:shader_get_uniform(sh_fx_composite,"u_lift"),gamma:shader_get_uniform(sh_fx_composite,"u_gamma"),gain:shader_get_uniform(sh_fx_composite,"u_gain"),
        grade:shader_get_uniform(sh_fx_composite,"u_grade"),tint:shader_get_uniform(sh_fx_composite,"u_tint"),dof:shader_get_uniform(sh_fx_composite,"u_dof"),
        fx:shader_get_uniform(sh_fx_composite,"u_fx"),shock:shader_get_uniform(sh_fx_composite,"u_shock"),shock_w:shader_get_uniform(sh_fx_composite,"u_shock_w"),
        s_bloom:shader_get_sampler_index(sh_fx_composite,"u_bloom"),s_bloom2:shader_get_sampler_index(sh_fx_composite,"u_bloom2"),
        s_soft:shader_get_sampler_index(sh_fx_composite,"u_soft"),s_heat:shader_get_sampler_index(sh_fx_composite,"u_heat"),s_keep:shader_get_sampler_index(sh_fx_composite,"u_keep")};
    static zero=array_create(16,0);
    var prof=fx_level_profile(),f=global.fx,bt=surface_get_texture(_black);
    surface_set_target(_dst);shader_set(sh_fx_composite);
    texture_set_stage(u.s_bloom,bt);texture_set_stage(u.s_bloom2,bt);texture_set_stage(u.s_soft,bt);texture_set_stage(u.s_heat,bt);
    texture_set_stage(u.s_keep,surface_get_texture(_keep));gpu_set_tex_filter_ext(u.s_keep,true);
    shader_set_uniform_f(u.res,_W,_H);shader_set_uniform_f(u.time,0);shader_set_uniform_f(u.bk,0,0,0);
    shader_set_uniform_f(u.lift,prof.lift[0],prof.lift[1],prof.lift[2]);shader_set_uniform_f(u.gamma,prof.gamma[0],prof.gamma[1],prof.gamma[2]);shader_set_uniform_f(u.gain,prof.gain[0],prof.gain[1],prof.gain[2]);
    shader_set_uniform_f(u.grade,prof.sat,prof.contrast,prof.vig,prof.vig_r);
    var tk=f.tint.k*power(f.tint.life/max(.001,f.tint.total),1.6);
    shader_set_uniform_f(u.tint,color_get_red(f.tint.col)/255,color_get_green(f.tint.col)/255,color_get_blue(f.tint.col)/255,clamp(tk,0,.6));
    shader_set_uniform_f(u.dof,.5,1,1,0);shader_set_uniform_f(u.fx,0,0);shader_set_uniform_f_array(u.shock,zero);shader_set_uniform_f(u.shock_w,7);
    draw_surface(_src,0,0);shader_reset();surface_reset_target();
}
