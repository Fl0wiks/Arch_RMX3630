#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'echo ---svc---; systemctl status rmx3630-wifi --no-pager -l | head -25; echo ---journal---; journalctl -b -u rmx3630-wifi --no-pager 2>&1 | tail -40; echo ---rfkill---; rfkill list 2>&1; echo ---iw---; iw dev 2>&1; echo ---ip---; ip -br link show wlan0 2>&1; echo ---nm---; nmcli radio wifi 2>&1; nmcli dev status 2>&1 | head; echo ---wifi-log---; ls -la /run/rmx3630-*.log 2>&1; tail -40 /run/rmx3630-wifi.log 2>&1; echo ---dmesg-tail---; dmesg | tail -60'
