#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'echo ---failed---; systemctl --failed --no-pager; echo ---gpu---; systemctl status rmx3630-gpu --no-pager -l | head -20; echo ---phosh---; systemctl status rmx3630-phosh-direct --no-pager -l | head -20; echo ---procs---; ps aux | grep -E "phosh|gnome-shell|phoc|weston|Xwayland|seatd" | grep -v grep; echo ---dri---; ls -la /dev/dri/ 2>&1; echo ---log---; tail -30 /run/rmx3630-gpu.log 2>&1'
