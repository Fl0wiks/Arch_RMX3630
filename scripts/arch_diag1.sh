#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "===== wrapper log ====="
$R 'cat /run/rmx3630-systemd-wrapper.log 2>&1 | tail -40'
echo "===== stage1 log ====="
$R 'cat /run/rmx3630-arch-stage1.log 2>&1 | tail -30'
echo "===== failed units ====="
$R 'systemctl --failed --no-pager 2>&1'
echo "===== key units ====="
$R 'systemctl is-active rmx3630-gpu rmx3630-phosh-direct rmx3630-audio rmx3630-input rmx3630-softpower rmx3630-wifi rmx3630-pulse-sink rmx3630-battery rmx3630-charge-limit NetworkManager sshd 2>&1'
echo "===== phosh-direct status ====="
$R 'systemctl status rmx3630-phosh-direct --no-pager -l 2>&1 | head -40'
echo "===== gpu status ====="
$R 'systemctl status rmx3630-gpu --no-pager -l 2>&1 | head -30'
echo "===== dri ====="
$R 'ls -la /dev/dri 2>&1; for f in /sys/class/drm/*/status; do echo "$f: $(cat $f)"; done 2>&1'
echo "===== mounts ====="
$R 'findmnt -no SOURCE,FSTYPE,SIZE,AVAIL / 2>&1; df -h / 2>&1'
echo "===== done ====="
