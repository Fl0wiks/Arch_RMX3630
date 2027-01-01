#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
timeout 20 $SSH root@172.16.42.1 'timeout 4 python3 /tmp/touch.py tap 130 500; sleep 1.5
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 timeout 8 grim /tmp/f2.png
ls -la /tmp/f2.png' 2>&1 | tail -3
timeout 10 $SSH root@172.16.42.1 'cat /tmp/f2.png' > "$base/f2.png" 2>/dev/null
cp -f "$base/f2.png" /mnt/a/LinuxRMX3630/work/f2.png
ls -la /mnt/a/LinuxRMX3630/work/f2.png
