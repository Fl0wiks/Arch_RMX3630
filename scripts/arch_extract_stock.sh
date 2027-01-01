#!/usr/bin/env bash
set -euo pipefail

base="$HOME/rmx3630-arch"
stock="$base/stock"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
mkbootimg="$HOME/rmx3630-build/tools/mkbootimg"
dumps="/mnt/d/extracted_20261116_223210"

mkdir -p "$stock"

# 1. boot.img
if [ ! -f "$stock/boot/kernel" ]; then
    mkdir -p "$stock/boot"
    python3 "$mkbootimg/unpack_bootimg.py" --boot_img "$dumps/boot.img" --out "$stock/boot"
fi

# 2. vendor_boot.img
if [ ! -f "$stock/vendor_boot/vendor_ramdisk00" ]; then
    mkdir -p "$stock/vendor_boot"
    python3 "$mkbootimg/unpack_bootimg.py" --boot_img "$dumps/vendor_boot.img" --out "$stock/vendor_boot"
fi
if [ ! -d "$stock/vendor_boot_root/lib/modules" ]; then
    rm -rf "$stock/vendor_boot_root"
    mkdir -p "$stock/vendor_boot_root"
    lz4 -d -c "$stock/vendor_boot/vendor_ramdisk00" | (cd "$stock/vendor_boot_root" && cpio -idmu --no-absolute-filenames 2>/dev/null)
fi

# 3. vendor_dlkm.img
if [ ! -d "$stock/vendor_dlkm/lib/modules" ]; then
    rm -rf "$stock/vendor_dlkm"
    mkdir -p "$stock/vendor_dlkm"
    debugfs -R "rdump / $stock/vendor_dlkm" "$dumps/vendor_dlkm.img" >/dev/null 2>&1 || true
fi

# 4. odm.img (firmware + wifi config + audio)
if [ ! -d "$stock/odm/firmware" ]; then
    mkdir -p "$stock/odm"
    "$tools/usr/bin/fsck.erofs" --path=/firmware --extract="$stock/odm" "$dumps/odm.img" >/dev/null 2>&1 || true
    "$tools/usr/bin/fsck.erofs" --path=/etc/wifi --extract="$stock/odm" "$dumps/odm.img" >/dev/null 2>&1 || true
    "$tools/usr/bin/fsck.erofs" --path=/etc/audio --extract="$stock/odm" "$dumps/odm.img" >/dev/null 2>&1 || true
fi

# 5. vendor.img (firmware + wifi config)
if [ ! -d "$stock/vendor/firmware" ]; then
    mkdir -p "$stock/vendor"
    "$tools/usr/bin/fsck.erofs" --path=/firmware --extract="$stock/vendor" "$dumps/vendor.img" >/dev/null 2>&1 || true
    "$tools/usr/bin/fsck.erofs" --path=/etc/wifi --extract="$stock/vendor" "$dumps/vendor.img" >/dev/null 2>&1 || true
fi

echo "=== stock tree ==="
find "$stock" -maxdepth 3 -type d | sort
echo "=== boot files ==="
ls -la "$stock/boot"
echo "=== vendor_boot_root modules count ==="
ls "$stock/vendor_boot_root/lib/modules" 2>/dev/null | wc -l
echo "=== vendor_dlkm modules ==="
find "$stock/vendor_dlkm" -name '*.ko' | wc -l
echo "=== odm firmware ==="
ls -la "$stock/odm/firmware" 2>/dev/null | head -20
echo "=== odm etc/wifi ==="
ls -la "$stock/odm/etc/wifi" 2>/dev/null | head -20
echo "=== vendor firmware ==="
ls -la "$stock/vendor/firmware" 2>/dev/null | head -40
echo "=== vendor etc/wifi ==="
ls -la "$stock/vendor/etc/wifi" 2>/dev/null | head -20
