#!/bin/bash
# win.sh mode outdir WxH [args]
cd /c/Users/Home/Documents/plaag
D=builds/test-runs/picker/iso; mkdir -p $D "$2"; ISO=$(cygpath -w "$PWD/$D"); L=builds/test-runs/picker/win.log
APPDATA="$ISO" LOCALAPPDATA="$ISO" timeout ${TMO:-110} C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe --audio-driver Dummy --path . --windowed --resolution ${3:-1920x1080} --fixed-fps 30 -s res://builds/test-runs/picker/drive.gd -- "$1" "$(cygpath -m $PWD/$2)" --windowed ${@:4} > $L 2>&1
grep -E "SCRIPT ERROR|Parse Error|^ERROR|   at: |present ms" $L | grep -v -i -E "certificate|unref|Unreferenced|leaked|PagedAll" | head -20
