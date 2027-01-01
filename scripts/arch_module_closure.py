#!/usr/bin/env python3
"""Compute dependency closure of RMX3630 vendor modules from stock modules.dep files."""
from pathlib import Path
import sys

S = Path.home() / "rmx3630-arch/stock"
VB = S / "vendor_boot_root/lib/modules"
VD = S / "vendor_dlkm/lib/modules"

deps = {}
for depfile in [VB / "modules.dep", VD / "modules.dep"]:
    for line in depfile.read_text().splitlines():
        mod, sep, rest = line.partition(":")
        if not sep:
            continue
        name = Path(mod).name
        deps[name] = [Path(x).name for x in rest.split()]

def closure(targets):
    out = []
    seen = set()
    visiting = set()
    def visit(m):
        if m in seen:
            return
        if m in visiting:
            raise SystemExit(f"cycle {m}")
        if m not in deps:
            raise SystemExit(f"missing from modules.dep: {m}")
        visiting.add(m)
        for d in deps[m]:
            visit(d)
        visiting.remove(m)
        seen.add(m)
        out.append(m)
    for t in targets:
        visit(t)
    return out

audio = """mtk-mbox.ko mtk_rpmsg_mbox.ko mtk_tinysys_ipi.ko mtk-afe-external.ko kernel_fb.ko scp.ko mt6358-accdet.ko snd-speaker_manager.ko snd-soc-mt6366.ko mtk-scp-ultra.ko snd-soc-mtk-scp-ultra.ko mtk-scp-audiocommon.ko adsp.ko audio_ipi.ko mtk-scp-audio.ko snd-soc-audiodsp-common.ko rps_perf.ko ccmni.ko ccci_util_lib.ko ccci_auxadc.ko mtk_mdpm.ko pmic_lbat_service.ko mtk_low_battery_throttling.ko mtk_dynamic_loading_throttling.ko mtk_pbm.ko ccci_md_all.ko snd-soc-mtk-common.ko snd-soc-mt6789-afe.ko snd-hal-feedback.ko snd-soc-sipa.ko snd-audio-extend.ko mtk-sp-spk-amp.ko nvmem-mt635x-efuse.ko mtk-btcvsd.ko mt6789-mt6366.ko""".split()
gpu = "tinysys-scmi.ko fhctl.ko mtk_gpufreq_mt6789.ko mali_kbase_mt6789.ko".split()
wifi = "cfg80211.ko connadp.ko btif_drv.ko connfem.ko wmt_drv.ko wmt_chrdev_wifi.ko oplus_wificapcenter.ko mddp.ko wlan_drv_gen4m_6789.ko".split()
inp = "mtk-kpd.ko mtk-pmic-keys.ko".split()

for label, targets in [("audio", audio), ("gpu", gpu), ("wifi", wifi), ("input", inp)]:
    c = closure(targets)
    print(f"=== {label}: {len(c)} modules ===")
    for m in c:
        src = "VD" if (VD / m).exists() else ("VB" if (VB / m).exists() else "MISSING")
        print(f"{src} {m}")
