/// Camera-relative bounded atmosphere, with profiles per existing level. No particle instances.
function weather_profile(_level) {
    return level_def(_level).weather; // each level owns its profile in level_definitions()
}
function weather_init() {
    global.weather={clock:0,index:0,remaining:35,type:"mist",fog:0.04,rain:0,wind:0.12,sun:0.25,
        target_fog:0.07,target_rain:0,target_wind:0.15,target_sun:0.25,transitions:0};
    weather_set("mist",35);
}
function weather_set(_type,_duration) {
    var w=global.weather,p=weather_profile(global.selected_level);
    w.type=_type;w.remaining=_duration;w.transitions++;
    w.target_fog=p.fog;w.target_rain=0;w.target_wind=p.wind*0.25;w.target_sun=0.35;
    switch(_type) {
        case "clear":w.target_fog=p.fog*0.3;w.target_sun=0.85;break;
        case "mist":w.target_fog=p.fog*1.3;w.target_sun=0.25;break;
        case "wind":w.target_wind=p.wind;break;
        case "gust":w.target_wind=1;w.target_sun=0.45;break;
        case "cloud":w.target_sun=0.05;w.target_fog=p.fog*1.2;break;
        case "light_rain":w.target_rain=0.35*p.rain;w.target_sun=0.05;break;
        case "heavy_rain":w.target_rain=p.rain;w.target_sun=0;w.target_wind=p.wind*0.8;break;
        case "clearing":w.target_sun=0.9;w.target_fog=p.fog*0.6;break;
    }
}
function weather_step(_dt) {
    var w=global.weather;w.clock+=_dt;w.remaining-=_dt;
    if(w.remaining<=0) {
        var types=["clear","wind","gust","cloud","light_rain","heavy_rain","light_rain","clearing","mist"];
        var durations=[40,28,8,15,15,45,15,25,35];
        w.index=(w.index+1) mod array_length(types);weather_set(types[w.index],durations[w.index]);
    }
    var blend=1-exp(-_dt/3);
    w.fog=lerp(w.fog,w.target_fog,blend);w.rain=lerp(w.rain,w.target_rain,blend);
    w.wind=lerp(w.wind,w.target_wind,blend);w.sun=lerp(w.sun,w.target_sun,blend);
}
function weather_ambient() {
    if(w3_on())return global.w3.tint; // 3D level: the night ambient of its own light (scripts/world3d)
    var w=global.weather,p=weather_profile(global.selected_level),gain=0.94+0.15*w.sun-0.07*w.rain;
    return make_color_rgb(clamp(color_get_red(p.ambient)*gain,112,175),clamp(color_get_green(p.ambient)*gain,125,180),clamp(color_get_blue(p.ambient)*gain,140,190));
}
