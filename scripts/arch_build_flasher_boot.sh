#!/usr/bin/env bash
set -euo pipefail
base="$HOME/rmx3630-arch"
stock="$base/stock"
work="$base/work/initramfs-flasher"
root="$work/rootfs"
ov=/mnt/a/LinuxRMX3630/arch-overlay
busybox="$HOME/rmx3630-build/qemu-test/bin/busybox.static"
out="$base/out"
tools="$HOME/rmx3630-build/tools"
kernel="$base/stock/boot/kernel"
key="$tools/mkbootimg/tests/data/testkey_rsa2048.pem"

rm -rf "$work"
mkdir -p "$root/bin" "$root/lib/modules" "$root/proc" "$root/sys" "$root/dev" "$root/run" "$root/tmp" "$root/newroot"

install -m 0755 "$busybox" "$root/bin/busybox"
install -m 0755 "$ov/initramfs-init-flasher" "$root/init"
install -m 0644 /mnt/a/rmx3630_work/PostMarketOS/initramfs/modules.load.display-probe \
    "$root/lib/modules/modules.load.probe"

count=0
while IFS= read -r module; do
    case "$module" in
        ''|'#'*) continue ;;
    esac
    src="$stock/vendor_boot_root/lib/modules/$module"
    if [ ! -f "$src" ]; then
        echo "Missing initramfs module: $module" >&2
        exit 3
    fi
    install -m 0644 "$src" "$root/lib/modules/$module"
    count=$((count + 1))
done < "$root/lib/modules/modules.load.probe"
echo "initramfs modules: $count"

ramdisk="$work/initramfs.cpio.lz4"
(
    cd "$root"
    find . -print0 | sort -z | cpio --null --create --format=newc --owner=0:0 2>/dev/null | lz4 -l -12 - "$ramdisk"
)
ls -la "$ramdisk"

raw="$out/boot_a_flasher-raw.img"
img="$out/boot_a_flasher.img"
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
python3 "$tools/mkbootimg/unpack_bootimg.py" --boot_img "$img" --out "$base/work/boot-flasher-check" 2>&1 | grep -E 'magic|kernel_size|ramdisk size|os version|os patch|header version|command line|signature size'
rm -rf "$base/work/boot-flasher-check"
