#!/usr/bin/env bash
# Build a Windows build for playtesters: export/BlackBloom.exe, one file with the game packed inside
# (and BlackBloom.console.exe, the same with a console for error messages). GODOT may point at any
# Godot 4.8 binary; its Windows export templates must be installed (Editor > Manage Export Templates,
# or 4.8.stable under %APPDATA%/Godot/export_templates).
#   bash tools/export.sh           a release build
#   bash tools/export.sh debug     a debug build, with error messages and asserts
cd "$(dirname "$0")/.." || exit 1
godot="${GODOT:-$HOME/tools/godot/Godot_v4.8-stable_win64_console.exe}"
mkdir -p export
how="--export-release"
[ "$1" = "debug" ] && how="--export-debug"
"$godot" --headless --path . "$how" "Windows Desktop" export/BlackBloom.exe 2>&1 | grep -vE "show_pending|leak" | grep -iE "error|warn|export" || true
if [ -f export/BlackBloom.exe ]; then
	ls -la export/
else
	echo "No build: see the messages above."
	exit 1
fi
