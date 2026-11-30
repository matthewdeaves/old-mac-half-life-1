#!/bin/bash
# The remote tar in sync-build-host.sh and push-arm64-slice.sh must run under LC_ALL=C: the
# ssh client forwards LANG/LC_* (Debian's ssh_config SendEnv), a container's C.UTF-8 does not
# exist on macOS, and tar there dies with "Failed to set default locale". A fake ssh records
# its argv; no Mac is touched.
#   tests/test-sync-locale.sh
set -uo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
W="$(mktemp -d "${TMPDIR:-/tmp}/sync-locale.XXXXXX")"; trap 'rm -rf "$W"' EXIT
fail=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got [$2] want [$3]"; fail=1; fi; }

mkdir -p "$W/bin" "$W/repo/scripts" "$W/repo/installer" "$W/repo/sysreport"
cp "$REPO/scripts/sync-build-host.sh" "$W/repo/scripts/"
printf '#!/bin/sh\nexit 0\n' > "$W/repo/scripts/lock-check.sh"
echo a > "$W/repo/installer/a"; echo b > "$W/repo/sysreport/b"
# fake ssh (it never has the directory, so the first directory sync is the one tar and stops): record "host cmd", swallow stdin, say nothing (empty md5 on the far side)
cat > "$W/bin/ssh" <<'EOS'
#!/bin/bash
while [ "$1" = -o ]; do shift 2; done
echo "$*" >> "$SSH_LOG"
cat > /dev/null
# a per-file md5 read answers with the repo's own digest, so the files count as in sync
case "$2" in "md5 -q ~/oldmac/"*) f="${2#md5 -q ~/oldmac/}"; f="${f% 2>/dev/null}"; md5sum "$REPO_DIR/$f" 2>/dev/null | cut -d' ' -f1 ;; esac
EOS
printf '#!/bin/sh\nexit 0\n' > "$W/bin/scp"
chmod +x "$W/bin/ssh" "$W/bin/scp" "$W/repo/scripts/"*.sh
git -C "$W/repo" init -q && git -C "$W/repo" add -A && git -C "$W/repo" -c user.email=t@t -c user.name=t commit -qm x
run() { ( cd "$W/repo" && PATH="$W/bin:$PATH" SSH_LOG="$W/ssh.log" REPO_DIR="$W/repo" LANG=C.UTF-8 LC_ALL=C.UTF-8 sh scripts/sync-build-host.sh "$@" ) >"$W/run.out" 2>&1 </dev/null; }
run --refresh-manifest

: > "$W/ssh.log"; run fakemini --all
check "--all unpacks with LC_ALL=C" "$(grep -c 'LC_ALL=C tar xf - -C oldmac' "$W/ssh.log")" 1
check "--all: no tar without the locale" "$(grep 'tar xf' "$W/ssh.log" | grep -vc 'LC_ALL=C tar')" 0

: > "$W/ssh.log"; run fakemini
check "directory sync unpacks with LC_ALL=C" "$(grep -c "LC_ALL=C tar xf - -C oldmac" "$W/ssh.log")" 1
check "directory sync: the far fingerprint ignores Finder's .DS_Store" "$(grep -c '! -name .DS_Store | LC_ALL=C sort' "$W/ssh.log" | sed 's/^[1-9]$/some/')" some
check "directory sync: the unpack removes a stray .DS_Store" "$(grep -cF 'find oldmac/installer -name .DS_Store -exec rm -f {} \;' "$W/ssh.log")" 1
check "directory sync: no tar without the locale" "$(grep 'tar xf' "$W/ssh.log" | grep -vc 'LC_ALL=C tar')" 0

check "push-arm64-slice.sh: its remote tar sets the locale" "$(grep -c "LC_ALL=C tar xf" "$REPO/scripts/push-arm64-slice.sh")" 1
exit "$fail"
