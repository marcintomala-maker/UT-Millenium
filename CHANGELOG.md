# Changelog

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
