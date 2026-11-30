fg_audio_tick(max(0,delta_time/1000000));
texture_warmup_step(); // unpack shared texture pages while the menu is open (render_pipeline)
if(menu_mode=="boss_test"){boss_test_menu_step();exit;}
if(menu_mode=="review"){review_center_step();exit;}
var previous_menu_index=menu_index;
var labels=menu_labels(menu_mode), count=array_length(labels);
if (keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W")) || pad_pressed("up")) menu_index=(menu_index+count-1) mod count;
if (keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S")) || pad_pressed("down")) menu_index=(menu_index+1) mod count;
var ui=menu_geometry(count,menu_mode=="characters" || menu_mode=="levels");
var mx=device_mouse_x_to_gui(0), my=device_mouse_y_to_gui(0), hover=-1;
for(var i=0;i<count;i++) if(point_in_rectangle(mx,my,ui.x,ui.y+i*62,ui.x+ui.w,ui.y+i*62+ui.h)) hover=i;
if (hover>=0 && (ui_pointer_moved() || mouse_check_button_pressed(mb_left))) menu_index=hover; // a resting pointer does not undo the arrow keys / d-pad
fg_audio_hover(previous_menu_index,menu_index);
if (menu_mode!="main" && (keyboard_check_pressed(vk_escape) || pad_pressed("back"))) {
    fg_sfx("ui_back");
    menu_mode=menu_mode=="levels" ? "characters" : "main";
    menu_index=0;
    exit;
}
if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space) || pad_pressed("confirm") || (mouse_check_button_pressed(mb_left) && hover>=0)) menu_activate(menu_index);
