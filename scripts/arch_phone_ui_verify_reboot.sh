#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
SCP="scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SCP /mnt/a/LinuxRMX3630/work/touch.py /mnt/a/LinuxRMX3630/work/uinput_type.py root@172.16.42.1:/tmp/ 2>&1
timeout 50 $SSH root@172.16.42.1 'set -e
timeout 4 python3 /tmp/touch.py swipe 540 2000 400; sleep 0.6
timeout 4 python3 /tmp/touch.py tap 410 1500; sleep 0.8
timeout 10 python3 /tmp/uinput_type.py "rmx3630"; sleep 0.4
timeout 4 python3 /tmp/touch.py tap 540 1368; sleep 1.8
DBUS=$(tr "\0" "\n" < /proc/$(pgrep -x phosh | head -1)/environ | sed -n "s/^DBUS_SESSION_BUS_ADDRESS=//p")
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 timeout 8 grim /tmp/ui_home.png
timeout 4 python3 /tmp/touch.py swipe 540 2380 1200; sleep 1.0
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 timeout 8 grim /tmp/ui_grid.png
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 XDG_SESSION_TYPE=wayland DBUS_SESSION_BUS_ADDRESS="$DBUS" setsid /usr/bin/nautilus >/tmp/nautilus.log 2>&1 < /dev/null &
sleep 2.5
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 timeout 8 grim /tmp/ui_files.png
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 XDG_SESSION_TYPE=wayland DBUS_SESSION_BUS_ADDRESS="$DBUS" setsid /usr/bin/kgx >/tmp/kgx.log 2>&1 < /dev/null &
sleep 2.5
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 timeout 8 grim /tmp/ui_term.png
ls -la /tmp/ui_*.png' 2>&1 | tail -10
for n in ui_home ui_grid ui_files ui_term; do
  timeout 15 $SSH root@172.16.42.1 "cat /tmp/$n.png" > "$base/$n.png" 2>/dev/null
  cp -f "$base/$n.png" "/mnt/a/LinuxRMX3630/work/$n.png"
done
ls -la /mnt/a/LinuxRMX3630/work/ui_*.png
