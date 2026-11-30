# Release inputs

Fleet release procedure governs promotion; this page maps the Half-Life inputs.

## Package
Release DMGs build on a Tiger G4 using `-format UDZO`, with md5 checks of every binary. See the packaging decision in `docs/adr/` under 0005 and the command reference in `docs/BUILD-COMMANDS.md`.

## Verify
Run the checks in `docs/TESTS.md`. Claims in both the release notes and the publish script's `--title` must match the evidence; the mismatch story is in `docs/INCIDENTS.md`, 2026-08-28.

## arm64 slices on a leased VM
The arm64 slices (engine, Mods installer, System Report) build on a leased macOS arm64 VM, from `/tmp` only, in about 10 minutes. The VM may have no internet, so everything is staged first on a box that has it:

```sh
scripts/make-arm64-bundle.sh BUNDLE_DIR    # repo HEAD, pinned source trees, SDL tarball (about 380 MB, 2 min)
scripts/lease-build-arm64.sh BUNDLE_DIR OUT_DIR   # while you hold a lease: copy, build, copy back, wipe
```

`lease-build-arm64.sh` reaches the VM at `VM_DEST` (default `admin@127.0.0.1`, options `VM_SSH_OPTS`, default `-p 2222`), runs `scripts/arm64-vm-build.sh` there, copies `dist/{arm64,installer-arm64,sysreport-arm64}` back to OUT_DIR, checks every Mach-O header says arm64, writes `SHA256SUMS`, and removes `/tmp/hl-arm64-lease` on every exit. Re-cut the bundle after a pin bump or a change under `scripts/`, `installer/` or `sysreport/` (it is made from the committed HEAD).

Next, on a build mini: copy `OUT_DIR/dist/arm64` to `~/oldmac/dist/arm64` and the other two to `~/oldmac/dist/` (the layout `push-arm64-slice.sh` and `push-mod-arm64.sh` write), then `build-all.sh` fuses them. The 25 mod dylib pairs (`build-mod-arm64.sh --all`) take hours and are not part of a lease; a mini's existing `dist/mods-arm64` is reused while its hlsdk commit matches (`docs/adr/0016`).
