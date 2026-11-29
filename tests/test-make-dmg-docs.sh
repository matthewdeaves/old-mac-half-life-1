#!/bin/bash
# test-make-dmg-docs.sh - the sourced scripts/make-dmg-docs.sh writes the image's
# README.txt (with the version) and an executable, syntactically valid fixer.
#   tests/test-make-dmg-docs.sh      exit status = number of failed checks
set -u
REAL=$(cd "$(dirname "$0")/.." && pwd)
T=$(mktemp -d "${TMPDIR:-/tmp}/make-dmg-docs-test.XXXXXX") || exit 99
trap 'rm -rf "$T"' EXIT
fail=0
ok () { if [ "$2" = 0 ]; then echo "ok   $1"; else echo "FAIL $1"; fail=$((fail + 1)); fi; }
( set -euo pipefail; IMG="$T"; VERSION=v9.9; . "$REAL/scripts/make-dmg-docs.sh" ) >/dev/null 2>&1
ok "make-dmg-docs: sourcing under set -euo pipefail succeeds" $?
grep -q 'v9\.9' "$T/README.txt"; ok "make-dmg-docs: README.txt carries the version" $?
[ -x "$T/Fix Launch Problems.command" ]; ok "make-dmg-docs: fixer is executable" $?
bash -n "$T/Fix Launch Problems.command"; ok "make-dmg-docs: fixer parses" $?
exit $fail
