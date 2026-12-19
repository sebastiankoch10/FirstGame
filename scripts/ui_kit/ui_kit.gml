/// Building blocks of the interface (K75, user 18.12.2026: HUD after concept B, menus after concept C;
/// docs/Design/Visuelles Leitbild & Animation.md "Oberflaeche"). Prefix uk_.
/// Everything here is drawn in design pixels: a UK_W x UK_H canvas laid over the GUI, so one unit is one screen pixel
/// at 1080p and scales with the window. Shapes come from one shader (sh_ui_shape) and type from SDF fonts, so both
/// stay sharp at every window size. Every use is bracketed by uk_begin / uk_end.
#macro UK_W 1920
#macro UK_H 1080
// faces (uk_faces): menus in Barlow, HUD in Cinzel and Alegreya Sans
#macro UKF_BODY 0
#macro UKF_BOLD 1
#macro UKF_LABEL 2
#macro UKF_HEAD 3
#macro UKF_SERIF 4
#macro UKF_SERIFB 5
#macro UKF_HUD 6
#macro UKF_HUDB 7
#macro UKF_HUDI 8
#macro UKF_NUM 9 // damage numbers: Barlow Condensed Bold with a dark outline (K76)
// palette of the menus (GameMaker colours are $BBGGRR)
#macro UK_AC $4BB8F2
#macro UK_TX $F6F3F1
#macro UK_TX2 $DFD6D0
#macro UK_MU $B4A49A
#macro UK_HP $4D48E5
#macro UK_UP $A8E27E
#macro UK_PN $150F0C
#macro UK_CARD $19120F
#macro UK_INK $0A1215
// palette of the HUD
#macro UK_GOLD $72BDE3
#macro UK_GOLD_HI $9ADCF6
#macro UK_GOLD_LO $2C6A8F
#macro UK_BRONZE $3A6A8A
#macro UK_PARCH $B9CDD6
#macro UK_STONE $110C0F
#macro UK_VOID $060507
#macro UK_FONT_REF "Hamburgefonstiv 0123456789"

function uk_hex(_c) {return ((_c & $FF)<<16) | (_c & $FF00) | ((_c>>16) & $FF);} // $RRGGBB as written in the concept pages
function uk_state() {static S={depth:0,k:1,filter:false,mip:false,mat:undefined,hold:undefined,arr:array_create(28,0),u:-1};return S;}
/// The design canvas on the GUI: {x, y: its corner in GUI units, sx, sy: GUI units per design pixel, k: screen pixels
/// per design pixel}. It lies on the picture of the game (render_out_rect: letterboxed and centred), so the interface
/// keeps its proportions in every window. Capture tools that draw into a surface of their own set global.uk_k_fix.
function uk_map() {
    if(variable_global_exists("uk_k_fix") && global.uk_k_fix>0)return {x:0,y:0,sx:GUI_W/UK_W,sy:GUI_H/UK_H,k:global.uk_k_fix};
    var R=render_out_rect(),kx=display_get_gui_width()/max(1,window_get_width()),ky=display_get_gui_height()/max(1,window_get_height());
    return {x:R.x*kx,y:R.y*ky,sx:R.w/UK_W*kx,sy:R.h/UK_H*ky,k:R.w/UK_W};
}
/// Start of a block of kit drawing. Default: design pixels. _gui: the kit draws in GUI units instead (screens that keep
/// their old layout), no change of coordinates.
function uk_begin(_gui=false) {
    var S=uk_state();if(S.depth++>0)return;
    var M=uk_map();S.filter=gpu_get_texfilter();S.mip=gpu_get_tex_mip_enable();gpu_set_texfilter(true);gpu_set_tex_mip_enable(mip_markedonly);gpu_set_tex_mip_filter(tf_linear);
    S.mat=matrix_get(matrix_world);
    if(_gui){S.k=M.k*UK_W/GUI_W;return;}
    S.k=M.k;matrix_set(matrix_world,matrix_multiply(matrix_build(M.x,M.y,0,0,0,0,M.sx,M.sy,1),S.mat));
}
function uk_end() {
    var S=uk_state();if(--S.depth>0)return;
    S.depth=0;matrix_set(matrix_world,S.mat);gpu_set_texfilter(S.filter);gpu_set_tex_mip_enable(S.mip);
    draw_set_alpha(1);draw_set_color(c_white);draw_set_halign(fa_left);draw_set_valign(fa_top);
}
/// Pointer in design pixels.
function uk_mx() {var M=uk_map();return (ui_mx()-M.x)/M.sx;}
function uk_my() {var M=uk_map();return (ui_my()-M.y)/M.sy;}
function uk_in(_x,_y,_w,_h) {var mx=uk_mx(),my=uk_my();return mx>=_x && my>=_y && mx<_x+_w && my<_y+_h;}
/// A drawn piece (spr_uk_*, made at twice its size on a 1080p screen: tests/tools/ui/ui_kit_assets.py) at its origin.
function uk_piece(_spr,_sub,_x,_y,_a=1,_c=c_white) {draw_sprite_ext(_spr,_sub,_x,_y,.5,.5,0,_c,_a);}
/// Sign of element _el, _size pixels wide around its centre.
function uk_glyph(_el,_x,_y,_size,_c=c_white,_a=1) {var k=_size/sprite_get_width(spr_uk_elem);draw_sprite_ext(spr_uk_elem,clamp(_el,0,6),_x,_y,k,k,0,_c,_a);}
/// A bar fill (spr_uk_fill: 0 boss life, 1 the part just lost, 2 experience) stretched to the box. The strips sit in the
/// texture group Default, which has no mipmaps, so the thin bar does not blur; never switch the mip mode around a draw
/// here: on a page with mipmaps (group UI) every switch makes the runtime unpack the whole page again (18.12.2026: two
/// unpacks of a 2048 page per frame, the game fell to 2 frames per second once the experience bar filled).
function uk_fill(_sub,_x,_y,_w,_h,_a=1) {
    if(_w<=0)return;
    draw_sprite_part_ext(spr_uk_fill,_sub,6,1,4,42,_x,_y,_w/4,_h/42,c_white,_a);
}
/// Inside a kit block, around drawing that needs plain GUI coordinates (a surface of its own, older GUI code): takes
/// the canvas off and puts it back.
function uk_plain_begin() {var S=uk_state();if(S.depth<=0){S.hold=undefined;return;}S.hold=matrix_get(matrix_world);matrix_set(matrix_world,S.mat);}
function uk_plain_end() {var S=uk_state();if(S.hold!=undefined)matrix_set(matrix_world,S.hold);S.hold=undefined;}
/// Plain fade without the shader (large veils over the picture): alpha _a0 at the top to _a1 at the bottom, or from
/// the left to the right with _side.
function uk_fade(_x,_y,_w,_h,_c,_a0,_a1,_side=false) {
    draw_primitive_begin(pr_trianglestrip);
    draw_vertex_colour(_x,_y,_c,_a0);draw_vertex_colour(_x+_w,_y,_c,_side ? _a1 : _a0);draw_vertex_colour(_x,_y+_h,_c,_side ? _a0 : _a1);draw_vertex_colour(_x+_w,_y+_h,_c,_a1);
    draw_primitive_end();
}

// ---- shapes ---------------------------------------------------------------------------------------------------
/// One shape of sh_ui_shape (its header explains the fields). Colours as GameMaker colours with their own alpha.
function uk_shape(_mode,_x,_y,_w,_h,_r,_c0,_a0,_c1,_a1,_g,_bw,_bc,_ba,_soft,_arc0,_arc1,_skew,_lv,_ph,_amp) {
    var S=uk_state(),A=S.arr,m=_soft*2+2,sx=abs(_skew)*_h*.5;
    if(S.u<0)S.u=shader_get_uniform(sh_ui_shape,"u_d");
    A[0]=_x+_w*.5;A[1]=_y+_h*.5;A[2]=_w*.5;A[3]=_h*.5;A[4]=_r;A[5]=_bw;A[6]=S.k;A[7]=_mode;
    A[8]=color_get_red(_c0)/255;A[9]=color_get_green(_c0)/255;A[10]=color_get_blue(_c0)/255;A[11]=_a0;
    A[12]=color_get_red(_c1)/255;A[13]=color_get_green(_c1)/255;A[14]=color_get_blue(_c1)/255;A[15]=_a1;
    A[16]=color_get_red(_bc)/255;A[17]=color_get_green(_bc)/255;A[18]=color_get_blue(_bc)/255;A[19]=_ba;
    A[20]=_g;A[21]=_soft;A[22]=_arc0;A[23]=_arc1;A[24]=_skew;A[25]=_lv;A[26]=_ph;A[27]=_amp;
    shader_set(sh_ui_shape);shader_set_uniform_f_array(S.u,A);
    draw_primitive_begin(pr_trianglestrip);
    draw_vertex_colour(_x-m-sx,_y-m,c_white,1);draw_vertex_colour(_x+_w+m+sx,_y-m,c_white,1);
    draw_vertex_colour(_x-m-sx,_y+_h+m,c_white,1);draw_vertex_colour(_x+_w+m+sx,_y+_h+m,c_white,1);
    draw_primitive_end();shader_reset();
}
function uk_rect(_x,_y,_w,_h,_r,_c,_a=1) {uk_shape(0,_x,_y,_w,_h,_r,_c,_a,_c,_a,0,0,0,0,0,0,1,0,0,0,0);}
/// Gradient: _g 0 down, 1 right, 2 from the centre, 3 diagonal.
function uk_grad(_x,_y,_w,_h,_r,_c0,_a0,_c1,_a1,_g=0) {uk_shape(0,_x,_y,_w,_h,_r,_c0,_a0,_c1,_a1,_g,0,0,0,0,0,1,0,0,0,0);}
/// Filled box with a border of its own colour and alpha.
function uk_panel(_x,_y,_w,_h,_r,_c,_a,_bw,_bc,_ba) {uk_shape(0,_x,_y,_w,_h,_r,_c,_a,_c,_a,0,_bw,_bc,_ba,0,0,1,0,0,0,0);}
function uk_panel_g(_x,_y,_w,_h,_r,_c0,_a0,_c1,_a1,_g,_bw,_bc,_ba) {uk_shape(0,_x,_y,_w,_h,_r,_c0,_a0,_c1,_a1,_g,_bw,_bc,_ba,0,0,1,0,0,0,0);}
function uk_frame(_x,_y,_w,_h,_r,_bw,_c,_a=1) {uk_shape(0,_x,_y,_w,_h,_r,_c,0,_c,0,0,_bw,_c,_a,0,0,1,0,0,0,0);}
/// Soft shadow or glow: a blurred box, _soft is the blur in pixels.
function uk_shadow(_x,_y,_w,_h,_r,_soft,_c,_a) {uk_shape(0,_x,_y,_w,_h,_r,_c,_a,_c,_a,0,0,0,0,_soft,0,1,0,0,0,0);}
function uk_disc(_x,_y,_r,_c,_a=1) {uk_shape(0,_x-_r,_y-_r,_r*2,_r*2,_r,_c,_a,_c,_a,0,0,0,0,0,0,1,0,0,0,0);}
/// Ring or a part of it: _arc0 start and _arc1 sweep in turns, clockwise from the top.
function uk_ring(_x,_y,_r,_bw,_c,_a=1,_arc0=0,_arc1=1) {uk_shape(0,_x-_r,_y-_r,_r*2,_r*2,_r,_c,0,_c,0,0,_bw,_c,_a,0,_arc0,_arc1,0,0,0,0);}
/// Diamond around its centre, _r is half the diagonal.
function uk_diamond(_x,_y,_r,_c,_a=1,_bw=0,_bc=0,_ba=0,_c1=-1) {var c1=_c1<0 ? _c : _c1;uk_shape(1,_x-_r,_y-_r,_r*2,_r*2,0,_c,_a,c1,_a,3,_bw,_bc,_ba,0,0,1,0,0,0,0);}
/// Part of a box by angle (the clock over a cooling ability): start and sweep in turns, clockwise from the top.
function uk_pie(_x,_y,_w,_h,_r,_c,_a,_arc0,_arc1) {uk_shape(0,_x,_y,_w,_h,_r,_c,_a,_c,_a,0,0,0,0,0,_arc0,_arc1,0,0,0,0);}
/// Slanted bar (the hits of the auto hit sequence).
function uk_slant(_x,_y,_w,_h,_skew,_c0,_a0,_c1,_a1,_bw=0,_bc=0,_ba=0) {uk_shape(0,_x,_y,_w,_h,0,_c0,_a0,_c1,_a1,0,_bw,_bc,_ba,0,0,1,_skew,0,0,0);}
/// Liquid in a disc: _f is the fill from 0 to 1, colours from the surface down, _ph moves the wave.
function uk_liquid(_x,_y,_r,_f,_c0,_c1,_c2,_ph=0,_amp=3) {uk_shape(2,_x-_r,_y-_r,_r*2,_r*2,_r,_c0,1,_c1,1,0,0,_c2,1,0,0,1,0,_r-2*_r*clamp(_f,0,1.2),_ph,_f>=1 ? 0 : _amp);}
/// Line with round ends.
function uk_line(_x0,_y0,_x1,_y1,_w,_c,_a=1) {
    var S=uk_state(),A=S.arr,m=_w*.5+2;if(S.u<0)S.u=shader_get_uniform(sh_ui_shape,"u_d");
    A[0]=_x0;A[1]=_y0;A[2]=_x1;A[3]=_y1;A[4]=_w*.5;A[5]=0;A[6]=S.k;A[7]=3;
    A[8]=color_get_red(_c)/255;A[9]=color_get_green(_c)/255;A[10]=color_get_blue(_c)/255;A[11]=_a;A[12]=A[8];A[13]=A[9];A[14]=A[10];A[15]=_a;
    A[16]=0;A[17]=0;A[18]=0;A[19]=0;A[20]=0;A[21]=0;A[22]=0;A[23]=1;A[24]=0;A[25]=0;A[26]=0;A[27]=0;
    var xa=min(_x0,_x1)-m,xb=max(_x0,_x1)+m,ya=min(_y0,_y1)-m,yb=max(_y0,_y1)+m;
    shader_set(sh_ui_shape);shader_set_uniform_f_array(S.u,A);
    draw_primitive_begin(pr_trianglestrip);draw_vertex_colour(xa,ya,c_white,1);draw_vertex_colour(xb,ya,c_white,1);draw_vertex_colour(xa,yb,c_white,1);draw_vertex_colour(xb,yb,c_white,1);
    draw_primitive_end();shader_reset();
}
/// Anything drawn between these two (sprites, parts of sheets) is cut to a box with rounded corners (_r).
function uk_mask_begin(_x,_y,_w,_h,_r) {
    var S=uk_state(),A=S.arr;if(S.u<0)S.u=shader_get_uniform(sh_ui_shape,"u_d");
    A[0]=_x+_w*.5;A[1]=_y+_h*.5;A[2]=_w*.5;A[3]=_h*.5;A[4]=_r;A[5]=0;A[6]=S.k;A[7]=4;
    for(var i=8;i<16;i++)A[i]=1;
    for(var i=16;i<28;i++)A[i]=0;
    A[23]=1;
    shader_set(sh_ui_shape);shader_set_uniform_f_array(S.u,A);
}
function uk_mask_end() {shader_reset();}
/// A sprite frame in a box with round corners (ability symbols). Tint and alpha as usual. The sprite is drawn the
/// usual way with the shader set, so the runner hands it the sprite's own part of its texture page.
function uk_icon(_spr,_sub,_x,_y,_size,_r=0,_c=c_white,_a=1) {
    if(!sprite_exists(_spr))return;
    if(_r<=0){draw_sprite_stretched_ext(_spr,_sub,_x,_y,_size,_size,_c,_a);return;}
    uk_mask_begin(_x,_y,_size,_size,_r);draw_sprite_stretched_ext(_spr,_sub,_x,_y,_size,_size,_c,_a);uk_mask_end();
}

// ---- backdrop of the menus (concept C) ---------------------------------------------------------------------------
/// Does an open screen want the game blurred behind it? Then render_present composes the frame into a surface of
/// its own and lays it down blurred and darkened (uk_backdrop_from); the HUD is not drawn.
function uk_backdrop_wanted() {
    if(!variable_global_exists("game_paused") || !variable_global_exists("levelup_active") || !variable_global_exists("chest_collected") || !global.game_paused)return false;
    if(variable_global_exists("game_over") && global.game_over)return true; // the run end (K75 package 4)
    if(global.levelup_active || global.chest_collected)return true;
    // the pause with its tabs, the world map, the drag menu and the choice of an element orb (package 4)
    return (variable_global_exists("normal_pause_active") && global.normal_pause_active) || world_map_active() || edrag_active() || echoice_active();
}
function uk_backdrop_state() {static B={full:-1,q:[-1,-1]};return B;}
/// The window-sized surface the frame is composed into (render_present); it is the target until surface_reset_target.
function uk_backdrop_target() {
    var B=uk_backdrop_state(),w=max(1,window_get_width()),h=max(1,window_get_height());
    if(!surface_exists(B.full) || surface_get_width(B.full)!=w || surface_get_height(B.full)!=h){if(surface_exists(B.full))surface_free(B.full);B.full=surface_create(w,h);}
    surface_set_target(B.full);return B.full;
}
/// Picture _src blurred at a quarter of its size, darkened to 38 % and a little enlarged (its edges stay out of the
/// picture), drawn over _w x _h of the current target.
function uk_backdrop_from(_src,_w,_h) {
    if(!surface_exists(_src))return;
    var B=uk_backdrop_state(),qw=max(8,surface_get_width(_src) div 4),qh=max(8,surface_get_height(_src) div 4);
    for(var i=0;i<2;i++)if(!surface_exists(B.q[i]) || surface_get_width(B.q[i])!=qw || surface_get_height(B.q[i])!=qh){if(surface_exists(B.q[i]))surface_free(B.q[i]);B.q[i]=surface_create(qw,qh);}
    var f=gpu_get_texfilter();gpu_set_blendenable(false);gpu_set_texfilter(true);
    fx_pass(B.q[0],_src);fx_blur(B.q[0],B.q[1],1);fx_blur(B.q[0],B.q[1],1.8);
    var k=1.03,dw=_w*k,dh=_h*k,g=make_color_rgb(97,97,97);
    draw_surface_stretched_ext(B.q[0],(_w-dw)*.5,(_h-dh)*.5,dw,dh,g,1);
    gpu_set_blendenable(true);gpu_set_texfilter(f);
}

// ---- type -----------------------------------------------------------------------------------------------------
/// The faces: free fonts under the SIL Open Font License (datafiles/fonts with their licences; metric table from
/// tests/tools/ui/ui_kit_assets.py fonts). ref: advance of UK_FONT_REF, asc: ascender, cap: capital height, as
/// shares of the em; px: the size the distance field is made at.
function uk_faces() {
    static F=[
        {file:"Barlow-Regular.ttf",ref:12.7820,asc:1.0000,cap:.7000,px:32},
        {file:"Barlow-SemiBold.ttf",ref:13.0510,asc:1.0000,cap:.7000,px:32},
        {file:"BarlowCondensed-SemiBold.ttf",ref:10.4330,asc:1.0000,cap:.7000,px:36},
        {file:"BarlowCondensed-Bold.ttf",ref:10.6950,asc:1.0000,cap:.7000,px:48},
        {file:"Cinzel-Regular.ttf",ref:15.1550,asc:.9760,cap:.7000,px:32},
        {file:"Cinzel-Bold.ttf",ref:15.8810,asc:.9760,cap:.7000,px:40},
        {file:"AlegreyaSans-Medium.ttf",ref:11.6860,asc:.8000,cap:.6420,px:32},
        {file:"AlegreyaSans-Bold.ttf",ref:11.8890,asc:.8000,cap:.6440,px:32},
        {file:"AlegreyaSans-Italic.ttf",ref:10.9040,asc:.8000,cap:.6400,px:32},
        {file:"BarlowCondensed-Bold.ttf",ref:10.6950,asc:1.0000,cap:.7000,px:48,fx:true}];
    return F;
}
/// A face, loaded on first use; uk_fonts_load loads all of them at the start of a run (texture_warmup_finish).
function uk_face(_i) {
    var F=uk_faces()[_i];
    if(F[$ "font"]==undefined){
        var f=font_add("fonts/"+F.file,F.px,false,false,32,255),keep=draw_get_font();
        if(font_exists(f)){font_enable_sdf(f,true);if(F[$ "fx"]==true){font_sdf_spread(f,12);font_enable_effects(f,true,{outlineEnable:true,outlineDistance:5,outlineColour:c_black,outlineAlpha:.92,dropShadowEnable:true,dropShadowSoftness:6,dropShadowOffsetX:2,dropShadowOffsetY:3,dropShadowColour:c_black,dropShadowAlpha:.5});}}
        F.font=f;draw_set_font(f);F.em=max(1,string_width(UK_FONT_REF)/F.ref);draw_set_font(keep);
    }
    return F;
}
function uk_fonts_load() {var n=array_length(uk_faces());for(var i=0;i<n;i++)uk_face(i);}
/// _t cut with ".." until it fits _w.
function uk_fit(_t,_w,_face,_px) {
    if(uk_text_w(_t,_face,_px)<=_w)return _t;
    while(string_length(_t)>1 && uk_text_w(_t+"..",_face,_px)>_w)_t=string_copy(_t,1,string_length(_t)-1);
    return _t+"..";
}
function uk_text_w(_t,_face,_px,_tr=0) {var F=uk_face(_face);draw_set_font(F.font);return string_width(_t)*_px/F.em+(_tr==0 ? 0 : _tr*_px*max(0,string_length(_t)-1));}
/// One line, set by its capitals: _y is their top edge. _h: 0 left, 1 centred, 2 right. _tr: letter spacing in em.
/// _c2: colour at the foot of the letters (a gradient down the line). Returns the width.
function uk_text(_x,_y,_t,_face,_px,_c=c_white,_a=1,_h=0,_tr=0,_c2=-1) {
    var F=uk_face(_face),s=_px/F.em,yy=_y-(F.asc-F.cap)*_px,cb=_c2<0 ? _c : _c2;
    draw_set_font(F.font);draw_set_halign(fa_left);draw_set_valign(fa_top);
    if(_tr==0){var w=string_width(_t)*s,xx=_x-(_h==0 ? 0 : (_h==1 ? w*.5 : w));draw_text_transformed_colour(xx,yy,_t,s,s,0,_c,_c,cb,cb,_a);return w;}
    var n=string_length(_t),sp=_tr*_px,w=string_width(_t)*s+sp*max(0,n-1),xx=_x-(_h==0 ? 0 : (_h==1 ? w*.5 : w));
    for(var i=1;i<=n;i++){var ch=string_char_at(_t,i);draw_text_transformed_colour(xx,yy,ch,s,s,0,_c,_c,cb,cb,_a);xx+=string_width(ch)*s+sp;}
    return w;
}
/// The same, set by the middle of its capitals (labels in rows, buttons and chips).
function uk_textm(_x,_y,_t,_face,_px,_c=c_white,_a=1,_h=0,_tr=0,_c2=-1) {return uk_text(_x,_y-uk_faces()[_face].cap*_px*.5,_t,_face,_px,_c,_a,_h,_tr,_c2);}
/// With a dark shadow under it (type over the world). _sa: alpha of the shadow.
function uk_text_sh(_x,_y,_t,_face,_px,_c=c_white,_a=1,_h=0,_tr=0,_c2=-1,_sa=.85) {
    var o=max(1,_px*.06);uk_text(_x,_y+o,_t,_face,_px,c_black,_a*_sa,_h,_tr);uk_text(_x+o*.5,_y+o,_t,_face,_px,c_black,_a*_sa*.5,_h,_tr);
    return uk_text(_x,_y,_t,_face,_px,_c,_a,_h,_tr,_c2);
}
function uk_textm_sh(_x,_y,_t,_face,_px,_c=c_white,_a=1,_h=0,_tr=0,_c2=-1,_sa=.85) {return uk_text_sh(_x,_y-uk_faces()[_face].cap*_px*.5,_t,_face,_px,_c,_a,_h,_tr,_c2,_sa);}
/// Paragraph: _y is the top of the capitals of the first line, _lh the line pitch, _w the width. Returns its height.
function uk_para(_x,_y,_t,_face,_px,_lh,_w,_c=c_white,_a=1) {
    var F=uk_face(_face),s=_px/F.em;draw_set_font(F.font);draw_set_halign(fa_left);draw_set_valign(fa_top);
    draw_text_ext_transformed_colour(_x,_y-(F.asc-F.cap)*_px,_t,_lh/s,_w/s,s,s,0,_c,_c,_c,_c,_a);
    return string_height_ext(_t,_lh/s,_w/s)*s;
}
function uk_para_h(_t,_face,_px,_lh,_w) {var F=uk_face(_face),s=_px/F.em;draw_set_font(F.font);return string_height_ext(_t,_lh/s,_w/s)*s;}

// ---- blocks of the menus (concept C) --------------------------------------------------------------------------
/// Dark panel with a hairline and a soft shadow.
function uk_card(_x,_y,_w,_h,_r=12,_a=.76) {
    uk_shadow(_x,_y+10,_w,_h,_r,16,c_black,.35);uk_panel(_x,_y,_w,_h,_r,UK_PN,_a,1,c_white,.10);
}
/// Chip: a small rounded label. Returns its width. _px type size, _h height.
function uk_chip(_x,_y,_t,_c=UK_TX2,_bc=c_white,_ba=.08,_h=26,_px=14,_tr=.09) {
    var w=uk_text_w(_t,UKF_LABEL,_px,_tr)+round(_h*.77);
    uk_rect(_x,_y,w,_h,_h*.5,_bc,_ba);uk_textm(_x+w*.5,_y+_h*.5,_t,UKF_LABEL,_px,_c,1,1,_tr);return w;
}
function uk_chip_w(_t,_h=26,_px=14,_tr=.09) {return uk_text_w(_t,UKF_LABEL,_px,_tr)+round(_h*.77);}
/// Key cap. Returns its width. Arrow keys: "<", ">", "^", "v" are drawn as arrows.
function uk_key(_x,_y,_t,_a=1) {
    var arrow=(_t=="<" || _t==">" || _t=="^" || _t=="v"),w=arrow ? 34 : max(34,uk_text_w(_t,UKF_LABEL,15,.06)+18),h=24;
    uk_panel(_x,_y,w,h,6,c_white,.12*_a,1,c_white,.18*_a);
    if(arrow)uk_arrow(_x+w*.5,_y+h*.5,_t=="<" ? 2 : (_t==">" ? 0 : (_t=="^" ? 3 : 1)),11,c_white,_a);
    else uk_textm(_x+w*.5,_y+h*.5,_t,UKF_LABEL,15,c_white,_a,1,.06);
    return w;
}
/// Small arrow around its centre: _dir 0 right, 1 down, 2 left, 3 up; _s its length.
function uk_arrow(_x,_y,_dir,_s,_c,_a=1,_w=1.6) {
    var dx=[1,0,-1,0][_dir],dy=[0,1,0,-1][_dir],h=_s*.5,tx=_x+dx*h,ty=_y+dy*h,b=_s*.3;
    uk_line(_x-dx*h,_y-dy*h,tx,ty,_w,_c,_a);
    uk_line(tx,ty,tx-dx*b-dy*b,ty-dy*b-dx*b,_w,_c,_a);uk_line(tx,ty,tx-dx*b+dy*b,ty-dy*b+dx*b,_w,_c,_a);
}
/// A row of key hints: [[keys...], label] pairs, e.g. [[["^","v"],"Waehlen"],[["Enter"],"Bestaetigen"]].
/// _h: 0 from the left, 1 centred on _x. Returns the width.
function uk_hints(_x,_y,_list,_h=0,_c=UK_MU) {
    var w=uk_hints_w(_list),n=array_length(_list);
    var xx=_h==1 ? _x-w*.5 : _x;
    for(var i=0;i<n;i++){var ks=_list[i][0];
        for(var k=0;k<array_length(ks);k++)xx+=uk_key(xx,_y,ks[k])+4;
        xx+=4+uk_text_sh(xx,_y+6,_list[i][1],UKF_BODY,18,_c,1,0,0,-1,.6)+(i<n-1 ? 18 : 0);}
    return w;
}
/// Width of a row of hints (uk_hints), e.g. to set one against the right edge.
function uk_hints_w(_list) {
    var w=0,n=array_length(_list);
    for(var i=0;i<n;i++){var ks=_list[i][0];for(var k=0;k<array_length(ks);k++)w+=uk_key_w(ks[k])+4;w+=4+uk_text_w(_list[i][1],UKF_BODY,18)+(i<n-1 ? 18 : 0);}
    return w;
}
/// Number _v with _d decimals and a decimal comma.
function uk_num(_v,_d) {return string_replace(string_format(_v,0,_d),".",",");}
/// Bright tone of element _el for cards and signs (steel without one).
function uk_elem_col(_el) {return _el>=0 ? style_base(element_vfx(_el))[2] : uk_hex($CFD6E6);}
function uk_key_w(_t) {return (_t=="<" || _t==">" || _t=="^" || _t=="v") ? 34 : max(34,uk_text_w(_t,UKF_LABEL,15,.06)+18);}
/// Bar with a rounded track: _f fill 0..1, _f2 a lighter trail behind it (lost life), -1 for none.
function uk_bar(_x,_y,_w,_h,_f,_c,_f2=-1,_c2=c_white,_ta=.12) {
    uk_rect(_x,_y,_w,_h,_h*.5,c_white,_ta);
    if(_f2>0)uk_rect(_x,_y,max(_h,_w*clamp(_f2,0,1)),_h,_h*.5,_c2,1);
    if(_f>0)uk_rect(_x,_y,max(_h,_w*clamp(_f,0,1)),_h,_h*.5,_c,1);
}
/// Button of the menus: _state 0 quiet, 1 under the pointer, 2 the main action (amber).
function uk_button(_x,_y,_w,_h,_t,_state=0,_px=20) {
    if(_state==2){uk_rect(_x,_y,_w,_h,10,UK_AC,1);uk_textm(_x+_w*.5,_y+_h*.5,_t,UKF_HEAD,_px,UK_INK,1,1,.14);return;}
    uk_panel(_x,_y,_w,_h,10,c_white,_state==1 ? .14 : .07,1,c_white,_state==1 ? .30 : .14);
    uk_textm(_x+_w*.5,_y+_h*.5,_t,UKF_HEAD,_px,UK_TX,_state==1 ? 1 : .86,1,.14);
}
