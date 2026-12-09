#!/bin/bash
# make_dist.sh U_FILE OUT_DIR  -> OUT_DIR/UT Millenium/... and OUT_DIR/UT-Millenium-v1.0.zip
set -e
REPO="$(cd "$(dirname "$0")/.." && pwd)"
U="$1"; OUT="$2"
D="$OUT/UT Millenium"
rm -rf "$D" "$OUT/UT-Millenium-v1.0.zip"
mkdir -p "$D/UT Millenium Data/Mod"
cp "$REPO/Launcher/UT Millenium Launcher.cmd" "$D/"
cp "$REPO/Launcher/README.txt" "$D/UT Millenium Data/README.txt"
# plain steps for Smart App Control, next to the launcher and at the top of the zip
sed 's/\r$//; s/$/\r/' "$REPO/Launcher/HOW TO RUN.txt" > "$D/HOW TO RUN.txt"
sed 's/\r$//; s/$/\r/' "$REPO/Launcher/HOW TO RUN.txt" > "$OUT/HOW TO RUN.txt"
cp "$U" "$D/UT Millenium Data/Mod/UTMillenium.u"
cp "$REPO/UTMillenium/UTMillenium.int" "$D/UT Millenium Data/Mod/UTMillenium.int"
for f in "$REPO"/Launcher/ps/*.ps1; do
  b=$(basename "$f" .ps1)
  sed 's/\r$//; s/$/\r/' "$f" > "$D/UT Millenium Data/Mod/$b.txt"
done
(cd "$OUT" && zip -qr -X UT-Millenium-v1.0.zip "HOW TO RUN.txt" "UT Millenium")
echo "built $OUT/UT-Millenium-v1.0.zip"
