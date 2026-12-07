// World effects are drawn after lighting in Draw End; menus use Draw GUI.
if(w3_on())w3_draw_instances(); // 3D level: every world figure as a billboard at its foot (scripts/world3d)
run_progress_world_draw(); // the ruin of the run (scripts/run_progress)
heavy_ground_draw(); // 2D level: impact marks and frost of the heavy hits under the figures (scripts/samurai_heavy)
