#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
timeout 25 $SSH root@192.168.0.105 'timeout 4 python3 /tmp/touch.py swipe 540 2000 400; sleep 0.6
timeout 4 python3 /tmp/touch.py tap 410 1500; sleep 0.8
timeout 10 python3 /tmp/uinput_type.py "$(printf "rmx3630\n")"; echo type_rc=$?; sleep 2.5
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 timeout 8 grim /tmp/unlock_enter.png; echo grim_rc=$?; ls -la /tmp/unlock_enter.png' 2>&1 | tail -8
timeout 15 $SSH root@192.168.0.105 'cat /tmp/unlock_enter.png' > "$base/unlock_enter.png" 2>/dev/null
ls -la "$base/unlock_enter.png"
