#!/bin/bash
cd /c/Users/Home/Documents/plaag
D=builds/test-runs/picker/iso; mkdir -p $D; ISO=$(cygpath -w "$PWD/$D"); L=builds/test-runs/picker/hl.log
APPDATA="$ISO" LOCALAPPDATA="$ISO" timeout ${TMO:-60} C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe --headless --audio-driver Dummy --path . -s "$1" -- "${@:2}" > $L 2>&1
grep -v -i -E "certificate|unref|Unreferenced" $L | head -${LINES_OUT:-25}
