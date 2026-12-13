#!/bin/sh
# Usage: dump.sh <project dir> <out json>
S="C:/Users/Home/AppData/Local/Temp/claude/s/098614468604/scratchpad/std"
mkdir -p "$S/appdata"
APPDATA="C:\\Users\\Home\\AppData\\Local\\Temp\\claude\\s\\098614468604\\scratchpad\\std\\appdata" LOCALAPPDATA="C:\\Users\\Home\\AppData\\Local\\Temp\\claude\\s\\098614468604\\scratchpad\\std\\appdata" \
timeout 90 "C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe" --headless --audio-driver Dummy --path "$1" --script "$S/dump_standard.gd" -- "out=$2" 2>&1 | grep -v -E "^\s*$|Godot Engine v|^WARNING: .*shader" | tail -15
