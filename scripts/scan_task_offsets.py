#!/usr/bin/env python3
"""Scan a kernel ELF for direct accesses to task_struct ABI reserve slot offsets."""
import struct
import subprocess
import bisect
import sys


def load_symbols(path):
    out = subprocess.check_output(["nm", path], text=True, errors="replace")
    syms = []
    for line in out.splitlines():
        parts = line.split()
        if len(parts) >= 3:
            try:
                addr = int(parts[0], 16)
            except ValueError:
                continue
            syms.append((addr, parts[2]))
    syms.sort()
    return syms


def scan(elf, sec_off, sec_vaddr, sec_size, label, targets):
    data = open(elf, "rb").read()[sec_off:sec_off + sec_size]
    syms = load_symbols(elf)
    addrs = [s[0] for s in syms]
    hits = {}
    for i in range(0, len(data) - 4, 4):
        w = struct.unpack_from("<I", data, i)[0]
        op = w & 0xFFC00000
        desc = None
        if op in (0xF9400000, 0xF9000000, 0xB9400000, 0xB9000000, 0xB9800000):
            imm12 = (w >> 10) & 0xFFF
            scale = 4 if op in (0xB9400000, 0xB9000000, 0xB9800000) else 8
            off = imm12 * scale
            if off in targets:
                kind = "LDR" if op in (0xF9400000, 0xB9400000, 0xB9800000) else "STR"
                desc = "%s off=%d" % (kind, off)
        elif op in (0x39400000, 0x39000000, 0x79400000, 0x79000000, 0x39800000, 0x79800000):
            imm12 = (w >> 10) & 0xFFF
            scale = 2 if op in (0x79400000, 0x79000000, 0x79800000) else 1
            off = imm12 * scale
            if off in targets:
                desc = "LD/STB/H off=%d" % off
        elif (w & 0xFF800000) in (0x91000000, 0xD1000000):
            imm12 = (w >> 10) & 0xFFF
            if imm12 in targets:
                kind = "ADD" if (w & 0xFF800000) == 0x91000000 else "SUB"
                desc = "%s imm=%d" % (kind, imm12)
        if desc:
            va = sec_vaddr + i
            idx = bisect.bisect_right(addrs, va) - 1
            fn = syms[idx][1] if idx >= 0 else "?"
            hits.setdefault((fn, desc), []).append(va)
    print("=== %s: %d distinct (func, op) hits ===" % (label, len(hits)))
    for (fn, desc), vas in sorted(hits.items()):
        print("%-45s %-20s x%d @ %s" % (fn, desc, len(vas), hex(vas[0])))


if __name__ == "__main__":
    elf = sys.argv[1]
    sec_off = int(sys.argv[2], 0)
    sec_vaddr = int(sys.argv[3], 0)
    sec_size = int(sys.argv[4], 0)
    label = sys.argv[5]
    targets = {int(x) for x in sys.argv[6:]}
    scan(elf, sec_off, sec_vaddr, sec_size, label, targets)
