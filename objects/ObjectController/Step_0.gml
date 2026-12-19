run_resume_apply(); // the first step of a resumed run puts back the rest of it (scripts/run_resume, K74)
fg_audio_tick(max(0,delta_time/1000000));
enemy_cull_step(); // view rectangle of the enemy draw and separation (scripts/gameplay)
boss_test_pending_start();
boss_test_tick(max(0,delta_time/1000000));review_tick(max(0,delta_time/1000000));
if(troom_step()) return; // test room: frozen world, training dummy, its menu (scripts/test_room)
particle_cull_step(); // particles far outside the view sleep until the view comes near (combat_feedback)
if(edrag_step()) return; // a full element container: drag menu, pauses the run (scripts/element_drag)
if(echoice_step()) return; // an element orb of an event: choice of three, pauses the run (scripts/element_choice, K71)
if(world_map_step()) return; // Tab: world map, pauses the run (scripts/world_map)
if(talent_menu_step()) return; // character screen (talents + equipment) owns the frame while open
/// Step Event for ObjectController

// Escape oeffnet/verlaesst die normale Pause; Auswahl-Menues haben Vorrang.
if (!global.levelup_active && !global.chest_collected) {
    // Gamepad: Start opens and closes the pause, B only closes it (in a running round B is the dodge).
    if ((keyboard_check_pressed(vk_escape) || pad_pressed("pause") || (global.game_paused && pad_pressed("back"))) && !global.game_over && !review_feedback_active()) { // Esc in the verdict dialog only closes the dialog
        if (global.settings_active) {global.settings_active=false; global._pause_index=0; return;}
        if (global.game_paused && global.normal_pause_active) {
            global.game_paused = false;
            global.normal_pause_active = false;
            instance_activate_all();
            global.pause_initialized = false;
            if(instance_exists(ObjectPlayer)) {ObjectPlayer.mouse_move_armed=false; ObjectPlayer.menu_input_guard=1;}
        } else if (!global.game_paused) {
            global.game_paused = true;
            global.normal_pause_active = true;
            global._pause_index=0;
            global.pause_initialized = false;
        }
    }
}

// Keep player/camera/GUI instances alive. Simulation is guarded, not deactivated.
if(global.game_paused && !global.game_over && !global.normal_pause_active && !global.levelup_active && !global.chest_collected && !world_map_active() && !edrag_active() && !echoice_active()) global.normal_pause_active=true;
// === PAUSE & ZAUBERAUSWAHL ===
if (global.game_paused) {
    if (variable_global_exists("game_over") && global.game_over) {
        if (!global.pause_initialized) {
            global.pause_initialized = true;

        }
        round_menu_step();
        return;
    }
    if (!global.pause_initialized) {
        global.pause_initialized = true;

    }

    if (global.chest_collected || global.levelup_active) {
        if(!global.choice_open) {global.choice_open=true;global.choice_mouse_armed=false;global.choice_pad_armed=false;global.choice_open_ms=current_time;}
        if(!mouse_check_button(mb_left))global.choice_mouse_armed=true;
        // A is also the jump: a pad confirms only with a fresh press, not earlier than 0.35 s after the choice opened
        if(!variable_global_exists("choice_pad_armed")){global.choice_pad_armed=false;global.choice_open_ms=current_time;}
        if(!pad_held("confirm") && current_time-global.choice_open_ms>=350)global.choice_pad_armed=true;
        var option_count = array_length(global.spell_options);
        if (option_count == 0) {
            show_debug_message("WARNUNG: Keine Spell-Optionen vorhanden!");
        }

        var previous_spell_index=global.selected_spell_index;
        // ---- Navigation per Pfeiltasten ----
        if (option_count > 0) {
            // K75: the cards stand side by side, left and right change the card as well
            if (keyboard_check_pressed(vk_up) || keyboard_check_pressed(vk_left) || pad_pressed("up") || pad_pressed("left")) {
                global.selected_spell_index =
                    (global.selected_spell_index - 1 + option_count) % option_count;
            }
            if (keyboard_check_pressed(vk_down) || keyboard_check_pressed(vk_right) || pad_pressed("down") || pad_pressed("right")) {
                global.selected_spell_index =
                    (global.selected_spell_index + 1) % option_count;
            }
        }

        // ---- Maus-Hover passend zur Draw-UI (the cards of spell_choices_draw, scripts/spell_ui_v2) ----
        var hover = spell_choice_hit();
        global._ui_hover_index = hover;
        if (hover >= 0 && (ui_pointer_moved() || mouse_check_button_pressed(mb_left))) global.selected_spell_index = hover; // a resting pointer does not undo the arrow keys / d-pad
        fg_audio_hover(previous_spell_index,global.selected_spell_index);

        // K76 (user 19.12.2026): "Neu wuerfeln", three times a run in the level-up: R (free there), Y on the pad, or the button
        if(spell_reroll_can() && ((current_time-global.choice_open_ms>=350 && keyboard_check_pressed(ord("R"))) || (global.choice_pad_armed && pad_pressed("reroll")) || (global.choice_mouse_armed && mouse_check_button_pressed(mb_left) && spell_reroll_hit()))){spell_reroll();return;}

        // ---- Auswahl bestätigen: Space ODER Linksklick auf Karte ----
        var confirm = false;
        // Gameplay keys never confirm a skill choice.
        if (global.choice_mouse_armed && mouse_check_button_pressed(mb_left) && hover >= 0) confirm = true;
        if (global.choice_pad_armed && pad_pressed("confirm")) confirm = true; // gamepad: A on the selected card
        // keyboard (K75): Enter takes the selected card, 1 to 9 a card directly; like the pad not before 0.35 s
        if (current_time - global.choice_open_ms >= 350) {
            if (keyboard_check_pressed(vk_enter)) confirm = true;
            for (var k_n = 0; k_n < min(option_count, 9); k_n++) if (keyboard_check_pressed(ord(string(k_n + 1)))) {global.selected_spell_index = k_n; confirm = true;}
        }

        if (confirm) {
            if (array_length(global.spell_options) > 0) {
                var idx = clamp(global.selected_spell_index, 0, max(0, array_length(global.spell_options)-1));
                var selected = global.spell_options[idx];
                if (is_struct(selected)) {
                    // choice rank (order 02.12.2026): the ability card opens its two changes in the same window
                    if(variable_struct_exists(selected,"variants") && is_array(selected.variants)){global.spell_options=selected.variants;global.selected_spell_index=0;global.choice_mouse_armed=false;global.choice_pad_armed=false;global.choice_open_ms=current_time;fg_sfx("spell_select");return;}
                    if(variable_struct_exists(selected,"type") && selected.type=="fusionrank")fmc_fusion_take(selected); // a rank of a fusion and its choice (K72, scripts/form_choices)
                    else {
                        if(variable_struct_exists(selected,"type") && (selected.type=="fusion" || selected.type=="duo"))rx_take(selected); // reactions (scripts/reactions)
                        else if (variable_struct_exists(selected, "id")) learn_spell(selected.id);
                        if(variable_struct_exists(selected,"variant"))spell_variant_set(selected.id,selected.rank,selected.variant);
                    }

                }

                // Zustand zurücksetzen
                global.choice_open=false;global.choice_mouse_armed=false;global.choice_pad_armed=false;
                global.chest_collected = false;
                global.levelup_active  = false;
                global.game_paused     = false;
                instance_activate_all();
                global.pause_initialized = false;
                global._ui_hover_index = -1;
                global.start_choice_pending=false;
                global.next_levelup_time=global.round_seconds+progression_config().min_gap;
                if(instance_exists(ObjectPlayer)) {ObjectPlayer.mouse_move_armed=false; ObjectPlayer.menu_input_guard=1; apply_passives(ObjectPlayer);}
            }
        }

        return; // solange Auswahl ansteht, Rest skippen
    }

    if (global.normal_pause_active) {round_menu_step(); return;}
}

if(current_time<global.gf_freeze_until)return; // K76 short stop: the world holds for at most 60 ms, menus and HUD stay (scripts/game_feel)
var simulation_dt=max(0,delta_time/1000000);
run_life_resume_step(); // the figure stands up again after a lost life (scripts/run_lives)
boss_world_step(simulation_dt);
if(global.game_paused || global.game_over) return;
hud_step(simulation_dt);element_step(simulation_dt);savegame_step(simulation_dt);
effects_step();
feedback_step(simulation_dt);gf_step(simulation_dt);hc_step(simulation_dt);weather_step(simulation_dt);
spell_v2_step(simulation_dt);equipment_step(simulation_dt);run_progress_step(simulation_dt);spell_vfx_step(simulation_dt);tech_fx_step(simulation_dt);
if(w3_on())w3_step(simulation_dt); // 3D level: embers at the fire bowls (scripts/world3d)
fxp_step(simulation_dt);atmos_step(simulation_dt);fx_step(simulation_dt);fx_attacks_step(simulation_dt);fx_char_step(simulation_dt);fx_world_step(simulation_dt);fx_spells_step(simulation_dt); // graphics overhaul: particles, atmosphere, post events (visual only)
class_effects_step(simulation_dt);
chain_visual_step(simulation_dt);


// === MAINTENANCE: COOLDOWNS & PASSIVES ===
var pl = (variable_global_exists("player")) ? global.player : noone;
if (instance_exists(pl)) {
    apply_passives(pl);
}

atmosphere_step(max(0,delta_time/1000000));
// Independent automatic spell cooldowns.
spell_cooldowns_step();

// === LEVEL-UP CHECK ===
progression_try_level();

// === AUTOMATIC SPELLS ===
if (!global.game_paused) {
    auto_spells_step();
}

progression_audit_step();
