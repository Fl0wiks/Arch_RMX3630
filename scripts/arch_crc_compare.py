#!/usr/bin/env python3
"""Compare __versions CRCs of stock modules with Module.symvers of a kernel build."""
import struct, sys, subprocess, re

def elf_sections(data):
    section_offset = struct.unpack_from("<Q", data, 0x28)[0]
    section_size = struct.unpack_from("<H", data, 0x3A)[0]
    section_count = struct.unpack_from("<H", data, 0x3C)[0]
    names_index = struct.unpack_from("<H", data, 0x3E)[0]
    def sh(i):
        off = section_offset + i * section_size
        name_off = struct.unpack_from("<I", data, off)[0]
        file_off = struct.unpack_from("<Q", data, off + 0x18)[0]
        file_size = struct.unpack_from("<Q", data, off + 0x20)[0]
        return name_off, file_off, file_size
    _, names_off, names_size = sh(names_index)
    names = data[names_off:names_off+names_size]
    out = {}
    for i in range(section_count):
        no, fo, fs = sh(i)
        ne = names.find(b"\0", no)
        out[names[no:ne].decode("ascii")] = (fo, fs)
    return out

def module_versions(path):
    data = open(path, "rb").read()
    secs = elf_sections(data)
    if "__versions" not in secs:
        return {}
    off, size = secs["__versions"]
    res = {}
    for rel in range(0, size, 64):
        crc = struct.unpack_from("<Q", data, off + rel)[0]
        name_start = off + rel + 8
        name_end = data.find(b"\0", name_start, name_start + 56)
        name = data[name_start:name_end].decode("ascii")
        res[name] = crc
    return res

def symvers(path):
    res = {}
    for line in open(path):
        parts = line.split()
        if len(parts) >= 2 and parts[0].startswith("0x"):
            res[parts[1]] = int(parts[0], 16)
    return res

def main():
    symvers_path = sys.argv[1]
    modules = sys.argv[2:]
    sv = symvers(symvers_path)
    for mod in modules:
        vers = module_versions(mod)
        match = mismatch = missing = 0
        mismatches = []
        for name, crc in vers.items():
            if name not in sv:
                missing += 1
            elif sv[name] == crc:
                match += 1
            else:
                mismatch += 1
                mismatches.append((name, crc, sv[name]))
        print(f"{mod}: total={len(vers)} match={match} mismatch={mismatch} missing={missing}")
        for name, a, b in mismatches[:10]:
            print(f"  MISMATCH {name}: module=0x{a:08x} symvers=0x{b:08x}")

if __name__ == "__main__":
    main()
