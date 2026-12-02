#!/bin/sh
# Walk sheets for the cast (2 December, Gary's yes to "a sheet of every
# character walking and standing, looked at whenever a model or animation
# changes"): each model walking, at four moments of a stride from the front,
# the side and behind, and standing, one sheet each (<dir>/sheets/<model>.png),
# with its hands' numbers in <dir>/<model>/run.log. A minute or so a model.
#
#   tools/cast_sheets.sh /tmp/cast                 # everyone who walks in the game as Player A plays it
#   tools/cast_sheets.sh /tmp/cast bram tam        # these models
#
# Then look at every sheet. (Looks B, C and D are left out unless named: Gary,
# 25 November, "you only need to worry about player a".)
set -u
GODOT=${GODOT:-godot}
out=${1:-/tmp/cast}
shift 2>/dev/null || true
models=${*:-"player_a bram bram_coat corin corin_mam tam tilly nell ned hob elder farmer merchant child_b child_c krell enforcer hale sun_guard shard_hunter tobin trader ysa refugee"}
mkdir -p "$out"
for m in $models; do
	mkdir -p "$out/$m"
	xvfb-run -a -s "-screen 0 1100x800x24" "$GODOT" --rendering-driver opengl3 --rendering-method gl_compatibility \
		--resolution 640x720 --path . res://tests/bram_walk_peek.tscn -- "$out/$m" "$m" "model=$m" > "$out/$m/run.log" 2>&1
	echo "cast_sheets: $m: $(ls "$out/$m"/*.png 2>/dev/null | wc -l | tr -d ' ') stills"
done
python3 tools/cast_sheets.py "$out" $models
