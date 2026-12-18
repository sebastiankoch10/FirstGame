// Type ladder of the menus (package F, 07.12.2026; since 18.12.2026 K75 package 4 in the faces of the interface).
// In the GUI the ladder is set in the SDF faces of scripts/ui_kit (Barlow, sharp at every window size) at the capital
// heights the pixel cuts had: small 7, body and bold 9, title 18 GUI px (logo sizes a whole multiple). Text drawn into
// the world (a figure's life, the DPS over the dummy) keeps Pixel Operator (Jayvee Enaguas, CC0 1.0), whose glyph
// pixels sit on the pixel grid of the world: fnt_ui_small (capitals 7 px), fnt_ui_body and fnt_ui_bold (9 px),
// fnt_ui_title (18 px). Call sites keep the scale they used with the built-in font; the ladder maps it: a smaller old
// size reads as the regular cut, a larger one as the bold cut of the same size, so the hierarchy survives.
function ui_font_for(_s) {return _s<.74 ? fnt_ui_small : (_s<.96 ? fnt_ui_body : (_s<1.25 ? fnt_ui_bold : fnt_ui_title));}
function ui_mul_for(_s) {return _s<2.5 ? 1 : max(2,round(_s/1.6));} // logo sizes only: the title cut at a whole multiple
/// The GUI events take the faces of the interface; every other event (the world) the pixel cuts.
function ui_type_gui() {return event_type==ev_draw && (event_number==ev_gui || event_number==ev_gui_begin || event_number==ev_gui_end);}
/// Face of the interface and its size (em in GUI px) for an old scale.
function ui_face_for(_s) {return _s<.96 ? UKF_BODY : (_s<1.25 ? UKF_BOLD : UKF_HEAD);}
function ui_px_for(_s) {return (_s<.74 ? 7 : (_s<1.25 ? 9 : 18))*ui_mul_for(_s)/uk_faces()[ui_face_for(_s)].cap;}
// Text set from its top: the built-in font had empty rows above its capitals and every layout was placed for them, so
// the capitals keep that place (2 px below the line box for body and bold, 3 for small, 1 for the title cut).
function ui_top_pad(_f) {return draw_get_valign()!=fa_top ? 0 : (_f==fnt_ui_small ? 3 : (_f==fnt_ui_title ? 1 : 2));}
/// Top of the line box of face _F at size _px for text placed at _y with the current vertical alignment.
function ui_type_top(_y,_F,_px,_s) {
    var va=draw_get_valign(),cap=_F.cap*_px,asc=(_F.asc-_F.cap)*_px;
    if(va==fa_middle)return _y-cap*.5-asc;
    if(va==fa_bottom)return _y-cap-asc-round(_px*.22);
    return _y+ui_top_pad(ui_font_for(_s))*ui_mul_for(_s)-asc;
}
function ui_text(_x,_y,_t,_s=1) {
    if(!ui_type_gui()){
        var f=ui_font_for(_s),m=ui_mul_for(_s),yy=round(_y)+ui_top_pad(f)*m;draw_set_font(f);
        if(m==1)draw_text(round(_x),yy,_t);else draw_text_transformed(round(_x),yy,_t,m,m,0);
        return;
    }
    var F=uk_face(ui_face_for(_s)),px=ui_px_for(_s),k=px/F.em,yy=ui_type_top(_y,F,px,_s),va=draw_get_valign(),c=draw_get_colour(),a=draw_get_alpha(),tf=gpu_get_texfilter();
    gpu_set_texfilter(true);draw_set_font(F.font);draw_set_valign(fa_top);
    draw_text_transformed_colour(_x,yy,_t,k,k,0,c,c,c,c,a);
    draw_set_valign(va);gpu_set_texfilter(tf);draw_set_font(ui_font_for(_s)); // the font the old ladder left set
}
// Wrapped text: _sep and _w are given in the units of the old scaled call, so the wrap width on screen stays _w*_s.
// Lines keep the old pitch where it is wider than the cut needs, otherwise the cut's own height plus 2 px.
function ui_sep(_sep,_s) {var lh=string_height("Ag");return _sep<0 ? -1 : max(round(_sep*_s/ui_mul_for(_s)),lh+2);}
function ui_sep_gui(_sep,_s,_F,_px) {var lh=string_height("Ag")*_px/_F.em;return max(_sep<0 ? 0 : round(_sep*_s),round(lh*.82)+2);}
function ui_text_ext(_x,_y,_t,_sep,_w,_s=1) {
    if(!ui_type_gui()){
        var f=ui_font_for(_s),m=ui_mul_for(_s),yy=round(_y)+ui_top_pad(f)*m;draw_set_font(f);
        if(m==1)draw_text_ext(round(_x),yy,_t,ui_sep(_sep,_s),_w*_s);
        else draw_text_ext_transformed(round(_x),yy,_t,ui_sep(_sep,_s),_w*_s/m,m,m,0);
        return;
    }
    var F=uk_face(ui_face_for(_s)),px=ui_px_for(_s),k=px/F.em;draw_set_font(F.font);
    var sep=ui_sep_gui(_sep,_s,F,px),yy=ui_type_top(_y,F,px,_s),va=draw_get_valign(),c=draw_get_colour(),a=draw_get_alpha(),tf=gpu_get_texfilter();
    gpu_set_texfilter(true);draw_set_valign(fa_top);
    draw_text_ext_transformed_colour(_x,yy,_t,sep/k,_w*_s/k,k,k,0,c,c,c,c,a);
    draw_set_valign(va);gpu_set_texfilter(tf);draw_set_font(ui_font_for(_s)); // the font the old ladder left set
}
function ui_text_w(_t,_s=1) {
    if(!ui_type_gui()){draw_set_font(ui_font_for(_s));return string_width(_t)*ui_mul_for(_s);}
    var F=uk_face(ui_face_for(_s));draw_set_font(F.font);var w=string_width(_t)*ui_px_for(_s)/F.em;draw_set_font(ui_font_for(_s));return w;
}
function ui_text_h(_t,_s=1) {
    if(!ui_type_gui()){draw_set_font(ui_font_for(_s));return string_height(_t)*ui_mul_for(_s);}
    var F=uk_face(ui_face_for(_s)),px=ui_px_for(_s);draw_set_font(F.font);var h=ui_sep_gui(-1,_s,F,px)*max(1,string_count("\n",_t)+1);draw_set_font(ui_font_for(_s));return h;
}
function ui_text_ext_h(_t,_sep,_w,_s=1) {
    if(!ui_type_gui()){draw_set_font(ui_font_for(_s));var m=ui_mul_for(_s);return string_height_ext(_t,ui_sep(_sep,_s),_w*_s/m)*m;}
    var F=uk_face(ui_face_for(_s)),px=ui_px_for(_s),k=px/F.em;draw_set_font(F.font);var sep=ui_sep_gui(_sep,_s,F,px);
    var h=string_height_ext(_t,sep/k,_w*_s/k)*k;draw_set_font(ui_font_for(_s));return h;
}
