/// @description Hier Beschreibung einfügen
// Sie können Ihren Code in diesem Editor schreiben
//show_debug_message("Particle erstellt bei X: " + string(x) + ", Y: " + string(y));
xp_value = 1;
collect_radius = 96;
collect_speed = combat_config().particle_speed/60;

speed=0;hspeed=0;vspeed=0;depth=-y; // the step only updates the depth while the particle moves

magnetized=false;particle_collected=false;

magnet_generation=0;magnet_velocity=0;

// Elemental particle (order 28.11.): the pickup gives experience (xp_value) and counts for its element.
// The technical name stays ObjectElementParticle. Bosses re-run element_particle_setup for large particles of their element.
burst_time=0;burst_age=0;burst_x0=x;burst_y0=y;burst_x1=x;burst_y1=y;
element_particle_setup(id,element_roll());
