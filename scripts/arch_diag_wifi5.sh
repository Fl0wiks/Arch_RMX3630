#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'journalctl -b -k --no-pager 2>&1 | grep -E "wlanProbe|wlanRemove|wlanNetRegister|wlanNetDestroy|wlanProbeSuccess|wlanProbeFail|probe of 18000000|wifi: probe|wlan.*probe" | head -60; echo ====; journalctl -b -k --no-pager 2>&1 | grep -n "wlanProbe:" | head; echo ====; journalctl -b -k --no-pager 2>&1 | grep -n "wlanRemove:" | head; echo ====; journalctl -b -k --no-pager 2>&1 | awk "/19:37:10/ && /wlan|WMT|wmt/" | head -80'
