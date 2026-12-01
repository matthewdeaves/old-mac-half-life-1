#!/usr/bin/env python3
"""Verify the x86_64 slices of Mach-O files were built against the 10.10 SDK.

usage: verify-x86-sdk.py [--arch x86_64|i386] [--min 10.6|any] [--min-map TSV] [--sdk 10.10] [--libsystem 1213.0.0]
                         [--no-arc-all | --no-arc FILE ...] ROOT_OR_FILE...

Hard-fails (exit 1) on every x86_64 slice that has no LC_VERSION_MIN_MACOSX /
LC_BUILD_VERSION ("none"), a minos other than --min, an sdk other than --sdk, or
a libSystem current version other than --libsystem. ARC runtime symbols
(objc_retain, objc_release, objc_autorelease, objc_storeStrong, ...) fail any
slice listed in --no-arc, or every slice with --no-arc-all: the private
NSObjCRuntime.h (see scripts/intel-sdk.sh) is only sound for non-ARC code.
Other architectures are not looked at. Prints one TSV row per slice.
"""
import os, struct, sys

CPU_X86_64 = 0x01000007
CPU_I386 = 7
ARCH = "x86_64"   # --arch i386 checks the 32-bit slices instead
ARC = (b"_objc_retain\0", b"_objc_release\0", b"_objc_autorelease\0", b"_objc_storeStrong\0",
       b"_objc_retainAutoreleasedReturnValue\0", b"_objc_autoreleaseReturnValue\0",
       b"_objc_retainAutorelease\0", b"_objc_loadWeak\0", b"_objc_storeWeak\0",
       b"_objc_destroyWeak\0", b"_objc_initWeak\0", b"_objc_copyWeak\0")

def ver(v):
    return "%d.%d" % (v >> 16, (v >> 8) & 0xff) + (".%d" % (v & 0xff) if v & 0xff else "")

def ver3(v):
    """Dylib versions are always major.minor.patch (otool prints 1213.0.0)."""
    return "%d.%d.%d" % (v >> 16, (v >> 8) & 0xff, v & 0xff)

def x86_slice(b):
    """Return (offset, size) of the slice for ARCH, or None."""
    want = CPU_I386 if ARCH == "i386" else CPU_X86_64
    m = struct.unpack_from(">I", b, 0)[0]
    if m in (0xcafebabe, 0xcafebabf):
        n = struct.unpack_from(">I", b, 4)[0]
        w = 20 if m == 0xcafebabe else 32
        for i in range(n):
            if m == 0xcafebabe:
                cpu, _, off, size, _ = struct.unpack_from(">iiIII", b, 8 + i * w)
            else:
                cpu, _, off, size, _ = struct.unpack_from(">iiQQI", b, 8 + i * w)
            if (cpu & 0xffffffff) == want:
                return off, size
        return None
    if struct.unpack_from("<I", b, 0)[0] in (0xfeedface, 0xfeedfacf) and struct.unpack_from("<i", b, 4)[0] & 0xffffffff == want:
        return 0, len(b)
    return None

def inspect(path):
    b = open(path, "rb").read()
    s = x86_slice(b)
    if not s:
        return None
    off, size = s
    ncmds = struct.unpack_from("<I", b, off + 16)[0]
    p = off + (28 if ARCH == "i386" else 32)
    minos = sdk = None
    libsys = None
    for _ in range(ncmds):
        cmd, csz = struct.unpack_from("<II", b, p)
        if cmd == 0x24:
            v, sd = struct.unpack_from("<II", b, p + 8); minos, sdk = ver(v), ver(sd)
        elif cmd == 0x32:
            _, v, sd = struct.unpack_from("<III", b, p + 8); minos, sdk = ver(v), ver(sd)
        elif cmd in (0xc, 0x8000001c, 0x18, 0x1f):  # LOAD_DYLIB, LOAD_WEAK_DYLIB...
            nameoff, _, cur, _ = struct.unpack_from("<IIII", b, p + 8)
            name = b[p + nameoff:p + csz].split(b"\0")[0].decode("latin1")
            if name.endswith("libSystem.B.dylib"):
                libsys = ver3(cur)
        p += csz
    arc = [a[:-1].decode() for a in ARC if a in b[off:off + size]]
    return minos, sdk, libsys, arc

def main(argv):
    global ARCH
    opt = {"--min": "10.6", "--sdk": "10.10", "--libsystem": "1213.0.0", "--arch": "x86_64"}
    noarc, noarc_all, roots, minmap = set(), False, [], {}
    i = 0
    while i < len(argv):
        a = argv[i]
        if a in opt: opt[a] = argv[i + 1]; i += 2
        elif a == "--min-map":   # TSV path<TAB>minos: per-file floor ("any" for --min means: only with a map or print)
            for ln in open(argv[i + 1]):
                f = ln.rstrip("\n").split("\t")
                if len(f) >= 2: minmap[f[0]] = f[1]
            i += 2
        elif a == "--no-arc-all": noarc_all = True; i += 1
        elif a == "--no-arc": noarc.add(os.path.abspath(argv[i + 1])); i += 2
        else: roots.append(a); i += 1
    ARCH = opt["--arch"]
    files = []
    for r in roots:
        if os.path.isdir(r):
            for d, _, fs in os.walk(r):
                files += [os.path.join(d, f) for f in fs if not os.path.islink(os.path.join(d, f))]
        else:
            files.append(r)
    bad = n = 0
    for f in sorted(files):
        try:
            res = inspect(f)
        except (OSError, struct.error):
            continue
        if res is None:
            continue
        n += 1
        minos, sdk, libsys, arc = res
        why = []
        if minos is None: why.append("none")
        else:
            want_min = minmap.get(os.path.relpath(f, roots[0]) if os.path.isdir(roots[0]) else f, opt["--min"]) if minmap else opt["--min"]
            if opt["--min"] != "any" and minos != want_min: why.append("minos %s != %s" % (minos, want_min))
        if minos is not None and sdk != opt["--sdk"]: why.append("sdk %s != %s" % (sdk, opt["--sdk"]))
        if libsys != opt["--libsystem"]: why.append("libSystem %s != %s" % (libsys, opt["--libsystem"]))
        if arc and (noarc_all or os.path.abspath(f) in noarc): why.append("ARC symbols: " + ",".join(arc))
        print("\t".join([f, ARCH, minos or "none", sdk or "-", libsys or "-", ",".join(arc) or "-", "FAIL: " + "; ".join(why) if why else "ok"]))
        bad += bool(why)
    print("# %d %s slices checked, %d failed" % (n, ARCH, bad), file=sys.stderr)
    return 1 if bad or n == 0 else 0

if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
