#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'systemctl status rmx3630-pulse-sink rmx3630-audio --no-pager -l | head -50; echo ---journal---; journalctl -u rmx3630-pulse-sink -n 30 --no-pager 2>&1 | tail -25; echo ---pactl---; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 pactl info 2>&1 | head -10; echo ---sinks---; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 pactl list short sinks 2>&1'
