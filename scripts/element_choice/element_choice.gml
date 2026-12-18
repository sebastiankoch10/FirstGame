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
/// Concept C (K75 package 4): the game blurred behind it (uk_backdrop_wanted), dark cards, the chosen one lifted with an
/// amber edge, its element colour as a glow and a band; the key of each card and the hints in the kit's chips.
function echoice_draw() {
    var C=echoice_state(),L=echoice_layout(),k=UK_W/max(1,L.gw),n=array_length(C.els);
    draw_set_alpha(.3);draw_set_color(c_black);draw_rectangle(0,0,L.gw,L.gh,false);draw_set_alpha(1);
    uk_begin(true);
    uk_textm(L.gw/2,L.y0-56,"ELEMENTKUGEL WAEHLEN",UKF_HEAD,26,UK_TX,1,1,.06);
    uk_textm(L.gw/2,L.y0-30,"Die gewaehlte Kugel fuellt das Behaeltnis ihres Elements.",UKF_BODY,13,UK_TX2,1,1);
    for(var i=0;i<n;i++) {
        var r=echoice_rect(L,i),sel=i==C.sel,ec=uk_elem_col(C.els[i]),dy=sel ? -6 : 0;
        uk_shadow(r.x,r.y+dy+8,r.w,r.h,12,sel ? 24 : 16,c_black,sel ? .6 : .4);
        uk_panel(r.x,r.y+dy,r.w,r.h,12,sel ? mv3_col("card_hi") : mv3_col("card"),.98,sel ? 2 : 1,sel ? UK_AC : c_white,sel ? 1 : .08);
        uk_disc(r.x+r.w/2,r.y+dy+72,sel ? 50 : 42,ec,sel ? .22 : .12); // the glow of its element behind the crystal
        uk_rect(r.x+r.w/2-26,r.y+dy+r.h-54,52,3,1.5,ec,sel ? 1 : .6);
    }
    uk_end();
    for(var i=0;i<n;i++){var r=echoice_rect(L,i),sel=i==C.sel;mv3_crystal(r.x+r.w/2,r.y+(sel ? 66 : 72),sel ? 34 : 30,element_color(C.els[i],1));}
    uk_begin(true);
    for(var i=0;i<n;i++){var r=echoice_rect(L,i),sel=i==C.sel,dy=sel ? -6 : 0;
        uk_textm(r.x+r.w/2,r.y+dy+128,string_upper(element_name(C.els[i])),UKF_HEAD,17,sel ? UK_TX : UK_TX2,1,1,.06);}
    uk_end();
    // keys and hints in design pixels (the size of the chips everywhere else)
    uk_begin();
    if(!pad_in_use())for(var i=0;i<n;i++){var r=echoice_rect(L,i),dy=C.sel==i ? -6 : 0,t=string(i+1);uk_key((r.x+r.w/2)*k-uk_key_w(t)/2,(r.y+dy+r.h-38)*k,t,C.sel==i ? 1 : .7);}
    uk_hints(L.gw/2*k,(L.y0+L.ch+30)*k,pad_in_use() ? [[["<",">"],"Wechseln"],[["A"],"Nehmen"]] : [[["1","2","3"],"Direkt nehmen"],[["<",">"],"Wechseln"],[["Enter"],"Nehmen"]],1);
    uk_end();
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_alpha(1);draw_set_color(c_white);
}
