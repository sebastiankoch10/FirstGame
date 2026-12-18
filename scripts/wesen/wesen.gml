/// K62: figures of the creatures (Beschwoerung, Begleiter). The agent draws them (user 12.12.2026, docs/Design/Formen &
/// Elemente.md 7): tests/tools/art/wesen/build.py writes their tone maps to scripts/wesen_figuren (generated). Here a
/// map is cut into runs once and drawn in the ramp of an element: 1 map pixel = 1 world unit (Visuelles Leitbild 8.3),
/// the feet at the origin, facing right or mirrored.
function wesen_runs(_name,_fr) {
    static cache={};
    var key=_name+"#"+string(_fr);
    if(variable_struct_exists(cache,key))return cache[$ key];
    var M=wesen_maps()[$ _name],rows=M.frames[_fr mod array_length(M.frames)],out=[],h=array_length(rows);
    for(var yy=0;yy<h;yy++){var row=rows[yy],n=string_length(row),x0=-1,cur="";
        for(var xx=0;xx<=n;xx++){var ch=xx<n ? string_char_at(row,xx+1) : ".";
            if(ch!=cur){if(cur!="" && cur!=".")array_push(out,[yy-(h-1),x0-M.ox,xx-1-M.ox,cur=="e" ? 4 : (cur=="w" ? 5 : real(cur))]);cur=ch;x0=xx;}}}
    cache[$ key]=out;return out;
}
function wesen_h(_name) {return array_length(wesen_maps()[$ _name].frames[0]);}
/// Draws frame _fr of figure _name with its feet at (_x,_y), mirrored if _flip, in the ramp _R [core, light, body,
/// shadow]. _rise hides that many rows at the foot and sinks the figure by them (it comes out of the ground). Inside
/// fm_pb/fm_pe (scripts/forms).
function wesen_draw(_name,_fr,_x,_y,_flip,_R,_a=1,_rise=0,_scale=1) {
    static ink=make_colour_rgb(20,20,28);
    var L=wesen_runs(_name,_fr),x0=round(_x),y0=round(_y)+round(_rise);
    for(var i=0;i<array_length(L);i++){var r=L[i];if(round(r[0]*_scale)+round(_rise)>0)continue;
        var c=r[3]==4 ? ink : (r[3]==5 ? c_white : _R[r[3]]);
        // Scale shared run boundaries so neighbouring spans stay contiguous and the feet stay planted.
        var left=round(r[1]*_scale),right=round((r[2]+1)*_scale)-1;
        for(var yy=round((r[0]-1)*_scale)+1;yy<=round(r[0]*_scale);yy++){
            if(_flip)fm_run(x0-right,x0-left,y0+yy,c,_a);
            else fm_run(x0+left,x0+right,y0+yy,c,_a);
        }
    }
}
/// A figure of element _el (-1 steel) as "Kern mit Schwarm": glow, the body, loose pixels round it. _hz: height above
/// the ground. Sets its own upright anchor in the 3D level.
function wesen_figure(_name,_fr,_x,_y,_face,_el,_t,_a,_w3,_hz=0,_rise=0,_scale=1) {
    var R=fm_ramp(_el),h=wesen_h(_name)*_scale,P=[];
    if(_w3)w3_up(_x,_y);
    fm_glow(_x,_y-_hz-h*.5,h*.7+6,R[_el==6 ? 1 : 2],(_el==6 ? .2 : .26)*_a); // the dark ones glow in their light tone, so they stand out against night ground
    for(var i=0;i<8;i++)array_push(P,_x+(fm_h(i,7)-.5)*h*.9,_y-_hz-fm_h(i+9,7)*max(4,h-_rise));
    fm_pb();wesen_draw(_name,_fr,_x,_y-_hz,_face<0,R,_a,_rise,_scale);fm_swarm(P,_x,_y-_hz-h*.5,_el,_t,.8*_a,3,0);fm_pe();
}
/// The shadow of a figure on the ground: a flat dark oval, _w wide (inside fm_pb/fm_pe, ground pass).
function wesen_shadow(_x,_y,_w,_a) {
    for(var yy=-2;yy<=2;yy++){var hw=round(_w*.5*sqrt(1-sqr(yy/3)));fm_run(_x-hw,_x+hw,_y+yy,c_black,.3*_a);}
}
