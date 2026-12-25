@echo off
rem Starts the game in Godot (K81). Godot 4.8 lies under C:\Godot.
rem Options of the game follow after "--", for example:  "Spiel starten.cmd" -- build=all rank=6
start "" "C:\Godot\Godot_v4.8-stable_win64.exe" --path "%~dp0." %*
