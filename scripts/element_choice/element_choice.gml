/// Choice of an element orb from an event (K71, user 17.12.2026: "da moechte ich, dass man vielleicht ein bisschen mehr
/// bekommt ... dann kann man sich nochmal umentscheiden und rumprobieren"): three different elements as cards, the first
/// the element of the orb itself; a click, keys 1-3, or left/right and Enter (pad: left/right, A) take one as a charge
/// of its container (element_orb_grant). Pauses the run like the drag menu (ObjectController Step, ui_modal_draw).
/// Prefix echoice_; element_choice_open is called by element_collect for an orb with elem_choice (element_orb_drop).
function echoice_state() {if(!variable_global_exists("echoice") || !is_struct(global.echoice))global.echoice={open:false,els:[],sel:0,t:0};return global.echoice;}
function echoice_active() {return variable_global_exists("echoice") && is_struct(global.echoice) && global.echoice.open;}
function element_choice_open(_first=-1) {
    var C=echoice_state(),pool=[],els=[];
    for(var i=0;i<ELEMENT_COUNT;i++)if(i!=_first)array_push(pool,i);
    if(_first>=0)array_push(els,clamp(_first,0,ELEMENT_COUNT-1));
    while(array_length(els)<3 && array_length(pool)>0){var k=min(array_length(pool)-1,floor(element_rand()*array_length(pool)));array_push(els,pool[k]);array_delete(pool,k,1);}
    C.open=true;C.els=els;C.sel=0;C.t=0;global.game_paused=true;global.pause_initialized=false;fg_sfx("ui_click");
    return true;
}
function echoice_layout() {var gw=display_get_gui_width(),gh=display_get_gui_height(),cw=180,ch=200,gap=24,tw=3*cw+2*gap;return {x0:round((gw-tw)/2),y0:round(gh/2-ch/2),cw:cw,ch:ch,gap:gap,gw:gw,gh:gh};}
function echoice_rect(_L,_i) {return {x:_L.x0+_i*(_L.cw+_L.gap),y:_L.y0,w:_L.cw,h:_L.ch};}
/// Owns the frame while open (ObjectController Step).
function echoice_step() {
    if(!echoice_active())return false;
    var C=echoice_state(),L=echoice_layout(),mx=ui_mx(),my=ui_my(),ready=C.t>.25;C.t+=1/60;
    for(var i=0;i<3;i++){var r=echoice_rect(L,i);if(point_in_rectangle(mx,my,r.x,r.y,r.x+r.w,r.y+r.h)){C.sel=i;if(ready && mouse_check_button_pressed(mb_left))return echoice_take(i);}}
    if(keyboard_check_pressed(vk_left) || pad_pressed("left"))C.sel=(C.sel+2) mod 3;
    if(keyboard_check_pressed(vk_right) || pad_pressed("right"))C.sel=(C.sel+1) mod 3;
    if(ready)for(var i=0;i<3;i++)if(keyboard_check_pressed(ord(string(i+1))))return echoice_take(i);
    if(ready && (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space) || pad_pressed("confirm")))return echoice_take(C.sel);
    return true;
}
function echoice_take(_i) {
    var C=echoice_state(),el=C.els[clamp(_i,0,array_length(C.els)-1)];
    C.open=false;global.game_paused=false;global.pause_initialized=false;
    element_orb_grant(el);
    if(instance_exists(ObjectPlayer)){ObjectPlayer.mouse_move_armed=false;ObjectPlayer.menu_input_guard=1;}
    return true;
}
function echoice_draw() {
    var C=echoice_state(),L=echoice_layout();
    draw_set_alpha(.55);draw_set_color(c_black);draw_rectangle(0,0,L.gw,L.gh,false);draw_set_alpha(1);
    mv3_text(L.gw/2,L.y0-62,"ELEMENTKUGEL WAEHLEN",mv3_col("ivory"),1.3,fa_center);
    mv3_text(L.gw/2,L.y0-30,"Die gewaehlte Kugel fuellt das Behaeltnis ihres Elements.  Klick, 1-3 oder Enter",mv3_col("ivory"),.82,fa_center);
    for(var i=0;i<array_length(C.els);i++) {
        var r=echoice_rect(L,i),el=C.els[i],sel=i==C.sel,col=element_color(el,1);
        mv3_card(r.x,r.y,r.w,r.h);
        if(sel){draw_set_color(mv3_col("gold"));draw_rectangle(r.x-3,r.y-3,r.x+r.w+2,r.y+r.h+2,true);draw_rectangle(r.x-2,r.y-2,r.x+r.w+1,r.y+r.h+1,true);}
        mv3_crystal(r.x+r.w/2,r.y+72,sel ? 34 : 30,col);
        mv3_text(r.x+r.w/2,r.y+122,element_name(el),mv3_col("ink"),1.1,fa_center);
        mv3_text(r.x+r.w/2,r.y+r.h-30,string(i+1),mv3_col("ink_soft"),.9,fa_center);
    }
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_alpha(1);draw_set_color(c_white);
}
