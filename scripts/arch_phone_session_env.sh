#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'for p in 1371 1374 1457 1508; do echo "== $p $(tr "\0" " " < /proc/$p/cmdline | cut -c1-60)"; tr "\0" "\n" < /proc/$p/environ | grep -E "DBUS_SESSION_BUS_ADDRESS|WAYLAND_DISPLAY|XDG_RUNTIME_DIR|DISPLAY"; done; echo == socket; ls -la /run/user/10000/ 2>/dev/null; ls -la /run/user/10000/dbus-1 2>/dev/null; find /run/user/10000 -maxdepth 2 -type s 2>/dev/null' 2>&1
