#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'systemctl is-active rmx3630-wifi NetworkManager 2>&1; ip -br link show wlan0 2>&1; nmcli -t -f DEVICE,STATE,CONNECTION device status 2>&1 | head; echo ---gpu---; cat /run/rmx3630-gpu.log; cat /proc/gpufreqv2/mfgsys_power_control; dmesg | grep -E "mali-g57|Panfrost ready" | tail -3; echo ---load---; cat /proc/loadavg'
