#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'echo ---wlan-lines---; journalctl -b -k --no-pager 2>&1 | grep -iE "\[wlan\]|wlanProbe|nicpm|wifi_sigma|WIFI_RAM|kalDevReg|hifAxi|wmt_ctrl_trg_assert|Driver own" | tail -80; echo ---svc-journal---; journalctl -b -u rmx3630-wifi --no-pager 2>&1 | tail -30; echo ---count---; journalctl -b -k --no-pager 2>&1 | grep -ci "\[wlan\]"; echo ---modules---; lsmod | grep -E "wlan|wmt|connadp|connfem"; echo ---firmware-check---; ls -la /vendor/firmware/WIFI_RAM_CODE* /vendor/firmware/*.cfg 2>&1 | head'
