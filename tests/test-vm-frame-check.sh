#!/bin/bash
# test-vm-frame-check.sh - vm-frame-check.sh asks the table for the vm host and
# bounds every ssh, with a fake shared.sh and ssh. No hosts, no VM.
#   tests/test-vm-frame-check.sh      exit status = number of failed checks
set -u
REAL=$(cd "$(dirname "$0")/.." && pwd)
T=$(mktemp -d "${TMPDIR:-/tmp}/vm-frame-test.XXXXXX") || exit 99
trap 'rm -rf "$T"' EXIT
mkdir -p "$T/scripts" "$T/bin"
cp "$REAL/scripts/vm-frame-check.sh" "$T/scripts/"
cat > "$T/scripts/shared.sh" <<'STUB'
#!/bin/sh
echo "shared $*" >> "$STUB_LOG"
case "$1" in
	fleet-hosts.sh) [ "${STUB_NONE:-0}" = 1 ] || echo vmX ;;
	pick-bench-host.sh) shift; host="$2"; shift 4; RETRO_BENCH_LOCK="$host" exec "$@" ;;
	launch-game.sh) echo "PID 4242" ;;
	qemu-vm.sh) printf png > "$3" ;;
esac
STUB
# ssh: kill -0 succeeds once (engine alive for the first poll), then fails.
cat > "$T/bin/ssh" <<'STUB'
#!/bin/sh
echo "ssh $*" >> "$STUB_LOG"
case "$*" in
	*"kill -0"*) [ -e "$STUB_LOG.alive" ] && exit 1; : > "$STUB_LOG.alive"; exit 0 ;;
esac
exit 0
STUB
chmod +x "$T/scripts/"*.sh "$T/bin/"*
export STUB_LOG="$T/log" PATH="$T/bin:$PATH"
fail=0
ok () { if [ "$2" = 0 ]; then echo "ok   $1"; else echo "FAIL $1"; fail=$((fail + 1)); fi; }
: > "$T/log"
(cd "$T" && env -u RETRO_BENCH_LOCK scripts/vm-frame-check.sh 5 "$T/out.png" >/dev/null 2>&1) < /dev/null; rc=$?
ok "vm-frame-check: succeeds on a captured frame" "$rc"
grep -q 'fleet-hosts.sh --role vm' "$T/log"; ok "vm-frame-check: asks the table for the vm host" $?
grep -q 'pick-bench-host.sh --run vmX' "$T/log"; ok "vm-frame-check: claims the looked-up host" $?
n=$(grep -c '^ssh ' "$T/log"); b=$(grep '^ssh ' "$T/log" | grep -c 'BatchMode=yes -o ConnectTimeout=10')
if [ "$n" -gt 0 ] && [ "$n" = "$b" ]; then r=0; else r=1; fi
ok "vm-frame-check: every ssh has BatchMode and ConnectTimeout" "$r"
: > "$T/log"
(cd "$T" && env -u RETRO_BENCH_LOCK STUB_NONE=1 scripts/vm-frame-check.sh 5 "$T/o2.png" >/dev/null 2>&1) < /dev/null; rc=$?
[ "$rc" = 2 ]; r=$?
ok "vm-frame-check: no vm host in the table exits 2" "$r"
exit $fail
