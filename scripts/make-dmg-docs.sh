#!/usr/bin/env bash
# Sourced by make-dmg.sh: writes the prose file the image carries, README.txt,
# into $IMG. Split out because it is about 160 lines of text that change with
# the release notes, not with the packaging steps; it uses the caller's $IMG,
# $VERSION and build-id variables.

# ---- user-facing README inside the image ------------------------------------
cat > "$IMG/README.txt" <<EOF
Half-Life - Old-Mac universal build ($VERSION)
==============================================

Half-Life 1 on the open-source Xash3D FWGS engine, as ONE universal app for
PowerPC, Intel and Apple Silicon Macs. The right code slice (PowerPC G3,
PowerPC G4/G5, 32-bit Intel, 64-bit Intel or Apple Silicon) and the right
renderer + display mode are chosen automatically at launch.

CHECK YOUR MAC IS COVERED
-------------------------
The app carries one code slice per CPU family, and macOS picks by CPU alone -
it ignores the OS version. So an unsupported combination does NOT fall back to
a slice that would have worked; it just fails to launch. Check this table:

    G3  (PowerPC 750)              10.3.9 Panther, 10.4 Tiger or 10.5 Leopard
    G4  (PowerPC 7400/7450)        10.3.9 Panther, 10.4 Tiger or 10.5 Leopard
    G5  (PowerPC 970)              10.3.9 Panther, 10.4 Tiger or 10.5 Leopard
    Intel, 32-bit (Core Solo/Duo)  10.6 Snow Leopard
    Intel, 64-bit                  10.6.8 Snow Leopard or newer
    Apple Silicon                  macOS 11 or newer, native arm64

Every PowerPC slice is built for 10.3.9, so any PowerPC Mac from Panther up
should run this. Confirmed here on a G3 under 10.3.9 and 10.4, a G4 under
10.4, G5s under 10.3.9, 10.4 and 10.5, Intel minis under 10.6.8 and 10.7, and
an M5 under macOS 26. The other combinations are untested only because there
is no machine set up that way, and a report either way is useful - see below.

One honest gap: the 32-bit Intel slice has not yet been run on a real Core
Solo or Core Duo Mac, only proven loadable on 64-bit machines. If you have a
2006 Mac mini, iMac, MacBook or MacBook Pro, your report is especially useful.

This is a Mac OS X / macOS build and is NOT for Mac OS 9 / Classic.

YOU NEED YOUR OWN COPY OF HALF-LIFE
-----------------------------------
This image ships the engine and the recompiled Mac game code, but NOT Half-Life's
game data (maps, models, sounds, textures) - that is Valve's. Supply it from your
own retail copy (Steam or disc); the folder tested against is the "valve" folder
from the Game of the Year edition, and a Steam install's works the same way.

There is deliberately NO "valve" folder on this image. Everything we built lives
inside Half-Life.app, so yours stays yours: drop it in untouched, with nothing to
merge and nothing of ours to overwrite by accident.

INSTALL
-------
1. Drag the "Half-Life" folder from this disk image to your Applications
   folder. (Not Desktop, Documents or Downloads: recent macOS silently blocks
   an app writing there.)
2. Put your own "valve" folder in /Applications/Half-Life, right beside
   Half-Life.app (there is a note there; copy the whole folder from your
   retail copy, unmodified). It should contain at least:
       valve/pak0.pak
       valve/liblist.gam
       valve/*.wad   (halflife.wad, decals.wad, liquids.wad, xeno.wad, ...)
       valve/maps/  valve/models/  valve/sound/  valve/sprites/  valve/gfx/
3. Double-click Half-Life.app.

Final layout:
   /Applications/Half-Life/Half-Life.app     (ours: engine + Mac game code inside)
   /Applications/Half-Life/valve/            (yours: retail game data, untouched)

The default controls are listed in CONTROLS.txt in the same folder.

DISPLAY
-------
Fullscreen at your desktop resolution; a G3 starts at 800x600.

Your saves and settings are written into your valve folder as you play. The app
itself is never written to, so you can replace it with a newer version at any
time without losing anything.

MODS (Blue Shift, Opposing Force, They Hunger, and 22 more)
-----------------------------------------------------------
If "Half-Life Mods.app" is on this disk image, copy it into the same folder as
Half-Life.app and run it. It installs any of 25 Half-Life mods so they appear in
the game's Custom Game menu, on PowerPC and Intel alike.

It ships the recompiled PowerPC + Intel game code for every mod. What it does
NOT ship is the mods themselves: it fetches each one from that mod's own public
release, checks it against a known checksum and unpacks it for you. Budget
roughly 6 GB of free space for a full install. It needs 256 MB of memory and
says so if the machine has less.

18 of the 25 download automatically. The other seven do not, and the app names
each one and says why:
  - Blue Shift, Opposing Force and Deathmatch Classic are Valve products you
    buy, not free mods, so nothing here will ever download them. If you own them
    and their folders are already beside Half-Life.app, the installer adds the
    Mac game code and they work like the rest.
  - Four more are published only as Windows installer programs that no Mac tool
    can open. Unpack those on a PC, put the folder beside Half-Life.app, and run
    the installer again.

Every mod belongs to the people who made it. This project supplies game code and
no content whatsoever.

IF IT DOES NOT LAUNCH, OR YOU HAVE AN UNTESTED MAC
--------------------------------------------------
Run "Half-Life System Report.app" from this disk image. It says what your Mac
is and which slice it would load, and copies that to the clipboard in one press
so you can paste it into a report at:
   https://github.com/matthewdeaves/old-mac-half-life-1/issues

It reads only and sends nothing anywhere. It runs on any PowerPC Mac from
10.3, 32-bit Intel from 10.4, 64-bit Intel from 10.5 and Apple Silicon
natively, so it starts on machines where the game does not.

The tested list above is the hardware available here, not the limit of what can
work. Reports are how that list gets widened, and a report that it simply worked
is as useful as one that it did not.

MODERN macOS (privacy protection)
---------------------------------
Recent macOS (Catalina, 10.15, 2019 and later) silently blocks an app from
writing its saves and settings if it is stored inside Desktop, Documents or
Downloads - no prompt, and Full Disk Access does not help. If you see a dialog
saying macOS is blocking Half-Life, this is why: move the whole Half-Life
folder to your home folder or /Applications and launch it from there.

NOTES
-----
* Hardware OpenGL on every machine, with an automatic software fallback.
* The developer console is available on all machines (open with the ~ key).
* LAN multiplayer works, including across PowerPC and Intel.
* Built with AI assistance (Claude Code), directed and hardware-tested by the author.

MORE OLD-MAC BUILDS
-------------------
If you like this, you may also like my old-Mac universal builds of Quake:
  Quake     (QuakeSpasm) : https://github.com/matthewdeaves/old-mac-quakespasm
  Quake II  (yquake2)    : https://github.com/matthewdeaves/old-mac-quake2
  Quake III (ioquake3)   : https://github.com/matthewdeaves/old-mac-quake3

Project: https://github.com/matthewdeaves/old-mac-half-life-1
EOF
