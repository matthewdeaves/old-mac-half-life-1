# Release inputs

Fleet release procedure governs promotion; this page maps the Half-Life inputs.

## Package
Release DMGs build on a Tiger G4 using `-format UDZO -fs HFS+ -layout SPUD` (Apple Partition Map + HFS+; never APFS, GPT, ULFO or ULMO), with md5 checks of every binary. `make-dmg.sh` and `pack-folder-dmg.sh` then run `scripts/check-controls.sh` (spec: `controls.tsv`; a failure publishes no DMG) and `scripts/notary-precheck-dmg.sh`. See the packaging decision in `docs/adr/` under 0005 and the command reference in `docs/BUILD-COMMANDS.md`.

## Notarisation
Flow, rules and the precheck are in old-mac-build-host `docs/notarization.md`; in short:
- PlayBook signs on Matt's Mac (Developer ID, hardened runtime, timestamp). No certificates on build hosts or VMs.
- A ppc-only Mach-O inside a bundle fails: fuse a stub Intel slice or ship it outside the bundle.
- i386/x86_64 slices link against a >= 10.9 SDK with an honest SDK record (never vtool-edit the sdk field); arm64 needs a >= 11.0 SDK and a signature; dylib compatibility versions must be <= what the slice's minos OS ships.
- Run `scripts/notary-precheck-dmg.sh <dmg>` (container if no 7z) on every draft DMG and attach `<dmg>.notary-precheck.txt` with `gh release upload`. A FAIL does not block an ad-hoc Classic-Mac draft, but the draft body says "not notarisable as is: notary-precheck FAIL, see attached" and it is never handed to PlayBook.
- Ad-hoc builds are not notarisable and ship as Classic-Mac DMGs. `Fix Launch Problems.command` stays.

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
