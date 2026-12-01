#!/bin/bash
# test-make-dmg-flow.sh - scripts/make-dmg.sh end to end in a sandbox: fake hosts
# (ssh/rsync/scp run locally), hdiutil/codesign/PlistBuddy stubs. No hosts.
#   tests/test-make-dmg-flow.sh [make-dmg.sh]   exit status = number of failed checks
set -u
REAL=$(cd "$(dirname "$0")/.." && pwd)
SCRIPT=${1:-$REAL/scripts/make-dmg.sh}
T=$(mktemp -d "${TMPDIR:-/tmp}/make-dmg-flow-test.XXXXXX") || exit 99
trap 'rm -rf "$T"' EXIT
mkdir -p "$T/repo/scripts" "$T/repo/MacOSX" "$T/repo/configs" "$T/bin" "$T/home"
cp "$SCRIPT" "$T/repo/scripts/make-dmg.sh"
for s in build-pins.sh make-dmg-docs.sh; do cp "$REAL/scripts/$s" "$T/repo/scripts/"; done
sed -i "s|/usr/libexec/PlistBuddy|$T/bin/PlistBuddy|g" "$T/repo/scripts/make-dmg.sh"
printf '#!/bin/sh\nexit 0\n' > "$T/repo/scripts/lock-check.sh"
for s in check-controls.sh notary-precheck-dmg.sh; do printf '#!/bin/sh\nexit 0\n' > "$T/repo/scripts/$s"; done
printf '#!/bin/sh\necho "ppc ppc750 ppc7400 i386 x86_64 arm64"\n' > "$T/repo/scripts/macho-archs.py"
echo 9.9 > "$T/repo/VERSION"
for i in Half-Life Half-Life-Mods Half-Life-SysReport; do echo icon > "$T/repo/MacOSX/$i.icns"; done
echo cfg > "$T/repo/configs/userconfig.cfg"; echo cfg > "$T/repo/configs/config.cfg"
# ssh/scp/rsync: drop options, treat "host:path" as a path under $HOME (the fake host's home).
cat > "$T/bin/ssh" <<'STUB'
#!/bin/sh
while [ $# -gt 0 ]; do case "$1" in -o) shift 2 ;; -*) shift ;; *) break ;; esac; done
shift
[ $# -gt 0 ] || exit 0
cd "$HOME" && exec sh -c "$*"
STUB
cat > "$T/bin/rsync" <<'STUB'
#!/bin/sh
while [ $# -gt 0 ]; do case "$1" in -e) shift 2 ;; -*) shift ;; *) break ;; esac; done
src=${1#*:}; dst=${2#*:}
case "$1" in *:*) src="$HOME/$src" ;; esac
mkdir -p "$dst" && cp -R "$src"/. "$dst"/
STUB
cat > "$T/bin/scp" <<'STUB'
#!/bin/sh
[ "$1" = -q ] && shift
src=$1; dst=$2
case "$src" in *:*) src=${src#*:} ;; esac
case "$dst" in *:*) dst=${dst#*:} ;; esac
cp "$src" "$dst"
STUB
cat > "$T/bin/md5" <<'STUB'
#!/bin/sh
printf 'MD5 (%s) = %s\n' "$1" "$(md5sum "$1" | cut -d' ' -f1)"
STUB
cat > "$T/bin/hdiutil" <<'STUB'
#!/bin/sh
case "$1" in
create) while [ $# -gt 0 ]; do case "$1" in -srcfolder) src=$2 ;; esac; last=$1; shift; done
        tar cf "$last" -C "$src" . ;;
attach) while [ $# -gt 0 ]; do img=$1; shift; done   # no -mountpoint: report device + mount point like Tiger
        mp="$img.mnt"; mkdir -p "$mp" && tar xf "$img" -C "$mp" || exit 1
        printf '/dev/disk9\tApple_partition_scheme\t\n/dev/disk9s2\tApple_HFS\t%s\n' "$mp" ;;
esac
exit 0
STUB
printf '#!/bin/sh\nexit 0\n' > "$T/bin/codesign"
cat > "$T/bin/PlistBuddy" <<'STUB'
#!/bin/sh
# kv-file stand-in: "Set :K V", "Add :K string V", "Print :K"; the file is "K V" lines.
shift; cmd=$1; plist=$2
op=${cmd%% *}; rest=${cmd#* }; key=${rest%% *}; key=${key#:}; val=${rest#* }
case "$op" in
Print) grep "^$key " "$plist" | cut -d' ' -f2- | grep . ;;
Set) grep -q "^$key " "$plist" || exit 1
     grep -v "^$key " "$plist" > "$plist.n"; echo "$key $val" >> "$plist.n"; mv "$plist.n" "$plist" ;;
Add) val=${val#string }; echo "$key $val" >> "$plist" ;;
esac
STUB
chmod +x "$T/bin/"* "$T/repo/scripts/"*
# The fake build host's home: three bundles, the mod installer with one mod.
. "$T/repo/scripts/build-pins.sh"
H="$T/home/oldmac/dist"; A="$H/universal-app/Half-Life.app"
V="$A/Contents/Resources/Half-Life/valve"
mkdir -p "$A/Contents/MacOS" "$V/cl_dlls" "$V/dlls"
for f in xash3d xash3d.bin libxash.dylib libref_gl.dylib libref_soft.dylib libmenu.dylib \
         filesystem_stdio.dylib libSDL2-2.0.0.dylib; do echo "$f" > "$A/Contents/MacOS/$f"; done
echo 'exec xash3d.bin -console' > "$A/Contents/MacOS/xash3d"
for f in cl_dlls/client_ppc cl_dlls/client_amd64 cl_dlls/client cl_dlls/client_arm64 \
         dlls/hl_ppc dlls/hl_amd64 dlls/hl dlls/hl_arm64; do echo "$f" > "$V/$f.dylib"; done
echo "$PIN_ENGINE_COMMIT" > "$A/Contents/Resources/BUILD-STAMP"
touch "$A/Contents/Info.plist"
M="$H/Half-Life Mods.app"; mkdir -p "$M/Contents/MacOS" "$M/Contents/Resources/mods/foo"
echo m > "$M/Contents/MacOS/HalfLifeMods"; touch "$M/Contents/Info.plist"
echo s > "$M/Contents/Resources/mods/foo/server.dylib"; echo c > "$M/Contents/Resources/mods/foo/client.dylib"
S="$H/Half-Life System Report.app"; mkdir -p "$S/Contents/MacOS" "$S/Contents/Resources"
echo r > "$S/Contents/MacOS/HalfLifeSystemReport"; touch "$S/Contents/Info.plist"
fail=0
ok () { if [ "$2" = 0 ]; then echo "ok   $1"; else echo "FAIL $1"; fail=$((fail + 1)); fi; }
export HOME="$T/home" PATH="$T/bin:$PATH" SRC_HOST=fakebuild DMG_HOST=fakedmg BENCH_NO_LOCK=1 SRC_APP=oldmac/dist/universal-app/Half-Life.app
out=$("$T/repo/scripts/make-dmg.sh" v9.9 2>&1); rc=$?
if [ "$rc" = 0 ]; then r=0; else r=1; fi
ok "make-dmg: full run exits 0" $r
[ "$rc" = 0 ] || echo "$out" | tail -15
DMG="$T/repo/dist/Half-Life-OldMac-v9.9.dmg"
if [ -s "$DMG" ]; then r=0; else r=1; fi
ok "make-dmg: writes dist/Half-Life-OldMac-v9.9.dmg" $r
case "$out" in *"verified: engine + game code inside the DMG match source"*) r=0 ;; *) r=1 ;; esac
ok "make-dmg: byte-for-byte verify passed" $r
case "$out" in *"signatures verified on all three bundles"*) r=0 ;; *) r=1 ;; esac
ok "make-dmg: signing phase ran" $r
case "$out" in *"mod builds bundled and arch-checked: 1"*) r=0 ;; *) r=1 ;; esac
ok "make-dmg: mod dylibs arch-checked" $r
tar tf "$DMG" | grep -q 'Half-Life Mods.app/Contents/Resources/mods/foo/client.dylib'; ok "make-dmg: image holds the mod dylib" $?
tar tf "$DMG" | grep -q 'README.txt'; ok "make-dmg: image holds README.txt" $?
# A stale app (stamp differs from the pin) must refuse before any image exists.
echo stale > "$A/Contents/Resources/BUILD-STAMP"; rm -f "$DMG"
out=$("$T/repo/scripts/make-dmg.sh" v9.9 2>&1); rc=$?
if [ "$rc" != 0 ] && [ ! -e "$DMG" ]; then r=0; else r=1; fi
ok "make-dmg: refuses a stale BUILD-STAMP" $r
exit $fail
