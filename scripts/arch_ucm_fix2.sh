#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 pulseaudio --kill 2>&1; sleep 1; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 pulseaudio --start --exit-idle-time=-1 2>&1; sleep 3; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 pactl list short cards 2>&1; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 pactl list short sinks 2>&1; echo ---sink-svc---; systemctl status rmx3630-pulse-sink --no-pager -l | head -12; echo ---log---; tail -5 /run/rmx3630-pulse-sink.log'
