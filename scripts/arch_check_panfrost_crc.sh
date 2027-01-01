#!/usr/bin/env bash
set -uo pipefail
B="$HOME/rmx3630-build"
python3 /mnt/a/LinuxRMX3630/scripts/arch_crc_compare.py "$B/out-baseline/Module.symvers" \
    "$B/out-baseline/drivers/gpu/drm/scheduler/gpu-sched.ko" \
    "$B/out-baseline/drivers/gpu/drm/panfrost/panfrost.ko"
echo "=== download progress ==="
ls "$HOME/rmx3630-arch/rootfs/var/cache/pacman/pkg/"*.pkg.tar.xz 2>/dev/null | wc -l
du -sh "$HOME/rmx3630-arch/rootfs/var/cache/pacman/pkg"
ps aux | grep -c '[c]url'
