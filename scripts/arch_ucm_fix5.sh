#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 pulseaudio --kill 2>&1; sleep 1; rm -f /tmp/pa.log; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 pulseaudio --start --exit-idle-time=-1 --log-target=file:/tmp/pa.log --log-level=debug 2>&1; sleep 3; grep -iE "ucm|platform-soc|card|profile|mt6789|alsa" /tmp/pa.log | tail -40; echo ---sinks---; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 pactl list short cards; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 pactl list short sinks'
