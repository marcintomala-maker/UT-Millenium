#!/bin/bash
# make_dist.sh U_FILE OUT_DIR [--no-godot]
#   -> OUT_DIR/UT Millennium/... and OUT_DIR/UT-Millennium-v1.0.zip
# Default build: players start "UT Millennium.exe", which is Godot's official
# signed program, unchanged and only renamed, plus our start window as
# "UT Millennium.pck" (data). See docs/GODOT-LAUNCHER.md.
# --no-godot: the plain .cmd build (players must Unblock the zip first).
# Needs: zip, python3, curl, unzip, sha512sum. GODOT_LINUX=<Godot 4.8 Linux
# editor> to pack the window (downloaded if not given).
set -e
REPO="$(cd "$(dirname "$0")/.." && pwd)"
U="$1"; OUT="$2"; MODE="$3"
D="$OUT/UT Millennium"
rm -rf "$D" "$OUT/UT-Millennium-v1.0.zip" "$OUT/HOW TO RUN.txt"
mkdir -p "$D/UT Millennium Data/Mod"
crlf() { sed 's/\r$//; s/$/\r/' "$1" > "$2"; }
cp "$U" "$D/UT Millennium Data/Mod/UTMillenium.u"
cp "$REPO/UTMillenium/UTMillenium.int" "$D/UT Millennium Data/Mod/UTMillenium.int"
for f in "$REPO"/Launcher/ps/*.ps1; do
  crlf "$f" "$D/UT Millennium Data/Mod/$(basename "$f" .ps1).txt"
done

if [ "$MODE" = "--no-godot" ]; then
  cp "$REPO/Launcher/UT Millennium Launcher.cmd" "$D/"
  crlf "$REPO/Launcher/README.txt" "$D/UT Millennium Data/README.txt"
  # plain steps for Smart App Control, next to the launcher and at the top of the zip
  crlf "$REPO/Launcher/HOW TO RUN (no Godot).txt" "$D/HOW TO RUN.txt"
  crlf "$REPO/Launcher/HOW TO RUN (no Godot).txt" "$OUT/HOW TO RUN.txt"
  # the .cmd sits next to the Data folder in this build
  sed -i 's/^set "DATA=%~dp0"\r$/set "DATA=%~dp0UT Millennium Data\\"\r/' "$D/UT Millennium Launcher.cmd"
  grep -q 'set "DATA=%~dp0UT Millennium Data' "$D/UT Millennium Launcher.cmd" || { echo "no-godot path fix failed"; exit 1; }
  (cd "$OUT" && zip -qr -X UT-Millennium-v1.0.zip "HOW TO RUN.txt" "UT Millennium")
  echo "built $OUT/UT-Millennium-v1.0.zip (no Godot)"
  exit 0
fi

# Default: Godot start window. The launcher lives in the Data folder, so
# players only see "UT Millennium" and README.txt.
cp "$REPO/Launcher/UT Millennium Launcher.cmd" "$D/UT Millennium Data/"
crlf "$REPO/Launcher/README.txt" "$D/README.txt"

VER=4.8-stable
WINZIP="Godot_v${VER}_win64.exe.zip"
WINSHA=77434f7784af1cdec189904028a8ba1fe491c101d95eed480f9fe09d960eb33c06bd1115b03f5ad70a644315973b869296eb1cc9b8be45940b0acce4a0dd9b7a
CACHE="${GODOT_CACHE:-$HOME/.cache/utm-godot}"
mkdir -p "$CACHE"
get() { [ -f "$CACHE/$1" ] || curl -fsSL -o "$CACHE/$1" "https://github.com/godotengine/godot/releases/download/$VER/$1"; }
get "$WINZIP"
echo "$WINSHA  $CACHE/$WINZIP" | sha512sum -c --quiet - || { echo "Godot download doesn't match the official fingerprint"; exit 1; }
# Godot's official signed Windows program, renamed only (the signature stays valid)
unzip -p "$CACHE/$WINZIP" "Godot_v${VER}_win64.exe" > "$D/UT Millennium.exe"
for n in LICENSE.txt COPYRIGHT.txt; do
  curl -fsSL "https://raw.githubusercontent.com/godotengine/godot/$VER/$n" | sed 's/\r$//; s/$/\r/' > "$D/UT Millennium Data/Godot $n"
done

# our start window, packed (data, not a program)
if [ -z "$GODOT_LINUX" ]; then
  get "Godot_v${VER}_linux.x86_64.zip"
  [ -x "$CACHE/Godot_v${VER}_linux.x86_64" ] || unzip -o -q "$CACHE/Godot_v${VER}_linux.x86_64.zip" -d "$CACHE"
  GODOT_LINUX="$CACHE/Godot_v${VER}_linux.x86_64"
fi
PROJ="$(mktemp -d)"
cp -r "$REPO/Launcher/godot/." "$PROJ/"
"$GODOT_LINUX" --headless --path "$PROJ" --import >/dev/null 2>&1 || true
"$GODOT_LINUX" --headless --path "$PROJ" --export-pack pck "$D/UT Millennium.pck" >/dev/null 2>&1 || true
rm -rf "$PROJ"
[ -s "$D/UT Millennium.pck" ] || { echo "packing the start window failed"; exit 1; }

# zip: the .pck unpacks hidden (Windows' own Extract All keeps the flag),
# so players see only "UT Millennium", README.txt and the Data folder
python3 -I - "$OUT" <<'PY'
import os, sys, zipfile, time
out = sys.argv[1]; top = 'UT Millennium'
z = zipfile.ZipFile(os.path.join(out, 'UT-Millennium-v1.0.zip'), 'w', zipfile.ZIP_DEFLATED, compresslevel=9)
for root, dirs, files in os.walk(os.path.join(out, top)):
    dirs.sort()
    for f in sorted(files):
        p = os.path.join(root, f)
        rel = os.path.relpath(p, out).replace(os.sep, '/')
        zi = zipfile.ZipInfo(rel, time.localtime(os.path.getmtime(p))[:6])
        zi.compress_type = zipfile.ZIP_DEFLATED
        zi.create_system = 0                      # MS-DOS attributes
        zi.external_attr = 0x22 if f == top + '.pck' else 0x20   # Hidden+Archive / Archive
        with open(p, 'rb') as fh:
            z.writestr(zi, fh.read())
z.close()
PY
echo "built $OUT/UT-Millennium-v1.0.zip"
