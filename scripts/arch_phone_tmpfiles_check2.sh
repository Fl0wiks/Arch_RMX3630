#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'echo == userspace 12:46; journalctl -b --no-pager -o short-precise --since "2026-12-30 12:46:00" --until "2026-12-30 12:46:40" 2>/dev/null | grep -v " kernel:" | grep -v "sshd\[" | head -60; echo == tmp.conf; cat /usr/lib/tmpfiles.d/tmp.conf 2>&1; echo == systemd.conf; cat /usr/lib/tmpfiles.d/systemd.conf 2>&1 | head -60; echo == etc tmpfiles; ls -la /etc/tmpfiles.d/ 2>&1' 2>&1 | head -140
