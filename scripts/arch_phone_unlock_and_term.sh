#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
timeout 40 $SSH root@192.168.0.105 'timeout 4 python3 /tmp/touch.py swipe 540 2000 400; sleep 0.6
timeout 4 python3 /tmp/touch.py tap 410 1500; sleep 0.8
timeout 10 python3 /tmp/uinput_type.py "rmx3630"; sleep 0.4
timeout 4 python3 /tmp/touch.py tap 540 1368; sleep 1.5
DBUS=$(tr "\0" "\n" < /proc/$(pgrep -x phosh | head -1)/environ | sed -n "s/^DBUS_SESSION_BUS_ADDRESS=//p")
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 XDG_SESSION_TYPE=wayland DBUS_SESSION_BUS_ADDRESS="$DBUS" setsid /usr/bin/kgx >/tmp/kgx.log 2>&1 < /dev/null &
sleep 3
echo == ps; ps -eo pid,user,args | grep -E "kgx|nautilus|phosh " | grep -v grep
echo == kgxlog; tail -5 /tmp/kgx.log
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 timeout 8 grim /tmp/term.png; echo grim_rc=$?; ls -la /tmp/term.png' 2>&1 | tail -12
timeout 15 $SSH root@192.168.0.105 'cat /tmp/term.png' > "$base/term.png" 2>/dev/null
cp -f "$base/term.png" /mnt/a/LinuxRMX3630/work/term.png
ls -la /mnt/a/LinuxRMX3630/work/term.png
