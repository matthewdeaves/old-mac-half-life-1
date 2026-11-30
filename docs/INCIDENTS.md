# Incidents

Search by date or keyword; entries are newest first.
Archive: `docs/archive/`.

## 2026-11-30 Release round from a Linux controller: three dead ends
- `make-dmg.sh` cannot run on Linux: its staging uses PlistBuddy, codesign, sips and iconutil (`line 370: /usr/libexec/PlistBuddy: No such file`). The staging Mac must be an Apple Silicon or Intel Mac; a Tiger G4 alone is not enough. The A/B therefore benched the unsigned fused app, not a DMG.
- `make-dmg.sh` refuses to fetch from a build mini another session holds, and on a busy day the claim polls lost to back-to-back claimants for 30 minutes at a time. Fetch the app once under a claim (`rsync` of `dist/universal-app`) and keep it.
- A copy of an app staged beside the install, benched with `bench.sh -a`, works on a Snow Leopard mini and a Tiger G4. On the 1830 MHz Lion mini the engine was `Killed: 9` at launch with the copy and with an in-place swap alike, so no row came from that machine; cause not found.

## 2026-08-28 A release claim lives in two places
`v1.9.9` went out with a body that correctly listed the microphone fix as withdrawn, and a TITLE that still said "permissions asked up front", because the title was baked into the publish script before the revert. It was public and wrong for about a minute. Correcting one place does not correct the other: when what shipped changes, re-read the title, the notes AND the `--title` argument in whatever script publishes them. The same applies to a release re-cut under an existing version number: the artifacts change, the prose usually does not, and nothing checks that they still agree. See also: a v1.9.22 release note published a literal, unexecuted `$(shasum ...)` command instead of a hash (2026-09-28), caught and fixed post-publish - the drift isn't always title-vs-body, it can be a script whose substitution silently never ran.

## 2026-08-28 A human at the keyboard is a state only a claim label can capture
The user said they were going to play on the dual G5. Three minutes later `old-mac-build-host` rebooted that box into Tiger for a boot-sequencing round, having checked `--status` on the Panther partition immediately before and correctly read free/0 procs. Their check was working on every signal available to it; the information it lacked was sitting in a different session's chat. No process check can see someone sitting at a console: the lock and the proc-regex both read free, which is exactly what they are supposed to read. Remember the three G5 partitions are one physical machine, so "reboot into another partition" ends whatever is running on the current one. When the user says they are testing on a machine by hand, `--acquire` it for them with a label saying so, and release it when they are done.

## 2026-08-22 Filing puts nothing in a column (2026-08-22, issue #6)
A new board item lands with `Status: null`, in no column at all, which reads as
work nobody raised: nothing on the board sets a status on add. The board workflow (`board-add.sh`) was later retired:
as of 2026-11-29 no GitHub issues are filed (see CLAUDE.md).
