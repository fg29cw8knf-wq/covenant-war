# Playing the game on your Mac

## 1. Download

**https://github.com/fg29cw8knf-wq/covenant-war/releases/download/mac/CovenantWar-Mac.dmg**

This link always gives the newest build: it's rebuilt by itself every time the
game's `main` branch changes. The page
https://github.com/fg29cw8knf-wq/covenant-war/releases/tag/mac says when it was built.

It's built twice. First, in a few minutes, an app whose shaders aren't baked in
(it stutters the first time through while they're made), as
`CovenantWar-Mac.zip`; then, about an hour later, the same app built on a Mac
with its shaders baked in, as `CovenantWar-Mac.dmg`, which takes the zip's
place (21 December: baked, the zip was over GitHub's 2 GB limit for a file; a
disk image packs it smaller). If the link above says "Not Found", the baked one
is still being made: the release page has the zip in the meantime
(https://github.com/fg29cw8knf-wq/covenant-war/releases/download/mac/CovenantWar-Mac.zip).

## 2. Open it

**The .dmg:** double-click it in **Downloads**. A window opens with **The Covenant
War** and an **Applications** folder: drag the game onto Applications (say
Replace if an older one is there), then open it from Applications. Eject the disk
image afterwards (the eject button beside it in Finder).

Don't double-click the game inside that window: it runs from there, but
everything loads many times slower (it's packed tight inside the disk image and
unpacked again every time it's read; 21 December, two single loads of 18 and 19
seconds on an M1 Max). Since that day the game says so itself if it's opened
that way, with a **Close the game** button.

**The .zip:** Safari usually unzips it into **Downloads** as **The Covenant War**.
If you see `CovenantWar-Mac.zip` instead, double-click it. Then double-click
**The Covenant War**.

## The first time it's opened: the chapters

Since 27 December the download is the game itself without its chapters, so it
fits under GitHub's limit however big the game gets. The first time you open
it, it fetches them by itself (about 2.5 GB, once) while the notice and the
opening film play; if they aren't all here when the film ends, a bar says how
far it's got. Lose the connection, or close the game, and it carries on from
where it was. After that it needs no connection, and a new version fetches only
what's changed: a new creature is about 30 MB (the 27 new ones of 1 January
2027 and the 50 new card paintings came to about 1.5 GB together).

They're kept in your Library folder (**Application Support > Godot >
app_userdata > The Covenant War > game_files**). Your saves are beside that
folder, not in it: deleting **game_files** only means fetching it again.

## 3. The first time only

The app isn't signed with a paid Apple developer account yet, so macOS says it
can't check it and won't open it. To allow it:

1. Click **Done** (not Move to Bin).
2. Open **System Settings > Privacy & Security** and scroll down to **Security**.
3. Next to "The Covenant War was blocked…", click **Open Anyway**, then enter your
   Mac password.
4. Double-click the game again and click **Open**.

After that it opens normally. Each new download asks once more.

On a Mac with an Apple chip (M1 and later) the game needs **macOS 14 (Sonoma) or
later** since 21 December: the baked shaders are made for it (aimed at macOS 13,
Godot's baker left out the ones macOS 13 can't run and the app closed on the
gaps; README, "Gary's Mac, 21 December"). Intel Macs: macOS 11 or later, as before.

**New Game on a Mac that has already played the snow** (26 December): New Game
opens on the hero waking in the attic, and **New Game from the snow**, in the
bottom right corner of the title screen, plays the whole opening. On a Mac that
has never played it, New Game is the whole opening, as it will be for players.

The Mac app plays at full quality, with mouse, keyboard or a controller. Your
progress is saved on the Mac, separately from the iPhone. Since 23 October the
opening film plays at its full 4K through the Mac's own video player (about
420 MB of the download); click it for Skip, or press Esc.
