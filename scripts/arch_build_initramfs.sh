#!/usr/bin/env bash
set -euo pipefail
base="$HOME/rmx3630-arch"
stock="$base/stock"
work="$base/work/initramfs"
root="$work/rootfs"
ov=/mnt/a/LinuxRMX3630/arch-overlay
busybox="$HOME/rmx3630-build/qemu-test/bin/busybox.static"

rm -rf "$work"
mkdir -p "$root/bin" "$root/lib/modules" "$root/proc" "$root/sys" "$root/dev" "$root/run" "$root/tmp" "$root/newroot"

install -m 0755 "$busybox" "$root/bin/busybox"
install -m 0755 "$ov/initramfs-init" "$root/init"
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
du -sh "$root"
