#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'echo ---procs---; ps aux | grep -E "phosh|phoc|gnome-shell|squeekboard" | grep -v grep; echo ---session-script---; cat /usr/local/bin/rmx3630-phosh-session; echo ---journal---; journalctl -u rmx3630-phosh-direct -n 30 --no-pager 2>&1 | tail -25; echo ---tools---; which grim wlr-randr wayland-info gdbus 2>&1; echo ---runtime---; ls -la /run/user/10000/ 2>&1 | head -20'
