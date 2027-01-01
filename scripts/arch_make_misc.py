#!/usr/bin/env python3
"""Create a 512 KiB RMX3630 misc image that persistently selects slot A.

The MediaTek boot control block lives at offset 0x800 of the misc partition:
  [0:4]   suffix (e.g. b"_a\\0\\0")
  [4:8]   magic b"BCAB"
  [8]     version (1)
  [9]     nb_slot in low 3 bits (2)
  [12]    slot A flags: priority (bits 0-3), tries (bits 4-6), successful (bit 7)
  [13]    slot A extra: verity_corrupted (bit 0)
  [14]    slot B flags
  [15]    slot B extra
  [28:32] CRC32 of bytes [0:28]
"""

from __future__ import annotations

import argparse
import hashlib
import struct
import zlib
from pathlib import Path

SIZE = 512 * 1024
OFFSET = 0x800


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("output", type=Path)
    args = parser.parse_args()

    block = bytearray(32)
    block[0:4] = b"_a\x00\x00"
    block[4:8] = b"BCAB"
    block[8] = 1
    block[9] = 2
    block[12] = 0xFF  # A: priority 15, tries 7, successful
    block[13] = 0x00
    block[14] = 0xFE  # B: priority 14, tries 7, successful rescue
    block[15] = 0x00
    crc = zlib.crc32(block[:28]) & 0xFFFFFFFF
    struct.pack_into("<I", block, 28, crc)

    image = bytearray(SIZE)
    image[OFFSET : OFFSET + 32] = block

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_bytes(image)
    print(f"misc image: {args.output} ({len(image)} bytes)")
    print(f"slot A: priority={block[12] & 0x0F}, tries={(block[12] >> 4) & 0x07}, successful={(block[12] >> 7) & 0x01}")
    print(f"slot B: priority={block[14] & 0x0F}, tries={(block[14] >> 4) & 0x07}, successful={(block[14] >> 7) & 0x01}")
    print(f"CRC: 0x{crc:08X}")
    print(f"SHA256: {hashlib.sha256(image).hexdigest()}")


if __name__ == "__main__":
    main()
