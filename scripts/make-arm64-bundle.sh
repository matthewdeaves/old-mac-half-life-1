#!/bin/bash
# make-arm64-bundle.sh - stage everything the arm64 slices need into one directory,
# on a box with internet, so a leased Apple Silicon VM (which may have none) can
# build them from /tmp alone. Runs on the dev box (Linux or macOS).
#
#   scripts/make-arm64-bundle.sh BUNDLE_DIR
#
# BUNDLE_DIR afterwards holds:
#   repo/                this repo's HEAD (scripts, installer, sysreport, compat-include, VERSION)
#   oldmac/vendor/       engine (+3 submodules), hlsdk, mbedtls, zlib, lzma, each at its
#                        scripts/build-pins.sh commit (shallow; pin-check.sh only reads HEAD)
#   dl/SDL2-<ver>.tar.gz the SDL the arm64 slice links, checked against its pinned sha256
#   SHA256SUMS           of dl/ and BUNDLE-STAMP (the commits the bundle was cut from)
# scripts/lease-build-arm64.sh ships it to the VM and runs scripts/arm64-vm-build.sh there.
# Re-run it after any pin bump: it replaces the whole directory.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
B="${1:-}"
[ -n "$B" ] || { echo "usage: make-arm64-bundle.sh BUNDLE_DIR" >&2; exit 2; }
. "$ROOT/scripts/build-pins.sh"

# The forks are private: let git borrow gh's login when gh is installed.
if command -v gh >/dev/null 2>&1; then
	export GIT_CONFIG_COUNT=2 GIT_CONFIG_KEY_0=credential.helper GIT_CONFIG_VALUE_0=
	export GIT_CONFIG_KEY_1=credential.helper GIT_CONFIG_VALUE_1='!gh auth git-credential'
fi

rm -rf "$B"
mkdir -p "$B/repo" "$B/oldmac/vendor" "$B/dl"

# Only what the three arm64 drivers read.
git -C "$ROOT" archive HEAD scripts installer sysreport compat-include VERSION | tar -x -C "$B/repo"

# clone_pin <dir> <url> <commit>: shallow fetch of exactly the pinned commit.
clone_pin() {
	local dir="$B/oldmac/vendor/$1"
	git init -q "$dir"
	git -C "$dir" fetch -q --depth 1 "$2" "$3"
	git -C "$dir" checkout -q --detach FETCH_HEAD
	[ "$(git -C "$dir" rev-parse HEAD)" = "$3" ] || { echo "!! $1: HEAD is not $3" >&2; exit 1; }
	if [ -f "$dir/.gitmodules" ]; then
		git -C "$dir" submodule update -q --init --recursive --depth 1
	fi
	echo "    ok  $1 $(short "$3")"
}
echo "==> source trees at their pins"
clone_pin xash3d-fwgs      "$PIN_ENGINE_URL"  "$PIN_ENGINE_COMMIT"
clone_pin hlsdk-portable   "$PIN_HLSDK_URL"   "$PIN_HLSDK_COMMIT"
clone_pin mbedtls-installer "$PIN_MBEDTLS_URL" "$PIN_MBEDTLS_COMMIT"
clone_pin zlib-installer   "$PIN_ZLIB_URL"    "$PIN_ZLIB_COMMIT"
clone_pin lzma-installer   "$PIN_LZMA_URL"    "$PIN_LZMA_COMMIT"
for pair in "3rdparty/mainui:$PIN_MENU_COMMIT" "3rdparty/mainui/miniutl:$PIN_MINIUTL_COMMIT" \
            "3rdparty/libbacktrace/libbacktrace:$PIN_LIBBACKTRACE_COMMIT"; do
	have="$(git -C "$B/oldmac/vendor/xash3d-fwgs/${pair%%:*}" rev-parse HEAD)"
	[ "$have" = "${pair#*:}" ] || { echo "!! submodule ${pair%%:*} is at $have" >&2; exit 1; }
done

echo "==> SDL tarball"
read -r SDL_VER SDL_SHA256 < <("$ROOT/scripts/build-arm64.sh" --sdl-pin)
TGZ="$B/dl/SDL2-$SDL_VER.tar.gz"
curl -fsSL -o "$TGZ" "https://www.libsdl.org/release/SDL2-$SDL_VER.tar.gz"
echo "$SDL_SHA256  $TGZ" | sha256sum -c - >/dev/null || { echo "!! $TGZ is not sha256 $SDL_SHA256" >&2; exit 1; }

# The pins and this repo's commit, so a bundle can be matched to the tree it came from.
{ echo "repo $(git -C "$ROOT" rev-parse HEAD)"; echo "engine $PIN_ENGINE_COMMIT"; echo "hlsdk $PIN_HLSDK_COMMIT"; echo "sdl $SDL_VER"; } > "$B/BUNDLE-STAMP"
( cd "$B" && sha256sum dl/* BUNDLE-STAMP > SHA256SUMS )
echo "== bundle ready: $B ($(du -sh "$B" | cut -f1)) =="
