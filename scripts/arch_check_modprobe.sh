#!/usr/bin/env bash
set -uo pipefail
R="$HOME/rmx3630-arch/rootfs"
KVER=5.10.209-android12-9-o-gae960139474e
echo "=== VT/fbcon config ==="
grep -E '^(CONFIG_VT|# CONFIG_VT|CONFIG_FRAMEBUFFER_CONSOLE|# CONFIG_FRAMEBUFFER_CONSOLE|CONFIG_DRM_FBDEV_EMULATION)' /mnt/a/LinuxRMX3630/boot_config.extracted
echo "=== modprobe --show-depends ==="
for m in tinysys_scmi fhctl mtk_gpufreq_mt6789 mali_kbase_mt6789 gpu_sched panfrost cfg80211 connadp btif_drv connfem wmt_drv wmt_chrdev_wifi oplus_wificapcenter mddp wlan_drv_gen4m_6789 mtk_kpd mtk_pmic_keys rmx3630_battery rmx3630_charge_limit mt6789_mt6366 scp; do
    echo "--- $m ---"
    modprobe -d "$R" -S "$KVER" --show-depends "$m" 2>&1 | head -8
done
