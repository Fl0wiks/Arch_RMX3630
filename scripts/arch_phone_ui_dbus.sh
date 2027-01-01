#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'DBUS=$(tr "\0" "\n" < /proc/$(pgrep -x phosh | head -1)/environ | sed -n "s/^DBUS_SESSION_BUS_ADDRESS=//p")
echo "DBUS=$DBUS"
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 DBUS_SESSION_BUS_ADDRESS="$DBUS" busctl --user list 2>&1 | head -25
echo == introspect shell
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 DBUS_SESSION_BUS_ADDRESS="$DBUS" gdbus introspect --session --dest org.gnome.Shell --object-path /org/gnome/Shell 2>&1 | head -40
echo == input devices
for d in /sys/class/input/event*; do echo "$d: $(cat $d/device/name 2>/dev/null)"; done
ls -la /dev/input/ | head -20' 2>&1 | head -90
