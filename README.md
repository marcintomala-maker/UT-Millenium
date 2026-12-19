# UT Millennium

A quick-play front end for **Unreal Tournament (1999, GOTY)**, built for players
who want a match *now*. It needs your own copy of the game: it ships no Epic
Games files and never changes your Steam install.

- A small portrait main menu (the original Tournament ladder artwork) with the
  UT menu music.
- **EASY / MEDIUM / HARD**: a random allowed game mode, a random map, and bots
  from random factions, each with its own random difficulty
  (Easy: Novice to Experienced, Medium: Skilled to Masterful, Hard: Inhuman and Godlike).
- One match in borderless fullscreen, then straight back to the menu.
- **ESC** pauses the match and shows the menu ("MATCH IN PROGRESS", **QUIT MATCH**).
- A pre-match board (the ladder artwork) with game mode, objectives, teams and map.
- Stats: winning streak, highest streak, K/D, wins, losses, kills, captures.
- **Casual Move Speed** (on by default: everybody moves 10% slower, dodges stay
  original) and **Max Bots** (fill the map to its maximum).
- Settings: brightness, FOV, frame-rate cap, mouse, volumes, key bindings,
  HUD and crosshair (original UT page), character (3D preview: drag to rotate, wheel to zoom on the face; Xan unlocked),
  game modes, per-mode map lists, mutators (with mouse-over descriptions), auto taunt.
- Modern default keys (WASD, C to crouch, 1-0 for weapons), no joystick options.
- Mutators: **Chainsaw Zombies**, **Impact Hammer Zombies**, **One Man Army**,
  **Bullet Time** (each kill slows time to 30% for 2.5 real seconds), **Akimbo**
  (everyone starts with dual Enforcers and full ammo).
- Team games: you play on the team picked in the Character screen, with teammates
  from your character's faction; characters without a faction get a random team.
- **ADD MAPS**: pick a folder of downloaded maps (zips too) and they join the pool.
- **Play Intro / Play Outro**: the original city intro and the
  Tournament-winner ending with your character.

## Install (players)

1. Unzip the download anywhere (Extract All). No Unblock step is needed.
2. Run `UT Millennium` (Godot's official signed program with our start
   window, see `docs/GODOT-LAUNCHER.md`) and confirm your Unreal Tournament
   folder. Steam and GOG installs are found automatically (registry, Steam
   libraries, then the usual folders on drives C to H); otherwise drag the
   folder into the window.
3. The launcher downloads the free OldUnreal 469e patch (101 MB, checksum
   verified) and builds a private `Game` folder in `UT Millennium Data`. If the
   UT install already runs 469e, its files are used and nothing is downloaded.
   Offline: put `OldUnreal-UTPatch469e-Windows-x86.zip` in Downloads first.
4. It creates a "UT Millennium" Desktop shortcut with the UT icon. Later starts
   show a start screen with the Tournament ladder artwork and a random map or
   team story from UT, which closes when the menu is up.

`UT Millennium Data\UT Millennium Launcher.cmd /setup` redoes the setup (for example after moving UT).

Everything of ours is a `.cmd` script, PowerShell text files and game data,
not an exe: Windows 11 Smart App Control blocks new unsigned programs. The
only exe shipped is Godot's own signed program, unchanged (DECISIONS
2026-12-19). The OldUnreal game files are digitally signed too.

## Layout

| Folder | What |
|---|---|
| `UTMillenium/Classes` | UnrealScript source of the mod package |
| `UTMillenium/UTMillenium.int` | Mutator registrations |
| `Launcher/` | Windows launcher (`UT Millennium Launcher.cmd`, shipped in `UT Millennium Data`); its PowerShell helpers (`ps/`) ship as `UT Millennium Data/Mod/*.txt`; `godot/` is the start window |
| `Tools/` | `ucc_make_linux.py` (compile with the Linux UCC), `make_dist.sh` (player folder + zip) |

## Building

**Mod package (`UTMillenium.u`)**: put the `UTMillenium` folder in a 469e
install next to `System`, add `EditPackages=UTMillenium` to the
`[Editor.EditorEngine]` section, and run `ucc make`. On Linux,
`Tools/ucc_make_linux.py` runs the 469e `ucc-bin` and answers its v436
compatibility prompts. UT Millennium targets 469e only.

**Release folder**: `Tools/make_dist.sh <UTMillenium.u> <outdir>` builds
`UT Millennium.exe` (Godot 4.8's signed program, downloaded and SHA-512
checked), `UT Millennium.pck` (the start window, packed with the Godot Linux
editor), `README.txt`, and `UT Millennium Data` with the launcher, Godot's
license and `Mod/` (`UTMillenium.u`, `UTMillenium.int`, and the
`Launcher/ps/*.ps1` files renamed to `.txt`), plus the zip.
`--no-godot` builds the old plain `.cmd` zip with `HOW TO RUN.txt`.

## Credits

- Idea and mod design: **Marcin "Durago" Tomala**
- Mod programming: Claude (Anthropic)
- Unreal Tournament: Epic Games and Digital Extremes
- OldUnreal 469 patch: AnthraX, Higor, Buggie, Dots, Smirftsch and contributors
- Start window: runs on the Godot Engine (MIT license)

Unreal and Unreal Tournament are trademarks of Epic Games, Inc.
UT Millennium is a free fan project and isn't made or endorsed by Epic Games.
