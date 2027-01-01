#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'echo == journal-window; journalctl -b --no-pager -o short-precise --since "2026-12-30 12:45:30" --until "2026-12-30 12:47:40" 2>/dev/null | grep -v -E "session|sshd|systemd-logind.*Removed" | head -60; echo == tmpfiles; systemctl list-timers --all --no-pager 2>&1 | head -15; echo == pacman-hooks; ls /usr/share/libalpm/hooks/ 2>&1 | head -20; echo == wayland-clean; journalctl -b --no-pager 2>/dev/null | grep -i -E "wayland-0|removing.*run|runtime" | head -20' 2>&1 | head -110
