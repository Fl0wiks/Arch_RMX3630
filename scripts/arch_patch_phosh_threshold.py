#!/usr/bin/env python3
"""Lower Phosh home bar drag threshold from 0.3 to 0.15 in the phosh binary.

Phosh compiles PHOSH_HOME_DRAG_THRESHOLD (0.3) as:
    mov  xN, #0x3333333333333333
    movk xN, #0x3fd3, lsl #48
    fmov d0, xN
Patch the movk immediate to 0x3fc3 (0.15). Idempotent.
"""
import struct
import sys
from pathlib import Path

args = [a for a in sys.argv[1:] if not a.startswith("--")]
check_only = "--check" in sys.argv
path = Path(args[0] if args else "/usr/lib/phosh/phosh")
data = bytearray(path.read_bytes())

MOV_PAT = 0xFFFFFFE0
MOV_VAL = 0xB200E7E0   # mov xN, #0x3333333333333333
MOVK_PAT = 0xFFFFFFE0
MOVK_VAL = 0xF2E7FA60  # movk xN, #0x3fd3, lsl #48 (0.3)
NEW_MOVK = 0xF2E7F860  # movk xN, #0x3fc3, lsl #48 (0.15)

patched = []
already = 0
words = len(data) // 4
for i in range(words):
    off = i * 4
    w = struct.unpack_from("<I", data, off)[0]
    if (w & MOVK_PAT) == NEW_MOVK:
        reg = w & 0x1F
        for j in range(max(0, i - 16), i):
            pw = struct.unpack_from("<I", data, j * 4)[0]
            if (pw & MOV_PAT) == MOV_VAL and (pw & 0x1F) == reg:
                already += 1
                break
        continue
    if (w & MOVK_PAT) != MOVK_VAL:
        continue
    reg = w & 0x1F
    found = False
    for j in range(max(0, i - 16), i):
        pw = struct.unpack_from("<I", data, j * 4)[0]
        if (pw & MOV_PAT) == MOV_VAL and (pw & 0x1F) == reg:
            found = True
            break
    if not found:
        continue
    new_w = (w & ~0x03FFE0) | (0x3FC3 << 5)
    assert (new_w & MOVK_PAT) == NEW_MOVK, hex(new_w)
    struct.pack_into("<I", data, off, new_w)
    patched.append(hex(off))

if patched:
    print(f"{path}: patched {len(patched)} threshold immediate(s): {', '.join(patched)}")
    if not check_only:
        tmp = path.with_name(path.name + ".new")
        tmp.write_bytes(data)
        tmp.chmod(path.stat().st_mode & 0o7777)
        tmp.replace(path)
elif already:
    print(f"{path}: already patched ({already} threshold immediate(s))")
else:
    print(f"{path}: threshold immediates not found", file=sys.stderr)
    sys.exit(1)
