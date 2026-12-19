# Changelog

## 2026-12-19 (later)
- **Spelled "UT Millennium" (two n's) everywhere players see it** (Ania): title,
  menu, start screen, exe, folders, Desktop shortcut, zip, README, launcher
  banner. The hidden mod file `UTMillenium.u` and its settings keep the old
  spelling, so stats and settings stay (Ania chose this). The launcher takes
  over an old "UT Millenium" folder next to the new one (game folder, stats,
  added maps, patch zip) and replaces the old Desktop shortcut.
- Start screen redone (Ania: "really ugly"): the Tutorial map's own picture
  (DM-Tutorial's preview, exported once from the player's files), the title
  "UT MILLENNIUM" and one short line ("Welcome to the Tournament, Contender."
  and 7 more). Tested on Linux with the real DM-Tutorial picture (screenshot).
- Main menu background: UT's own `UTtech1.Base.panelbase2` (dark teal-green
  brushed metal), tiled and kept dark. Built and screenshot-checked on Linux
  (469e + UT files copied read-only from Ania's PC).
- Godot start window merged to main (PR 1, Ania tested it on Windows: works).
- **Godot start window is the default way to start UT Millenium** (Ania), as
  in Jedi Millennium: players double-click `UT Millenium` (Godot's official
  signed program, renamed only) and no longer need to tick "Unblock" on the
  zip. The window removes Windows' download mark on first start, then starts
  the launcher. The launcher moved into `UT Millenium Data`; players see
  only `UT Millenium` and `README.txt`.
- Start screen: Unreal Tournament's ladder artwork and logo (exported once
  from the player's own files with OldUnreal's ucc) and a random map
  description or team bio from UT's own `Botpack.int`. It stays up as the
  loading screen until the menu appears (replaces the LOADING console).
- Desktop shortcut opens the start window (redone once for older installs).
- `make_dist.sh`: Godot build by default (zip ~70 MB instead of ~94 KB);
  `--no-godot` for the old zip. README rewritten for the new start.
- Tested on Linux only (window, pictures with stand-in tiles, flavor text,
  loading-screen close, build and zip). Windows untested: see
  `docs/GODOT-LAUNCHER.md`.

## 2026-12-09
- Assault: in the second half the player stays on the same team color and
  the teams just swap attack/defense. Before, the second half re-picked the
  player's team (random for faction-less characters), so the player could
  end up attacking twice. Team factions are kept between halves too.
  Tested on Linux (469e, AS-HiSpeed, scripted end of the first half):
  old code put a faction-less player on the attacking team again in 2 of 4
  runs; with the fix 8 of 8 runs kept the color and swapped roles.
- README (player and repo): what to do when Windows blocks the launcher
  (unzipped without Unblock): one PowerShell line with Unblock-File.
  Lessons and delivery checklist updated.
- "HOW TO RUN.txt" next to the launcher and at the top of the zip: plain
  steps to get past Smart App Control (Unblock the zip before unzipping).
- Credits: Marcin "Durago" Tomala. Main menu: "By Marcin "Durago" Tomala"
  under MILLENIUM; the menu layout grew from 360x640 to 360x656 and the
  launcher makes the menu window a bit narrower to match (screenshot-checked
  on Linux at 482x880; Windows window size not tested).

## 2026-12-04
- Project setup files: CLAUDE.md, docs/LESSONS.md, docs/DELIVERY.md,
  DECISIONS.md, this changelog.
- `ut-millenium-v1` merged into `main` (Marcin's go-ahead).

## 2026-12-02
- Akimbo mutator (dual Enforcers, full ammo).
- Zombies no longer go for pickups; one zombie mutator / one weapon arena at
  a time (tooltips explain it).
- Always equal teams; "Play as Spectator" doesn't take a bot slot.
- Setup explains the OldUnreal patch before the Y/N question.

## 2026-11-27
- Bullet Time mutator; teammates from the player's faction (random team for
  faction-less characters); HUD and Crosshair page; mouse sensitivity 1.5 in
  0.1 steps; Just Two Teams on; Max Bots on; Tab scoreboard, T/Enter/Y chat.
- Zombies hunt the player; Xan Kriegor name; GOG detection; reuse an
  existing 469e install; offline patch instructions; looping LOADING
  indicator; Desktop shortcut.
- Character preview on top (drag to rotate, wheel to zoom), own menu cursor,
  QUIT MATCH, WASD defaults, briefing TV static, mutator tooltips.

## 2026-11-26
- First playable version: portrait main menu, EASY/MEDIUM/HARD matches,
  stats and streaks, settings, mutators, briefing board, intro/outro,
  launcher with automatic OldUnreal 469e setup.
