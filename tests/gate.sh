#!/usr/bin/env bash
# gate.sh - the checks a commit must pass before it is pushed (scripts/push.sh, .githooks/pre-push).
# Hermetic: no fleet host, no network. Same set CI runs (.github/workflows/tests.yml) plus
# tests/test-standard.sh. shellcheck is not installed on u26, so it runs in a container; without
# docker that step prints SKIP. SC2336/SC2337 are excluded: they come from a newer shellcheck than
# CI runs and flag long-standing patterns (grep -q in pipefail pipelines) the build drivers rely on.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT" || exit 1
fail=0
run () { local name="$1"; shift; echo "== $name"; if "$@"; then echo "ok   $name"; else echo "FAIL $name"; fail=1; fi; }

run "repo invariants" python3 tests/test-repo.py
for t in test-standard test-lock-check test-host-selection test-pin-check test-vm-frame-check \
	test-make-dmg-docs test-sync-locale test-make-dmg-flow; do
	run "$t" bash "tests/$t.sh"
done
run "python tests" python3 tests/test-macho-archs.py
syntax () { local f rc=0; for f in scripts/*.sh tests/*.sh .githooks/pre-push; do bash -n "$f" || { echo "syntax: $f"; rc=1; }; done
	for f in scripts/*.py tests/*.py; do python3 -I -c 'import sys; compile(open(sys.argv[1]).read(), sys.argv[1], "exec")' "$f" || { echo "syntax: $f"; rc=1; }; done; return $rc; }
run "syntax" syntax
if command -v shellcheck >/dev/null 2>&1; then
	run "shellcheck" shellcheck -S warning -e SC2336,SC2337 scripts/*.sh tests/*.sh
elif command -v docker >/dev/null 2>&1 && docker image inspect koalaman/shellcheck-alpine >/dev/null 2>&1; then
	run "shellcheck (docker)" docker run --rm --init -v "$ROOT:/mnt:ro" -w /mnt koalaman/shellcheck-alpine shellcheck -S warning -e SC2336,SC2337 scripts/*.sh tests/*.sh
else
	echo "SKIP shellcheck (no shellcheck, no docker image koalaman/shellcheck-alpine)"
fi
[ "$fail" = 0 ] && echo "gate: PASS" || echo "gate: FAIL"
exit $fail
