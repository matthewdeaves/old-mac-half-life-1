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
   Half-Life to ~/Half-Life, your home folder, and clears the two things
   recent macOS does to an unsigned app before it can be double-clicked (see
   MODERN macOS below). On Panther, Tiger or Leopard this step still works,
   it just has nothing to clear.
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
# Run this once if Half-Life won't open, or before you play for the first
# time on a Mac running Sequoia or newer.
set +e
HERE="$(cd -P "$(dirname "$0")" && pwd -P)"
TARGET="$HOME/Half-Life"

echo "Half-Life fixer"
echo "==============="
echo

# Three separate things here, not one, each with its own date - checked
# against multiple independent sources rather than trusted from memory, after
# two sibling ports' READMEs turned out to have this wrong in two different
# directions (one dated it to Lion 10.7.3, one to Sierra 10.12):
#   1. The quarantine attribute itself (com.apple.quarantine, the "are you
#      sure you want to open this application downloaded from the Internet"
#      dialog) - Leopard, 10.5, Darwin 9. Tiger (10.4) added the underlying
#      extended-attribute filesystem support this needs, but nothing used it
#      yet, so Tiger itself has none of this.
#   2. Gatekeeper's code-signature enforcement (actually BLOCKING an
#      unsigned/unnotarized app, not just a dismissable warning) - previewed
#      in Lion 10.7.3, shipped generally in 10.7.5, and made the DEFAULT
#      behaviour only in Mountain Lion, 10.8.
#   3. App Translocation (a quarantined app silently runs from a random
#      hidden path instead of where it was launched from, which breaks
#      anything using a relative/nearby path to find its own data) - a much
#      later, different mechanism, Sierra 10.12.
# What this tool actually needs to know is just #1: Step 3 below exists to
# clear the quarantine flag, and #2 and #3 are both consequences of that same
# flag being set, so clearing it early covers both regardless of which one
# would have bitten on a given macOS. So Panther and Tiger (10.3/10.4, Darwin
# 7/8) are the only OSes with NOTHING here to fix, at all. Leopard and Snow
# Leopard DO carry the quarantine flag and its warning dialog, so they still
# get Step 3 below, even though neither has Gatekeeper's hard block or App
# Translocation - clearing it there has never been strictly necessary, only
# ever a courtesy against a dismissable prompt.
# Darwin major, not `sw_vers`: this is already how the rest of this project
# gates old-macOS behaviour.
OLD_MACOS=0
DARWIN_MAJOR="$(uname -r 2>/dev/null | cut -d. -f1)"
case "$DARWIN_MAJOR" in
	''|*[!0-9]*) ;;                                    # unknown uname - assume modern, run every step
	*) [ "$DARWIN_MAJOR" -lt 9 ] && OLD_MACOS=1 ;;
esac

# Step 1: get off the disk image, if that is where this is running from.
# Same detection as the game's own launcher (Contents/MacOS/xash3d): a
# read-only volume cannot take the write-test file at all.
ON_DMG=0
if ! touch "$HERE/.hlfixtest" 2>/dev/null; then
	ON_DMG=1
else
	rm -f "$HERE/.hlfixtest"
fi

if [ "$ON_DMG" = 1 ]; then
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
	if [ ! -d "$HERE/valve" ]; then
		echo "Your own Half-Life \"valve\" folder is not here yet. Copy it in"
		echo "beside Half-Life.app at:"
		echo "    $TARGET"
		echo "before you launch the game."
		echo
	fi
	if [ "$OLD_MACOS" = 1 ]; then
		echo "This Mac's macOS predates the app-quarantine system entirely, so"
		echo "there is nothing else for this tool to do - just double-click"
		echo "Half-Life.app from here."
		echo
	fi
elif [ "$OLD_MACOS" = 1 ]; then
	echo "This Mac is running an older macOS with no app-quarantine system at"
	echo "all (added in a later version of macOS) - there is nothing for this"
	echo "tool to fix here."
	echo
else
	# Step 2: already off the image. Is it somewhere recent macOS silently
	# blocks an unsigned app's saves and settings writes (no prompt, no
	# error until the app's own check catches it)?
	case "$HERE" in
		"$HOME/Desktop"|"$HOME/Desktop"/*|"$HOME/Documents"|"$HOME/Documents"/*|"$HOME/Downloads"|"$HOME/Downloads"/*)
			if [ "$HERE" = "$TARGET" ]; then
				: # already the target
			elif [ -e "$TARGET" ]; then
				echo "This folder is inside Desktop, Documents or Downloads, which recent"
				echo "macOS blocks an unsigned app from writing to - but $TARGET"
				echo "already exists, so this cannot move it there for you."
				echo "Move this folder to your home folder or /Applications by hand,"
				echo "then run this again."
				echo
			else
				echo "This folder is inside Desktop, Documents or Downloads. Recent macOS"
				echo "silently blocks an unsigned app's saves and settings there, so"
				echo "moving the whole folder to:"
				echo "    $TARGET"
				echo
				mv "$HERE" "$TARGET" && HERE="$TARGET" && echo "  moved."
				echo
			fi
			;;
		*)
			echo "Location looks fine: $HERE"
			echo
			;;
	esac
fi

# Step 3: clear Gatekeeper quarantine on every bundle here, and re-register
# each with LaunchServices. Same approach as scripts/clear-launch-quarantine.sh
# (this repo's canonical primitive, synced from old-mac-build-host): verify by
# `xattr -l`'s actual output rather than trust any removal command's exit code
# (measured 2026-08-28: modern `xattr -dr` exits 0 whether or not the flag was
# ever there, and Leopard/PPC's `-p` exits 0 for a flag that is NOT present),
# and fall back to a manual per-file walk since `-dr` itself does not exist on
# every xattr this ships for (Leopard prints usage and exits 64). Clearing the
# flag before the app is ever launched is also what keeps an unsigned app out
# of App Translocation - a translocated app runs from a hidden randomized
# path, which would read as "somewhere else entirely" to Step 2 above, no
# matter how correct that step's own logic is.
#
# Skipped on OLD_MACOS: the message already printed above covers this case,
# and Panther/Tiger/Leopard/Snow Leopard's own xattr (where it exists at all)
# has nothing to find here - running the loop would only silently report "no
# quarantine flag" for a reason the player was never told, which is the exact
# thing this whole check exists to stop doing.
if [ "$OLD_MACOS" = 1 ]; then
	:
else
LSREGISTER=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
echo "Clearing quarantine..."
for app in "$HERE/Half-Life.app" "$HERE/Half-Life Mods.app" "$HERE/Half-Life System Report.app"; do
	[ -d "$app" ] || continue
	had=0
	xattr -l "$app" 2>/dev/null | grep -q '^com\.apple\.quarantine:' && had=1
	xattr -dr com.apple.quarantine "$app" >/dev/null 2>&1 || true
	find "$app" 2>/dev/null | while IFS= read -r f; do
		xattr -d com.apple.quarantine "$f" >/dev/null 2>&1 || true
	done
	if xattr -l "$app" 2>/dev/null | grep -q '^com\.apple\.quarantine:'; then
		echo "  $(basename "$app"): quarantine flag survived, please report this"
	elif [ "$had" = 1 ]; then
		echo "  $(basename "$app"): cleared"
	else
		echo "  $(basename "$app"): no quarantine flag"
	fi
	[ -x "$LSREGISTER" ] && "$LSREGISTER" -f "$app" >/dev/null 2>&1
done
fi

echo
echo "Done. Half-Life is at:"
echo "    $HERE"
echo
echo "Double-click Half-Life.app from there to play."
echo
read -p "Press Return to close this window..." _
FIXEOF
chmod +x "$IMG/Fix Launch Problems.command"
