#!/usr/bin/env bash
set -uo pipefail
echo "=== config symbols ==="
grep -E '^(CONFIG_DRM|# CONFIG_DRM|CONFIG_DRM_SCHED|CONFIG_DRM_GEM_SHMEM_HELPER|CONFIG_IOMMU_IO_PGTABLE_LPAE|CONFIG_PM_DEVFREQ|CONFIG_DEVFREQ_GOV_SIMPLE_ONDEMAND|CONFIG_IOMMU_SUPPORT|CONFIG_MMU|CONFIG_ARM64|CONFIG_DRM_PANFROST|CONFIG_DRM_LIMA|CONFIG_DRM_MEDIATEK)' /mnt/a/LinuxRMX3630/boot_config.extracted | grep -E 'DRM|IOMMU|DEVFREQ|MMU' | head -40
echo "=== out sizes ==="
du -sh "$HOME/rmx3630-build/out-baseline" "$HOME/rmx3630-build/out-droidspaces"
echo "=== out-baseline kernel.release ==="
cat "$HOME/rmx3630-build/out-baseline/include/config/kernel.release"
echo "=== out-baseline modules.order has panfrost? ==="
grep -i panfrost "$HOME/rmx3630-build/out-baseline/modules.order" || echo none
echo "=== clang ==="
ls "$HOME/rmx3630-build/clang/bin" | head
"$HOME/rmx3630-build/clang/bin/clang" --version | head -2
echo "=== aarch64 gcc ==="
which aarch64-linux-gnu-gcc || true
echo "=== power crcs file ==="
cat /mnt/a/rmx3630_work/PostMarketOS/kernel-modules/rmx3630-power-stock-crcs.txt
