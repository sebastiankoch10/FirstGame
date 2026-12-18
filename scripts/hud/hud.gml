/// Compact HUD. All ratios read live gameplay state; drawing never advances simulation.
function hud_step(_dt) {
    if(!instance_exists(ObjectPlayer)) return;
    var pl=ObjectPlayer;
    if(!variable_instance_exists(pl,"hud_hp_trail")) {
        pl.hud_hp_trail=pl.hp; pl.hud_damage_hold=0; pl.hud_hit_flash=0;
    }
    pl.health_visible_time=max(0,pl.health_visible_time-_dt);
    pl.hud_hit_flash=max(0,pl.hud_hit_flash-_dt);
    if(variable_instance_exists(pl,"hurt_blink"))pl.hurt_blink=max(0,pl.hurt_blink-_dt);
    pl.hud_damage_hold=max(0,pl.hud_damage_hold-_dt);
    if(pl.hp>=pl.hud_hp_trail) pl.hud_hp_trail=pl.hp;
    else if(pl.hud_damage_hold<=0) pl.hud_hp_trail=max(pl.hp,pl.hud_hp_trail-_dt*pl.max_hp*0.65);
    hud_cheat_step();hud_minimap_step();dmeter_step(); // key M: damage meter (K70)
}
function hud_radial(_x,_y,_size,_remaining) {
    var fraction=clamp(_remaining,0,1);
    if(fraction<=0) return;
    var half=_size/2,cx=_x+half,cy=_y+half;
    var angle=(1-fraction)*360;
    draw_set_color(make_color_rgb(3,6,13)); draw_set_alpha(0.76);
    // Clip to the square icon, including every corner; reveal clockwise from twelve o'clock.
    while(angle<359.999) {
        var next_angle=min(360,angle+5,(floor((angle+0.0001)/45)+1)*45);
        var ax=dsin(angle),ay=-dcos(angle),bx=dsin(next_angle),by=-dcos(next_angle);
        var ascale=half/max(abs(ax),abs(ay)),bscale=half/max(abs(bx),abs(by));
        draw_triangle(cx,cy,cx+ax*ascale,cy+ay*ascale,cx+bx*bscale,cy+by*bscale,false);
        angle=next_angle;
    }
    draw_set_alpha(1); draw_set_color(c_white);
}
/// HUD on the grid of the world (K55, user 10.12.2026, concept A; Technische Architektur R2): the HUD is drawn into a
/// VIEW_W x VIEW_H surface, one HUD pixel = one world pixel, and laid over the window exactly like the world
/// (render_present: whole factors nearest, else sharp-bilinear), so at 1080p every HUD pixel is 2 x 2 screen pixels.
/// The ability icons are drawn afterwards at their own 64 px (32 HUD px = 64 screen px at 1080p); digits and outlines
/// over them come in a second HUD pass. Menus, tooltips and the test helpers stay on the GUI (GUI_W x GUI_H).
#macro HUD_W VIEW_W
#macro HUD_H VIEW_H
#macro HUD_INK make_color_rgb(14,12,20)
#macro HUD_IRON make_color_rgb(52,50,62)
#macro HUD_IRON_L make_color_rgb(96,92,110)
#macro HUD_GLASS make_color_rgb(18,16,24)
#macro HUD_GOLD make_color_rgb(232,184,74)
#macro HUD_GOLD_D make_color_rgb(150,104,40)
#macro HUD_TEXT make_color_rgb(221,233,230)
/// HUD px -> GUI: the world's rect of the last present (render_info, window px) in GUI coordinates; s = screen px per
/// HUD px (2 at 1080p).
function hud_map() {
    var R=variable_global_exists("render_info") && is_struct(global.render_info) ? global.render_info : {x:0,y:0,w:HUD_W,h:HUD_H};
    var ww=max(1,window_get_width()),wh=max(1,window_get_height()),kx=display_get_gui_width()/ww,ky=display_get_gui_height()/wh;
    return {x:R.x*kx,y:R.y*ky,sx:R.w/HUD_W*kx,sy:R.h/HUD_H*ky,s:R.w/HUD_W};
}
function hud_gx(_x) {var M=hud_map();return M.x+_x*M.sx;}
function hud_gy(_y) {var M=hud_map();return M.y+_y*M.sy;}
/// The pointer (mouse or pad) in HUD px.
function hud_mouse() {var M=hud_map();return {x:(ui_mx()-M.x)/M.sx,y:(ui_my()-M.y)/M.sy};}
/// One HUD pass: draw in HUD px between begin and end. The surface keeps premultiplied colour over transparent black,
/// laid on like the 3D world's pixel layer.
function hud_pass_begin() {
    if(!variable_global_exists("hud_surf"))global.hud_surf=-1;
    if(!surface_exists(global.hud_surf))global.hud_surf=surface_create(HUD_W,HUD_H);
    global.hud_mw=matrix_get(matrix_world);matrix_set(matrix_world,matrix_build_identity()); // HUD px 1:1 in the surface
    surface_set_target(global.hud_surf);draw_clear_alpha(c_black,0);
    gpu_set_blendmode_ext_sepalpha(bm_src_alpha,bm_inv_src_alpha,bm_one,bm_inv_src_alpha);gpu_set_texfilter(false);
    draw_set_alpha(1);draw_set_color(c_white);draw_set_halign(fa_left);draw_set_valign(fa_top);
}
function hud_pass_end() {
    gpu_set_blendmode(bm_normal);surface_reset_target();
    var M=hud_map(),s=M.s,gw=HUD_W*M.sx,gh=HUD_H*M.sy;
    if(abs(s-round(s))<.001 || s<1) {
        matrix_set(matrix_world,global.hud_mw);gpu_set_texfilter(s<1);gpu_set_blendmode_ext(bm_one,bm_inv_src_alpha);draw_surface_stretched(global.hud_surf,M.x,M.y,gw,gh);
    } else { // sharp-bilinear like the world: nearest to the next whole multiple, then one bilinear step
        var n=ceil(s),pw=HUD_W*n,ph=HUD_H*n;
        if(!variable_global_exists("hud_pre"))global.hud_pre=-1;
        if(!surface_exists(global.hud_pre) || surface_get_width(global.hud_pre)!=pw || surface_get_height(global.hud_pre)!=ph){if(surface_exists(global.hud_pre))surface_free(global.hud_pre);global.hud_pre=surface_create(pw,ph);}
        surface_set_target(global.hud_pre);gpu_set_blendenable(false);gpu_set_texfilter(false);draw_surface_ext(global.hud_surf,0,0,n,n,0,c_white,1);gpu_set_blendenable(true);surface_reset_target();
        matrix_set(matrix_world,global.hud_mw);
        gpu_set_texfilter(true);gpu_set_blendmode_ext(bm_one,bm_inv_src_alpha);draw_surface_stretched(global.hud_pre,M.x,M.y,gw,gh);
    }
    gpu_set_texfilter(false);gpu_set_blendmode(bm_normal);draw_set_alpha(1);draw_set_color(c_white);
}
/// Panel of concept A: ink outline, iron rim with a light top-left edge, dark glass inside.
function hud_frame(_x,_y,_w,_h,_a=.86) {
    draw_set_alpha(1);draw_set_color(HUD_INK);draw_rectangle(_x,_y,_x+_w-1,_y+_h-1,false);
    draw_set_color(HUD_IRON);draw_rectangle(_x+1,_y+1,_x+_w-2,_y+_h-2,false);
    draw_set_color(HUD_IRON_L);draw_rectangle(_x+1,_y+1,_x+_w-2,_y+1,false);draw_rectangle(_x+1,_y+1,_x+1,_y+_h-2,false);
    draw_set_alpha(_a);draw_set_color(HUD_GLASS);draw_rectangle(_x+2,_y+2,_x+_w-3,_y+_h-3,false);draw_set_alpha(1);
}
/// Thin bar: ink, dark track, the filled part with a light top line and a dark bottom line, optional trail behind it.
function hud_bar(_x,_y,_w,_h,_part,_col,_light,_dark,_trail=-1,_trail_col=c_white) {
    draw_set_color(HUD_INK);draw_rectangle(_x,_y,_x+_w-1,_y+_h-1,false);
    draw_set_color(make_color_rgb(30,26,38));draw_rectangle(_x+1,_y+1,_x+_w-2,_y+_h-2,false);
    var fw=round((_w-2)*clamp(_part,0,1)),tw=round((_w-2)*clamp(_trail,0,1));
    if(tw>fw){draw_set_color(_trail_col);draw_rectangle(_x+1+fw,_y+1,_x+tw,_y+_h-2,false);}
    if(fw>0){draw_set_color(_col);draw_rectangle(_x+1,_y+1,_x+fw,_y+_h-2,false);
        draw_set_color(_light);draw_rectangle(_x+1,_y+1,_x+fw,_y+1,false);if(_h>3){draw_set_color(_dark);draw_rectangle(_x+1,_y+_h-2,_x+fw,_y+_h-2,false);}}
}
/// A filled disc of radius _r row by row (whole pixels).
function hud_disc(_cx,_cy,_r,_col) {
    draw_set_color(_col);
    var rr=(_r+.5)*(_r+.5); // +.5: round rows, no single pixel at the poles
    for(var yy=-_r;yy<=_r;yy++){var hw=floor(sqrt(max(0,rr-yy*yy)));draw_rectangle(_cx-hw,_cy+yy,_cx+hw,_cy+yy,false);}
}
/// Liquid in a globe of radius _r up to _fill (0..1): a light surface line that sways, body, shadow below.
function hud_liquid(_cx,_cy,_r,_fill,_light,_body,_shadow,_glow=false) {
    if(_fill<=0)return;
    var level=_cy+_r-round(2*_r*clamp(_fill,0,1)),t=current_time/1000;
    for(var yy=max(level-1,_cy-_r);yy<=_cy+_r;yy++) {
        var hw=floor(sqrt(max(0,(_r+.5)*(_r+.5)-(yy-_cy)*(yy-_cy)))),dep=(yy-level)/max(1,2*_r);
        if(yy>level+1){ // below the surface: one span per row
            draw_set_color(_glow ? (dep<.25 ? _light : (dep<.7 ? _body : _shadow)) : (dep<.55 ? _body : _shadow));
            draw_rectangle(_cx-hw,yy,_cx+hw,yy,false);continue;}
        for(var xx=_cx-hw;xx<=_cx+hw;xx++){var wave=round(sin((xx-_cx)*.5+t*3)*.8);if(yy<level+wave)continue;
            draw_set_color(yy<=level+wave ? _light : _body);draw_rectangle(xx,yy,xx,yy,false);}
    }
}
/// Layout of concept A in HUD px (user 10.12.2026): the abilities in one bar at the bottom middle (actives, a seam,
/// passives), experience as a thin bar along its top, the auto-hit sequence above it; life as a red globe on the left
/// with the lives and the level above it, the element orbs on the right; the time at the top middle, the map top right.
function hud_layout() {
    var na=spell_slot_limit(true),np=spell_slot_limit(false),size=34,pitch=40,split=4,total=(na+np-1)*pitch+split+size;
    var x0=round((HUD_W-total)/2),yy=HUD_H-52,px0=x0-8,px1=x0+total+8,py0=yy-14,mid=yy+size div 2;
    return {size:size,pitch:pitch,na:na,np:np,active_x:x0,passive_x:x0+na*pitch+split,y:yy,x0:x0,x1:x0+total,
        px0:px0,py0:py0,px1:px1,py1:HUD_H-4,xp_x0:x0-4,xp_y:yy-11,xp_x1:x0+total+4,
        combo_x0:x0+8,combo_x1:x0+total-8,combo_y:py0-8,combo_h:4,
        gx:px0-44,gy:mid,gr:25,orb_r:10,arc_x:HUD_W-1,arc_y:HUD_H-1,arc_r:104,arc_a0:172,arc_a1:98,plate_r:62,timer_y:5};
}
/// Every ability place: HUD rect, list entry (undefined when empty), group (0 active, 1 passive).
function hud_slots(_ui) {
    var out=[];
    for(var g=0;g<2;g++){var L=g==0 ? global.active_spells : global.passive_spells,n=g==0 ? _ui.na : _ui.np;
        for(var i=0;i<n;i++)array_push(out,{x:(g==0 ? _ui.active_x : _ui.passive_x)+i*_ui.pitch,y:_ui.y,g:g,e:i<array_length(L) ? L[i] : undefined});}
    return out;
}
/// Life as a red globe: the damage trail in gold behind the liquid, a pulse when low, a flash when hit; the shields of
/// the passives as rings around it; the three lives and the level above it.
function hud_globe_draw(_ui) {
    var pl=ObjectPlayer,cx=_ui.gx,cy=_ui.gy,r=_ui.gr,part=clamp(pl.hp/max(1,pl.max_hp),0,1),low=part<=.3;
    var trail=clamp((variable_instance_exists(pl,"hud_hp_trail") ? pl.hud_hp_trail : pl.hp)/max(1,pl.max_hp),0,1);
    var flash=variable_instance_exists(pl,"hud_hit_flash") ? clamp(pl.hud_hit_flash/.2,0,1) : 0,pulse=low ? .5+.5*sin(current_time/110) : 0;
    hud_disc(cx,cy,r+2,HUD_INK);hud_disc(cx,cy,r+1,merge_color(HUD_IRON,make_color_rgb(255,120,110),max(flash,pulse*.6)));hud_disc(cx,cy,r,make_color_rgb(16,14,22));
    if(trail>part)hud_liquid(cx,cy,r,trail,make_color_rgb(240,206,130),make_color_rgb(224,173,73),make_color_rgb(150,104,40));
    hud_liquid(cx,cy,r,part,make_color_rgb(255,120,110),make_color_rgb(214,58,64),make_color_rgb(120,24,36));
    draw_set_alpha(.7);draw_set_color(c_white);for(var k=0;k<4;k++)draw_rectangle(cx-r+5+k,cy-r+8-k,cx-r+5+k,cy-r+8-k,false);draw_set_alpha(1);
    // shields of the passives: an arc from the top, clockwise, as long as their share of the life
    if(variable_instance_exists(pl,"pv3") && is_struct(pl.pv3)) {
        var sh=[[pl.pv3.burst,4],[pl.pv3.life,6]];
        for(var i=0;i<2;i++){var s=sh[i][0];if(s.max<=0)continue;var pal=vfx_palette(sh[i][1]),rr=r+4+i*2,len=360*clamp(s.max/max(1,pl.max_hp),0,1),on=len*clamp(s.cur/s.max,0,1);
            for(var a=0;a<len;a+=180/(pi*rr)){var px=round(cx+dsin(a)*rr),py=round(cy-dcos(a)*rr);draw_set_color(a<on ? pal[1] : pal[0]);draw_set_alpha(a<on ? 1 : .5);draw_rectangle(px,py,px,py,false);}
            draw_set_alpha(1);}
    }
    draw_set_halign(fa_center);draw_set_valign(fa_middle);var t=string(ceil(pl.hp));
    draw_set_color(HUD_INK);for(var d=0;d<4;d++)ui_text(cx+(d==0)-(d==1),cy+1+(d==2)-(d==3),t);draw_set_color(merge_color(HUD_TEXT,c_white,flash));ui_text(cx,cy+1,t);
    run_lives_hud(cx-26,cy-r-12); // three lives (scripts/run_lives)
    draw_set_halign(fa_left);draw_set_valign(fa_top);var lv="Lv "+string(global.current_level);
    draw_set_color(HUD_INK);ui_text(cx+5,cy-r-15,lv);draw_set_color(HUD_GOLD);ui_text(cx+4,cy-r-16,lv);
    draw_set_color(c_white);
}
/// The bar of the abilities: panel, experience, slot frames and the seam between actives and passives.
function hud_bar_draw(_ui,_slots) {
    hud_frame(_ui.px0,_ui.py0,_ui.px1-_ui.px0,_ui.py1-_ui.py0+1,.78);
    hud_bar(_ui.xp_x0,_ui.xp_y,_ui.xp_x1-_ui.xp_x0,5,clamp(global.xp/max(1,global.xp_needed),0,1),make_color_rgb(176,122,255),make_color_rgb(226,196,255),make_color_rgb(110,70,170));
    for(var i=0;i<array_length(_slots);i++){var s=_slots[i];hud_frame(s.x,s.y,_ui.size,_ui.size,.92);}
    draw_set_color(HUD_IRON_L);draw_rectangle(_ui.passive_x-6,_ui.y+2,_ui.passive_x-5,_ui.y+_ui.size-3,false);
}
/// Round time at the top middle.
function hud_time_draw(_ui) {
    var t=format_round_time(global.round_seconds);draw_set_halign(fa_center);draw_set_valign(fa_top);
    draw_set_color(HUD_INK);ui_text(HUD_W/2+1,_ui.timer_y+1,t);draw_set_color(HUD_TEXT);ui_text(HUD_W/2,_ui.timer_y,t);
    draw_set_halign(fa_left);draw_set_color(c_white);
}
/// Element containers (K57, concept B "Bogen", user 10.12.2026 evening; Progression & Builds "Elementarbehaeltnisse,
/// Elementarkonto und Fusion"): all seven on a quarter arc around the bottom-right corner, the account total on a plate
/// in the corner. Each container: iron ring, glass, the element's liquid up to its fill, the symbol in the middle; a full
/// one has a light rim, four sparks and a soft glow (hud_orb_glow) and opens the drag menu on a click (scripts/element_drag).
function hud_orbs(_ui) {
    var out=[];
    for(var i=0;i<ELEMENT_COUNT;i++){var st=element_orb_state(i),a=lerp(_ui.arc_a0,_ui.arc_a1,i/(ELEMENT_COUNT-1));
        array_push(out,{el:i,x:_ui.arc_x+round(dcos(a)*_ui.arc_r),y:_ui.arc_y-round(dsin(a)*_ui.arc_r),fill:st.fill,full:st.full});}
    return out;
}
/// Index of the container under HUD point (_hx, _hy), or -1.
function hud_orb_at(_ui,_hx,_hy) {
    var O=hud_orbs(_ui);for(var i=0;i<array_length(O);i++)if(point_distance(_hx,_hy,O[i].x,O[i].y)<=_ui.orb_r+3)return O[i].el;
    return -1;
}
/// Quarter disc around the corner (_cx, _cy) towards the upper left.
function hud_qdisc(_cx,_cy,_r,_col) {
    draw_set_color(_col);var rr=(_r+.5)*(_r+.5);
    for(var yy=-_r;yy<=0;yy++){var hw=floor(sqrt(max(0,rr-yy*yy)));draw_rectangle(_cx-hw,_cy+yy,_cx,_cy+yy,false);}
}
/// One container at (_cx, _cy). _held: its element is out in the drag menu (an empty socket with a dashed rim).
function hud_orb_draw(_el,_cx,_cy,_r,_fill,_full,_held=false) {
    var R=style_base(element_vfx(_el)),cx=_cx,cy=_cy,r=_r;
    hud_disc(cx,cy,r+2,HUD_INK);hud_disc(cx,cy,r+1,_full && !_held ? R[1] : merge_color(HUD_IRON,R[2],.4));hud_disc(cx,cy,r,merge_color(make_color_rgb(16,14,22),R[3],.4));
    if(_held){draw_set_color(R[1]);for(var a=0;a<360;a+=30){var px=cx+round(dcos(a)*(r-3)),py=cy-round(dsin(a)*(r-3));draw_rectangle(px,py,px,py,false);}draw_set_color(c_white);return;}
    if(_full)hud_disc(cx,cy,r,HUD_GOLD_D);
    hud_liquid(cx,cy,r,_full ? 1 : _fill,R[1],R[2],R[3],_full);
    draw_set_alpha(.78);draw_set_color(c_white);for(var k=0;k<3;k++)draw_rectangle(cx-r+3+k,cy-r+5-k,cx-r+3+k,cy-r+5-k,false);draw_set_alpha(1);
    var spr=element_sprite(_el,false);
    if(spr>=0){var f=floor(current_time/110) mod sprite_get_number(spr);
        for(var d=0;d<4;d++)draw_sprite_ext(spr,f,cx+(d==0)-(d==1),cy+(d==2)-(d==3),1,1,0,HUD_INK,1); // ink outline
        draw_sprite(spr,f,cx,cy);
        if(_full){gpu_set_blendmode_ext_sepalpha(bm_src_alpha,bm_one,bm_one,bm_inv_src_alpha);draw_sprite_ext(spr,f,cx,cy,1,1,0,c_white,.5);gpu_set_blendmode_ext_sepalpha(bm_src_alpha,bm_inv_src_alpha,bm_one,bm_inv_src_alpha);}}
    if(_full)for(var a=45;a<360;a+=90){var px=cx+round(dcos(a)*(r+5)),py=cy-round(dsin(a)*(r+5)),tw=.6+.4*sin(current_time/140+a);
        draw_set_color(R[0]);draw_rectangle(px,py,px,py,false);draw_set_alpha(.63*tw);draw_set_color(R[1]);draw_rectangle(px-1,py,px+1,py,false);draw_rectangle(px,py-1,px,py+1,false);draw_set_alpha(1);}
    draw_set_color(c_white);
}
/// The arc: corner plate with the account total, then the seven containers. _held: element out in the drag menu.
function hud_orbs_draw(_ui,_held=-1) {
    var cx=_ui.arc_x,cy=_ui.arc_y,pr=_ui.plate_r;
    hud_qdisc(cx,cy,pr+1,HUD_INK);hud_qdisc(cx,cy,pr,HUD_IRON_L);hud_qdisc(cx,cy,pr-1,HUD_IRON);draw_set_alpha(.86);hud_qdisc(cx,cy,pr-2,HUD_GLASS);draw_set_alpha(1);
    var n=round(element_account_total()),t=n<10000 ? string(n) : (n<1000000 ? string(n div 1000)+"k" : string_format(n/1000000,0,1)+"M"),tx=cx-8,ty=cy-36; // at most four signs inside the plate
    draw_set_halign(fa_right);draw_set_valign(fa_top);
    draw_set_color(HUD_INK);ui_text(tx+1,ty+1,t);draw_set_color(HUD_TEXT);ui_text(tx,ty,t);
    draw_set_color(HUD_INK);ui_text(tx+1,cy-18,"PARTIKEL",.6);draw_set_color(make_color_rgb(150,160,176));ui_text(tx,cy-19,"PARTIKEL",.6);
    var cw=ui_text_w(t,1),ix=tx-cw-8,iy=ty+7; // a small cloud of all elements before the number
    for(var k=0;k<6;k++){draw_set_color(style_base(element_vfx(k))[1]);var ox=[-3,3,0,-1,2,0][k],oy=[0,-1,-3,2,2,0][k],sz=(k mod 3==0) ? 1 : 0;draw_rectangle(ix+ox,iy+oy,ix+ox+sz,iy+oy+sz,false);}
    draw_set_halign(fa_left);draw_set_valign(fa_top);
    var O=hud_orbs(_ui);
    for(var i=0;i<array_length(O);i++){var o=O[i];hud_orb_draw(o.el,o.x,o.y,_ui.orb_r,o.fill,o.full,o.el==_held);
        var cn=element_orb_count(o.el);if(cn>1 && o.el!=_held){var nx=o.x+_ui.orb_r+2,ny=o.y+_ui.orb_r-6;draw_set_halign(fa_right);draw_set_color(HUD_INK);ui_text(nx+1,ny+1,string(cn),.6);draw_set_color(HUD_GOLD);ui_text(nx,ny,string(cn),.6);draw_set_halign(fa_left);}} // charges (K71)
    var F=element_orbs_full();
    if(_held<0 && array_length(F)>0 && pad_in_use()){var o=O[F[0]],bx=o.x-_ui.orb_r-15,by=o.y-5; // pad: X opens the drag menu
        draw_set_color(HUD_INK);draw_rectangle(bx-1,by-1,bx+9,by+9,false);draw_set_color(make_color_rgb(80,120,220));draw_rectangle(bx,by,bx+8,by+8,false);
        draw_set_halign(fa_center);draw_set_valign(fa_middle);draw_set_color(c_white);ui_text(bx+5,by+5,"X",.6);draw_set_halign(fa_left);draw_set_valign(fa_top);}
    draw_set_color(c_white);
}
/// Soft light of a full container on the screen grid (soft light is allowed, concept A), after the HUD pass.
function hud_orb_glow(_ui,_held=-1) {
    var O=hud_orbs(_ui),M=hud_map();gpu_set_blendmode(bm_add);
    for(var i=0;i<array_length(O);i++){var o=O[i];if(!o.full || o.el==_held)continue;var R=style_base(element_vfx(o.el)),gx=M.x+o.x*M.sx,gy=M.y+o.y*M.sy,p=.8+.2*sin(current_time/260);
        draw_set_color(R[1]);for(var k=0;k<4;k++){draw_set_alpha(.07*p);draw_circle(gx,gy,(_ui.orb_r+4+k*3)*M.sx,false);}}
    gpu_set_blendmode(bm_normal);draw_set_alpha(1);draw_set_color(c_white);
}
/// A left click here belongs to the HUD and the hero stays (ObjectPlayer): minimap, containers, test buttons.
function hud_click_hit() {
    var mh=hud_mouse(),mx=ui_mx(),my=ui_my();
    if(hud_minimap_hit(mh.x,mh.y) || (level_actor_room() && hud_orb_at(hud_layout(),mh.x,mh.y)>=0) || troom_list_hit(mx,my))return true; // test room: its list and the places of the bar
    var m=hud_cheat_menu(),R=[m.btn];
    if(m.open)array_push(R,{x:m.px,y:m.py,w:m.pw,h:m.ph});else{array_push(R,hud_levelup_rect());var P=hud_particle_rects();for(var i=0;i<array_length(P);i++)array_push(R,P[i]);}
    for(var i=0;i<array_length(R);i++)if(point_in_rectangle(mx,my,R[i].x,R[i].y,R[i].x+R[i].w,R[i].y+R[i].h))return true;
    return false;
}
/// Pointer over a container (HUD): its name and fill, and what a click does when it is full (GUI, after the passes).
function hud_orb_tip(_ui) {
    var mh=hud_mouse(),el=hud_orb_at(_ui,mh.x,mh.y);if(el<0)return;
    var st=element_orb_state(el),M=hud_map(),O=hud_orbs(_ui),o=O[el],gx=M.x+(o.x-_ui.orb_r-6)*M.sx,gy=M.y+(o.y-_ui.orb_r-4)*M.sy;
    var txt=element_name(el)+(st.full ? ": voll - "+pad_hint("Klick","X")+" zum Einsetzen" : ": "+string(floor(st.fill*100))+" %");
    var w=ui_text_w(txt,.8)+12,h=20;
    draw_set_alpha(.86);draw_set_color(make_color_rgb(10,16,20));draw_rectangle(gx-w,gy-h,gx,gy,false);draw_set_alpha(1);
    draw_set_color(element_color(el,1));draw_rectangle(gx-w,gy-h,gx,gy,true);
    draw_set_halign(fa_right);draw_set_valign(fa_middle);draw_set_color(c_white);ui_text(gx-6,gy-h/2,txt,.8);
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_color(c_white);
}
/// A small diamond of radius _r (whole pixels), with an ink edge one pixel wider when _ink.
function hud_diamond(_x,_y,_r,_col,_ink=true) {
    if(_ink){draw_set_color(HUD_INK);for(var k=-_r-1;k<=_r+1;k++){var hw=_r+1-abs(k);draw_rectangle(_x-hw,_y+k,_x+hw,_y+k,false);}}
    draw_set_color(_col);for(var k=-_r;k<=_r;k++){var hw=_r-abs(k);draw_rectangle(_x-hw,_y+k,_x+hw,_y+k,false);}
}
/// Auto-hit sequence above the bar (user 01.12.2026: "mega cool", about twice as wide as three slots): the unlocked hits
/// as segments, the current one bright and raised; gold while 4-5-6 repeat, a red blink when damage has just broken the
/// flow (large talent nodes, talents.gml). Only unlocked hits get a segment, at the width they have in the full row
/// (user 04.12.2026), the row stays centred. The Samurai (user 08.12.2026): her charge points stand in the gaps between
/// the combos; since K56 (playtest 10.12.2026) one point per charge, lit from the left: two before combo 2 (charges 1-2),
/// one before the finale (charge 3). HUD px since K55 (10.12.2026).
function hud_combo_draw(_ui) {
    if(!instance_exists(ObjectPlayer))return;
    var pl=ObjectPlayer,n=weapon_hits_unlocked();if(n<=1)return;
    var segs=n>=9 ? 9 : 6,sam=talent_class_key()=="Samurai" && n>=6,gap=2,bg=sam ? 18 : 2; // bg: gap between the combos
    var k=variable_instance_exists(pl,"weapon_seq") ? pl.weapon_seq : 0,flow=n>=6 && k>=4,yy=_ui.combo_y,hh=_ui.combo_h;
    var sw=(_ui.combo_x1-_ui.combo_x0-(segs-1)*gap-(segs div 3-1)*(bg-gap))/segs;
    var shown=min(n,segs),wide=shown*sw+(shown-1)*gap+(ceil(shown/3)-1)*(bg-gap),bx=_ui.combo_x0+(_ui.combo_x1-_ui.combo_x0-wide)*.5;
    var broken=variable_instance_exists(pl,"weapon_seq_broken") && global.round_seconds-pl.weapon_seq_broken<.8;
    if(sam)for(var b=1;b<ceil(shown/3);b++) { // the charge points in the gap after combo b: charges c0+1 .. c0+cnt
        var c0=b==1 ? 0 : 2,cnt=b==1 ? 2 : 1,need=c0+cnt,gx=bx+3*b*(sw+gap)+(b-1)*(bg-gap)-gap+bg*.5,ch=global.combo.charge,ready=ch>=need,cy=round(yy+hh*.5);
        for(var j=0;j<cnt;j++){var cx=round(gx+(j-(cnt-1)*.5)*5),on=c0+j<ch;
            hud_diamond(cx,cy,1,on ? (ready ? make_color_rgb(200,232,255) : make_color_rgb(140,200,255)) : make_color_rgb(60,70,90));}
    }
    for(var i=1;i<=shown;i++) {
        var x0=round(bx+(i-1)*(sw+gap)+(sam ? floor((i-1)/3)*(bg-gap) : 0)),x1=round(bx+(i-1)*(sw+gap)+(sam ? floor((i-1)/3)*(bg-gap) : 0)+sw)-1,cur=i==k,lift=cur ? 1 : 0;
        draw_set_color(HUD_INK);draw_rectangle(x0-1,yy-1-lift,x1+1,yy+hh,false);
        var col=cur ? (flow ? make_color_rgb(255,214,120) : c_white) : (i<k ? make_color_rgb(150,160,176) : make_color_rgb(70,80,98));
        if(i>=4 && !cur)col=merge_color(col,make_color_rgb(190,150,80),.35); // 4-6: the second large node
        if(i>=7 && !cur)col=merge_color(col,make_color_rgb(255,214,120),.35); // 7-9: the fourth
        if(broken)col=merge_color(col,make_color_rgb(230,70,70),.7);
        draw_set_color(col);draw_rectangle(x0,yy-lift,x1,yy+hh-1,false);
        if(cur){draw_set_color(merge_color(col,c_white,.6));draw_rectangle(x0,yy-lift,x1,yy-lift,false);}
    }
    combo_hud_draw(_ui); // charges and flawless charges (scripts/combo_charges)
    draw_set_color(c_white);
}
/// Corner of the HUD (concept A, 10.12.2026): the minimap top right (HUD px, size 84). The button of the test helpers
/// sits below it at the right edge, the test level-up left of that button; both are GUI rects (they open GUI menus).
function hud_corner() {
    var map=variable_global_exists("minimap_visible") && global.minimap_visible,size=84,mx=HUD_W-size-6,my=6,M=hud_map(),bw=20,by=map ? my+size+6 : my;
    return {map:map,mx:mx,my:my,size:size,btn:{x:M.x+(HUD_W-6-bw)*M.sx,y:M.y+by*M.sy,w:bw*M.sx,h:bw*M.sy}};
}
/// Test level-up (user 05.12.2026: "ein Ding fuer ein Level-Up ... 3 verschiedene Sachen vorgeschlagen"): a button left
/// of the test helpers fills the experience bar and runs the real level-up (progression_try_level), with its three
/// cards, fusions and gifts. Every game mode, like the test helpers; never in the pause, the level-up or game over.
function hud_levelup_rect() {var b=hud_corner().btn;return {x:b.x-b.w-6,y:b.y,w:b.w,h:b.h};}
function hud_test_levelup() {
    if(global.game_paused || global.game_over || !instance_exists(ObjectPlayer))return false;
    global.xp=max(global.xp,global.xp_needed);global.next_levelup_time=min(global.next_levelup_time,global.round_seconds);
    return progression_try_level();
}
/// Test particles (playtest 10.12.2026, K56): a row of seven small buttons below the test buttons, one per element; a
/// click gives HUD_TEST_PARTICLES particles of its element as if they were collected (element_gain). Hidden while the
/// test helpers menu is open, like the test level-up.
#macro HUD_TEST_PARTICLES 100
function hud_particle_rects() {
    var b=hud_corner().btn,s=round(b.h*.8),g=4,y0=b.y+b.h+6,x1=b.x+b.w,out=[];
    for(var i=0;i<ELEMENT_COUNT;i++)array_push(out,{x:x1-(ELEMENT_COUNT-i)*s-(ELEMENT_COUNT-1-i)*g,y:y0,w:s,h:s,el:i});
    return out;
}
function hud_test_particles(_el) {
    if(global.game_paused || global.game_over || !instance_exists(ObjectPlayer))return false;
    element_gain(_el,HUD_TEST_PARTICLES);element_orb_grant(_el,false);return true; // since K71 also one element orb (particles no longer fill containers)
}
/// Test helpers in every game mode (user order 29.11.2026): a button below the minimap opens a small menu with two
/// switches, "Kein Schaden" and "Ein-Treffer-Kill". Both can be changed at any time during the run; no debug build and
/// no key combination is needed. The same switches stand in the options tab of the pause menu (dev_cheats). Since K55
/// (10.12.2026) the map sits top right: the menu opens downwards.
function hud_cheat_menu() {
    var c=hud_corner(),b=c.btn,pw=196,ph=64,py=b.y+b.h+6;
    return {btn:b,open:variable_global_exists("hud_cheat_open") && global.hud_cheat_open,px:b.x+b.w-pw,py:py,pw:pw,ph:ph,
        rows:[{key:"god",label:"Kein Schaden",y:py+8},{key:"oneshot",label:"Ein-Treffer-Kill",y:py+34}]};
}
function hud_cheat_step() {
    if(global.game_paused || !instance_exists(ObjectPlayer))return;
    if(!variable_global_exists("hud_cheat_open"))global.hud_cheat_open=false;
    if(!mouse_check_button_pressed(mb_left))return;
    var m=hud_cheat_menu(),mx=ui_mx(),my=ui_my();
    if(point_in_rectangle(mx,my,m.btn.x,m.btn.y,m.btn.x+m.btn.w,m.btn.y+m.btn.h)){global.hud_cheat_open=!global.hud_cheat_open;fg_sfx("ui_click");return;}
    if(!m.open){var lr=hud_levelup_rect();if(point_in_rectangle(mx,my,lr.x,lr.y,lr.x+lr.w,lr.y+lr.h)){fg_sfx("ui_click");hud_test_levelup();return;}
        var P=hud_particle_rects();for(var i=0;i<array_length(P);i++)if(point_in_rectangle(mx,my,P[i].x,P[i].y,P[i].x+P[i].w,P[i].y+P[i].h)){fg_sfx("ui_click");hud_test_particles(P[i].el);return;}}
    if(!m.open)return;
    for(var i=0;i<array_length(m.rows);i++)if(point_in_rectangle(mx,my,m.px,m.rows[i].y,m.px+m.pw,m.rows[i].y+22)){var c=dev_cheats();c[$ m.rows[i].key]=!c[$ m.rows[i].key];fg_sfx("ui_click");return;}
    if(!point_in_rectangle(mx,my,m.px,m.py,m.px+m.pw,m.py+m.ph))global.hud_cheat_open=false; // a click elsewhere closes the menu
}
function hud_cheat_draw() {
    var m=hud_cheat_menu(),c=dev_cheats(),b=m.btn,on=c.god || c.oneshot,line=make_color_rgb(164,200,190),warm=make_color_rgb(255,170,120);
    var mx=ui_mx(),my=ui_my(),hot=point_in_rectangle(mx,my,b.x,b.y,b.x+b.w,b.y+b.h);
    if(!m.open){ // the test level-up left of it: an arrow up; its name shows on hover
        var lr=hud_levelup_rect(),lh=point_in_rectangle(mx,my,lr.x,lr.y,lr.x+lr.w,lr.y+lr.h),ax=lr.x+lr.w*.5,ay=lr.y+lr.h*.5;
        draw_set_alpha(lh ? .75 : .45);draw_set_color(make_color_rgb(10,16,20));draw_rectangle(lr.x,lr.y,lr.x+lr.w,lr.y+lr.h,false);
        draw_set_alpha(1);draw_set_color(lh ? c_white : line);draw_rectangle(lr.x,lr.y,lr.x+lr.w,lr.y+lr.h,true);
        draw_triangle(ax,ay-8,ax-7,ay,ax+7,ay,false);draw_rectangle(ax-3,ay,ax+3,ay+7,false);
        // the test particles below (K56): the element's sign in a small box
        var P=hud_particle_rects(),tip=lh ? "Stufenaufstieg (Test)" : "",ty=P[0].y+P[0].h+4;
        for(var i=0;i<array_length(P);i++){var p=P[i],ph=point_in_rectangle(mx,my,p.x,p.y,p.x+p.w,p.y+p.h),spr=element_sprite(p.el,false);
            draw_set_alpha(ph ? .75 : .45);draw_set_color(make_color_rgb(10,16,20));draw_rectangle(p.x,p.y,p.x+p.w,p.y+p.h,false);
            draw_set_alpha(1);draw_set_color(ph ? c_white : merge_color(line,element_color(p.el,1),.5));draw_rectangle(p.x,p.y,p.x+p.w,p.y+p.h,true);
            if(spr>=0)draw_sprite(spr,0,round(p.x+p.w*.5),round(p.y+p.h*.5)+1);
            if(ph)tip="+"+string(HUD_TEST_PARTICLES)+" "+element_name(p.el)+" und eine Kugel (Test)";}
        if(tip!=""){draw_set_halign(fa_right);draw_set_valign(fa_top);draw_set_color(c_white);ui_text(b.x+b.w,ty,tip,.8);draw_set_halign(fa_left);} // below the buttons
    }
    draw_set_alpha(on ? .75 : .45);draw_set_color(make_color_rgb(10,16,20));draw_rectangle(b.x,b.y,b.x+b.w,b.y+b.h,false);
    draw_set_alpha(1);draw_set_color(on ? warm : (hot ? c_white : line));draw_rectangle(b.x,b.y,b.x+b.w,b.y+b.h,true);
    // sign: a small shield
    var sx=b.x+b.w*.5,sy=b.y+b.h*.5;
    draw_line(sx-6,sy-7,sx+6,sy-7);draw_line(sx-6,sy-7,sx-6,sy+1);draw_line(sx+6,sy-7,sx+6,sy+1);draw_line(sx-6,sy+1,sx,sy+8);draw_line(sx+6,sy+1,sx,sy+8);
    if(c.god)draw_rectangle(sx-3,sy-4,sx+3,sy+1,false);
    if(c.oneshot){draw_line(sx-9,sy+9,sx+9,sy-9);}
    if(c.points>0){draw_set_halign(fa_right);draw_set_valign(fa_middle);ui_text((m.open ? b.x : hud_levelup_rect().x)-6,b.y+b.h*.5,"+"+string(c.points)+" Punkte",.8);}
    if(m.open) {
        draw_set_alpha(.86);draw_set_color(make_color_rgb(10,16,20));draw_rectangle(m.px,m.py,m.px+m.pw,m.py+m.ph,false);
        draw_set_alpha(1);draw_set_color(line);draw_rectangle(m.px,m.py,m.px+m.pw,m.py+m.ph,true);
        draw_set_halign(fa_left);draw_set_valign(fa_middle);
        for(var i=0;i<array_length(m.rows);i++) {
            var r=m.rows[i],v=c[$ r.key],rh=point_in_rectangle(mx,my,m.px,r.y,m.px+m.pw,r.y+22);
            if(rh){draw_set_alpha(.18);draw_set_color(c_white);draw_rectangle(m.px+2,r.y,m.px+m.pw-2,r.y+22,false);draw_set_alpha(1);}
            draw_set_color(v ? warm : line);draw_rectangle(m.px+10,r.y+4,m.px+24,r.y+18,true);
            if(v)draw_rectangle(m.px+13,r.y+7,m.px+21,r.y+15,false);
            draw_set_color(v ? c_white : make_color_rgb(200,214,210));ui_text(m.px+34,r.y+12,r.label);
            draw_set_halign(fa_right);draw_set_color(v ? warm : make_color_rgb(120,140,138));ui_text(m.px+m.pw-10,r.y+12,v ? "AN" : "AUS");draw_set_halign(fa_left);
        }
    }
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_alpha(1);draw_set_color(c_white);
}
function hud_draw() {
    if(global.game_paused || !instance_exists(ObjectPlayer)) return;
    var ui=hud_layout(),S=hud_slots(ui),M=hud_map(),w=display_get_gui_width();
    draw_set_font(-1);draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_alpha(1);
    // first HUD pass: everything under the icons
    hud_pass_begin();
    hud_bar_draw(ui,S);hud_combo_draw(ui);hud_globe_draw(ui);hud_orbs_draw(ui);hud_time_draw(ui);
    boss_hud_draw(HUD_W/2-170,20,340);hud_minimap();dmeter_hud_draw(); // damage meter top left (K70)
    hud_pass_end();
    hud_orb_glow(ui);
    // the icons at their own 64 px, the cooldown over them (GUI)
    var mh=hud_mouse(),hovered=undefined,big=abs(32*M.s-64)>.01;
    for(var i=0;i<array_length(S);i++){var s=S[i];if(!is_struct(s.e))continue;
        var sid=name_to_spell_id(s.e.name),ix=M.x+(s.x+1)*M.sx,iy=M.y+(s.y+1)*M.sy,is=32*M.sx;
        gpu_set_texfilter(big);spell_ui_icon(sid,ix,iy,is);gpu_set_texfilter(false);
        if(s.g==0){var full_cd=variable_struct_exists(s.e,"cooldown") ? s.e.cooldown : spell_values(sid,s.e.level).cooldown;hud_radial(ix,iy,is,s.e.cooldown_timer/max(1,full_cd));}
        if(point_in_rectangle(mh.x,mh.y,s.x,s.y,s.x+ui.size,s.y+ui.size))hovered=s.e;}
    // second HUD pass: levels and the flash of a ready ability over the icons
    hud_pass_begin();
    draw_set_halign(fa_right);draw_set_valign(fa_bottom);
    for(var i=0;i<array_length(S);i++){var s=S[i];if(!is_struct(s.e))continue;
        if(s.g==0 && variable_struct_exists(s.e,"ready_flash") && s.e.ready_flash>0){draw_set_color(make_color_rgb(244,234,177));draw_rectangle(s.x,s.y,s.x+ui.size-1,s.y+ui.size-1,true);}
        var lv=string(s.e.level),lx=s.x+ui.size-3,ly=s.y+ui.size-1;draw_set_color(HUD_INK);for(var d=0;d<4;d++)ui_text(lx+(d==0)-(d==1),ly+(d==2)-(d==3),lv,.6);draw_set_color(c_white);ui_text(lx,ly,lv,.6);}
    draw_set_halign(fa_left);draw_set_valign(fa_top);
    hud_pass_end();
    hud_cheat_draw();talent_hud_draw();map_marker_hud_draw();hud_orb_tip(ui);
    troom_list_draw(); // test room: the list of all abilities and its targets on the bar (scripts/test_room)
    if(is_struct(hovered))spell_tooltip(name_to_spell_id(hovered.name),hovered.level,12,94,min(420,w-24),M.y+ui.py0*M.sy-12,false);
    draw_set_alpha(1);draw_set_color(c_white);draw_set_halign(fa_left);draw_set_valign(fa_top);
}
