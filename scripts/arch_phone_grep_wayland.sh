#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'grep -rn "wayland-0\|/run/user" /usr/local /etc/systemd /usr/lib/tmpfiles.d 2>/dev/null | head -30; echo == tmpfiles-all; ls /usr/lib/tmpfiles.d/; echo == clean-now-test; touch -d "2026-12-24 20:35" /run/user/10000/testfile; systemd-tmpfiles --clean 2>&1 | head -5; ls -la /run/user/10000/testfile 2>&1; rm -f /run/user/10000/testfile' 2>&1 | head -60
