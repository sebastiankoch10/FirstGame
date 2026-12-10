// Auto hits of the Held, the Arkanistin and the Waldlaeufer as plain bands (K52, user 10.12.2026: concept "V2 Band wie
// die Samurai"). The technique of the Samurai's heavy hits (scripts/samurai_heavy, sh_heavy_band: cross profile and
// length gradient of the data picture spr_heavy_band, ramp of the element) in narrow widths: steel without an element,
// the ramp of the element of the hit's node with one. Arcs lie on the real sector of a hit, rings on the real radius of
// its area and run out when it strikes, shots pull a band behind them, what falls from the sky or is shot into it
// stands upright. They replace the boards of Codex (scripts/attack_fx) and the agent's placeholder looks, both removed
// on 10.12.2026. Visual only: damage, areas and their times stay with the class code (master_combat, class_weapons,
// combo_charges); the times here follow them (a band waits with "wait" frames until its moment).
// Fields beyond the Samurai's bands: w width in world px, cpp profile columns per world px (the profile of the data
// picture is 25 px wide for an arc and a ring, 10 px from the axis for a stab), wait, and for upright bands up (+1
// rises, -1 falls), z0 height of its origin over the foot point, tail (length of the tail) and head ("arrow": an arrow
// flies at its head, scripts/samurai_heavy heavy_band_draw). What the design keeps visible stays: the flail in the
// pose, the bolt and the star as the Flug of the technique book, the arrows (Faehigkeiten, VFX & Audio, 10.12.2026).
#macro HB_W_SWING 10   // arc of a melee hit (the Samurai's: 25 px)
#macro HB_W_RING 6     // rings of impacts, waves and discharges
#macro HB_W_UP 6       // upright bands: stars and arrows falling, shots into the sky
#macro HB_W_BOLT 7     // trail of the Arkanistin's bolt
#macro HB_W_ARROW 5    // trail of an arrow
#macro HB_TRAIL_BOLT 40
#macro HB_TRAIL_ARROW 52
#macro HB_SKY 150      // height out of which stars and arrows fall (world px)
#macro HB_FALL_MARK 12 // small ring where one arrow of a rain lands; the area itself shows one ring on its radius

function hb_seed(_x,_y) {return (round(_x)*7+round(_y)*13) mod 997;}
/// Arc over the sector of a hit around the foot point (_x,_y): direction, half angle, reach (its outer edge), sweep
/// sense (+1 from the right to the left side of the direction). _list: the talent preview's list.
function hb_swing(_x,_y,_dir,_span,_r,_sweep,_dur,_vel,_list=undefined,_wait=0) {
    return heavy_fx_add({kind:"band",x:_x,y:_y,dir:_dir,span:_span,r:_r,from:-_sweep,to:_sweep,stab:false,form:0,age:0,dur:max(1,_dur),el:_vel,
        seed:hb_seed(_x,_y),w:HB_W_SWING,cpp:25/HB_W_SWING,wait:_wait},_list);
}
/// Thrust along _dir out to _r.
function hb_stab(_x,_y,_dir,_r,_dur,_vel,_list=undefined,_wait=0,_w=HB_W_SWING) {
    return heavy_fx_add({kind:"band",x:_x,y:_y,dir:_dir,span:8,r:_r,from:0,to:0,stab:true,form:3,age:0,dur:max(1,_dur),el:_vel,
        seed:hb_seed(_x,_y),w:_w,cpp:20/_w,wait:_wait},_list);
}
/// Ring on the floor running from _r0 to _r1 (a contracting one with _r0 > _r1), whole all around while it runs.
function hb_ring(_x,_y,_r0,_r1,_dur,_vel,_list=undefined,_wait=0) {
    return heavy_fx_add({kind:"wave",x:_x,y:_y,dir:0,r0:_r0,r1:_r1,form:0,age:0,dur:max(1,_dur),el:_vel,ring:true,clear:0,
        w:HB_W_RING,cpp:25/HB_W_RING,wait:_wait},_list);
}
/// Upright band at the foot point (_x,_y): _up +1 rises from the height _z0 by _r, -1 falls from _z0 to the floor
/// (_r = _z0); _tail limits the length of its tail.
function hb_up(_x,_y,_up,_z0,_r,_dur,_vel,_list=undefined,_wait=0,_tail=70,_head="") {
    return heavy_fx_add({kind:"band",x:_x,y:_y,dir:_up>0 ? 90 : 270,span:8,r:_r,from:0,to:0,stab:true,form:3,age:0,dur:max(1,_dur),el:_vel,
        seed:hb_seed(_x,_y),w:HB_W_UP,cpp:20/HB_W_UP,wait:_wait,up:_up,z0:_z0,tail:_tail,head:_head},_list);
}
/// An arrow out of the sky onto (_x,_y): it lands _at frames from now, a ring of _rr runs out there.
function hb_fall(_x,_y,_at,_rr,_vel,_list=undefined) {
    hb_up(_x,_y,-1,HB_SKY,HB_SKY,12,_vel,_list,max(0,_at-12),70,"arrow");
    if(_rr>0)hb_ring(_x,_y,min(8,_rr*.2),_rr,12,_vel,_list,_at);
}

/// Bands of auto hit _k of the Held (master_sword_step and the talent preview): the arc of the hit over its sector
/// (_span half angle, _r reach, _sweep sense), its pressure wave out to _wave. 4 runs once around her, 8 crosses a
/// second cut over the first, 9 is one long thrust; at the end of 3 the head of the flail lands.
function hb_sword_hit(_k,_x,_y,_dir,_span,_r,_sweep,_wave,_vel,_list=undefined) {
    var k=clamp(_k,1,9),dur=k==4 ? 14 : 8;
    if(k==9)hb_stab(_x,_y,_dir,_r,7,_vel,_list);else hb_swing(_x,_y,_dir,_span,_r,_sweep,dur,_vel,_list);
    if(k==8)hb_swing(_x,_y,_dir,_span,_r*.86,-_sweep,dur,_vel,_list,5);
    if(k==3){var a=_dir+_span*_sweep;hb_ring(_x+lengthdir_x(_r*.8,a),_y+lengthdir_y(_r*.8,a),4,24,10,_vel,_list,dur-2);}
    if(_wave>0)hb_ring(_x,_y,_r*.5,max(_r*.6,_wave),10,_vel,_list,4); // the wave strikes at once (sword_wave): a short ring, not one that stands
}
/// Bands of auto hit _k of the Arkanistin and the Waldlaeufer at its release (class_move_release and the talent
/// preview). (_x,_y) her feet, (_tx,_ty) the feet of the target, _r the radius of the area (0 for shots: their band is
/// drawn with the shot, hb_trail_draw), (_t2x,_t2y) the second target of the double nova. The times are those of
/// class_effects_step: the arc strikes at .09 s, the circle at .3 s, star and nova at 1 s (the nova again at 1.32 s
/// after it pulled), the rain from .4 s every .16 s. The star itself flies as a shot (class_effects_draw).
function hb_class_hit(_mage,_k,_x,_y,_dir,_tx,_ty,_r,_waves,_vel,_list=undefined,_t2x=undefined,_t2y=undefined) {
    var k=clamp(_k,1,9);
    if(_mage) {
        switch(k) {
            case 2:case 7:hb_swing(_x,_y,_dir,60,_r,k==7 ? -1 : 1,6,_vel,_list);break;
            case 3:hb_up(_tx,_ty,1,0,90,18,_vel,_list,0,90);hb_ring(_tx,_ty,_r*.2,_r,12,_vel,_list,18);break; // a pillar rises, the ring strikes
            case 4:case 9:hb_ring(_tx,_ty,min(8,_r*.2),_r,12,_vel,_list,60);break; // the star lands
            case 6:case 8: { // the nova lands, pulls together and strikes again
                var T=[[_tx,_ty]];if(k==8 && !is_undefined(_t2x))array_push(T,[_t2x,_t2y]);
                for(var i=0;i<array_length(T);i++){var px=T[i][0],py=T[i][1];hb_ring(px,py,min(8,_r*.2),_r,12,_vel,_list,60);hb_ring(px,py,_r*1.3,_r*.25,19,_vel,_list,62);hb_ring(px,py,_r*.2,_r*.85,12,_vel,_list,79);}
            } break;
        }
        return;
    }
    if(k==4 || k==6 || k==9) { // arrows into the sky, then one wave after the other comes down on the area
        for(var i=-1;i<=1;i++)hb_up(_x+i*6,_y,1,24,110,9,_vel,_list,abs(i)*2,70,"arrow");
        // every wave strikes the whole area: one ring on its radius when the first arrows land, each arrow only a small mark
        for(var i=0;i<_waves;i++){var a=i*137.5,d=_r*.55*sqrt((i+.5)/max(1,_waves));hb_fall(_tx+lengthdir_x(d,a),_ty+lengthdir_y(d,a),round((.4+i*.16)*60),HB_FALL_MARK,_vel,_list);}
        if(_waves>0)hb_ring(_tx,_ty,min(8,_r*.2),_r,12,_vel,_list,24);
    }
}
/// Bands of a discharge (combo_discharge). Plain: the Held cuts three circles around him, the Arkanistin's ring runs
/// out from her, the arrows of the Waldlaeufer come down on the group. Flawless (its form comes from the element):
/// a large ring and a cut all around.
function hb_discharge(_cls,_flawless,_x,_y,_tx,_ty,_vel) {
    if(_flawless){hb_ring(_x,_y,30,220,30,_vel);hb_swing(_x,_y,0,180,140,1,16,_vel);return;}
    switch(_cls) {
        case "Sword":for(var i=0;i<3;i++)hb_swing(_x,_y,i*120,180,170*(.55+i*.225),i mod 2 ? -1 : 1,14,_vel,undefined,i*5);hb_ring(_x,_y,40,170,30,_vel);break;
        case "Mage":hb_ring(_x,_y,20,240,42,_vel);break;
        case "Ranger":for(var i=0;i<5;i++){var a=i*137.5,d=115*.6*sqrt((i+.5)/5);hb_fall(_tx+lengthdir_x(d,a),_ty+lengthdir_y(d,a),12+i*14,HB_FALL_MARK,_vel);}hb_ring(_tx,_ty,20,115,14,_vel,undefined,12);break; // the field cx_rain, 115 px
    }
}
/// Band behind a shot in flight (projectile_draw, talent preview): head at (_x,_y), tail _len px back along _dir, all
/// three layers at once in the transform that is set (3D: the shot's upright anchor, w3_draw_instances).
function hb_trail_draw(_x,_y,_dir,_len,_w,_vel,_alpha=1) {
    var sh=sh_heavy_band;if(_len<3 || !shader_is_compiled(sh) || !sprite_exists(spr_heavy_band))return;
    var U=heavy_band_u(),f={kind:"trail",el:_vel,dir:_dir,cpp:20/_w},tex=sprite_get_texture(spr_heavy_band,0),uv=sprite_get_uvs(spr_heavy_band,0),trim=[0,0,64,360];
    var ox=round(_x-lengthdir_x(_len,_dir)),oy=round(_y-lengthdir_y(_len,_dir)),wd=ceil(_w*.5)+1,len=_len+2;
    var px=lengthdir_x(1,_dir+90),py=lengthdir_y(1,_dir+90),ex=lengthdir_x(1,_dir),ey=lengthdir_y(1,_dir),pts=[[-2,-wd],[-2,wd],[len,-wd],[len,wd]];
    draw_set_alpha(_alpha);
    for(var l=0;l<3;l++) {
        heavy_band_set(sh,U,f,ox,oy,1,3,l,1,_len,_dir,0,1,_len,tex,uv,trim);
        draw_primitive_begin_texture(pr_trianglestrip,tex);
        for(var i=0;i<4;i++){var gx=ex*pts[i][0]+px*pts[i][1],gy=ey*pts[i][0]+py*pts[i][1];draw_vertex_texture(ox+gx,oy+gy,gx,gy);}
        draw_primitive_end();
    }
    shader_reset();draw_set_alpha(1);
}
