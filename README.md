# Half-Life on old Macs

Half-Life 1 on the open-source [Xash3D FWGS](https://github.com/FWGS/xash3d-fwgs) engine, as one universal `Half-Life.app` for PowerPC, Intel and Apple Silicon Macs, from Mac OS X 10.3.9 Panther to current macOS. It also plays 25 Half-Life mods. Mac OS X and macOS only; not Mac OS 9. No Valve game content is included.

## Latest release

[Latest release](https://github.com/matthewdeaves/old-mac-half-life-1/releases/latest), disk image `Half-Life-<version>-Classic-Mac.dmg`. One DMG covers every supported Mac.

From 1.9.25 the apps are signed with a Developer ID and notarised by Apple. Earlier releases are ad-hoc signed only.

The DMG holds one `Half-Life` folder with three apps:

- `Half-Life.app`, the game
- `Half-Life Mods.app`, which installs the 25 supported mods from where their authors published them, verified by checksum (see [`installer/README.md`](installer/README.md))
- `Half-Life System Report.app`, which reports the Mac and the slice the game would load, if the game will not launch; it reads only and sends nothing

## Supported Macs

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

## Game data

Your own Half-Life `valve` folder (Steam or disc) goes in `Half-Life/valve`, with lower case names as Steam installs them. It needs `pak0.pak`, `liblist.gam`, the `.wad` files and the `maps`, `models`, `sound`, `sprites` and `gfx` folders. The DMG has no `valve` folder. Without one the app shows a "needs your game data" message and quits.

## Install

1. Open the DMG and drag the `Half-Life` folder to `/Applications` (not Desktop, Documents or Downloads: those are privacy-gated per app and the game cannot save there).
2. Copy your game files into `Half-Life/valve`.
3. On macOS 10.12 or later, double-click `Fix Launch Problems.command` in the folder once. If macOS refuses, right-click it and choose Open, or use System Settings > Privacy & Security > Open Anyway. It clears the download quarantine flag on the whole folder.
4. Double-click `Half-Life.app`.

On macOS 10.14 and later the game asks for microphone access at first launch; it is for voice chat only.

## Controls and fullscreen

| Action | Keys |
|---|---|
| Move | W / S, UP / DOWN |
| Strafe | A / D |
| Turn | LEFT / RIGHT, mouse |
| Jump | SPACE |
| Crouch | CTRL, C |
| Use / flashlight / reload | E / F / R |
| Fire / alt fire | MOUSE1 / MOUSE2 |
| Walk | SHIFT |
| Weapons | 1-9, 0, mouse wheel, Q last weapon |
| Scoreboard | TAB |
| Chat / team chat | Y / U |
| Spray | T |
| Quick save / load | F6 / F7 |
| Menu / console | ESC / `` ` `` |

The full list is in [`docs/CONTROLS.md`](docs/CONTROLS.md).

The game starts fullscreen at the desktop's resolution; the G3 starts at 800x600. There is no Alt-Enter shortcut in this engine. To go windowed, open the console and type `fullscreen 0`, then `vid_restart` (`fullscreen 1` and `vid_restart` to go back). This is from the engine source and was not tried on every Mac; on a G3 the launcher forces 800x600 fullscreen.

## Dedicated server

A headless Linux server builds from the same pins and is released separately. It needs glibc 2.31 or newer and ships no content. Read [`server/README.md`](server/README.md) before exposing it: it answers unauthenticated status queries with a larger reply and can be used as a traffic reflector.

## Build

Upstream is cloned at pinned commits into a git-ignored `vendor/`; no upstream source or game data is committed here. See [`docs/BUILD-COMMANDS.md`](docs/BUILD-COMMANDS.md), [`docs/RELEASE.md`](docs/RELEASE.md), [`scripts/build-pins.sh`](scripts/build-pins.sh) and [`vendor/MANIFEST.md`](vendor/MANIFEST.md).

## License and credit

The code here is under the [GPLv3](LICENSE), as is the Xash3D FWGS engine it builds; [`docs/LICENSING.md`](docs/LICENSING.md) covers artwork and vendored trees. Half-Life and the `valve` data are Valve's, and this ships neither. An unofficial fan project, not endorsed by Valve.

Built on [FWGS](https://github.com/FWGS) (xash3d-fwgs, mainui_cpp, miniutl, hlsdk-portable), [alex-free's legacy SDL2](https://forums.macrumors.com/threads/2262878/) for the PowerPC slices, [libbacktrace](https://github.com/ianlancetaylor/libbacktrace), and for the mod installer [Mbed-TLS](https://github.com/Mbed-TLS/mbedtls), [zlib](https://github.com/madler/zlib) and [7-Zip](https://github.com/ip7z/7zip). The mods are their authors' work.

Other ports: [Quake](https://github.com/matthewdeaves/old-mac-quakespasm), [Quake II](https://github.com/matthewdeaves/old-mac-quake2), [Quake III Arena](https://github.com/matthewdeaves/old-mac-quake3).
