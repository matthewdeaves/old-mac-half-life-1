#!/bin/bash
# test-host-selection.sh - how make-dmg.sh, fleet-bench.sh and build-server-x86_64.sh
# pick hosts, with a fake shared.sh (fleet-hosts.sh answers) and a fake ssh/scp. No hosts.
#   tests/test-host-selection.sh      exit status = number of failed checks
set -u
REAL=$(cd "$(dirname "$0")/.." && pwd)
T=$(mktemp -d "${TMPDIR:-/tmp}/host-selection-test.XXXXXX") || exit 99
trap 'rm -rf "$T"' EXIT
mkdir -p "$T/scripts" "$T/bin" "$T/benchmarks"
for s in make-dmg.sh fleet-bench.sh build-server-x86_64.sh; do cp "$REAL/scripts/$s" "$T/scripts/"; done
echo v0 > "$T/VERSION"
cat > "$T/scripts/shared.sh" <<'STUB'
#!/bin/sh
[ "$1" = fleet-hosts.sh ] || exit 2
shift
echo "fleet-hosts $*" >> "$STUB_LOG"
[ "${STUB_NONE:-0}" = 1 ] || printf 'hostA\nhostB\n'
STUB
for s in sync-build-host.sh build-server-linux.sh; do
	printf '#!/bin/sh\necho "%s $*" >> "$STUB_LOG"\n' "$s" > "$T/scripts/$s"
done
# ssh: succeeds only for the host in $STUB_UP; logs every call.
cat > "$T/bin/ssh" <<'STUB'
#!/bin/sh
for a; do case "$a" in -*|*=*) ;; *) host="$a"; break ;; esac; done
echo "ssh $*" >> "$STUB_LOG"
[ "$host" = "$STUB_UP" ]
STUB
printf '#!/bin/sh\necho "scp $*" >> "$STUB_LOG"\n' > "$T/bin/scp"
chmod +x "$T/scripts/"*.sh "$T/bin/"*
export STUB_LOG="$T/log" PATH="$T/bin:$PATH" STUB_UP=hostB
fail=0
ok () { if [ "$2" = 0 ]; then echo "ok   $1"; else echo "FAIL $1"; fail=$((fail + 1)); fi; }
: > "$T/log"
out=$(cd "$T" && env -u SRC_HOST -u DMG_HOST -u BUILD_HOSTS scripts/make-dmg.sh v0 2>&1); rc=$?
if [ "$rc" != 0 ]; then r=0; else r=1; fi
ok "make-dmg: refuses without DMG_HOST" $r
case "$out" in *"source host with built bundle: hostB"*) r=0 ;; *) r=1 ;; esac
ok "make-dmg: SRC_HOST is the first table host that holds the bundle" $r
grep -q 'fleet-hosts --role build' "$T/log"; ok "make-dmg: asks the table for build hosts" $?

: > "$T/log"
out=$(cd "$T" && BENCH_CSV="$T/r.csv" scripts/fleet-bench.sh -n 1 2>&1)
grep -q 'fleet-hosts --cap bench' "$T/log"; ok "fleet-bench: default hosts come from the table" $?
case "$out" in *"[hostA] unreachable"*) r=0 ;; *) r=1 ;; esac
ok "fleet-bench: iterates the table's hosts" $r

: > "$T/log"
(cd "$T" && env -u RETRO_BENCH_LOCK STUB_UP=boxZ HOST=boxZ BENCH_NO_LOCK=1 scripts/build-server-x86_64.sh --version v9 >/dev/null 2>&1)
grep -q "^sync-build-host.sh boxZ" "$T/log"; ok "build-server: remote path syncs the named host" $?
grep -q 'scp -q boxZ:oldmac/dist/server/half-life-server-v9-linux-x86_64.tar.gz' "$T/log"; ok "build-server: fetches the tarball from the named host" $?
: > "$T/log"
(cd "$T" && env -u HOST -u RETRO_BENCH_LOCK STUB_UP=hostA BENCH_NO_LOCK=1 scripts/build-server-x86_64.sh --version v9 >/dev/null 2>&1)
grep -q 'fleet-hosts --cap docker' "$T/log"; ok "build-server: unset HOST asks the table for a docker host" $?
grep -q "^sync-build-host.sh hostA" "$T/log"; ok "build-server: unset HOST builds on the first docker host" $?
: > "$T/log"
(cd "$T" && env -u HOST STUB_NONE=1 scripts/build-server-x86_64.sh --version v9 >/dev/null 2>&1)
grep -q '^build-server-linux.sh --arch x86_64 --version v9' "$T/log"; ok "build-server: no docker host builds here" $?
: > "$T/log"
(cd "$T" && HOST=local scripts/build-server-x86_64.sh --version v9 >/dev/null 2>&1)
grep -q '^build-server-linux.sh --arch x86_64 --version v9' "$T/log"; ok "build-server: HOST=local builds here" $?
exit $fail
