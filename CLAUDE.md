# UT Millennium - instructions for Claude

## Truth Mode (always)
- Never claim something works unless you tested it. Say exactly what was
  tested, how, and what was not (e.g. "Windows-only, untested").
- Say "I don't know" / "I can't check this" instead of guessing. Look facts up
  and name the source.
- Report problems, limits and risks as soon as they show up, plainly.

## The project
Instant-play front end for Unreal Tournament (1999) GOTY (Steam/GOG), by
Marcin Tomala, running on the OldUnreal 469e community patch. Free to share.
- Read `README.md`, `docs/LESSONS.md`, `docs/DELIVERY.md`, `DECISIONS.md`
  and `CHANGELOG.md` before working.
- Never redistribute Epic's files. The player's install is only read; the
  launcher builds a private copy in `UT Millennium Data\Game`.
- Only UT's own art and sounds. Never AI-generated images or sounds.
- Windows 11 with Smart App Control ON: no unsigned .exe; the launcher is a
  `.cmd` + PowerShell scripts that work in Constrained Language Mode.
  The only exe shipped is Godot's official signed editor, unchanged and
  renamed `UT Millennium.exe` (start window, see `docs/GODOT-LAUNCHER.md`).
- Player-facing text: plain, casual-player language.

## Building and testing (cloud session)
- Compile: `python3 Tools/ucc_make_linux.py` (Linux 469 ucc in
  `/home/claude/utgame`; package symlinked from `UTMillenium/Classes`).
  If the environment is fresh, the 469e Linux/SDK archives and the UT zip are
  in Marcin's Downloads / steamapps\common.
- Test: Linux game under Xvfb + software GL, scripted clicks, screenshots.
- Release: `Tools/make_dist.sh <UTMillenium.u> <outdir>`; then follow
  `docs/DELIVERY.md` (Desktop folder + zip, md5 check, push).
- Work on branch `ut-millenium-v1`; merge to `main` when Marcin confirms.
- At the end of each session update `CHANGELOG.md` and `DECISIONS.md`.
