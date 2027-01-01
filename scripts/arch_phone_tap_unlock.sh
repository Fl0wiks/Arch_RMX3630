#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
timeout 20 $SSH root@172.16.42.1 'timeout 4 python3 /tmp/touch.py tap 540 1368; sleep 2.5; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 timeout 8 grim /tmp/u1.png; ls -la /tmp/u1.png' 2>&1 | tail -4
timeout 10 $SSH root@172.16.42.1 'cat /tmp/u1.png' > "$base/u1.png" 2>/dev/null
cp -f "$base/u1.png" /mnt/a/LinuxRMX3630/work/u1.png
ls -la /mnt/a/LinuxRMX3630/work/u1.png
