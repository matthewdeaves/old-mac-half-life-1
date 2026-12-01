#!/bin/bash
# notary-precheck-dmg.sh - run the notarisation precheck on a release DMG and keep the output.
#
#   scripts/notary-precheck-dmg.sh dist/Half-Life-<ver>-Classic-Mac.dmg
#
# Writes the full output next to the DMG as <dmg>.notary-precheck.txt. Attach that file to the GitHub
# draft (`gh release upload <tag> <dmg>.notary-precheck.txt`). A FAIL does not stop an ad-hoc Classic-Mac
# draft, but it is printed loudly and the draft body must say "not notarisable as is: notary-precheck
# FAIL, see attached"; such a draft is never handed to PlayBook (old-mac-build-host docs/notarization.md).
# The precheck needs 7z and python3: it runs here when both exist, otherwise in the oldmac-tools:local
# container (docker run --init). Exit: 0 PASS, 1 FAIL, 2 could not run.
set -u
DMG="${1:?usage: notary-precheck-dmg.sh <file.dmg>}"
[ -f "$DMG" ] || { echo "notary-precheck-dmg: no such file: $DMG" >&2; exit 2; }
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
DMG="$(cd "$(dirname "$DMG")" && pwd)/$(basename "$DMG")"
OUT="$DMG.notary-precheck.txt"
if { command -v 7zz || command -v 7z || command -v 7za; } >/dev/null 2>&1 && command -v python3 >/dev/null 2>&1; then
	"$HERE/notary-precheck.sh" "$DMG" >"$OUT" 2>&1; rc=$?
elif command -v docker >/dev/null 2>&1; then
	BH="${OLDMAC_BUILDHOST_REPO:-$ROOT/../old-mac-build-host}"; BH="$(cd "$BH" && pwd)"
	docker run --rm --init -v "$ROOT:/repo:ro" -v "$BH:$BH:ro" -v "$(dirname "$DMG"):/dmg:ro" \
		-e OLDMAC_BUILDHOST_REPO="$BH" -e RETRO_SHARED_CACHE=/tmp/shared-cache \
		oldmac-tools:local bash /repo/scripts/notary-precheck.sh "/dmg/$(basename "$DMG")" >"$OUT" 2>&1; rc=$?
else
	echo "notary-precheck-dmg: needs 7z + python3, or docker with the oldmac-tools:local image" >&2; exit 2
fi
cat "$OUT"
case "$rc" in
	0) echo "notary-precheck-dmg: PASS, output in $OUT" ;;
	1) echo "notary-precheck-dmg: ***** FAIL ***** $(basename "$DMG") is not notarisable as is; output in $OUT" >&2
	   echo "notary-precheck-dmg: attach it to the draft, say so in the draft body, and never hand this draft to PlayBook" >&2 ;;
	*) echo "notary-precheck-dmg: could not run (exit $rc), output in $OUT" >&2; rc=2 ;;
esac
exit "$rc"
