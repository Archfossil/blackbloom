#!/usr/bin/env bash
# Build models from the scripts in tools/models with Blender, headless. BLENDER may point at any
# Blender 4.2+ binary.
#   bash tools/models.sh                  every model
#   bash tools/models.sh chest            one
#   PREVIEWS=<folder> bash tools/models.sh   put the preview renders there (default: a temp folder)
# Each writes models/<name>.glb, which Godot imports, and <name>.png, a lit render to check it by.
cd "$(dirname "$0")/.." || exit 1
blender="${BLENDER:-$HOME/tools/blender/blender.exe}"
godot="${GODOT:-$HOME/tools/godot/Godot_v4.8-stable_win64_console.exe}"
previews="${PREVIEWS:-$(mktemp -d)}"
mkdir -p models "$previews"
win() { if command -v cygpath > /dev/null; then cygpath -w "$1"; else echo "$1"; fi; }

names=("$@")
if [ ${#names[@]} -eq 0 ]; then
	for f in tools/models/*.py; do
		n="$(basename "$f" .py)"
		[ "$n" = "kit" ] || names+=("$n")
	done
fi
failed=0
for n in "${names[@]}"; do
	if "$blender" --background --factory-startup --python-exit-code 1 --python "tools/models/$n.py" -- \
		"$(win "$PWD/models/$n.glb")" "$(win "$previews/$n.png")" > "$previews/$n.log" 2>&1; then
		echo "built $n -> models/$n.glb, preview $(win "$previews/$n.png")"
	else
		echo "FAILED $n (log: $(win "$previews/$n.log"))"
		tail -15 "$previews/$n.log"
		failed=1
	fi
done
# Let Godot see the new files.
"$godot" --headless --path . --import > /dev/null 2>&1
exit $failed
