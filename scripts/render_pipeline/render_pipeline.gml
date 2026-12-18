/// Screen-resolution rendering (K67, user 15.12.2026, Visuelles Leitbild 4.5; replaces the 960x540 grid of R2).
/// The world layer of figures and effects is drawn into an APP_W x APP_H application surface, APP_K screen pixels per
/// world unit; the camera still spans VIEW_W x VIEW_H world units. Pixel art stays unfiltered at whole factors (its
/// pixels stay visible and crisp), painted art is drawn between paint_begin and paint_end (filtered, mipmapped).
/// ObjectRender's Post-Draw scales the surface to the window: integer factors with nearest sampling, any other factor
/// "sharp-bilinear" (nearest to the next integer multiple, then one bilinear step). The GUI stays GUI_W x GUI_H.
#macro GUI_W 1280
#macro GUI_H 720
function render_init() {
    if(variable_global_exists("render_ready") && global.render_ready)return;
    global.render_ready=true;global.render_pre=-1;global.w3_draw=false;global.render_info={scale:1,mode:"",x:0,y:0,w:VIEW_W,h:VIEW_H};
    application_surface_draw_enable(false);
    ini_open("firstgame_settings.ini");var mode=ini_read_real("Grafik","vollbild",0);ini_close();
    if(mode>=1){window_enable_borderless_fullscreen(mode>=2);window_set_fullscreen(true);}else render_window_default();
    render_room_start();
}
/// Windowed size: the largest whole multiple of the world view that fits the desktop; on 1080p desktops 1280x720
/// (sharp-bilinear), where fullscreen is an exact 2x.
function render_window_default() {
    if(window_get_fullscreen())return;
    var dw=display_get_width(),dh=display_get_height(),n=1;
    while(VIEW_W*(n+1)<=dw-48 && VIEW_H*(n+1)<=dh-96)n++;
    var w=VIEW_W*n,h=VIEW_H*n;
    if(n==1 && dw>=1280 && dh>=800){w=GUI_W;h=GUI_H;}
    // test copies keep their window off the screen (tests/tools/test_copy.py, FG_TEST_SHOW=1 shows it)
    var hide=variable_global_exists("test_window_hidden") && global.test_window_hidden;
    if(window_get_width()!=w || window_get_height()!=h || hide){window_set_size(w,h);call_later(2,time_source_units_frames,hide ? function(){window_set_position(-20000,0);} : function(){window_center();});}
}
/// Display mode (user 04.12.2026: "Vollbild im Fenstermodus" in the options): 0 window, 1 fullscreen, 2 fullscreen window
/// (borderless, the desktop keeps its resolution and other windows come up at once). Saved as Grafik/vollbild (0, 1, 2).
/// The borderless switch only acts on the next change to fullscreen, so a change while in fullscreen leaves it first.
function render_display_mode() {return window_get_fullscreen() ? (window_get_borderless_fullscreen() ? 2 : 1) : 0;}
function render_display_label() {return ["Fenster","Vollbild","Vollbild im Fenstermodus"][render_display_mode()];}
function render_set_display_mode(_m) {
    _m=clamp(_m,0,2);
    ini_open("firstgame_settings.ini");ini_write_real("Grafik","vollbild",_m);ini_close();
    if(_m==0){window_set_fullscreen(false);call_later(2,time_source_units_frames,function(){render_window_default();});return;}
    window_enable_borderless_fullscreen(_m==2);
    if(window_get_fullscreen()){window_set_fullscreen(false);call_later(2,time_source_units_frames,function(){window_set_fullscreen(true);});}
    else window_set_fullscreen(true);
}
/// On/off for the older menus (legacy pause screen): on is the plain fullscreen.
function render_set_fullscreen(_on) {render_set_display_mode(_on ? 1 : 0);}
function render_room_start() {
    // One view per room, its port is exactly the application surface (no implicit scaling by GameMaker).
    var aw=APP_W,ah=APP_H;
    if(view_enabled){view_xport[0]=0;view_yport[0]=0;view_wport[0]=aw;view_hport[0]=ah;}
    if(surface_exists(application_surface) && (surface_get_width(application_surface)!=aw || surface_get_height(application_surface)!=ah))
        surface_resize(application_surface,aw,ah);
    display_set_gui_size(GUI_W,GUI_H);
}
/// The picture in the window: the world view scaled to fit, letterboxed and centred ({x, y, w, h, s}).
function render_out_rect() {
    var ww=max(1,window_get_width()),wh=max(1,window_get_height()),s=min(ww/VIEW_W,wh/VIEW_H),dw=round(VIEW_W*s),dh=round(VIEW_H*s);
    return {x:(ww-dw) div 2,y:(wh-dh) div 2,w:dw,h:dh,s:s};
}
/// Post-Draw: application surface -> window (letterboxed, centred).
function render_present() {
    if(!surface_exists(application_surface))return;
    // GameMaker resizes the application surface to the window when the window size changes after the room started
    // (window_set_size, fullscreen toggle): the world was then drawn 4:3-stretched into 1280x720 until the next room
    // (found 27.11. in scene recordings). Restore the world grid; the new size applies from the next frame.
    var aw=APP_W,ah=APP_H;
    if(surface_get_width(application_surface)!=aw || surface_get_height(application_surface)!=ah)surface_resize(application_surface,aw,ah);
    var sw=surface_get_width(application_surface),sh=surface_get_height(application_surface);
    // s: window pixels per world unit; f: window pixels per surface pixel
    var o=render_out_rect(),s=o.s,dw=o.w,dh=o.h,dx=o.x,dy=o.y,f=dw/max(1,sw),whole=abs(f-round(f))<.001 && f>=1;
    // 3D level (scripts/world3d): the world in full output resolution first, the pixel layer over it; its colours were
    // drawn over transparent black, so it is laid on premultiplied
    var w3=w3_on();
    // a menu of concept C over the game (K75, uk_backdrop_wanted): the frame goes into a surface of its own first and
    // is laid down blurred and darkened at the end
    var bd=uk_backdrop_wanted() ? uk_backdrop_target() : -1;
    draw_clear(c_black);
    if(w3)w3_present(dx,dy,dw,dh);
    gpu_set_texfilter(false);
    if(w3)gpu_set_blendmode_ext(bm_one,bm_inv_src_alpha);else gpu_set_blendenable(false);
    if(whole || f<1) {
        if(f<1)gpu_set_texfilter(true);
        draw_surface_stretched(application_surface,dx,dy,dw,dh);
    } else {
        var n=ceil(f),pw=sw*n,ph=sh*n;
        if(!surface_exists(global.render_pre) || surface_get_width(global.render_pre)!=pw || surface_get_height(global.render_pre)!=ph) {
            if(surface_exists(global.render_pre))surface_free(global.render_pre);
            global.render_pre=surface_create(pw,ph);
        }
        gpu_set_blendenable(false);
        surface_set_target(global.render_pre);draw_surface_ext(application_surface,0,0,n,n,0,c_white,1);surface_reset_target();
        if(w3){gpu_set_blendenable(true);gpu_set_blendmode_ext(bm_one,bm_inv_src_alpha);}
        gpu_set_texfilter(true);draw_surface_stretched(global.render_pre,dx,dy,dw,dh);
    }
    gpu_set_texfilter(false);gpu_set_blendenable(true);gpu_set_blendmode(bm_normal);
    if(bd!=-1){surface_reset_target();uk_backdrop_from(bd,window_get_width(),window_get_height());}
    global.render_info={scale:s,mode:whole ? "ganzzahlig" : (f<1 ? "verkleinert" : "sharp-bilinear"),x:dx,y:dy,w:dw,h:dh};
}
/// Painted art (looks C, the Laubpavian, the court bosses, the smooth font) between these two: filtered with mipmaps.
/// Pixel art is drawn outside them, unfiltered (Visuelles Leitbild 4.5).
function paint_begin() {
    global.paint_prev=[gpu_get_tex_mip_enable(),gpu_get_tex_mip_filter()];
    gpu_set_texfilter(true);gpu_set_tex_mip_enable(mip_on);gpu_set_tex_mip_filter(tf_linear);
}
function paint_end() {
    gpu_set_texfilter(false);
    if(variable_global_exists("paint_prev")){gpu_set_tex_mip_enable(global.paint_prev[0]);gpu_set_tex_mip_filter(global.paint_prev[1]);}
}
/// A world coordinate on whole screen pixels of the drawing surface (pixel art stays crisp, movement stays smooth).
function px_snap(_v) {return round(_v*APP_K)/APP_K;}
/// Recordings and tests outside a 3D level: the world layer over black, in the size of the drawing surface.
function render_capture(_file) {
    var w=surface_get_width(application_surface),h=surface_get_height(application_surface),s=surface_create(w,h);
    surface_set_target(s);draw_clear(c_black);
    gpu_set_blendmode_ext(bm_one,bm_inv_src_alpha);draw_surface(application_surface,0,0);
    gpu_set_blendmode(bm_normal);surface_reset_target();
    surface_save(s,_file);surface_free(s);
}

/// Texture warm-up (26.11., user decision: load while the menu is open). The shared groups Default, Equipment and UI are
/// pages that GameMaker otherwise unpacks on first use, mid-fight (single frames up to ~350 ms). The main menu unpacks one
/// page every TEXTURE_WARMUP_GAP frames, so it stays usable in between; texture_warmup_finish() at run start completes
/// whatever is still missing (logged as TEXTURE_PREFETCH). Level groups are prefetched by level_world_create.
#macro TEXTURE_WARMUP_GAP 8
function texture_warmup_pages() {
    if(!variable_global_exists("texture_warmup_list")) {
        var l=[],groups=["Default","Equipment","UI"]; // UI: the pieces of the interface (spr_uk_*, K75)
        for(var g=0;g<array_length(groups);g++){var t=texturegroup_get_textures(groups[g]);for(var i=0;i<array_length(t);i++)array_push(l,t[i]);}
        global.texture_warmup_list=l;global.texture_warmup_index=0;global.texture_warmup_tick=0;
    }
    return global.texture_warmup_list;
}
function texture_warmup_done() {var l=texture_warmup_pages();return global.texture_warmup_index>=array_length(l);} // pages() first: it creates the index
function texture_warmup_step() {
    if(texture_warmup_done())return;
    global.texture_warmup_tick++;if(global.texture_warmup_tick<TEXTURE_WARMUP_GAP)return;
    global.texture_warmup_tick=0;
    var tex=global.texture_warmup_list[global.texture_warmup_index];global.texture_warmup_index++;
    if(!texture_is_ready(tex))texture_prefetch(tex);
}
function texture_warmup_finish() {
    var l=texture_warmup_pages(),t=get_timer(),n=0;
    while(global.texture_warmup_index<array_length(l)){var tex=l[global.texture_warmup_index];global.texture_warmup_index++;if(!texture_is_ready(tex)){texture_prefetch(tex);n++;}}
    texture_prefetch("Default");texture_prefetch("Equipment");texture_prefetch("UI"); // safety net for whole groups, no-op when resident
    uk_fonts_load(); // the faces of the interface (K75): their first use would cost up to ~300 ms, e.g. at the first level-up
    show_debug_message("TEXTURE_PREFETCH ms "+string((get_timer()-t)/1000)+" pages "+string(n)+" of "+string(array_length(l)));
}
