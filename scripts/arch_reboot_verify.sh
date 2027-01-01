#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "=== reboot ==="
timeout 15 $R 'sync; (sleep 1; reboot) >/dev/null 2>&1 & echo reboot_requested' || echo "reboot cmd sent (connection dropped)"
sleep 30
for i in $(seq 1 30); do
  out=$(timeout 12 $R 'echo up; uptime; cat /proc/loadavg' 2>/dev/null)
  if echo "$out" | grep -q '^up'; then
    echo "=== phone back after $((30 + i*8))s ==="
    echo "$out"
    break
  fi
  sleep 8
done
sleep 15
timeout 20 $R 'echo ---uptime---; uptime; echo ---failed---; systemctl --failed --no-pager; echo ---services---; systemctl is-active rmx3630-gpu rmx3630-phosh-direct rmx3630-wifi rmx3630-audio rmx3630-pulse-sink 2>&1; echo ---gpu-log---; cat /run/rmx3630-gpu.log 2>&1; echo ---drm---; ls -la /sys/class/drm/ | grep -E "render|card1"; echo ---procs---; ps aux | grep -E "phoc|phosh|squeek" | grep -v grep; echo ---df---; df -h /; echo ---boota---; sha256sum /dev/sdc34'
