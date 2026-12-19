# Godot start window (default build since 2026-12-19)

Ania 2026-12-19: "lets make it our default way of booting up the app ... just
like in Jedi Millennium". Copied from Jedi Millennium (`docs/GODOT-LAUNCHER.md`
in github.com/marcintomala-maker/Jedi-Millennium, where it was tested on
Ania's PC with Smart App Control ON from a browser download on 2026-12-15).
`Tools/make_dist.sh` builds it; `--no-godot` builds the old plain `.cmd` zip.

## Why
Windows puts a "downloaded from the internet" mark on every file of a
downloaded zip, and Smart App Control then refuses our `.cmd` and PowerShell
parts. No script can fix that itself. Godot's official **editor** program is
signed (Prehensile Tales B.V., Certum CA), so Smart App Control lets it run
even with the mark. (Godot's export templates, i.e. normal exported games,
are not signed.) We ship that program unchanged, renamed `UT Millennium.exe`,
plus our start window as `UT Millennium.pck` (data). Godot loads
`<exe name>.pck` from its own folder by itself, so a double-click runs our
window, not the editor. Changing the exe (icon, resources) would break the
signature, so File Explorer shows Godot's icon; the Desktop shortcut has
UT's icon.

## Player folder
```
UT Millennium/
  UT Millennium.exe          Godot 4.8 editor, signed, renamed only
  UT Millennium.pck          our start window (hidden in the zip)
  README.txt
  UT Millennium Data/
    UT Millennium Launcher.cmd
    Godot LICENSE.txt, Godot COPYRIGHT.txt
    Mod/ ...
```
The `.cmd` sits in the Data folder because a downloaded `.cmd` that is
double-clicked is blocked (Jedi Millennium, tested), so players should only
see the exe.

## What the window does (`Launcher/godot/main.gd`)
1. Borderless 960x540 window, no Godot logo. Picture: the Tournament ladder
   artwork (`UTMenu.Skins.Ladr11..34`, 4 x 3 tiles) with the UT logo
   (`Logo.UTLogo1..3`) and "MILLENNIUM". The pictures are exported once from
   the player's own files by the launcher (`:splash`, OldUnreal `ucc
   batchexport ... texture png`) into `UT Millennium Data\Game\Splash`.
   Before that (very first start): black screen with "UT MILLENNIUM".
2. A random map description (`MapTitle`/`MapDescription`) or team bio
   (`TeamName`/`TeamBio`) read from the player's own `Botpack.int`
   (private copy first, then the UT folder, then common Steam/GOG folders).
3. First start only: Windows' own PowerShell runs `Unblock-File` on our
   folder and hides `UT Millennium.pck`, then writes
   `UT Millennium Data\unblocked.ok`.
4. Set up already: starts the `.cmd` without a console window
   (`UTM_FROMWINDOW=1`) and stays up as the loading screen ("LOADING...")
   until the game log shows the menu (`UTM EnterLevel mode=0`), a problem
   file appears, or 2 minutes pass. Esc or a click closes it early.
   Not set up yet: opens the `.cmd` in its own console for the setup
   questions and closes after 2.5 s.
5. Sets `UTM_ENTRY` so `shortcut.txt` points the Desktop shortcut at the exe
   (older installs get the shortcut redone once: `shortcut-window.ok`).

## Tested (2026-12-19, Linux only)
- Build: `make_dist.sh` downloads Godot 4.8, the SHA-512 matches the
  fingerprint Jedi Millennium uses, the exe still carries the Prehensile
  Tales / Certum signature block (signature not verified on Windows here).
  Zip 70 MB (was 94 KB); the exe is 160 MB unzipped. `.pck` entry is marked
  Hidden in the zip.
- Window: Godot 4.8 Linux build renamed `UT Millennium` loads the same pck,
  under Xvfb + llvmpipe. With stand-in pictures (numbered test tiles, not UT
  art) the 4 x 3 ladder and 3 logo tiles land in the right order; flavor text
  came from 469e's `Botpack.int`; LOADING shows; the window closed 1.3 s
  after a stand-in launcher wrote the menu line. Without pictures / int:
  black title screen and the setup message, closed after ~3 s.
- `ucc batchexport ... texture png` works with the 469e Linux ucc
  (LadderFonts.utx, path with a space). UTMenu.u could not be exported here:
  it needs UT's own sound/texture packages, which aren't in this cloud box.

## Not tested (Windows-only)
- Anything on Windows: Smart App Control with this exe, Unblock-File, the
  hidden `.cmd` start, the `:splash` export with the Windows ucc.exe (and
  which file names it writes), the window icon, the shortcut change,
  upgrading an old folder in place.
