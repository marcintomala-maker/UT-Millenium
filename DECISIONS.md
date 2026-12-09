# Decisions

Why things are the way they are. Newest first.

- **Launcher stays; "HOW TO RUN.txt" explains Unblock** (2026-12-09, Ania):
  no script can unblock itself, and signing / Store / data-only routes were
  not wanted now. The file sits at the top of the zip and next to the
  launcher, because nobody reads the README.
- **Assault halves keep the teams** (2026-12-09): like original UT, the player
  keeps their color; attack and defense swap. The player's team and the team
  factions from the first half are saved in UTMGameAS's config and restored
  in the second half.
- **Equal teams always** (2026-12-02): player counts as one slot unless
  spectating; a balancer fixes uneven teams during the match. Exception: One
  Man Army.
- **Mutator exclusivity** (2026-12-02): only one weapon arena (as original UT
  enforces) and one zombie mutator. Everything else may combine.
- **Max Bots = map author's recommended maximum**, capped at 16 (2026-11-27,
  Marcin: "fine as is"). Original UT never auto-filled maps.
- **Player team = Character screen team** (Red for None); teammates from the
  player's faction (by skin); faction-less characters get a random team.
- **Own menu cursor** (2026-11-27): Windows' cursor vanished after window-mode
  switches; drawing UT's cursor ourselves is reliable.
- **`.cmd` launcher, no .exe** (2026-11-26): Smart App Control blocked our
  unsigned exe. Scripts are shipped as `.txt` and run via `iex`.
- **`CdPath=''`** (2026-11-26): the Steam version has no CD; the CD check
  otherwise stops the game.
- **OldUnreal 469e** is downloaded by the launcher (SHA256-checked), never
  bundled; its own files are signed, ours aren't needed as exes.
- **Portrait menu, borderless fullscreen matches**, both switched by console
  commands at runtime.
- **Grim Darkness mutator dropped**: lighting changes had no visible effect
  in 469.
