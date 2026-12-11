#!/usr/bin/env bash
# Run the headless checks. GODOT may point at any Godot 4.7+ binary.
cd "$(dirname "$0")/.." || exit 1
"${GODOT:-$HOME/tools/godot/Godot_v4.7.2-stable_win64_console.exe}" --headless --fixed-fps 60 --path . "res://tests/${1:-test_suite}.tscn" "${@:2}"
