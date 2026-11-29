#!/bin/bash
# Sourced by the build drivers after build-pins.sh: refuse a source tree that is
# not at its pin. A tree at the wrong commit builds the wrong code and every
# check on the output still passes. Needs $short from build-pins.sh.

# fetch-sources.sh prefers a modern git under ~/local where one exists, because
# Lion's own git is Xcode 4's 1.7. Read the trees back with the same one.
PINGIT=git
for cand in "$HOME/local/bin/git" /usr/local/bin/git /opt/homebrew/bin/git; do
	[ -x "$cand" ] && { PINGIT="$cand"; break; }
done

# _pin_compare <label> <directory> <expected-commit>. git 1.7 has no `git -C`.
_pin_compare() {
	local have=""
	have="$( cd "$2" && "$PINGIT" rev-parse HEAD 2>/dev/null || true )"
	if [ "$have" != "$3" ]; then
		echo "!! $1: $2" >&2
		echo "   is at $have" >&2
		echo "   want  $3   (scripts/build-pins.sh)" >&2
		echo "   run: scripts/fetch-sources.sh" >&2
		exit 1
	fi
	echo "    ok  $1 $(short "$3")"
}

# check_pin <label> <directory> <expected-commit>: an ordinary checkout.
check_pin() {
	if [ ! -d "$2/.git" ]; then
		echo "!! $1: no source tree at $2" >&2
		echo "   run: scripts/fetch-sources.sh" >&2
		exit 1
	fi
	_pin_compare "$1" "$2" "$3"
}

# check_sub <label> <directory> <expected-commit>: the menu, miniutl and
# libbacktrace are submodules (their .git is a FILE), and a superproject can
# record the wrong commit for one while .gitmodules names the right fork, which
# silently built unported source. Check the commit, not that `git submodule
# update` ran.
check_sub() {
	if [ ! -e "$2/.git" ]; then
		echo "!! $1: submodule missing at $2" >&2
		echo "   run: scripts/fetch-sources.sh" >&2
		exit 1
	fi
	_pin_compare "$1" "$2" "$3"
}
