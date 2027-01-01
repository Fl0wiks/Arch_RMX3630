#!/usr/bin/env bash
set -euo pipefail
base="$HOME/rmx3630-arch"
out="$base/out"
tools="$HOME/rmx3630-build/tools"
kernel="$base/stock/boot/kernel"
ramdisk="$base/work/initramfs/initramfs.cpio.lz4"
raw="$out/boot_a-raw.img"
img="$out/boot_a.img"
key="$tools/mkbootimg/tests/data/testkey_rsa2048.pem"
mkdir -p "$out"

# Stock kernel payload is already gzip (LK requires gzip for boot v4).
magic=$(od -An -tx1 -N2 "$kernel" | tr -d ' \n')
if [ "$magic" != "1f8b" ]; then
    echo "Stock kernel is not gzip: $magic" >&2
    exit 2
fi
gzip -t "$kernel"

rm -f "$raw" "$img"
python3 "$tools/mkbootimg/mkbootimg.py" \
    --header_version 4 \
    --os_version 12.0.0 \
    --os_patch_level 2025-01 \
    --kernel "$kernel" \
    --ramdisk "$ramdisk" \
    --cmdline 'rdinit=/init panic=10 loglevel=8 ignore_loglevel printk.devkmsg=on' \
    --gki_signing_algorithm SHA256_RSA2048 \
    --gki_signing_key "$key" \
    --gki_signing_avbtool_path "$tools/avb/avbtool.py" \
    --output "$raw"

raw_size=$(stat -c '%s' "$raw")
if (( raw_size < 4096 || raw_size % 4096 != 0 )); then
    echo "Unexpected raw boot image size: $raw_size" >&2
    exit 3
fi
# Realme's stock boot-v4 header declares a 4096-byte boot_signature section,
# but the section itself is all zeroes.  Replace the temporary GKI test
# signature with the exact stock representation.
dd if=/dev/zero of="$raw" bs=4096 count=1 seek=$((raw_size / 4096 - 1)) conv=notrunc status=none

partition_size=$((64 * 1024 * 1024))
if (( raw_size > partition_size )); then
    echo "Boot image is too large: $raw_size > $partition_size" >&2
    exit 3
fi

cp -- "$raw" "$img"
python3 "$tools/avb/avbtool.py" add_hash_footer \
    --image "$img" \
    --partition_name boot \
    --partition_size "$partition_size" \
    --algorithm SHA256_RSA2048 \
    --key "$key" \
    --prop com.android.build.boot.os_version:12 \
    --prop com.android.build.boot.security_patch:2025-01-01

sha256sum "$img"
ls -la "$raw" "$img"
python3 "$tools/mkbootimg/unpack_bootimg.py" --boot_img "$img" --out "$base/work/boot-check" 2>&1 | grep -E 'magic|kernel_size|ramdisk size|os version|os patch|header version|command line|signature size'
rm -rf "$base/work/boot-check"
python3 "$tools/avb/avbtool.py" verify_image --image "$img" 2>&1 | tail -3
