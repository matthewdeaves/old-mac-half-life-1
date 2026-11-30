#!/bin/bash
# test-lock-check.sh - lock-check.sh verdicts against a stub picker. No hosts.
#   tests/test-lock-check.sh      exit status = number of failed checks
set -u
REAL=$(cd "$(dirname "$0")/.." && pwd)
T=$(mktemp -d "${TMPDIR:-/tmp}/lock-check-test.XXXXXX") || exit 99
trap 'rm -rf "$T"' EXIT
mkdir -p "$T/scripts"
cp "$REAL/scripts/lock-check.sh" "$T/scripts/"
# The stub prints the picker's --status table: the row comes from $STUB_ROW.
cat > "$T/scripts/pick-build-host.sh" <<'STUB'
#!/bin/sh
printf '%-14s %-12s %-8s %-8s %-6s %s\n' HOST STATE OS LOCK-AGE PROCS OWNER
[ -n "${STUB_ROW:-}" ] && printf '%s\n' "$STUB_ROW"
exit 0
STUB
chmod +x "$T/scripts/"*.sh
ME="${USER:-unknown}@$(hostname -s 2>/dev/null || echo host):$(basename "$T")"

fail=0
# run NAME WANT_EXIT ROW [VAR=VALUE ...]
run () {
	local name="$1" want="$2" row="$3" got
	shift 3
	env -u RETRO_BENCH_LOCK -u BENCH_LOCK_CLAIM STUB_ROW="$row" "$@" "$T/scripts/lock-check.sh" h1 "test" >/dev/null 2>&1
	got=$?
	if [ "$got" = "$want" ]; then echo "ok   $name"; else echo "FAIL $name (exit $got, want $want)"; fail=$((fail + 1)); fi
}

run "free, no compilers"          0 "h1 free mac - 0 -" X=1
run "no lock, compilers running"  1 "h1 free mac - 3 -" X=1
run "no lock, bad process count"  1 "h1 free mac - ? -" X=1
run "unreachable"                 1 "h1 unreachable - - - -" X=1
run "no row at all"               1 "" X=1
run "someone else's lock"         1 "h1 locked mac 40 0 other@box:other-repo" X=1
run "our identity, no nonce"      0 "h1 locked mac 40 0 $ME" X=1
run "inside our --run claim"      0 "h1 locked mac 40 0 other@box:other-repo" RETRO_BENCH_LOCK=h1
run "run claim names other host"  1 "h1 locked mac 40 0 other@box:other-repo" RETRO_BENCH_LOCK=h2
run "matching nonce"              0 "h1 locked mac 40 0 other@box claim=abc" BENCH_LOCK_CLAIM=abc
run "different nonce"             1 "h1 locked mac 40 0 $ME claim=zzz" BENCH_LOCK_CLAIM=abc
run "nonce we cannot present"     1 "h1 locked mac 40 0 $ME claim=zzz" X=1
if "$T/scripts/lock-check.sh" >/dev/null 2>&1; then rc=0; else rc=$?; fi
if [ "$rc" = 2 ]; then echo "ok   usage"; else echo "FAIL usage (exit $rc, want 2)"; fail=$((fail + 1)); fi
exit "$fail"
