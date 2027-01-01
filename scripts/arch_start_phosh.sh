#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'systemctl start rmx3630-phosh-direct; sleep 3; systemctl status rmx3630-phosh-direct --no-pager -l | head -25; echo ---procs---; ps aux | grep -E "phoc|phosh|dbus-run" | grep -v grep; echo ---journal---; journalctl -u rmx3630-phosh-direct -n 60 --no-pager 2>&1 | tail -50'
