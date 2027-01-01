#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'echo ---wifi-svc---; cat /etc/systemd/system/rmx3630-wifi.service; echo ---wifi-script---; cat /usr/local/sbin/rmx3630-wifi-service; echo ---lsmod---; lsmod | grep -Ei "wlan|wmt|connfem|btif|connadp|wifi" ; echo ---dmesg---; dmesg | grep -iE "wlan|wmt|consys|wifi|connfem|18000000" | tail -50; echo ---firmware---; ls -la /vendor/firmware/ 2>&1 | head -30; ls -la /etc/wifi/ /odm/etc/wifi/ /odm/firmware/ 2>&1 | head -30'
