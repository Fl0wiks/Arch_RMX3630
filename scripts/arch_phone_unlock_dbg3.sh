#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
timeout 40 $SSH root@172.16.42.1 'timeout 4 python3 /tmp/touch.py swipe 540 2000 400; sleep 0.6
timeout 4 python3 /tmp/touch.py tap 410 1500; sleep 0.8
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 timeout 8 grim /tmp/k1.png
timeout 10 python3 /tmp/uinput_type.py "rmx3630"; echo type_rc=$?; sleep 0.5
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 timeout 8 grim /tmp/k2.png
timeout 4 python3 /tmp/touch.py tap 540 1368; sleep 3.0
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 timeout 8 grim /tmp/k3.png
ls -la /tmp/k?.png' 2>&1 | tail -10
for n in k1 k2 k3; do timeout 10 $SSH root@172.16.42.1 "cat /tmp/$n.png" > "$base/$n.png" 2>/dev/null; cp -f "$base/$n.png" /mnt/a/LinuxRMX3630/work/$n.png; done
ls -la /mnt/a/LinuxRMX3630/work/k?.png
