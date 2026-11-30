#!/bin/bash
# lease-build-arm64.sh - build the arm64 slices on a leased macOS arm64 VM and copy
# them back. Run it only while you hold a lease (the tunnel is down otherwise).
#
#   scripts/lease-build-arm64.sh [BUNDLE_DIR [OUT_DIR]]
#
#   BUNDLE_DIR  from scripts/make-arm64-bundle.sh   (default $HL_RELEASE_ROUND/arm64-bundle)
#   OUT_DIR     receives dist/arm64, dist/installer-arm64, dist/sysreport-arm64
#               (default $HL_RELEASE_ROUND/arm64)
#   VM_DEST     ssh destination      (default admin@127.0.0.1, the lease tunnel)
#   VM_SSH_OPTS ssh options          (default "-p 2222"; add -i KEY if needed)
#
# Lease rules kept: everything lives in /tmp/hl-arm64-lease, the build is short
# (SDL + engine + two small apps, about 10 minutes), and the directory is removed
# on every exit path. Say "done" to the lease owner afterwards.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
RR="${HL_RELEASE_ROUND:-/mnt/data/scratch/release-round/old-mac-half-life-1}"
BUNDLE="${1:-$RR/arm64-bundle}"
OUT="${2:-$RR/arm64}"
VM_DEST="${VM_DEST:-admin@127.0.0.1}"
VM_SSH_OPTS="${VM_SSH_OPTS:--p 2222}"
R=/tmp/hl-arm64-lease

[ -f "$BUNDLE/SHA256SUMS" ] || { echo "!! $BUNDLE is not a bundle; run scripts/make-arm64-bundle.sh first" >&2; exit 1; }
( cd "$BUNDLE" && sha256sum -c SHA256SUMS >/dev/null ) || { echo "!! bundle checksum mismatch; rebuild it" >&2; exit 1; }

# shellcheck disable=SC2086  # VM_SSH_OPTS is a word list on purpose
vm() { ssh $VM_SSH_OPTS -o BatchMode=yes -o ConnectTimeout=15 -o ServerAliveInterval=30 "$VM_DEST" "$@"; }
wipe() { vm "rm -rf $R /tmp/SDL2-arm64-* /tmp/SDL2-*.tar.gz" >/dev/null 2>&1 || true; }
trap wipe EXIT

t0=$SECONDS
vm 'test "$(uname -m)" = arm64 && echo "VM: $(sw_vers -productVersion) $(uname -m)"' || { echo "!! no VM answers; do you hold a lease?" >&2; exit 1; }
wipe
echo "==> copying the bundle to $R"
rsync -rlpt --delete -e "ssh $VM_SSH_OPTS -o BatchMode=yes" "$BUNDLE/" "$VM_DEST:$R/"
echo "==> building on the VM"
vm "$R/repo/scripts/arm64-vm-build.sh"
echo "==> copying the products back to $OUT"
mkdir -p "$OUT"
rsync -rlpt --delete -e "ssh $VM_SSH_OPTS -o BatchMode=yes" "$VM_DEST:$R/out/" "$OUT/"

echo "==> checking what came back"
bad=0
while IFS= read -r f; do
	got="$(python3 "$ROOT/scripts/macho-archs.py" "$f" 2>/dev/null || true)"
	[ "$got" = "arm64" ] || { echo "    !! $f: '$got'"; bad=1; }
done < <(find "$OUT/dist" -type f \( -name '*.dylib' -o -name xash3d -o -name installer -o -name sysreport -o -name hl-untranslocate \))
for d in arm64 installer-arm64 sysreport-arm64; do
	[ -s "$OUT/dist/$d/BUILD-STAMP" ] || { echo "    !! $d has no BUILD-STAMP"; bad=1; }
done
[ "$bad" -eq 0 ] || { echo "!! the arm64 products are not what they claim" >&2; exit 1; }
( cd "$OUT" && find dist -type f | LC_ALL=C sort | xargs sha256sum > SHA256SUMS )
echo "== arm64 done in $((SECONDS - t0)) s: $OUT =="
echo "   Tell the lease owner: done."
