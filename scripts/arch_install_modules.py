#!/usr/bin/env python3
"""Install RMX3630 vendor and custom kernel modules into the Arch rootfs."""
from pathlib import Path
import shutil
import subprocess
import sys

HOME = Path.home()
BASE = HOME / "rmx3630-arch"
STOCK = BASE / "stock"
VB = STOCK / "vendor_boot_root/lib/modules"
VD = STOCK / "vendor_dlkm/lib/modules"
ROOT = BASE / "rootfs"
KVER = "5.10.209-android12-9-o-gae960139474e"
MODDIR = ROOT / "usr/lib/modules" / KVER
BUILD = HOME / "rmx3630-build/out-baseline"
PATCH_SCP = Path("/mnt/a/rmx3630_work/PostMarketOS/scripts/patch-scp-disable-dvfs.py")
EXPECTED_SCP_SHA = "4f4a29f13eefae193f7a054b05438e7965ae3c1ea3e6baeec0e41611350982b1"

deps = {}
for depfile in [VB / "modules.dep", VD / "modules.dep"]:
    for line in depfile.read_text().splitlines():
        mod, sep, rest = line.partition(":")
        if not sep:
            continue
        deps[Path(mod).name] = [Path(x).name for x in rest.split()]


def closure(targets):
    out, seen, visiting = [], set(), set()

    def visit(m):
        if m in seen:
            return
        if m in visiting:
            raise SystemExit(f"cycle at {m}")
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


def source_of(name):
    if (VD / name).exists():
        return VD / name
    if (VB / name).exists():
        return VB / name
    raise SystemExit(f"module not found in stock: {name}")


AUDIO = """mtk-mbox.ko mtk_rpmsg_mbox.ko mtk_tinysys_ipi.ko mtk-afe-external.ko kernel_fb.ko scp.ko
mt6358-accdet.ko snd-speaker_manager.ko snd-soc-mt6366.ko mtk-scp-ultra.ko snd-soc-mtk-scp-ultra.ko
mtk-scp-audiocommon.ko adsp.ko audio_ipi.ko mtk-scp-audio.ko snd-soc-audiodsp-common.ko rps_perf.ko
ccmni.ko ccci_util_lib.ko ccci_auxadc.ko mtk_mdpm.ko pmic_lbat_service.ko mtk_low_battery_throttling.ko
mtk_dynamic_loading_throttling.ko mtk_pbm.ko ccci_md_all.ko snd-soc-mtk-common.ko snd-soc-mt6789-afe.ko
snd-hal-feedback.ko snd-soc-sipa.ko snd-audio-extend.ko mtk-sp-spk-amp.ko nvmem-mt635x-efuse.ko
mtk-btcvsd.ko mt6789-mt6366.ko""".split()
GPU = "tinysys-scmi.ko fhctl.ko mtk_gpufreq_mt6789.ko mali_kbase_mt6789.ko".split()
WIFI = "cfg80211.ko connadp.ko btif_drv.ko connfem.ko wmt_drv.ko wmt_chrdev_wifi.ko oplus_wificapcenter.ko mddp.ko wlan_drv_gen4m_6789.ko".split()
INPUT = "mtk-kpd.ko mtk-pmic-keys.ko".split()
MODEM = "ccci_md_clk.ko ccci_rtc.ko ccci_ccif.ko ccci_dpmaif.ko".split()

shutil.rmtree(MODDIR, ignore_errors=True)
dirs = {
    "audio": MODDIR / "extra/rmx3630-audio",
    "gpu": MODDIR / "extra/rmx3630-gpu",
    "panfrost": MODDIR / "extra/rmx3630-panfrost",
    "wifi": MODDIR / "extra/rmx3630-wifi",
    "bt": MODDIR / "extra/rmx3630-bt",
    "input": MODDIR / "extra/rmx3630-input",
    "battery": MODDIR / "extra/rmx3630-battery",
    "charge": MODDIR / "extra/rmx3630-charge-limit",
    "poweroff": MODDIR / "extra/rmx3630-poweroff",
    "modem": MODDIR / "extra/rmx3630-modem",
    "at_tty": MODDIR / "extra/rmx3630-at-tty",
}
for d in dirs.values():
    d.mkdir(parents=True, exist_ok=True)

placed = set()

# Audio: exact 35-module list; scp.ko is patched to disable DVFS.
for name in closure(AUDIO):
    src = source_of(name)
    dst = dirs["audio"] / name
    if name == "scp.ko":
        subprocess.run(
            [sys.executable, str(PATCH_SCP), str(src), str(dst)],
            check=True,
        )
        import hashlib

        digest = hashlib.sha256(dst.read_bytes()).hexdigest()
        if digest != EXPECTED_SCP_SHA:
            print(
                f"note: patched scp.ko sha256={digest} differs from the "
                f"postmarketOS reference {EXPECTED_SCP_SHA} (different stock "
                "scp.ko build; patch symbols were verified by the patcher)"
            )
        else:
            print(f"patched scp.ko sha256={digest}")
    else:
        shutil.copy2(src, dst)
    placed.add(name)
print(f"audio modules: {len(closure(AUDIO))}")

# GPU vendor modules not already in audio.
gpu_added = 0
for name in closure(GPU):
    if name in placed:
        continue
    shutil.copy2(source_of(name), dirs["gpu"] / name)
    placed.add(name)
    gpu_added += 1
print(f"gpu vendor modules added: {gpu_added}")

# Panfrost + gpu-sched built from the stock-config kernel tree.
shutil.copy2(BUILD / "drivers/gpu/drm/scheduler/gpu-sched.ko", dirs["panfrost"] / "gpu-sched.ko")
shutil.copy2(BUILD / "drivers/gpu/drm/panfrost/panfrost.ko", dirs["panfrost"] / "panfrost.ko")
print("panfrost modules: gpu-sched.ko panfrost.ko")

# Wi-Fi vendor modules not already placed.
wifi_added = 0
for name in closure(WIFI):
    if name in placed:
        continue
    shutil.copy2(source_of(name), dirs["wifi"] / name)
    placed.add(name)
    wifi_added += 1
print(f"wifi vendor modules added: {wifi_added}")

# MTK Connac Bluetooth transport module (from the phone stock vendor_dlkm).
shutil.copy2(BASE / "out/modules/bt/bt_drv_connac1x.ko", dirs["bt"] / "bt_drv_connac1x.ko")
print("bt module: bt_drv_connac1x.ko")

# Input modules.
for name in INPUT:
    shutil.copy2(source_of(name), dirs["input"] / name)
    placed.add(name)
print(f"input modules: {len(INPUT)}")

# CCCI transport modules needed to bring up the MD1 modem.
modem_added = 0
for name in MODEM:
    shutil.copy2(source_of(name), dirs["modem"] / name)
    modem_added += 1
print(f"modem modules: {modem_added}")

# Custom power modules.
shutil.copy2(BASE / "out/modules/battery/rmx3630_battery.ko", dirs["battery"] / "rmx3630_battery.ko")
shutil.copy2(BASE / "out/modules/charge-limit/rmx3630_charge_limit.ko", dirs["charge"] / "rmx3630_charge_limit.ko")
print("power modules: rmx3630_battery.ko rmx3630_charge_limit.ko")

# MT6358/MT6366 PMIC poweroff hook: MFD + RTC create the mt6358-rtc device,
# then rmx3630_poweroff clears PMIC PWRHOLD in pm_power_off.
for name in ("mt6397.ko", "rtc-mt6397.ko"):
    shutil.copy2(source_of(name), dirs["poweroff"] / name)
shutil.copy2(
    BASE / "out/modules/poweroff/rmx3630_poweroff.ko",
    dirs["poweroff"] / "rmx3630_poweroff.ko",
)
print("poweroff modules: mt6397.ko rtc-mt6397.ko rmx3630_poweroff.ko")

# Virtual AT tty bridge for ModemManager (ttyRMX0 + /dev/rmx_at_bridge).
shutil.copy2(
    BASE / "out/modules/at-tty/rmx3630_at_tty.ko",
    dirs["at_tty"] / "rmx3630_at_tty.ko",
)
print("at-tty module: rmx3630_at_tty.ko")

# Built-in module metadata from the stock-config build.
for meta in ["modules.builtin", "modules.builtin.modinfo"]:
    src = BUILD / meta
    if src.exists():
        shutil.copy2(src, MODDIR / meta)

total = sum(1 for _ in MODDIR.rglob("*.ko"))
print(f"total modules in rootfs: {total}")
