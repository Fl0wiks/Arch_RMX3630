#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'ps aux | grep pulse | grep -v grep; echo ---; ls -la /run/user/10000/pulse/ 2>&1; echo ---; cat /run/user/10000/pulseaudio.log 2>&1 | tail -20; echo ---try---; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 pulseaudio --start --exit-idle-time=-1 -vvv 2>&1 | tail -20; sleep 2; ps aux | grep pulse | grep -v grep; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 pactl info 2>&1 | head -5'
