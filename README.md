# Half-Life for old Macs

![Half-Life on an Intel Mac mini](docs/images/readme/hl-1.jpg)

Half-Life for PowerPC, Intel and Apple Silicon Macs, from Mac OS X 10.3.9 Panther to today's macOS. It is one app built on the open-source [Xash3D FWGS](https://github.com/FWGS/xash3d-fwgs) engine. It plays 25 Half-Life mods too.

## Download

**[Get the latest release](https://github.com/matthewdeaves/old-mac-half-life-1/releases/latest)** and pick `Half-Life-<version>-Classic-Mac.dmg`.

The one disk image works on every Mac listed below. It is signed and notarised by Apple, so it opens normally on new Macs too.

## Which Macs

| Mac | System |
|---|---|
| PowerPC G3, G4 and G5 | Mac OS X 10.3.9 or later |
| 32-bit Intel (Core Solo, Core Duo) | Mac OS X 10.6 |
| 64-bit Intel | Mac OS X 10.6 or later |
| Apple Silicon (M1 and later) | macOS 11 or later |

What has been tested on real Macs is in [docs/SUPPORT.md](docs/SUPPORT.md).

## Install

1. Open the disk image and drag the `Half-Life` folder to Applications. Don't keep it on the Desktop or in Documents or Downloads, because newer systems stop the game saving there.
2. Copy the `valve` folder from your own copy of Half-Life (Steam or disc) into it, so you have `Half-Life/valve/pak0.pak`. File names must be lower case.
3. Open `Half-Life.app`.

The game data is not included, and the game tells you if it can't find it. On newer systems it asks to use the microphone the first time: that is only for voice chat.

## Mods

![Half-Life Mods installing Xen Warrior on Tiger](docs/images/readme/mods-installer.jpg)

`Half-Life Mods.app`, in the same folder, downloads any of the 25 supported mods from where their authors published them and checks each file. The list is in [docs/MODS.md](docs/MODS.md).

If the game won't start, `Half-Life System Report.app` shows what your Mac is and which version of the game it would use. It sends nothing anywhere.

## Screenshots

<table>
<tr>
<td width="50%"><img src="docs/images/readme/hl-2.jpg" alt="Intel Mac mini"><br>Intel Mac mini</td>
<td width="50%"><img src="docs/images/readme/hl-3.jpg" alt="Intel Mac mini"><br>Intel Mac mini</td>
</tr>
<tr>
<td width="50%"><img src="docs/images/readme/hl-4.jpg" alt="Intel Mac mini"><br>Intel Mac mini</td>
<td width="50%"><img src="docs/images/readme/hl-5.jpg" alt="Intel Mac mini"><br>Intel Mac mini</td>
</tr>
<tr>
<td width="50%"><img src="docs/images/readme/menu.jpg" alt="Main menu"><br>Main menu</td>
</tr>
</table>

## Controls

| Action | Keys |
|---|---|
| Move and strafe | W A S D |
| Look | Mouse |
| Fire, second fire | Left and right mouse buttons |
| Jump, crouch | Space, Ctrl |
| Use, flashlight, reload | E, F, R |
| Weapons | 1 to 0, mouse wheel, Q for the last one |
| Quick save, quick load | F6, F7 |
| Menu, console | Esc, `` ` `` |

The full list is in [docs/CONTROLS.md](docs/CONTROLS.md).

The game starts full screen at your desktop's resolution, or 800x600 on a G3. For a window, open the console and type `fullscreen 0`, then `vid_restart`.

## Running a server

There is a Linux server too. Read [server/README.md](server/README.md) before you put one on the internet.

## Building it yourself

See [docs/BUILD-COMMANDS.md](docs/BUILD-COMMANDS.md), [docs/RELEASE.md](docs/RELEASE.md) and [vendor/MANIFEST.md](vendor/MANIFEST.md). The engine's source is fetched at fixed versions and is not kept here.

## Licence and credits

The code is [GPLv3](LICENSE), the same as the engine. [docs/LICENSING.md](docs/LICENSING.md) covers the artwork and bundled parts. Half-Life belongs to Valve. This is an unofficial fan project, not endorsed by Valve, and includes none of its files.

Built on [FWGS](https://github.com/FWGS) (xash3d-fwgs, mainui_cpp, miniutl, hlsdk-portable), [alex-free's SDL2 for old Macs](https://forums.macrumors.com/threads/2262878/), [libbacktrace](https://github.com/ianlancetaylor/libbacktrace), [Mbed-TLS](https://github.com/Mbed-TLS/mbedtls), [zlib](https://github.com/madler/zlib) and [7-Zip](https://github.com/ip7z/7zip). The mods are their authors' work.

## More games for old Macs

[Quake](https://github.com/matthewdeaves/old-mac-quakespasm), [Quake II](https://github.com/matthewdeaves/old-mac-quake2), [Quake III Arena](https://github.com/matthewdeaves/old-mac-quake3), [Marathon](https://github.com/matthewdeaves/alephone)
