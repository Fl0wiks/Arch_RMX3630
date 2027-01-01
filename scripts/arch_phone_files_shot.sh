#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
timeout 30 $SSH root@172.16.42.1 'DBUS=$(tr "\0" "\n" < /proc/$(pgrep -x phosh | head -1)/environ | sed -n "s/^DBUS_SESSION_BUS_ADDRESS=//p")
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 XDG_SESSION_TYPE=wayland DBUS_SESSION_BUS_ADDRESS="$DBUS" setsid /usr/bin/nautilus >/tmp/nautilus.log 2>&1 < /dev/null &
sleep 2.5
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 timeout 8 grim /tmp/f1.png
timeout 4 python3 /tmp/touch.py swipe 540 2390 1200; sleep 1.0
timeout 4 python3 /tmp/touch.py swipe 540 2390 1200; sleep 1.2
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 timeout 8 grim /tmp/g1.png
ls -la /tmp/f1.png /tmp/g1.png' 2>&1 | tail -5
for n in f1 g1; do timeout 10 $SSH root@172.16.42.1 "cat /tmp/$n.png" > "$base/$n.png" 2>/dev/null; cp -f "$base/$n.png" /mnt/a/LinuxRMX3630/work/$n.png; done
ls -la /mnt/a/LinuxRMX3630/work/f1.png /mnt/a/LinuxRMX3630/work/g1.png
