#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
SCP="scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'DBUS=$(tr "\0" "\n" < /proc/$(pgrep -x phosh | head -1)/environ | sed -n "s/^DBUS_SESSION_BUS_ADDRESS=//p")
echo "DBUS=$DBUS"
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 DBUS_SESSION_BUS_ADDRESS="$DBUS" setsid /usr/bin/nautilus >/tmp/nautilus.log 2>&1 < /dev/null &
sleep 6
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 timeout 10 grim /tmp/screen.png
echo grim_rc=$?
ls -la /tmp/screen.png /tmp/nautilus.log
tail -10 /tmp/nautilus.log
ps -eo pid,user,args | grep -E "nautilus|gvfs-udisks" | grep -v grep' 2>&1
$SCP root@192.168.0.105:/tmp/screen.png "$base/screen_files.png" 2>&1
cp -f "$base/screen_files.png" /mnt/a/LinuxRMX3630/work/screen_files.png
ls -la /mnt/a/LinuxRMX3630/work/screen_files.png
