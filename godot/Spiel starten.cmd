@echo off
rem Starts the game in Godot (K81). Godot 4.8 lies under C:\Godot.
if exist "%~dp0override.cfg" del "%~dp0override.cfg"
start "" "C:\Godot\Godot_v4.8-stable_win64.exe" --path "%~dp0."
