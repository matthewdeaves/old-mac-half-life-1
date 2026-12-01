# Half-Life old-Mac port

Half-Life 1 on Xash3D FWGS as one universal fat `Half-Life.app` for PowerPC, Intel and Apple Silicon.

## Traps
- waf can exit 0 after a failed task and install stale objects; verify each build (see docs/BUILD-VERIFICATION.md).
- Payload belongs at the `valve/` level, not the rodir root (see docs/SHIPPED-LAYOUT.md).
- Ship no Valve or mod-author assets (see docs/LICENSING.md).
- Engine changes belong on our forks' `oldmac` branches, pinned in `scripts/build-pins.sh`; no upstream PRs (see docs/BUILD-COMMANDS.md).
- Package release DMGs on a Tiger G4, with `-format UDZO -fs HFS+ -layout SPUD` (Apple Partition Map, never APFS/GPT) and binary hash checks (see docs/RELEASE.md).
- Every release DMG passes `scripts/check-controls.sh` (`controls.tsv`) and gets `scripts/notary-precheck-dmg.sh` output attached to its draft; Developer ID flow: old-mac-build-host `docs/notarization.md` (see docs/RELEASE.md). Keep "Fix Launch Problems.command".
- Fleet games get ONE TERM, never KILL; remote work runs inside a picker claim (`pick-bench-host.sh --run`), no hand-off reservations.
- Correct a release claim in both notes and publish-script title (see docs/INCIDENTS.md, 2026-08-28).
- A person at the console is invisible to probes; the claim label must record that use (see docs/INCIDENTS.md, 2026-08-28).
- Issues: do not file or track GitHub issues or tickets. Fix obvious work in a commit or PR; record a fixed bug in BUGFIXES.md and a failed experiment in docs/INCIDENTS.md; anything that needs Matt (a decision, a device check, a real-hardware test) goes in the session's final report.
- Before a release run `python3 tests/test-repo.py` and `tests/test-artifact.sh` (see docs/TESTS.md).
- Repo is public: no addresses, keys, tokens or `.env` content from retro-server-infra.
- Paste numbers from command output, never retype. No em dashes. No Claude co-author. Never rate or praise work.
- Each agent works in its own git worktree (`git worktree add`); never run tests or commit in a checkout another agent is using, because they would run over, or commit, that agent's unfinished changes.

## Where to look
- Docs → `docs/README.md`
- Build → `.claude/rules/build-commands.md`, `docs/BUILD-COMMANDS.md`
- Deploy → `docs/BUILD-COMMANDS.md`
- Smoke → `docs/BENCHMARKING.md`
- Bench → `docs/BENCHMARKING.md`
- Tests → `docs/TESTS.md`
- Release → `docs/RELEASE.md`
- History → `BUGFIXES.md`, `docs/INCIDENTS.md`, `docs/archive/`
- Hardware → `.claude/rules/legacy-mac-hardware.md`, `docs/FLEET-HARDWARE.md`
- Slices/config → `.claude/rules/core-facts.md`, `docs/CORE-FACTS.md`
- Layout → `.claude/rules/shipped-layout.md`, `docs/SHIPPED-LAYOUT.md`
- Verification → `.claude/rules/build-verification.md`, `docs/BUILD-VERIFICATION.md`
- VM → `docs/VM-TIGER.md`: `scripts/pick-bench-host.sh --run <vm alias from scripts/shared.sh fleet-hosts.sh --role vm> <label> -- <script>`, frame check `scripts/vm-frame-check.sh`

## Gate
- Own git worktree per agent. Run `git config core.hooksPath .githooks` once per clone.
- Push with `scripts/push.sh` (runs `tests/gate.sh` first, then `git push`). The gate is `test-repo.py`, the hermetic shell tests CI runs, `tests/test-standard.sh` (pin, shared.sh identical to the pinned canonical, shims, controls.tsv, DMG flags) and shellcheck (docker when not installed).
- Shared scripts are one-line shims through `scripts/shared.sh` at `shared-scripts.pin`; never hold a copy.
