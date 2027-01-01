#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'echo == phoc env; tr "\0" "\n" < /proc/1374/environ | sort; echo == sockets; ss -xlp 2>/dev/null | grep -i -E "wayland|dbus" | head -20; echo == find; find /run/user/10000 /tmp /var/run -maxdepth 2 \( -type s -o -name "wayland*" \) 2>/dev/null | head -30; echo == ls; ls -la /run/user/10000/ 2>&1; ls -la /run/user/10000/wayland* 2>&1; echo == grimtest; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 grim /tmp/t.png 2>&1; echo rc=$?; echo == grimtest2; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 grim /tmp/t2.png 2>&1; echo rc=$?' 2>&1 | head -80
