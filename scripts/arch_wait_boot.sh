#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
for i in $(seq 1 36); do
    if $R "echo alive" 2>/dev/null | grep -q alive; then
        echo "SSH up after $((i * 5))s"
        break
    fi
    sleep 5
done
echo "=== status ==="
$R "uptime; echo; ls -la /etc/systemd/system/rmx3630-gpu.service /etc/systemd/system/rmx3630-phosh-direct.service 2>&1; echo; systemctl is-active rmx3630-phosh-direct rmx3630-gpu rmx3630-audio rmx3630-wifi 2>&1; echo; ls -la /dev/dri 2>&1; echo; ls -la /rmx3630-apply-tail-image 2>&1"
echo "=== done ==="
