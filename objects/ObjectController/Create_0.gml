reset_round();
// Shared texture pages are unpacked in the main menu (texture_warmup_step); this completes whatever is still missing,
// so no page is unpacked mid-fight (up to ~350 ms per frame, perf suite 26.11.).
texture_warmup_finish();

global._ui_hover_index = -1;

show_debug_message("ObjectController: Initialisierung abgeschlossen.");
show_debug_message("RUNTIME room=" + room_get_name(room) + " player_instances=" + string(instance_number(ObjectPlayer)) + " spawner_instances=" + string(instance_number(ObjectSpawner)));

// Hazard drawings stay visible above world sprites; GUI is drawn separately.
depth=-10000;


atmosphere_init();
run_resume_early(); // a resumed run: seed and stage of its map, its time (scripts/run_resume, K74)
w3_room_start(); // the 3D world of level 2 (scripts/world3d); off in every other room
