// Type ladder of the menus and the HUD (package F, 07.12.2026; docs/Design/Visuelles Leitbild & Animation.md, "Menues").
// Pixel Operator (Jayvee Enaguas, CC0 1.0; tests/tools/ui/import_ui_fonts.py) in three sizes, drawn 1:1 so that every
// glyph pixel is one GUI pixel: fnt_ui_small (capitals 7 px), fnt_ui_body and fnt_ui_bold (9 px), fnt_ui_title (18 px).
// Call sites keep the scale they used with the built-in font; ui_font_for maps it onto the ladder: a smaller old size
// reads as the regular cut, a larger one as the bold cut of the same size, so the hierarchy survives without odd scales.
function ui_font_for(_s) {return _s<.74 ? fnt_ui_small : (_s<.96 ? fnt_ui_body : (_s<1.25 ? fnt_ui_bold : fnt_ui_title));}
function ui_mul_for(_s) {return _s<2.5 ? 1 : max(2,round(_s/1.6));} // logo sizes only: the title cut at a whole multiple
// Text set from its top: the built-in font had empty rows above its capitals and every layout was placed for them, so
// the capitals keep that place (2 px below the line box for body and bold, 3 for small, 1 for the title cut).
function ui_top_pad(_f) {return draw_get_valign()!=fa_top ? 0 : (_f==fnt_ui_small ? 3 : (_f==fnt_ui_title ? 1 : 2));}
function ui_text(_x,_y,_t,_s=1) {
    var f=ui_font_for(_s),m=ui_mul_for(_s),yy=round(_y)+ui_top_pad(f)*m;draw_set_font(f);
    if(m==1)draw_text(round(_x),yy,_t);else draw_text_transformed(round(_x),yy,_t,m,m,0);
}
// Wrapped text: _sep and _w are given in the units of the old scaled call, so the wrap width on screen stays _w*_s.
// Lines keep the old pitch where it is wider than the cut needs, otherwise the cut's own height plus 2 px.
function ui_sep(_sep,_s) {var lh=string_height("Ag");return _sep<0 ? -1 : max(round(_sep*_s/ui_mul_for(_s)),lh+2);}
function ui_text_ext(_x,_y,_t,_sep,_w,_s=1) {
    var f=ui_font_for(_s),m=ui_mul_for(_s),yy=round(_y)+ui_top_pad(f)*m;draw_set_font(f);
    if(m==1)draw_text_ext(round(_x),yy,_t,ui_sep(_sep,_s),_w*_s);
    else draw_text_ext_transformed(round(_x),yy,_t,ui_sep(_sep,_s),_w*_s/m,m,m,0);
}
function ui_text_w(_t,_s=1) {draw_set_font(ui_font_for(_s));return string_width(_t)*ui_mul_for(_s);}
function ui_text_h(_t,_s=1) {draw_set_font(ui_font_for(_s));return string_height(_t)*ui_mul_for(_s);}
function ui_text_ext_h(_t,_sep,_w,_s=1) {draw_set_font(ui_font_for(_s));var m=ui_mul_for(_s);return string_height_ext(_t,ui_sep(_sep,_s),_w*_s/m)*m;}
function ui_text_ext_w(_t,_sep,_w,_s=1) {draw_set_font(ui_font_for(_s));var m=ui_mul_for(_s);return string_width_ext(_t,ui_sep(_sep,_s),_w*_s/m)*m;}
