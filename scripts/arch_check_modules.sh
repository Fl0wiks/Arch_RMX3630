#!/usr/bin/env bash
set -uo pipefail
S="$HOME/rmx3630-arch/stock"
VB="$S/vendor_boot_root/lib/modules"
VD="$S/vendor_dlkm/lib/modules"

echo "=== sipa files ==="
ls -la "$S/odm/sipa.bin" "$S/odm/sixth/sipa.bin" 2>&1
file "$S/odm/sipa.bin" "$S/odm/sixth/sipa.bin" 2>&1
sha256sum "$S/odm/sipa.bin" "$S/odm/sixth/sipa.bin" 2>&1
echo "=== wifi cfg files ==="
ls -la "$S/odm/wifi.cfg" "$S/odm/wifisar.cfg" "$S/odm/txpowerctrl.cfg" 2>&1
echo "=== display-probe modules missing from vendor_boot_root ==="
missing=0
while IFS= read -r m; do
  case "$m" in ''|'#'*) continue;; esac
  if [ ! -f "$VB/$m" ]; then echo "MISSING $m"; missing=$((missing+1)); fi
done < /mnt/a/rmx3630_work/PostMarketOS/initramfs/modules.load.display-probe
echo "missing=$missing"
echo "=== audio modules location ==="
for m in mtk-mbox.ko mtk_rpmsg_mbox.ko mtk_tinysys_ipi.ko mtk-afe-external.ko kernel_fb.ko scp.ko mt6358-accdet.ko snd-speaker_manager.ko snd-soc-mt6366.ko mtk-scp-ultra.ko snd-soc-mtk-scp-ultra.ko mtk-scp-audiocommon.ko adsp.ko audio_ipi.ko mtk-scp-audio.ko snd-soc-audiodsp-common.ko rps_perf.ko ccmni.ko ccci_util_lib.ko ccci_auxadc.ko mtk_mdpm.ko pmic_lbat_service.ko mtk_low_battery_throttling.ko mtk_dynamic_loading_throttling.ko mtk_pbm.ko ccci_md_all.ko snd-soc-mtk-common.ko snd-soc-mt6789-afe.ko snd-hal-feedback.ko snd-soc-sipa.ko snd-audio-extend.ko mtk-sp-spk-amp.ko nvmem-mt635x-efuse.ko mtk-btcvsd.ko mt6789-mt6366.ko; do
  if [ -f "$VD/$m" ]; then echo "VD $m"; elif [ -f "$VB/$m" ]; then echo "VB $m"; else echo "MISSING $m"; fi
done
echo "=== gpu modules ==="
for m in tinysys-scmi.ko fhctl.ko mtk_gpufreq_mt6789.ko mali_kbase_mt6789.ko mali_mgm_mt6789.ko mali_prot_alloc_mt6789.ko gpueb.ko mtk_gpufreq_wrapper.ko; do
  if [ -f "$VD/$m" ]; then echo "VD $m: $(modinfo -F depends "$VD/$m" 2>/dev/null)"; elif [ -f "$VB/$m" ]; then echo "VB $m: $(modinfo -F depends "$VB/$m" 2>/dev/null)"; else echo "MISSING $m"; fi
done
echo "=== wifi modules ==="
for m in cfg80211.ko mac80211.ko connadp.ko btif_drv.ko connfem.ko wmt_drv.ko wmt_chrdev_wifi.ko oplus_wificapcenter.ko mddp.ko wlan_drv_gen4m_6789.ko; do
  if [ -f "$VD/$m" ]; then echo "VD $m: $(modinfo -F depends "$VD/$m" 2>/dev/null)"; elif [ -f "$VB/$m" ]; then echo "VB $m: $(modinfo -F depends "$VB/$m" 2>/dev/null)"; else echo "MISSING $m"; fi
done
echo "=== input modules ==="
for m in mtk-kpd.ko mtk-pmic-keys.ko; do
  if [ -f "$VB/$m" ]; then echo "VB $m: $(modinfo -F depends "$VB/$m" 2>/dev/null)"; else echo "MISSING $m"; fi
done
echo "=== scp patch script check ==="
head -40 /mnt/a/rmx3630_work/PostMarketOS/scripts/patch-scp-disable-dvfs.py
