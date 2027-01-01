#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "===== cmdline / pid1 ====="
$R 'cat /proc/cmdline; echo; ls -la /proc/1/exe; cat /proc/1/cmdline | tr "\0" " "; echo'
echo "===== markers ====="
$R 'ls -la /etc/machine-id /etc/ssh/ssh_host_* /var/lib/pacman/db.lck /etc/ld.so.preload /usr/lib/dbus-daemon-launch-helper /home/user 2>&1'
echo "===== unit files ====="
$R 'ls -la /etc/systemd/system/rmx3630-* 2>&1; echo ---; cat /etc/systemd/system/rmx3630-audio.service 2>&1; echo ---; ls -la /etc/systemd/system/rmx3630-gpu.service 2>&1'
echo "===== headless script ====="
$R 'cat /usr/local/bin/run-phosh-headless.sh 2>&1'
echo "===== wrapper ====="
$R 'ls -la /usr/bin/rmx3630-systemd-wrapper /sbin/rmx3630-systemd-wrapper 2>&1; sha256sum /usr/bin/rmx3630-systemd-wrapper 2>&1'
echo "===== mounts ====="
$R 'cat /proc/mounts | grep -E " / | /run | /tmp " | head -10'
echo "===== done ====="
