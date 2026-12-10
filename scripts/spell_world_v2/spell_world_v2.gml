function sword_visual_tier(_level) {return _level>=68 ? 3 : (_level>=34 ? 2 : 1);}
/// Blocking test of the level: walls, pillars and rim of the floor plan of the 3D level (scripts/world3d w3_blocked).
function scenery_point_blocked(_x,_y,_pad=0) {
    return room==RoomWorld3D && w3_blocked(_x,_y,_pad);
}
function scenery_resolve(_actor,_old_x,_old_y) {
    // Perf 28.11.: an actor that did not move, or whose new position is free, needs no further test (the common case:
    // one point test instead of two, none at all without movement). Same result as testing the old position first.
    if((_actor.x==_old_x && _actor.y==_old_y) || room!=RoomWorld3D)return;
    if(!scenery_point_blocked(_actor.x,_actor.y-6,10))return;
    if(scenery_point_blocked(_old_x,_old_y-6,10))return;
    var next_x=_actor.x,next_y=_actor.y;_actor.x=_old_x;
    if(scenery_point_blocked(_actor.x,next_y-6,10)) {
        _actor.x=next_x;_actor.y=_old_y;
        if(scenery_point_blocked(next_x,_actor.y-6,10)){_actor.x=_old_x;_actor.y=_old_y;}
    }
}
function miniboss_marker_draw() {
    with(ObjectBossMonster)if(hp>0 && !boss_completed && !boss_data.main) {
        var yy=y-visual_height-20+sin(current_time/200)*4;
        w3_fx_up(x,y);
        draw_set_color(make_color_rgb(182,131,245));draw_triangle(x-7,yy-7,x+7,yy-7,x,yy+2,false);
        draw_set_color(make_color_rgb(250,227,170));draw_triangle(x-4,yy-6,x+4,yy-6,x,yy-1,false);
    }
    w3_fx_end(global.w3_fx);
    draw_set_color(c_white);
}
