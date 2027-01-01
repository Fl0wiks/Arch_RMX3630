#!/usr/bin/env bash
set -euo pipefail
B="$HOME/rmx3630-build"
OUT="$B/out-droidspaces"
DIST="$B/dist"
STOCK="/mnt/c/Users/ssbul/.capy/files/file_01MAVMZM4F0W36KNRV27FM1QVY/boot.img"
rm -rf "$DIST"
mkdir -p "$DIST"
python3 /mnt/a/LinuxRMX3630/scripts/repack_boot.py \
  "$STOCK" \
  "$OUT/arch/arm64/boot/Image" \
  "$DIST" \
  "$B/tools/avb/avbtool.py" \
  "$B/tools/mkbootimg/tests/data/testkey_rsa2048.pem"
cp "$OUT/arch/arm64/boot/Image" "$DIST/Image"
cp "$OUT/System.map" "$DIST/System.map"
cp "$OUT/Module.symvers" "$DIST/Module.symvers"
cp "$OUT/.config" "$DIST/kernel.config"
cp "$B/logs/crc-droidspaces.txt" "$DIST/crc-report.txt"
cp "$B/logs/qemu-test.log" "$DIST/qemu-test.log" 2>/dev/null || cp "$B/qemu-test/qemu.log" "$DIST/qemu-test.log"
ls -la "$DIST"
echo "== avbtool verify =="
python3 "$B/tools/avb/avbtool.py" verify_image --image "$DIST/boot.img" || true
echo "== boot header =="
python3 - "$DIST/boot.img" <<'PY'
import struct, sys
d = open(sys.argv[1], 'rb').read()
ks, rs, osv, hs = struct.unpack_from('<4I', d, 8)
ver = struct.unpack_from('<I', d, 40)[0]
sig = struct.unpack_from('<I', d, 1580)[0]
print('magic', d[:8], 'ksize', ks, 'rsize', rs, 'osver', hex(osv), 'hsize', hs, 'ver', ver, 'sig', sig)
print('kernel head', d[4096:4104].hex())
r0 = 4096 + ((ks + 4095)//4096)*4096
print('ramdisk off', r0, 'head', d[r0:r0+8].hex())
PY
