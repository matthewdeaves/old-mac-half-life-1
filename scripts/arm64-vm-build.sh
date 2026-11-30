#!/bin/bash
# arm64-vm-build.sh - runs ON the leased Apple Silicon VM, from the bundle that
# scripts/make-arm64-bundle.sh staged and scripts/lease-build-arm64.sh copied to /tmp.
# Builds the three arm64 products in order (engine, Mods installer, System Report)
# and leaves them in <bundle>/out/dist/{arm64,installer-arm64,sysreport-arm64}, the
# layout of ~/oldmac/dist on a build mini. No network use, nothing outside /tmp.
set -euo pipefail

W="$(cd "$(dirname "$0")/../.." && pwd)"
case "$W" in /tmp/*) ;; *) echo "!! arm64-vm-build: $W is not under /tmp; leases build in /tmp only" >&2; exit 1 ;; esac
[ "$(uname -m)" = "arm64" ] || { echo "!! needs Apple Silicon (uname -m: $(uname -m))" >&2; exit 2; }

( cd "$W" && shasum -a 256 -c SHA256SUMS >/dev/null ) || { echo "!! bundle checksum mismatch" >&2; exit 1; }
export OLDMAC="$W/oldmac"
export OLDMAC_ARM64_SDL_TARBALL
OLDMAC_ARM64_SDL_TARBALL="$(ls "$W"/dl/SDL2-*.tar.gz)"
ln -sfn ../oldmac/vendor "$W/repo/vendor"      # installer/sysreport drivers read $ROOT/vendor
rm -rf "$W/out"; mkdir -p "$W/out/dist"

step() {
	local t0=$SECONDS
	echo "==> $*"
	"$@"
	echo "    ($((SECONDS - t0)) s)"
}
step "$W/repo/scripts/build-arm64.sh"
step "$W/repo/scripts/build-installer-arm64.sh"
step "$W/repo/scripts/build-sysreport-arm64.sh"

cp -R "$OLDMAC/dist/arm64" "$W/repo/dist/installer-arm64" "$W/repo/dist/sysreport-arm64" "$W/out/dist/"
cp "$W/BUNDLE-STAMP" "$W/out/"
echo "== arm64 products in $W/out/dist =="
