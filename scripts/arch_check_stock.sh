#!/usr/bin/env bash
set -uo pipefail
cd "$HOME/rmx3630-arch/stock"
echo "=== kernel version ==="
strings boot/kernel | grep -m2 'Linux version'
echo "=== vermagic ==="
for f in vendor_boot_root/lib/modules/musb_hdrc.ko \
         vendor_boot_root/lib/modules/mtk-kpd.ko \
         vendor_boot_root/lib/modules/cfg80211.ko \
         vendor_dlkm/lib/modules/wlan_drv_gen4m_6789.ko \
         vendor_dlkm/lib/modules/scp.ko \
         vendor_dlkm/lib/modules/mali_kbase_mt6789.ko \
         vendor_dlkm/lib/modules/wmt_drv.ko \
         vendor_dlkm/lib/modules/connadp.ko \
         vendor_dlkm/lib/modules/mt6789-mt6366.ko; do
    printf '%s: ' "$f"
    modinfo -F vermagic "$f" 2>/dev/null || echo "MISSING"
done
echo "=== vendor_dlkm modules of interest ==="
ls vendor_dlkm/lib/modules | grep -E 'gpu|sched|panfrost|wmt|wlan|conn|mddp|wifi|scp|adsp|audio|mt6366|mt6789|tinysys|fhctl|efuse|spk|sipa|ccci|pbm|btcvsd|hal_feedback|speaker|mtk-common|afe|accdet|mbox|rpmsg|ipi|rps|ccmni|mdpm|lbat|throttl|dynamic|nvmem|mtk-sp|snd-|mtk-scp|mtk_mdpm|mtk_pbm|mtk_low|mtk_dynamic|mtk_dvfsrc|mtk-afe|kernel_fb|audio_ipi|mtk-scp|mtk-sp|mtk-btcvsd|mt6789'
echo "=== vendor_boot modules of interest ==="
ls vendor_boot_root/lib/modules | grep -E 'cfg80211|mac80211|gpu_sched|panfrost|mtk-kpd|mtk-pmic|musb|wmt|wlan|conn|mddp|wifi|scp|adsp|audio|mt6366|mt6789|tinysys|fhctl|efuse|spk|sipa|ccci|pbm|btcvsd|hal_feedback|speaker|mtk-common|afe|accdet|mbox|rpmsg|ipi|rps|ccmni|mdpm|lbat|throttl|dynamic|nvmem|mtk-sp|snd-|mtk-scp|mtk_mdpm|mtk_pbm|mtk_low|mtk_dynamic|mtk_dvfsrc|mtk-afe|kernel_fb|audio_ipi|mtk-scp|mtk-sp|mtk-btcvsd|mt6789'
echo "=== vendor_boot_root vendor/firmware ==="
ls vendor_boot_root/vendor/firmware 2>/dev/null | head -40
echo "=== vendor_boot_root lib/modules count ==="
ls vendor_boot_root/lib/modules | wc -l
echo "=== vendor_dlkm modules count ==="
ls vendor_dlkm/lib/modules | wc -l
echo "=== vendor_dlkm etc ==="
find vendor_dlkm/etc -type f | head -20
