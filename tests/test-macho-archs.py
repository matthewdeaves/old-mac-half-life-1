#!/usr/bin/env python3
"""scripts/macho-archs.py names the slice of a thin Mach-O and of a fat one."""
import os
import struct
import subprocess
import sys
import tempfile

SCRIPT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "scripts", "macho-archs.py")


def run(data):
    with tempfile.NamedTemporaryFile(delete=False) as f:
        f.write(data)
    try:
        r = subprocess.run([sys.executable, "-I", SCRIPT, f.name], capture_output=True, text=True)
        return r.returncode, r.stdout.strip()
    finally:
        os.unlink(f.name)


fails = 0


def check(label, got, want):
    global fails
    ok = got == want
    fails += not ok
    print("%s %s" % ("ok  " if ok else "FAIL", label), "" if ok else "got %r want %r" % (got, want))


# thin little-endian x86_64 and arm64, thin big-endian ppc750
check("thin x86_64", run(struct.pack("<Iii", 0xFEEDFACF, 0x01000007, 3) + b"\0" * 20), (0, "x86_64"))
check("thin arm64", run(struct.pack("<Iii", 0xFEEDFACF, 0x0100000C, 0) + b"\0" * 20), (0, "arm64"))
check("thin ppc750", run(struct.pack(">Iii", 0xFEEDFACE, 18, 9) + b"\0" * 20), (0, "ppc750"))
fat = struct.pack(">II", 0xCAFEBABE, 2) + struct.pack(">iiIII", 18, 9, 0, 0, 0) + struct.pack(">iiIII", 7, 3, 0, 0, 0)
check("fat ppc750 + i386", run(fat), (0, "ppc750 i386"))
check("not Mach-O", run(b"hello world, not a macho")[0], 1)
sys.exit(fails)
