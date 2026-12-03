@echo off
rem Starts Plaag as it stands in this folder.
set "GODOT=%USERPROFILE%\Downloads\Godot_v4.6.3-stable_win64\Godot_v4.6.3-stable_win64.exe"
if not exist "%GODOT%" (
  echo Godot 4.6.3 was not found at "%GODOT%".
  pause
  exit /b 1
)
start "" "%GODOT%" --path "%~dp0."