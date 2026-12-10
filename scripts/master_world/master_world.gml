/// Shared contact shadow of figures and bosses (the renderer of the 2D forest went with it on 09.12.2026).
function master_shadow_draw(_x,_y,_width,_height,_strength=.3) {
    if(global.w3_draw){w3_shadow_blob(_x,_y,_width*1.1,_height*1.1,_strength*.75);return;} // 3D level: flat on the floor (scripts/world3d)
    draw_set_color(make_color_rgb(5,10,20));
    for(var i=3;i>=0;i--) {
        var grow=1+i*.18;draw_set_alpha(_strength*.22);
        draw_ellipse(_x-_width*grow,_y-_height*grow,_x+_width*grow,_y+_height*grow,false);
    }
    draw_set_alpha(1);draw_set_color(c_white);
}
