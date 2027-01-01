#!/usr/bin/env bash
# Usage: arch_phone_ui.sh launch <cmd...> | shot <name> | close <pattern>
set -uo pipefail
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
SCP="scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
action="$1"; shift
case "$action" in
  launch)
    cmd="$*"
    $SSH root@192.168.0.105 "DBUS=\$(tr '\0' '\n' < /proc/\$(pgrep -x phosh | head -1)/environ | sed -n 's/^DBUS_SESSION_BUS_ADDRESS=//p')
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 XDG_SESSION_TYPE=wayland DBUS_SESSION_BUS_ADDRESS=\"\$DBUS\" setsid $cmd >/tmp/ui-app.log 2>&1 < /dev/null &
sleep 5
tail -5 /tmp/ui-app.log" 2>&1
    ;;
  shot)
    name="${1:-screen}"
    $SSH root@192.168.0.105 'runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 timeout 10 grim /tmp/screen.png; echo grim_rc=$?; ls -la /tmp/screen.png' 2>&1
    $SCP root@192.168.0.105:/tmp/screen.png "$base/$name.png" 2>&1
    cp -f "$base/$name.png" "/mnt/a/LinuxRMX3630/work/$name.png"
    ls -la "/mnt/a/LinuxRMX3630/work/$name.png"
    ;;
  run)
    $SSH root@192.168.0.105 "$*" 2>&1
    ;;
esac
