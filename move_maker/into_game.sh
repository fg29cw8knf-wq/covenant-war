#!/bin/bash
# into_game.sh name [split_creature options]: a creature with its moves, made ready for the game's own folder (on a branch, never main)
set -e; n=$1; shift; T=/home/claude/moves/game; G=/home/claude/cw; cd /home/claude/render
node sep.mjs /home/claude/moves/out/$n.glb $T/$n.1.glb; cd $G
python3 tools/glb_flatten_rig.py $T/$n.1.glb $T/$n.2.glb | tail -1; python3 tools/glb_weld.py $T/$n.2.glb $T/$n.3.glb | tail -1; python3 tools/glb_turn.py $T/$n.3.glb $T/$n.4.glb -90 | tail -1
rm -f assets/models/creatures/${n}_atlas.png.import assets/models/creatures/${n}_glow.png* assets/models/creatures/${n}_mr.png*
python3 tools/split_creature.py $T/$n.4.glb assets/models/creatures/$n.glb "$@" | tail -4; python3 tools/glb_compact.py assets/models/creatures/$n.glb $T/$n.5.glb && mv $T/$n.5.glb assets/models/creatures/$n.glb; rm -f $T/$n.[1-4].glb; ls -la assets/models/creatures/ | grep "$n" | awk '{print $5,$9}'
