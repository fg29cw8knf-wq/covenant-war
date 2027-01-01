# How the eight people of 1 January were mended and fitted

Tam, Old Nell, the girl (`tilly.glb`), Hob, Ned, Corin's mam, Dask (`player_b`) and Wren (`player_c`): made in Tripo
from Kit's drawings, four views each.

1. `unpack.mjs`, then `nellstick.mjs` (her stick came with two legs), `matte.mjs` over the whole head.
2. `eyes_new.py` finds each eyeball's faces, paints the eye sharp in an unused patch of the picture, and `eyeput.mjs`
   puts it there (Tripo's own eyes are nine dots across). `fixes.py`: small paint repairs, and the girl's freckles.
3. `fit_eight.sh WHO...`: bones, turn, layers, shoulders and fingers, the game's skeleton and every move they had.
   Everything after the mended file is in `tools/`: `tripo_bones.py`, `shawl_weights.py`, `layer_weights.py`,
   `hold_rigid.py`, `glb_arms_down.py --shoulders --curl --out 58`, `rig_person.sh --keep-arms`, `cloth_matte.py`.
4. Then lips, eyelids (`Figure3D.MOUTHS`, `EYES`), strides (`tools/gait_pace.gd`), `tools/body_clear.gd`, and look:
   `tests/people_check.tscn` (every move, every face), `tests/people_close.tscn` (arms down; `up` for arms raised).

**Arms out is the right way to draw someone, but rest them at 58 degrees, not down**: brought right down, a shirt
folds in on itself under the arm and stands open there when they cheer.
Paths in these files are the workshop's (`/home/claude/render`), not the game's.

## The pictures go in packed (1 January)

A 4096 picture loaded as it is takes 89 MB of the phone's memory; packed
(`compress/mode=2`, `compress/high_quality=true`, as Player A's) it takes 22.
All eight came in unpacked at first: 1.4 GB for eight people. Every
`<name>_atlas.png`, `_mr.png` and `_normal.png` must have both lines, and no
old `path=` or `dest_files=` line in its `.import`, or Godot keeps the old one.
