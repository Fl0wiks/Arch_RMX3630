#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'echo == unix; grep -i -E "wayland|dbus" /proc/net/unix | head -20; echo == phoc-fd; ls -l /proc/1374/fd 2>&1 | head -30; echo == cwd; readlink /proc/1374/cwd; echo == phoc-env; tr "\0" "\n" < /proc/1374/environ; echo == tmp; ls -la /tmp | head -30; echo == find; find / -maxdepth 4 -name "wayland-0" 2>/dev/null | head' 2>&1 | head -90
