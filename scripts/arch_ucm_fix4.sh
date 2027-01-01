#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 pactl list short cards 2>&1; echo ---sinks---; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 pactl list short sinks 2>&1; echo ---profiles---; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 pactl list cards 2>&1 | grep -A 15 "Profiles:" | head -25; echo ---svc---; sleep 3; systemctl status rmx3630-pulse-sink --no-pager -l | head -12; echo ---log---; tail -5 /run/rmx3630-pulse-sink.log'
