#!/bin/bash
# pack-folder-dmg.sh - build the release DMG whose window shows ONE folder to drag plus a README.
#
#   scripts/pack-folder-dmg.sh SIGNED_STAGE OUT_DIR DMG_HOST VERSION
#
# SIGNED_STAGE is the directory make-dmg.sh left after signing (three apps, the helper, README.txt,
# BUILD-INFO.txt). Nothing inside an .app is touched here, so the signature stays valid; the apps are copied
# byte for byte. The image root gets:
#   README.txt                          same text as the one inside the folder
#   Half-Life/                          drag this to Applications
#     Half-Life.app  Half-Life Mods.app  Half-Life System Report.app
#     PUT YOUR valve FOLDER HERE.txt   (no empty valve/ folder: the app's "needs your game data" dialog fires only when valve/ is absent)
#     Fix Launch Problems.command  README.txt  CONTROLS.txt  BUILD-INFO.txt
# DMG_HOST is a Tiger Mac (hdiutil UDZO). The script claims it with pick-bench-host.sh --run, unless the
# caller already holds that host's claim (RETRO_BENCH_LOCK == DMG_HOST), the same guard make-dmg.sh uses.
# Output: OUT_DIR/Half-Life-<VERSION>-Classic-Mac.dmg, every file md5-checked inside the finished image.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STAGE="${1:?signed stage dir}"; OUT="${2:?out dir}"; HOST="${3:?dmg host}"; VER="${4:?version, e.g. 1.9.24}"
_PICK="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/pick-bench-host.sh"
if [ "${RETRO_BENCH_LOCK:-}" != "$HOST" ] && [ "${BENCH_NO_LOCK:-0}" != 1 ] && [ -x "$_PICK" ]; then
	export RETRO_BENCH_LOCK="$HOST"
	exec "$_PICK" --run "$HOST" "pack-folder-dmg" -- "$0" "$@"
fi
IMG="$OUT/img"; DMG="$OUT/Half-Life-$VER-Classic-Mac.dmg"; VOL="Half-Life $VER"
rm -rf "$IMG"; mkdir -p "$IMG/Half-Life"
for a in "Half-Life.app" "Half-Life Mods.app" "Half-Life System Report.app"; do
	[ -d "$STAGE/$a" ] || { echo "!! $STAGE/$a missing" >&2; exit 1; }
	cp -a "$STAGE/$a" "$IMG/Half-Life/"
done
cp -p "$STAGE/Fix Launch Problems.command" "$STAGE/README.txt" "$STAGE/BUILD-INFO.txt" "$IMG/Half-Life/"
cp "$ROOT/docs/CONTROLS.md" "$IMG/Half-Life/CONTROLS.txt"
cp -p "$STAGE/README.txt" "$IMG/README.txt"
cat > "$IMG/Half-Life/PUT YOUR valve FOLDER HERE.txt" <<'NOTE'
Put your own Half-Life "valve" folder in this folder, right beside Half-Life.app.

Copy the whole "valve" folder from your retail copy of Half-Life (Steam or
disc), whole and unmodified. It must contain pak0.pak, liblist.gam, the .wad
files and the maps, models, sound, sprites and gfx folders.

This game does not include Valve's game data. You can delete this note.
NOTE
chmod 755 "$IMG/Half-Life/Fix Launch Problems.command"
sha256_of() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi; }
( cd "$IMG" && find . -type f | sort | while IFS= read -r f; do sha256_of "$f"; done ) > "$OUT/img.sha256"
SSH="ssh -o BatchMode=yes -o ConnectTimeout=10 -o ServerAliveInterval=15 -o ServerAliveCountMax=4"
R="/tmp/hl-pack-$VER"
$SSH "$HOST" "rm -rf '$R' && mkdir -p '$R'"
rsync -a -e "$SSH" "$IMG/" "$HOST:$R/img/"
$SSH "$HOST" "rm -f '$R/out.dmg' && hdiutil create -volname '$VOL' -srcfolder '$R/img' -ov -format UDZO -fs HFS+ -layout SPUD '$R/out.dmg' >/dev/null && hdiutil verify '$R/out.dmg' >/dev/null"
md5f() { if command -v md5sum >/dev/null 2>&1; then md5sum "$1" | awk '{print $1}'; else md5 "$1" | awk '{print $NF}'; fi; }
SRC=$(cd "$IMG" && find . -type f | while IFS= read -r f; do printf '%s  %s\n' "$(md5f "$f")" "${f#./}"; done | sort -k2)
GOT=$($SSH "$HOST" bash -s "$R" <<'REMOTE'
ATT=$(hdiutil attach -nobrowse -readonly "$1/out.dmg" 2>/dev/null) || exit 7
DEV=$(echo "$ATT" | awk '/Apple_HFS/ {print $1; exit}')
MP=$(echo "$ATT" | sed -n 's/^[^ 	]*[ 	]*Apple_HFS[ 	]*//p' | head -n 1)
[ -n "$DEV" ] && [ -d "$MP" ] || exit 7
cd "$MP" && find . -type f -not -path './.Trashes/*' -not -name .DS_Store | while IFS= read -r f; do
  printf '%s  %s\n' "$(md5 "$f" | awk '{print $NF}')" "${f#./}"
done | sort -k2
hdiutil detach "$DEV" >/dev/null 2>&1 || hdiutil detach -force "$DEV" >/dev/null 2>&1 || true
REMOTE
)
[ "$SRC" = "$GOT" ] || { echo "!! files inside the DMG differ from the staged image" >&2; diff <(echo "$SRC") <(echo "$GOT") | head >&2; exit 1; }
scp -q "$HOST:$R/out.dmg" "$DMG"
$SSH "$HOST" "rm -rf '$R'" || true
"$ROOT/scripts/check-controls.sh" "$DMG" || { echo "!! controls gate failed for $DMG" >&2; rm -f "$DMG"; exit 1; }
"$ROOT/scripts/notary-precheck-dmg.sh" "$DMG" || echo "NOTE: notary-precheck did not pass; see $DMG.notary-precheck.txt (attach it to the draft)" >&2
echo "OK $DMG ($(echo "$GOT" | wc -l) files verified inside the image)"
