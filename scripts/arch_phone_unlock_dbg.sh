#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
SCP="scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 grim /tmp/s0.png
timeout 5 python3 /tmp/touch.py swipe 540 2000 400; sleep 0.6
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 grim /tmp/s1.png
timeout 5 python3 /tmp/touch.py tap 410 1500; sleep 0.8
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 grim /tmp/s2.png
timeout 12 python3 /tmp/uinput_type.py "rmx3630"; echo type_rc=$?; sleep 0.3
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 grim /tmp/s3.png
timeout 5 python3 /tmp/touch.py tap 540 1425; sleep 2.0
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 grim /tmp/s4.png
ls -la /tmp/s?.png' 2>&1 | tail -12
for i in 0 1 2 3 4; do $SCP root@192.168.0.105:/tmp/s$i.png "$base/s$i.png" 2>/dev/null; done
ls -la "$base"/s?.png 2>&1
