function sword_visual_tier(_level) {return _level>=68 ? 3 : (_level>=34 ? 2 : 1);}
/// Physical footprints stay at masonry bases; transparent facade pixels never form giant walls.
#macro SCENERY_CW 128
#macro SCENERY_CH 32
#macro SCENERY_GRID_PAD 16
/// Cell index over master_collision_props (rebuilt with the list in master_world_ground). A cell holds every prop whose
/// test area can reach it for pads up to SCENERY_GRID_PAD (vertical band centre p.y-6*sy, half height |12*sy|+pad;
/// horizontal reach at most 90*|sx|+pad, the twin pillars of prop 9). That is a superset of the props the full scan can
/// hit, so the boolean result is identical; only the number of props tested shrinks. Empty cells stay 0 (no allocation).
function scenery_grid_build() {
    var props=global.master_collision_props,cols=ceil(room_width/SCENERY_CW)+1,rows=ceil(room_height/SCENERY_CH)+1,grid=array_create(cols*rows,0);
    for(var i=0;i<array_length(props);i++) {
        var p=props[i],cy=p.y-6*p.image_yscale,ey=abs(12*p.image_yscale)+SCENERY_GRID_PAD,ex=90*abs(p.image_xscale)+SCENERY_GRID_PAD;
        var r0=max(0,floor((cy-ey)/SCENERY_CH)),r1=min(rows-1,floor((cy+ey)/SCENERY_CH)),c0=max(0,floor((p.x-ex)/SCENERY_CW)),c1=min(cols-1,floor((p.x+ex)/SCENERY_CW));
        for(var r=r0;r<=r1;r++)for(var c=c0;c<=c1;c++){var k=r*cols+c;if(!is_array(grid[k]))grid[k]=[];array_push(grid[k],p);}
    }
    global.master_collision_grid=grid;global.master_collision_cols=cols;global.master_collision_grid_src=props;
}
function scenery_point_blocked(_x,_y,_pad=0) {
    if(room!=Room1)return room==RoomWorld3D && w3_blocked(_x,_y,_pad); // 3D level: walls, pillars and rim of the floor plan
    if(dwp_point_blocked(_x,_y,_pad))return true; // thickets and court rim of the world progression
    if(!variable_global_exists("master_collision_props"))return false;
    var list=global.master_collision_props;
    // the index is only used while it was built from the current list (a list rebuilt elsewhere falls back to the full scan)
    if(_pad<=SCENERY_GRID_PAD && variable_global_exists("master_collision_grid_src") && global.master_collision_grid_src==list && array_length(global.master_collision_grid)>0) {
        var c=floor(_x/SCENERY_CW),r=floor(_y/SCENERY_CH),cols=global.master_collision_cols,k=r*cols+c;
        if(c>=0 && r>=0 && c<cols && k<array_length(global.master_collision_grid)){list=global.master_collision_grid[k];if(!is_array(list))return false;}
    }
    for(var i=0;i<array_length(list);i++) {
        var p=list[i],sy=p.image_yscale,sx=p.image_xscale;
        if(abs(_y-(p.y-6*sy))>12*sy+_pad)continue;
        if(p.master_prop==9) {
            if(abs(_x-(p.x-70*sx))<=20*sx+_pad || abs(_x-(p.x+70*sx))<=20*sx+_pad)return true;
        } else if(abs(_x-p.x)<=(p.master_prop==8 ? 28 : 65)*sx+_pad)return true;
    }
    return false;
}
function scenery_resolve(_actor,_old_x,_old_y) {
    // Perf 28.11.: an actor that did not move, or whose new position is free, needs no further test (the common case:
    // one point test instead of two, none at all without movement). Same result as testing the old position first.
    if((_actor.x==_old_x && _actor.y==_old_y) || (room!=Room1 && room!=RoomWorld3D))return; // level_world_room inline (perf 02.12.2026), plus the 3D level
    if(!scenery_point_blocked(_actor.x,_actor.y-6,10))return;
    if(scenery_point_blocked(_old_x,_old_y-6,10))return;
    var next_x=_actor.x,next_y=_actor.y;_actor.x=_old_x;
    if(scenery_point_blocked(_actor.x,next_y-6,10)) {
        _actor.x=next_x;_actor.y=_old_y;
        if(scenery_point_blocked(next_x,_actor.y-6,10)){_actor.x=_old_x;_actor.y=_old_y;}
    }
}
function particle_hidden_by_scenery(_particle) {
    if(room!=Room1)return false;
    if(!variable_global_exists("master_occluders"))return false;
    for(var i=0;i<array_length(global.master_occluders);i++) {
        var prop=global.master_occluders[i];if(!instance_exists(prop))continue; // trees of a clearing can be gone until the lists are rebuilt
        var half=prop.master_prop<4 ? 88 : (prop.master_prop==9 ? 95 : 40);
        var height=prop.master_prop<4 ? 220 : 175;
        if(abs(_particle.x-prop.x)<half*prop.image_xscale && _particle.y<prop.y-6 && _particle.y>prop.y-height*prop.image_yscale)return true;
    }
    return false;
}
function particle_occlusion_draw() {
    if(!level_world_room())return;
    var r=combat_view_rect();
    with(ObjectElementParticle)if(point_in_rectangle(x,y,r.left,r.top,r.right,r.bottom) && particle_hidden_by_scenery(id)) {
        draw_set_alpha(.55);draw_set_color(make_color_rgb(247,209,117));draw_circle(x,y-5,9,true); // the cloud itself glows over the scenery (element_clouds_draw)
    }
    draw_set_alpha(1);draw_set_color(c_white);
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
