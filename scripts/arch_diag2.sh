#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "===== device os-release ====="
$R 'cat /etc/os-release 2>&1 | head -5; echo; pacman -Q 2>/dev/null | wc -l'
echo "===== device systemd units ====="
$R 'ls -la /etc/systemd/system/ | grep -i rmx3630; echo ---; ls -la /usr/lib/systemd/system/ | grep -i rmx3630; echo ---; systemctl list-unit-files 2>/dev/null | grep -i rmx3630'
echo "===== device wants ====="
$R 'ls -la /etc/systemd/system/multi-user.target.wants/ /etc/systemd/system/graphical.target.wants/ 2>&1'
echo "===== device local scripts ====="
$R 'ls -la /usr/local/sbin/ /usr/local/bin/ 2>&1'
echo "===== device wrapper log size ====="
$R 'ls -la /run/ 2>&1 | head -30; echo ---; wc -c /run/rmx3630-systemd-wrapper.log 2>&1'
echo "===== image units ====="
wsl.exe -d Ubuntu -- bash -lc "debugfs -R 'ls -l /etc/systemd/system' ~/rmx3630-arch/out/rootfs.img 2>/dev/null | grep -i rmx3630"
echo "===== done ====="
