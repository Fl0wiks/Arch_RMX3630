#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'echo ---failed---; systemctl --failed --no-pager; echo ---services---; systemctl is-active rmx3630-gpu rmx3630-phosh-direct rmx3630-wifi rmx3630-audio rmx3630-pulse-sink 2>&1; echo ---df---; df -h /; echo ---block---; lsblk -o NAME,SIZE,FSTYPE,LABEL,MOUNTPOINT 2>&1 | tail -15; echo ---panfrost-dmesg---; dmesg | grep -iE "panfrost|mali" | tail -15; echo ---gpufreq---; cat /proc/gpufreqv2/mfgsys_power_control; head -30 /proc/gpufreqv2/gpufreq_status 2>&1'
