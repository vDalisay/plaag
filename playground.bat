@echo off
rem Keep the original argument string, including commas and equals signs.
set "GODOT=%USERPROFILE%\Downloads\Godot_v4.6.3-stable_win64\Godot_v4.6.3-stable_win64.exe"
if not exist "%GODOT%" (
  echo Godot 4.6.3 was not found at "%GODOT%".
  pause
  exit /b 1
)
if "%~1"=="" (
  echo Usage: playground.bat executioner [flags]
  exit /b 1
)
start "" "%GODOT%" --path "%~dp0." --windowed res://scenes/modes/endless/round.tscn -- --windowed --playground=%*
