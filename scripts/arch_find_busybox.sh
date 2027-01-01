#!/usr/bin/env bash
set -uo pipefail
echo "=== search existing busybox/apk ==="
find "$HOME" /mnt/a -maxdepth 5 \( -name 'apk.static' -o -name 'busybox.static' -o -name 'busybox' \) -type f 2>/dev/null | head -20
echo "=== alpine cdn connectivity ==="
curl -sS -I --max-time 15 https://dl-cdn.alpinelinux.org/alpine/v3.22/main/aarch64/APKINDEX.tar.gz 2>&1 | head -5
echo "=== unpack alpine test boot ==="
B="$HOME/rmx3630-arch/work/alpine-test-boot"
rm -rf "$B"; mkdir -p "$B"
python3 "$HOME/rmx3630-build/tools/mkbootimg/unpack_bootimg.py" --boot_img /mnt/a/rmx3630_work/PostMarketOS/out/rmx3630-alpine-test-boot.img --out "$B" 2>&1 | tail -5
ls -la "$B"
mkdir -p "$B/root"
lz4 -d -c "$B/ramdisk" | (cd "$B/root" && cpio -idmu --no-absolute-filenames 2>/dev/null)
ls -la "$B/root" "$B/root/bin" 2>/dev/null | head -40
file "$B/root/bin/busybox" 2>/dev/null
ls "$B/root/lib" 2>/dev/null | head
