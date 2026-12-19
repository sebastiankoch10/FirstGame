if(global.game_paused || current_time<global.gf_freeze_until || !instance_exists(ObjectPlayer)) exit;
// first step: join a cloud of the same element that lies close by (scripts/elements, 29.11.2026)
if(!variable_instance_exists(id,"cloud_checked")){cloud_checked=true;if(element_cloud_merge(id))exit;}
if(burst_time>0) { // boss burst: the particle flies out in an arc and settles; it cannot be collected on the way
    burst_age+=min(0.05,max(0,delta_time/1000000));
    var bp=clamp(burst_age/burst_time,0,1),be=1-(1-bp)*(1-bp);
    x=lerp(burst_x0,burst_x1,be);y=lerp(burst_y0,burst_y1,be)-sin(bp*pi)*46;depth=-burst_y1;
    if(bp>=1){burst_time=0;x=burst_x1;y=burst_y1;depth=-y;}
    exit;
}
// Fast path (perf 27.11.): a particle that is not pulled and lies outside the pickup square cannot move or be collected
// this frame, exactly as in the full test below (dist > radius >= 16); speed and depth stay as set when it last moved.
var pr=max(16,ObjectPlayer.pickup_radius);
if(!magnetized && (abs(ObjectPlayer.x-x)>pr || abs(ObjectPlayer.y-y)>pr)) exit;
speed=0;hspeed=0;vspeed=0;
depth=-y;
var dist=point_distance(x,y,ObjectPlayer.x,ObjectPlayer.y);
collect_radius=ObjectPlayer.pickup_radius;
if((magnetized || dist<=collect_radius) && dist>0) {
    var dt=min(0.05,max(0,delta_time/1000000));
    if(magnetized)magnet_velocity=min(combat_config().magnet_max,magnet_velocity+combat_config().magnet_acceleration*dt);
    var step_distance=min(dist,(magnetized ? magnet_velocity : combat_config().particle_speed)*dt);
    var dir=point_direction(x,y,ObjectPlayer.x,ObjectPlayer.y);
    x+=lengthdir_x(step_distance,dir);y+=lengthdir_y(step_distance,dir);
}

if(magnetized)fx_pickup_trail(id); // overhaul magnet trail (visual only); glints come from fx_world_step
if(point_distance(x,y,ObjectPlayer.x,ObjectPlayer.y)<=16) event_perform(ev_collision,ObjectPlayer);
