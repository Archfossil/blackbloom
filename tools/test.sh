#!/usr/bin/env bash
# Run the headless checks. GODOT may point at any Godot 4.8+ binary.
#   bash tools/test.sh                      every part of the suite, side by side
#   bash tools/test.sh test_suite -- combat one part
#   bash tools/test.sh playthrough -- 20    20 AI runs by pairs, shared between 4 processes
#   bash tools/test.sh playthrough -- 20 four   the same with the four companions
#   bash tools/test.sh playthrough -- 20 four shrines   and a boon from every shrine
#   bash tools/test.sh playthrough -- 12 four hound     with the Hound Below on their trail (or king, warden, saint, eater)
#   bash tools/test.sh playthrough -- 12 four barrow    the Harrow Barrow; add "duel" to fight the king alone, "late" for a slow party
# Every process gets its own throwaway user folder: they can't collide or touch a real save.
cd "$(dirname "$0")/.." || exit 1
godot="${GODOT:-$HOME/tools/godot/Godot_v4.8-stable_win64_console.exe}"
scene="${1:-test_suite}"
# Seconds before a part is killed and counted as failed: a script that fails to load hangs forever.
# Fifty-odd parts run side by side, so a busy machine needs the room: alone, most take under 40 s.
limit=300
[ "$scene" = "playthrough" ] && limit=280
shift
[ "$1" = "--" ] && shift
out="$(mktemp -d)"
trap 'rm -rf "$out"' EXIT

run() { # run <label> <args...>
	local home="$out/$1.user"
	mkdir -p "$home"
	command -v cygpath > /dev/null && home="$(cygpath -w "$home")"
	APPDATA="$home" XDG_DATA_HOME="$home" timeout "$limit" "$godot" --headless --fixed-fps 60 --path . \
		"res://tests/$scene.tscn" -- "${@:2}" > "$out/$1.log" 2>&1 &
	local pid=$!
	# A scene whose script won't load never quits by itself: don't wait out the limit for it.
	while kill -0 "$pid" 2> /dev/null; do
		if grep -q "Failed to load script" "$out/$1.log"; then kill "$pid" 2> /dev/null; break; fi
		sleep 0.5
	done
	wait "$pid"
	local code=$?
	echo "$SECONDS" > "$out/$1.time"
	return $code
}

labels=()
pids=()
start() { labels+=("$1"); run "$@" & pids+=($!); }

if [ "$scene" = "test_suite" ] && [ $# -eq 0 ]; then
	# Every part named in PARTS, so a new one can't be left out.
	parts=$(sed -n '/^const PARTS := {/,/^}/p' tests/test_suite.gd | grep -o '^	"[a-z_]*":' | tr -d '\t":')
	for part in $parts; do start "$part" "$part"; done
elif [ "$scene" = "playthrough" ]; then
	total="${1:-8}"
	shift
	first=0
	for i in 0 1 2 3; do
		count=$(((total + 3 - i) / 4))
		[ "$count" -gt 0 ] && start "runs$i" "$count" "$first" "$@"
		first=$((first + count))
	done
else
	start "$scene" "$@"
fi

failed=0
for i in "${!pids[@]}"; do
	log="$out/${labels[$i]}.log"
	wait "${pids[$i]}"
	code=$?
	# A script error aborts a test halfway without failing a check, so it counts as a failure.
	{ [ "$code" -eq 0 ] && ! grep -q "SCRIPT ERROR" "$log"; } || failed=$((failed + 1))
	echo "--- ${labels[$i]} ($(cat "$out/${labels[$i]}.time")s)"
	cat "$log"
done
echo
[ "$failed" -eq 0 ] && echo "ALL PASSED" || echo "$failed OF ${#pids[@]} PARTS FAILED"
exit "$failed"
