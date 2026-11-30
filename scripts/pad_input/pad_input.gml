/// Gamepad (user decision 30.11.2026, Leitbild G7 "Eingabegeraete"): every connected pad is read automatically and works
/// at the same time as mouse and keyboard; there is no switch in the settings. The existing keyboard and mouse reads stay
/// where they are, each place adds the matching pad action (pad_pressed / pad_held), so test copies that replace the
/// keyboard and mouse functions keep working.
///   Run:   left stick / d-pad move, A jump, B or RB dodge, Start pause, View map, Y talents.
///   Menus: either stick moves the real mouse pointer (hover and clicks work everywhere), A click / confirm,
///          X right click, B back, d-pad like the arrow keys, LB / RB switch tabs, LT held compares equipment.
/// pad_step() runs once per frame in the Begin Step of ObjectController and ObjectMainMenu.
/// Test copies set global.pad_off=true (a real pad on the test machine must not steer a test); a test can feed a fake
/// pad through global.pad_fake = {held:["a",...], lx, ly, rx, ry}.
#macro PAD_DEADZONE .24
#macro PAD_REPEAT_DELAY .38
#macro PAD_REPEAT_RATE .11
#macro PAD_CURSOR_SPEED 1150
function pad_state() {
    if(!variable_global_exists("pad") || !is_struct(global.pad))
        global.pad={held:{},prev:{},lx:0,ly:0,rx:0,ry:0,nav_dir:-1,nav_time:0,nav_fire:-1,
            cursor_x:-1,cursor_y:-1,mouse_x0:-1,mouse_y0:-1,moved:false,last_pad:false,connected:0};
    return global.pad;
}
function pad_fake_active() {return variable_global_exists("pad_fake") && is_struct(global.pad_fake);}
function pad_enabled() {return pad_fake_active() || !(variable_global_exists("pad_off") && global.pad_off);}
/// Physical buttons by name (GameMaker maps XInput, DirectInput and SDL pads onto these constants).
function pad_buttons() {
    static b=[["a",gp_face1],["b",gp_face2],["x",gp_face3],["y",gp_face4],["lb",gp_shoulderl],["rb",gp_shoulderr],
        ["lt",gp_shoulderlb],["rt",gp_shoulderrb],["start",gp_start],["view",gp_select],
        ["up",gp_padu],["down",gp_padd],["left",gp_padl],["right",gp_padr]];
    return b;
}
/// Game actions and the buttons that trigger them.
function pad_action_buttons(_action) {
    switch(_action) {
        case "jump":case "confirm":case "click":return ["a"];
        case "dodge":return ["b","rb"];
        case "back":return ["b"];
        case "rclick":return ["x"];
        case "pause":return ["start"];
        case "map":return ["view"];
        case "talents":return ["y"];
        case "tab_next":return ["rb"];
        case "tab_prev":return ["lb"];
        case "compare":return ["lt"];
    }
    return [];
}
/// Radial dead zone, rescaled so that the stick starts at 0 just outside it.
function pad_dead(_x,_y) {
    var m=point_distance(0,0,_x,_y);if(m<=PAD_DEADZONE)return [0,0];
    var k=min(1,(m-PAD_DEADZONE)/(1-PAD_DEADZONE))/m;return [_x*k,_y*k];
}
/// Menus own the stick (it moves the pointer); in a running round it moves the figure.
function pad_cursor_mode() {
    if(room!=Room1)return true;
    return (variable_global_exists("game_paused") && global.game_paused) || (variable_global_exists("game_over") && global.game_over);
}
function pad_step() {
    var P=pad_state(),dt=clamp(delta_time/1000000,0,.1);
    P.prev=P.held;P.nav_fire=-1;P.moved=false;
    if(!pad_enabled()){P.held={};P.lx=0;P.ly=0;P.rx=0;P.ry=0;P.nav_dir=-1;return;}
    var held={},lx=0,ly=0,rx=0,ry=0,B=pad_buttons(),nb=array_length(B),fake=pad_fake_active(),count=0;
    if(fake) {
        var F=global.pad_fake;
        for(var i=0;i<array_length(F.held);i++)held[$ F.held[i]]=true;
        lx=F.lx;ly=F.ly;rx=F.rx;ry=F.ry;count=1;
    } else {
        var n=gamepad_get_device_count();
        for(var d=0;d<n;d++) {
            if(!gamepad_is_connected(d))continue;
            count++;
            for(var i=0;i<nb;i++)if(gamepad_button_check(d,B[i][1]))held[$ B[i][0]]=true;
            var ax=gamepad_axis_value(d,gp_axislh),ay=gamepad_axis_value(d,gp_axislv);
            if(ax*ax+ay*ay>lx*lx+ly*ly){lx=ax;ly=ay;}
            ax=gamepad_axis_value(d,gp_axisrh);ay=gamepad_axis_value(d,gp_axisrv);
            if(ax*ax+ay*ay>rx*rx+ry*ry){rx=ax;ry=ay;}
        }
    }
    var v=pad_dead(lx,ly);lx=v[0];ly=v[1];v=pad_dead(rx,ry);rx=v[0];ry=v[1];
    P.held=held;P.lx=lx;P.ly=ly;P.rx=rx;P.ry=ry;P.connected=count;
    // d-pad as arrow keys: one step on press, then repeat while held (lists, tabs)
    var dir=held[$ "right"]==true ? 0 : (held[$ "up"]==true ? 1 : (held[$ "left"]==true ? 2 : (held[$ "down"]==true ? 3 : -1)));
    if(dir!=P.nav_dir){P.nav_dir=dir;P.nav_time=0;P.nav_fire=dir;}
    else if(dir>=0){
        var before=P.nav_time;P.nav_time+=dt;
        if(P.nav_time>=PAD_REPEAT_DELAY && floor((P.nav_time-PAD_REPEAT_DELAY)/PAD_REPEAT_RATE)!=floor((before-PAD_REPEAT_DELAY)/PAD_REPEAT_RATE))P.nav_fire=dir;
    }
    // pointer: the real mouse wins when it moved; the sticks move the same pointer in menus
    var gw=display_get_gui_width(),gh=display_get_gui_height(),mx=device_mouse_x_to_gui(0),my=device_mouse_y_to_gui(0);
    P.moved=P.mouse_x0>=0 && (abs(mx-P.mouse_x0)>.5 || abs(my-P.mouse_y0)>.5);
    var user_mouse=P.cursor_x<0 || abs(mx-P.cursor_x)>2 || abs(my-P.cursor_y)>2;
    if(P.cursor_x<0 || (user_mouse && !fake)){P.cursor_x=mx;P.cursor_y=my;}
    P.mouse_x0=mx;P.mouse_y0=my;
    var any=count>0 && (variable_struct_names_count(held)>0 || lx!=0 || ly!=0 || rx!=0 || ry!=0);
    if(any)P.last_pad=true;
    else if((user_mouse && P.moved) || keyboard_check(vk_anykey) || mouse_check_button(mb_any))P.last_pad=false;
    var sx=lx+rx,sy=ly+ry,mm=point_distance(0,0,sx,sy),m=min(1,mm);
    if(m>0 && pad_cursor_mode()) {
        var spd=PAD_CURSOR_SPEED*(.25+.75*m*m)*dt; // slow near the dead zone for aiming at small orbs, fast at full tilt
        P.cursor_x=clamp(P.cursor_x+sx/mm*spd,0,gw-1);P.cursor_y=clamp(P.cursor_y+sy/mm*spd,0,gh-1);
        if(!fake && window_has_focus() && gw>0 && gh>0)window_mouse_set(round(P.cursor_x*window_get_width()/gw),round(P.cursor_y*window_get_height()/gh));
    }
}
/// True in the frame an action's button went down (d-pad directions: also on repeat).
function pad_pressed(_action) {
    var P=pad_state();
    switch(_action){case "right":return P.nav_fire==0;case "up":return P.nav_fire==1;case "left":return P.nav_fire==2;case "down":return P.nav_fire==3;}
    var b=pad_action_buttons(_action);
    for(var i=0;i<array_length(b);i++)if(P.held[$ b[i]]==true && P.prev[$ b[i]]!=true)return true;
    return false;
}
function pad_held(_action) {
    var P=pad_state(),b=pad_action_buttons(_action);
    for(var i=0;i<array_length(b);i++)if(P.held[$ b[i]]==true)return true;
    return false;
}
/// Movement of the figure from the left stick or the d-pad: {x, y, amount 0..1}; amount 0 without input.
function pad_move() {
    var P=pad_state(),mx=P.lx,my=P.ly;
    if(P.held[$ "left"]==true)mx=-1;else if(P.held[$ "right"]==true)mx=1;
    if(P.held[$ "up"]==true)my=-1;else if(P.held[$ "down"]==true)my=1;
    var m=min(1,point_distance(0,0,mx,my));
    return {x:mx,y:my,amount:min(1,m*1.4)}; // full speed from about 70 % tilt, slower for fine positioning below
}
/// The pointer moved since the last frame (mouse or stick). Hover only takes over a list selection then, so arrow keys
/// and the d-pad keep working while the pointer rests on an entry.
function ui_pointer_moved() {return pad_state().moved;}
/// The last input came from a pad: hints show pad buttons instead of keys and clicks.
function pad_in_use() {return pad_state().last_pad;}
function pad_hint(_keyboard_text,_pad_text) {return pad_in_use() ? _pad_text : _keyboard_text;}
