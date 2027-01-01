#!/usr/bin/env bash
set -euo pipefail
B="$HOME/rmx3630-build"
T="$B/qemu-test"
mkdir -p "$T/rootfs/bin" "$T/rootfs/dev" "$T/rootfs/proc" "$T/rootfs/sys" "$T/rootfs/tmp"
cp "$T/bin/busybox.static" "$T/rootfs/bin/busybox"
chmod +x "$T/rootfs/bin/busybox"
aarch64-linux-gnu-gcc -static -O2 -o "$T/rootfs/dstest" /mnt/a/LinuxRMX3630/scripts/ds_kernel_test.c
cp /mnt/a/LinuxRMX3630/scripts/qemu_init.sh "$T/rootfs/init"
chmod +x "$T/rootfs/init"
(cd "$T/rootfs" && find . -print0 | cpio --null -o -H newc 2>/dev/null | gzip -9 > "$T/initramfs.cpio.gz")
ls -la "$T/initramfs.cpio.gz"
KERNEL="${1:-$B/out-droidspaces/arch/arm64/boot/Image}"
echo "booting $KERNEL"
timeout 180 qemu-system-aarch64 -M virt -cpu cortex-a72 -smp 2 -m 2048 -nographic -no-reboot -nic none \
  -kernel "$KERNEL" -initrd "$T/initramfs.cpio.gz" \
  -append "console=ttyAMA0 rdinit=/init panic=-1" \
  > "$T/qemu.log" 2>&1 || true
echo "=== qemu output (filtered) ==="
grep -aE 'KERNEL |TEST |RESULT |NET |CONFIG_|=== |Kernel panic|Unable to handle|Call trace|Run /init|Freeing unused' "$T/qemu.log" | head -120
