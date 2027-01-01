#!/usr/bin/env bash
set -uo pipefail
echo "=== stock boot kernel ==="
file "$HOME/rmx3630-arch/stock/boot/kernel"
od -An -tx1 -N4 "$HOME/rmx3630-arch/stock/boot/kernel"
echo "=== stock config DRM ==="
grep -E 'DRM_SCHED|DRM_PANFROST|DRM_LIMA|DRM_MEDIATEK|MODVERSIONS|MODULE_SIG|TRIM_UNUSED' /mnt/a/LinuxRMX3630/boot_config.extracted 2>/dev/null | head -20
echo "=== rmx3630-build ==="
ls -la "$HOME/rmx3630-build"
echo "=== out-droidspaces ==="
ls "$HOME/rmx3630-build/out-droidspaces" | head -40
echo "=== built modules ==="
find "$HOME/rmx3630-build/out-droidspaces" -name '*.ko' | head -40
echo "=== kernel tree ==="
ls "$HOME/rmx3630-build/kernel" | head -30
echo "=== droidspaces config diff vs stock ==="
if [ -f "$HOME/rmx3630-build/out-droidspaces/.config" ]; then
  diff <(sort /mnt/a/LinuxRMX3630/boot_config.extracted) <(sort "$HOME/rmx3630-build/out-droidspaces/.config") | head -60
fi
echo "=== panfrost source ==="
ls "$HOME/rmx3630-build/kernel/drivers/gpu/drm/panfrost" 2>/dev/null | head
ls "$HOME/rmx3630-build/kernel/drivers/gpu/drm/scheduler" 2>/dev/null | head
echo "=== android_kabi.h ==="
sed -n '1,80p' "$HOME/rmx3630-build/kernel/include/linux/android_kabi.h" 2>/dev/null
