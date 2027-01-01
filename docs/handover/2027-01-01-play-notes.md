# 1 January 2027, evening: Gary's twelve play notes

Gary played the live build (`6d2fce9`) and sent twelve notes. All twelve are answered on the branch
**`play-notes-1-jan`**. Nothing is on `main`: it waits for his yes, and so does everything the critic suggests.
README has each note, what was wrong and what was done ("Gary's twelve play notes of 1 January 2027").

## Where things are

| Note | Done | Where |
| --- | --- | --- |
| Brown marks on his face | His freckles, faded to 18% | `player_a_atlas.png`, `tools/soften_freckles.py` |
| Collar: "magically appearing", neck colour, "doesn't match his picture" | His own shirt's cloth; his open collar drawn as waistcoat lapels; a collar-up picture | `collar_up.gd`, `collar_up.gdshader`, `character_nm.gdshader`, `tools/collar_flaps.py`, `tools/collar_cloth.py`, `collar_cloth_data.gd` |
| Music loud from the attic | A trim a piece, a Music bus, a dip under voices | `scripts/ui/music.gd` |
| His face shows nothing / all faces | Feelings move the head too, thoughts reach his face, listeners answer, every line of the day says how it's felt | `figure_3d.gd` (`FEELS`, `HEARS`, `FACE_PULL`), `world.gd`, `talk_cam.gd`, `ashford.gd` |
| Children stand watching | They play tag, away from the pair | `ashford_life.gd`, `ashford_p1.gd` (`corin_calls`) |
| Standing: tap to read their story | A story page each, 61 of them | `scripts/story/lore_pages.gd`, `gods_page.gd`, `pause_menu.gd` |
| Corin's arm at the letter | The pocket has its own hold; the read hold's elbow moved | `ashford_p1.gd` (`POCKETS`, `SHEETS.corin`) |
| Bram's arms at the barrel | He, and nine others it did the same to, don't rub their hands sat | `figure_3d.gd` (`NO_RUB`) |
| Too much talk before the first duel? | The critic: yes. Twelve numbered suggestions, none built | `docs/critic/reviews/2027-01-01.md` |

## Open, in the order I'd take them

1. **Gary's yes or no** on the branch, and on the critic's numbered list (it would do 1 and 4, then 3). And on the
   critic's second review of the day, of the story pages (`docs/critic/reviews/2027-01-01-lore.md`): its 23 musts are
   in; 24 to 40, on the voice, and its two questions (is Ulmeth "he"; should Vexa's sign be on her page) are his.
2. **The two the new forearm watch found** (as old as their scenes): the hero's right forearm 5.6 cm into his side
   for 1.3 s taking the deck from Bram (`Ashford._first_deck`, the `easy` one-hand hold, `CASE_ELBOW`) **(mended the
   same night, on `duel-first`: `CASE_ELBOW_TAKE`, `docs/handover/2027-01-01-duel-first.md`)**, and Bram's
   4.2 cm for a tenth of a second at "Keep your collar up". Mend both with `tests/touch_check.gd` reading
   `"right fore"`, as `tests/pocket_reach_peek.gd` does.
3. **The collar close up**: a nick or two on his left lapel where the wing's tip was (`tools/collar_flaps.py`,
   the joined triangles). The mirror scene and Corin's hand on the collar at the wall weren't drawn here after the
   change: look at both on the trial build.
4. **A hand-rub for the broad-chested**: held out where it clears them their wrists can't bring the palms together.
   One hand over the other, crosswise, is how to do it. `tests/sit_rub_peek.tscn -- <dir> search` and `all`.
5. Nothing here was seen on a real Mac or iPhone.

The bot's parts run on this build: `sit_rub`, `pocket_reach`, `waking`, `prologue_day`, `lantern_duel`, `talk_corin`,
`jerks`, `jerks_leave`, `letter_late`. Not run: the white sky, `talk_afternoon`, `day_60`, the evening's stills, the
Thornwood and everything after it (nothing of theirs was touched, but the faces, the music and `NO_RUB` reach them).

## This workspace (Claude's cloud one), for whoever's next in it

- No graphics card. Stills are drawn by lavapipe: `VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json`, then
  `xvfb-run -a -s "-screen 0 1280x1024x24" godot --rendering-driver vulkan --rendering-method forward_plus ...`.
  One person on a plain stage is 30 to 60 seconds a still (`tests/hero_look_peek`, `pocket_reach_peek`,
  `sit_rub_peek`); Ashford is twenty seconds a still after five minutes of loading (`tests/arms_peek`).
- `.godot/imported` came from the Mac release's packs, not from an import (which would take hours). A changed
  picture is re-imported alone in a side project. **A new `class_name` isn't known here** until it's added by hand
  to `.godot/global_script_class_cache.cfg`; the builds make that file themselves.
- Godot's own output to a file comes in lumps: a quiet log isn't a stuck run. `ps` shows whether it's working.
- `pow()` of a negative is NaN on lavapipe (`jaw.gdshaderinc` had two): a face missing below the brows is that.
- A drawn test that waits on frames stops dead if a duel's board opens under it.
- Six creatures' pictures don't load here, so the bot's waking and Prologue day end "Problems found" on any build.
  Compare with a run of `main`, not with "Passed".
