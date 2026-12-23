# Supported Macs in detail

One binary with five slices. The CPU alone selects the slice.

| CPU | macOS | Slice |
|---|---|---|
| G3 | 10.3.9 to 10.5 | `ppc750` |
| G4 | 10.3.9 to 10.5 | `ppc7400` |
| G5 | 10.3.9 to 10.5 | `ppc7400` |
| Intel 32-bit (Core Solo / Duo) | 10.6 | `i386` |
| Intel 64-bit | 10.6 and later | `x86_64` |
| Apple Silicon | macOS 11 and later | `arm64` |

Not run on hardware: the `i386` slice, a G4 on 10.3.9, a G3 on 10.5, and macOS 10.12 to 26 on Intel. Release 1.9.24 was smoke-tested on G3 (10.3.9, 10.4.11), G5 (10.3.9, 10.4.11, 10.5.8), G4 (10.4.11), Intel (10.6.8, 10.7.5) and Apple Silicon (macOS 27).

## Signing

From 1.9.25 the apps are signed with a Developer ID and notarised by Apple. Earlier releases are ad-hoc signed only.
