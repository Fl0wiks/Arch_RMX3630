#!/usr/bin/env bash
set -euo pipefail
B="$HOME/rmx3630-build"
STOCK="/mnt/a/LinuxRMX3630/stock-boot.img"
DIAG="$B/diag"
rm -rf "$DIAG"; mkdir -p "$DIAG"
# extract stock kernel.raw (gzip) and decompress to stock-Image
python3 - "$STOCK" "$DIAG/stock-kernel.raw" "$DIAG/stock-Image" <<'PY'
import struct, sys, gzip
d = open(sys.argv[1], 'rb').read()
ks = struct.unpack_from('<I', d, 8)[0]
raw = d[4096:4096+ks]
open(sys.argv[2], 'wb').write(raw)
open(sys.argv[3], 'wb').write(gzip.decompress(raw))
PY
# stock kernel + stock ramdisk, our repack method (test-key AVB, sig=4096)
python3 /mnt/a/LinuxRMX3630/scripts/repack_boot.py "$STOCK" "$DIAG/stock-Image" "$DIAG/stock-repack" \
  "$B/tools/avb/avbtool.py" "$B/tools/mkbootimg/tests/data/testkey_rsa2048.pem" >/dev/null
mv "$DIAG/stock-repack/boot.img" "$DIAG/boot-stock-repack.img"
# baseline kernel (stock config, no DroidSpaces changes) + stock ramdisk
python3 /mnt/a/LinuxRMX3630/scripts/repack_boot.py "$STOCK" "$B/out-baseline/arch/arm64/boot/Image" "$DIAG/baseline" \
  "$B/tools/avb/avbtool.py" "$B/tools/mkbootimg/tests/data/testkey_rsa2048.pem" >/dev/null
mv "$DIAG/baseline/boot.img" "$DIAG/boot-baseline.img"
rm -rf "$DIAG/stock-repack" "$DIAG/baseline" "$DIAG/stock-Image"
(cd "$DIAG" && sha256sum *.img > SHA256SUMS)
ls -la "$DIAG"
cat "$DIAG/SHA256SUMS"
