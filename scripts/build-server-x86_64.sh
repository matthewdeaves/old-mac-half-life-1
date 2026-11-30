#!/usr/bin/env bash
# Build the Linux x86_64 dedicated server here, or on a native Intel host.
#
# usage: [HOST=<ssh alias>|local] scripts/build-server-x86_64.sh [--version V]
#   HOST unset: the first host `fleet-hosts.sh --cap docker` lists (native
#   linux/amd64), else build here (emulated linux/amd64 on arm64).
#   HOST=local: build here. HOST=<ssh alias>: build there and fetch the tarball.
# output: dist/server/half-life-server-<version>-linux-x86_64.tar.gz, the same
#         as a direct build-server-linux.sh run.
#
# Issue #22: the same pins built on both paths give byte-identical binaries
# (sha256 of xash, filesystem_stdio.so, hl_amd64.so, client_amd64.so), so the
# only difference is speed.
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

VERSION=""
while [ $# -gt 0 ]; do
	case "$1" in
		--version) VERSION="${2:?--version needs a value}"; shift 2 ;;
		-h|--help) sed -n '2,14p' "$0"; exit 0 ;;
		*) echo "$0: unknown argument: $1" >&2; exit 2 ;;
	esac
done

_PICK="$REPO_ROOT/scripts/pick-bench-host.sh"

# Provenance comes from THIS checkout; the build host's ~/oldmac has no .git.
GIT_COMMIT="$(git rev-parse --short HEAD 2>/dev/null || echo unknown)"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
	if git diff --quiet HEAD 2>/dev/null; then GIT_DIRTY=no; else GIT_DIRTY=yes; fi
else
	GIT_DIRTY=unknown
fi
if [ "$GIT_DIRTY" = yes ]; then
	echo "[build-server-x86_64] WARNING: working tree is dirty; BUILD-INFO will say +dirty. Do not publish this as a release." >&2
fi

build_locally() {
	echo "[build-server-x86_64] building here (emulated linux/amd64)"
	"$REPO_ROOT/scripts/build-server-linux.sh" --arch x86_64 ${VERSION:+--version "$VERSION"} --git-commit "$GIT_COMMIT" --git-dirty "$GIT_DIRTY"
}

if [ -z "${HOST:-}" ]; then
	HOST="$("$REPO_ROOT/scripts/shared.sh" fleet-hosts.sh --cap docker | head -1)" || HOST=""
	HOST="${HOST:-local}"
fi
case "$HOST" in
	local)
		build_locally
		;;
	*)
		# Claim-by-re-exec like deploy-dmg.sh: --run holds the lock for the whole
		# invocation, and RETRO_BENCH_LOCK stops this branch re-wrapping itself.
		if [ "${RETRO_BENCH_LOCK:-}" != "$HOST" ] && [ "${BENCH_NO_LOCK:-0}" != 1 ] && [ -x "$_PICK" ]; then
			export RETRO_BENCH_LOCK="$HOST"
			exec "$_PICK" --run "$HOST" "build-server-x86_64" -- "$0" ${VERSION:+--version "$VERSION"}
		fi
		echo "[build-server-x86_64] building on $HOST (native linux/amd64)"
		"$REPO_ROOT/scripts/sync-build-host.sh" "$HOST"
		[ -n "$VERSION" ] || VERSION="$(cat "$REPO_ROOT/VERSION" 2>/dev/null || echo unknown)"
		ssh -o BatchMode=yes -o ConnectTimeout=10 -o ServerAliveInterval=15 -o ServerAliveCountMax=4 "$HOST" "cd oldmac && scripts/build-server-linux.sh --arch x86_64 --version $VERSION --git-commit $GIT_COMMIT --git-dirty $GIT_DIRTY"
		# Named explicitly, not a remote glob: a glob with no match is passed
		# through literally only by default bash settings.
		TARBALL="half-life-server-$VERSION-linux-x86_64.tar.gz"
		mkdir -p "$REPO_ROOT/dist/server"
		scp -q "$HOST:oldmac/dist/server/$TARBALL" "$REPO_ROOT/dist/server/$TARBALL"
		echo "[build-server-x86_64] fetched: $REPO_ROOT/dist/server/$TARBALL"
		;;
esac
