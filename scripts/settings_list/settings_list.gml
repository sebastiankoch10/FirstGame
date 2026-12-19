/// K76 (user 19.12.2026): the one list of settings. The title menu, the settings of the pause and the options tab all
/// read it; before it stood in four places. A row is [label, value, key]; settings_change(key) applies one row and
/// stores it (each setting keeps its own ini key, Speichern & Einstellungen).
function settings_rows() {
    return [
        ["Anzeige",render_display_label(),"display"],
        ["Gesamtlautstaerke",string_delete(fg_audio_volume_label(1),1,2),"master"],
        ["Musik",string_delete(fg_audio_volume_label(2),1,2),"music"],
        ["Effekte",string_delete(fg_audio_volume_label(3),1,2),"effects"],
        ["Ton im Hintergrund",global.audio_background ? "Ein" : "Aus","background"],
        ["Effektqualitaet",string_delete(vfx_quality_label(),1,2),"quality"],
        ["Lichtblitze",string_delete(light_flash_label(),1,2),"flashes"],
        ["Bildschirmwackeln",gf_shake_label(),"shake"],
        ["Schadenszahlen",gf_dmg_label(),"numbers"]
    ];
}
function settings_count() {return array_length(settings_rows());}
/// Label and value of row _i in one line ("Musik: 65 %"), for the plain lists of the pause.
function settings_line(_i) {var r=settings_rows()[_i];return r[0]+": "+r[1];}
function settings_change(_key) {
    switch(_key) {
        case "display":render_set_display_mode((render_display_mode()+1) mod 3);break; // window, fullscreen, fullscreen window
        case "master":fg_audio_cycle_volume("master_volume");break;
        case "music":fg_audio_cycle_volume("music_volume");break;
        case "effects":fg_audio_cycle_volume("effects_volume");break;
        case "background":fg_audio_toggle_background();break;
        case "quality":vfx_quality_cycle();break;
        case "flashes":light_flash_toggle();break;
        case "shake":gf_shake_cycle();break;
        case "numbers":gf_dmg_cycle();break;
    }
}
/// Row _i of the list (index of the menus).
function settings_change_row(_i) {var R=settings_rows();if(_i>=0 && _i<array_length(R))settings_change(R[_i][2]);}
