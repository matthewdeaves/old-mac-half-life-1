#!/bin/bash
# test-pin-check.sh - scripts/pin-check.sh accepts a tree at its pin and refuses
# a wrong commit or a missing tree. Throwaway git repos only.
#   tests/test-pin-check.sh      exit status = number of failed checks
set -u
REAL=$(cd "$(dirname "$0")/.." && pwd)
T=$(mktemp -d "${TMPDIR:-/tmp}/pin-check-test.XXXXXX") || exit 99
trap 'rm -rf "$T"' EXIT
mkdir "$T/tree" && cd "$T/tree" || exit 99
git init -q . && git -c user.name=t -c user.email=t@t commit -q --allow-empty -m one
HEAD1=$(git rev-parse HEAD)
git -c user.name=t -c user.email=t@t commit -q --allow-empty -m two
HEAD2=$(git rev-parse HEAD)
mkdir "$T/sub" && cp -r "$T/tree/.git" "$T/sub/.git"
fail=0
ok () { if [ "$2" = 0 ]; then echo "ok   $1"; else echo "FAIL $1"; fail=$((fail + 1)); fi; }
run () { ( short() { printf '%.7s' "$1"; }; . "$REAL/scripts/pin-check.sh"; "$@" ) >"$T/out" 2>&1; }
run check_pin t "$T/tree" "$HEAD2"; ok "check_pin: tree at its pin passes" $?
run check_pin t "$T/tree" "$HEAD1"; [ $? = 1 ]; ok "check_pin: wrong commit exits 1" $?
run check_pin t "$T/none" "$HEAD2"; [ $? = 1 ]; ok "check_pin: missing tree exits 1" $?
run check_sub t "$T/sub" "$HEAD2"; ok "check_sub: submodule-style tree at its pin passes" $?
run check_sub t "$T/none" "$HEAD2"; [ $? = 1 ]; ok "check_sub: missing submodule exits 1" $?
exit $fail
