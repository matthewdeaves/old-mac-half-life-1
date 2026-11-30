#!/usr/bin/env bash
# Sourced by make-dmg.sh: writes the two prose files the image carries, README.txt
# and "Fix Launch Problems.command", into $IMG. Split out because they are about
# 330 lines of text that change with the release notes, not with the packaging
# steps; they use the caller's $IMG, $VERSION and build-id variables.

# ---- user-facing README inside the image ------------------------------------
cat > "$IMG/README.txt" <<EOF
Half-Life - Old-Mac universal build ($VERSION)
==============================================

Half-Life 1 on the open-source Xash3D FWGS engine, as ONE universal app for
PowerPC, Intel and Apple Silicon Macs. The right code slice (PowerPC G3,
PowerPC G4/G5, 32-bit Intel, 64-bit Intel or Apple Silicon) and the right
renderer + display mode are chosen automatically at launch.

FIRST: On macOS 10.12 or newer (including Apple Silicon), if the game cannot
find its data or will not open, run "Fix Launch Problems.command" once. It
clears the quarantine flag macOS puts on downloaded apps, which otherwise runs
the app from a hidden read-only copy where it cannot see your game data.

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
1. Double-click "Fix Launch Problems.command" on this disk image. It copies
   Half-Life to ~/Half-Life, your home folder, and clears the download flag
   macOS puts on an unsigned app (see TROUBLESHOOTING below). On Panther,
   Tiger or Leopard the copy still happens and it tells you there is nothing
   else to clear.
2. Copy your own "valve" folder into ~/Half-Life, beside Half-Life.app,
   whole and unmodified. It should contain at least:
       valve/pak0.pak
       valve/liblist.gam
       valve/*.wad   (halflife.wad, decals.wad, liquids.wad, xeno.wad, ...)
       valve/maps/  valve/models/  valve/sound/  valve/sprites/  valve/gfx/
3. Double-click Half-Life.app.

Doing this by hand instead: copy Half-Life.app into any normal folder (your
home folder or /Applications both work - NOT Desktop, Documents or
Downloads, recent macOS silently blocks an unsigned app writing there, see
MODERN macOS below), put your "valve" folder beside it, then launch it.

Final layout:
   ~/Half-Life/Half-Life.app                 (ours: engine + Mac game code inside)
   ~/Half-Life/valve/                        (yours: retail game data, untouched)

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

TROUBLESHOOTING: Half-Life cannot find its data / Basedir is .../AppTranslocation/...
-------------------------------------------------------------------------------
Only possible on macOS 10.12 Sierra or later. It means Half-Life.app still
carries the quarantine flag from being downloaded, and macOS ran it from a
temporary sandboxed copy instead of its real folder, so it cannot see the
valve folder next to it. Fix: right-click "Fix Launch Problems.command",
choose Open once, then try Half-Life.app again. Or from Terminal, inside the
Half-Life folder:
    xattr -dr com.apple.quarantine .
This only needs doing once per copy of the game.

On Panther, Tiger, Leopard or Lion this cannot happen -- those all predate
App Translocation -- so "Fix Launch Problems.command" is not needed there.
Running it anyway is safe: it checks the OS version itself and tells you so.

MODERN macOS (Gatekeeper and privacy protection)
-------------------------------------------------
The app is unsigned. On recent macOS this causes two separate problems, both
of which "Fix Launch Problems.command" (above, INSTALL step 1) handles for you:

1. Gatekeeper quarantines it, so the very first launch is blocked with a
   warning. (Manual fix: right-click Half-Life.app and choose Open, or run
   xattr -dr com.apple.quarantine on it.)
2. Recent macOS silently blocks an unsigned app from writing its saves and
   settings if it is stored inside Desktop, Documents or Downloads - no
   prompt, and Full Disk Access does not help, because it cannot attach to
   an app with no stable signed identity. If you see a dialog saying macOS
   is blocking Half-Life, this is why: move the whole Half-Life folder to
   your home folder or /Applications and launch it from there.

On Panther or Tiger, neither applies at all: run "Fix Launch Problems.command"
if you like, but there is nothing for it to do, and it will tell you so.
Leopard and Snow Leopard have the older, milder version of problem 1 (a
one-click "are you sure" warning, not a hard block) and not problem 2 at all;
the fixer still clears it for you as a courtesy. Problem 1 gets a real, hard
block starting with Lion (previewed 10.7.3, shipped 10.7.5, default from
Mountain Lion). Problem 2 is Catalina (10.15, 2019) on.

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

# ---- double-click fixer for modern macOS's two unsigned-app frictions -------
# Quarantine and TCC's Desktop/Documents/Downloads write-block used to both be
# manual steps in the README above (right-click Open, or an xattr command
# typed by hand, plus "move the folder yourself" once a player already hit
# the privacy-protection dialog from Contents/MacOS/xash3d). A human is not
# guaranteed to be there to do that - same reasoning as deploy-dmg.sh's own
# quarantine strip, applied to a player's own download instead of a bench
# deploy. A .command file opens in Terminal on double-click, no other click
# needed. Not needed and harmless on Panther/Tiger/Leopard: neither
# restriction exists pre-10.15, so every check below finds nothing to do.
cat > "$IMG/Fix Launch Problems.command" <<'FIXEOF'
#!/bin/bash
# Fix Launch Problems.command - the ONE launch helper for Half-Life.
# Clears the macOS "downloaded from the internet" flag that can make
# Half-Life.app launch cut off from its own data files (App Translocation, see
# the README's TROUBLESHOOTING section). Safe to run more than once; does
# nothing if there is nothing to fix. Same behaviour and wording as
# QuakeSpasm's helper: it fixes the whole folder it sits in, apps, your valve
# folder and everything else.
#
# Run from the disk image it first copies Half-Life to ~/Half-Life, because a
# read-only image cannot hold your game data.
set +e
HERE="$(cd -P "$(dirname "$0")" && pwd -P)"
TARGET="$HOME/Half-Life"

echo "Fixing Half-Life's launch flags..."
echo

# Step 1: get off the disk image, if that is where this is running from.
# A read-only volume cannot take the write-test file at all.
if ! touch "$HERE/.hlfixtest" 2>/dev/null; then
	echo "Running from the disk image. Copying Half-Life to:"
	echo "    $TARGET"
	echo
	mkdir -p "$TARGET"
	for item in "Half-Life.app" "Half-Life Mods.app" "Half-Life System Report.app" "README.txt" "BUILD-INFO.txt"; do
		if [ -e "$HERE/$item" ]; then
			cp -R "$HERE/$item" "$TARGET/" && echo "  copied $item"
		fi
	done
	HERE="$TARGET"
	echo
else
	rm -f "$HERE/.hlfixtest"
fi
cd "$HERE" || exit 1

if [ ! -e "Half-Life.app" ]; then
	echo "Couldn't find Half-Life.app next to this script."
	echo "Keep this file inside the Half-Life folder and try again."
	echo
	printf 'Press Return to close this window...'
	read -r _
	exit 1
fi

# The bug this fixes (App Translocation silently running Half-Life.app from a
# randomized sandbox path, cut off from its own valve/) was introduced in
# macOS 10.12 Sierra. Below that it cannot happen, so say so and stop rather
# than work through steps that would only ever be a no-op.
os_version="$(sw_vers -productVersion 2>/dev/null || echo 0)"
os_major="$(echo "$os_version" | cut -d. -f1)"
os_minor="$(echo "$os_version" | cut -d. -f2)"
needs_fix=1
case "$os_major" in
	''|*[!0-9]*) needs_fix=1 ;;	# couldn't read a version -- don't skip on a guess
	*)
		if [ "$os_major" -lt 10 ]; then
			needs_fix=0
		elif [ "$os_major" -eq 10 ]; then
			case "$os_minor" in
				''|*[!0-9]*) : ;;	# 10 with no readable minor -- don't skip on a guess
				*) [ "$os_minor" -lt 12 ] && needs_fix=0 ;;
			esac
		fi
		;;
esac

if [ "$needs_fix" = 0 ]; then
	echo "This Mac is running macOS $os_version, which is older than macOS 10.12"
	echo "Sierra -- the version that introduced the \"downloaded from the internet\""
	echo "App Translocation behavior this script fixes. It can't happen on this Mac,"
	echo "so there is nothing for this script to do."
	echo
	echo "You don't need this. Just double-click Half-Life.app."
	echo
	printf 'Press Return to close this window...'
	read -r _
	exit 0
fi

# Recent macOS silently blocks an unsigned app's saves and settings inside
# Desktop, Documents or Downloads. Move the folder out if that is where it is.
case "$HERE" in
	"$HOME/Desktop"|"$HOME/Desktop"/*|"$HOME/Documents"|"$HOME/Documents"/*|"$HOME/Downloads"|"$HOME/Downloads"/*)
		if [ "$HERE" != "$TARGET" ] && [ ! -e "$TARGET" ]; then
			echo "This folder is inside Desktop, Documents or Downloads, which recent macOS"
			echo "blocks an unsigned app from writing to. Moving the whole folder to:"
			echo "    $TARGET"
			cd "$HOME" && mv "$HERE" "$TARGET" && HERE="$TARGET" && cd "$HERE" && echo "  moved."
			echo
		else
			echo "This folder is inside Desktop, Documents or Downloads, which recent macOS"
			echo "blocks an unsigned app from writing to. Move it to your home folder or"
			echo "/Applications by hand, then run this again."
			echo
		fi
		;;
esac

TARGET_DIR="."

# Presence check trusted only via -l's printed output: xattr's own exit codes
# lie about presence on more than one xattr build on this fleet.
has_quarantine() { xattr -l "$1" 2>/dev/null | grep -q '^com\.apple\.quarantine:'; }

had_flag=0
find "$TARGET_DIR" 2>/dev/null | while IFS= read -r f; do
	has_quarantine "$f" && echo found
done | grep -q found && had_flag=1

# Fast recursive form first (modern xattr); then a manual walk with
# non-recursive -d per file for xattr builds that have no -r.
xattr -dr com.apple.quarantine "$TARGET_DIR" >/dev/null 2>&1 || true
find "$TARGET_DIR" 2>/dev/null | while IFS= read -r f; do
	xattr -d com.apple.quarantine "$f" >/dev/null 2>&1 || true
done

if [ "$had_flag" = 1 ]; then
	echo "Cleared the download flag."
else
	echo "Nothing to fix -- no download flag was set."
fi

# Force LaunchServices to re-register: a stale registration can make Finder
# open the wrong copy, independent of the quarantine flag.
LSREGISTER=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
if [ -x "$LSREGISTER" ]; then
	find "$TARGET_DIR" -maxdepth 4 -iname "*.app" -print 2>/dev/null | while IFS= read -r a; do
		[ -n "$a" ] || continue
		"$LSREGISTER" -f "$a" >/dev/null 2>&1 || true
	done
fi

if [ ! -f "valve/pak0.pak" ] && [ ! -f "valve/Pak0.pak" ] && [ ! -f "valve/PAK0.PAK" ]; then
	echo
	echo "*** No valve/pak0.pak yet -- Half-Life.app will not find its game data until you add it. ***"
	echo "Put your own Half-Life \"valve\" folder here, beside Half-Life.app:"
	echo "  $(pwd)/valve/pak0.pak"
fi

echo
echo "Done. Close this window, then double-click Half-Life.app again."
echo
printf 'Press Return to close this window...'
read -r _
FIXEOF
chmod +x "$IMG/Fix Launch Problems.command"
