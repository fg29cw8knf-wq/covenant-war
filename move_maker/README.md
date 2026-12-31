# The move maker

Makes every creature's moves from code, on 31 December 2026. Each script reads a creature from `rigged_for_moves/` and writes the same creature with its moves inside.

    python3 quad.py boulderox        # four legs: 12 creatures
    python3 person.py quarry_golem   # stands like a person: 4
    python3 ball.py pebblit          # round, two short feet: Pebblit, Somnowl
    python3 hover.py emberwisp       # never lands: Emberwisp, Lantern Moth, Bloomsprite
    python3 snake.py plague_asp      # long bodies: Riptide Serpent, Plague Asp, Deepmaw
    python3 bugs.py mirewidow        # many legs, and the heron: Mirewidow, Ironhide, Stormcaller

- `engine.py` does the work: turning bones, placing feet, trailing tails and hair, checking.
- Paths at the top of each `Rig(...)` call and in `write(...)` point at `/home/claude/moves/src` and `/out`; change them to suit.
- Every creature has the seven names the game needs (`idle`, `spawn`, `attack`, `hit`, `defeat`, `victory`, `run`), the two stances (`guard`, `rest`), and eleven or more extras.
- `sheet.py` draws a row of moments from each move. `film.py` films a creature frame by frame.
- `check()` prints anything that goes through the floor, a loop that doesn't close, or a joint that jumps.

A creature's line in the table at the bottom of its script says which bone is which. To add a creature, add a line.
