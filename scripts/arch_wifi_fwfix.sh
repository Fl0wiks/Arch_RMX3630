#!/usr/bin/env bash
set -uo pipefail
S=/mnt/a/LinuxRMX3630/scripts/arch_rssh.sh
bash "$S" 'set -e
cp -f /etc/wifi/wifi.cfg /vendor/firmware/wifi.cfg
cp -f /etc/wifi/wifi.cfg /vendor/firmware/wifi_sigma.cfg
cp -f /etc/wifi/txpowerctrl.cfg /vendor/firmware/txpowerctrl.cfg
chmod 0644 /vendor/firmware/wifi.cfg /vendor/firmware/wifi_sigma.cfg /vendor/firmware/txpowerctrl.cfg
sync
ls -la /vendor/firmware/wifi.cfg /vendor/firmware/wifi_sigma.cfg /vendor/firmware/txpowerctrl.cfg
echo "rebooting..."
(sleep 2; reboot) >/dev/null 2>&1 &
exit 0' 2>&1
echo "rc=$?"
