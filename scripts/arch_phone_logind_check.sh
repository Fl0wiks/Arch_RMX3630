#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'echo == runtime-unit; systemctl status user-runtime-dir@10000.service --no-pager -l 2>&1 | head -20; echo == log10000; journalctl -b --no-pager -o short-precise 2>/dev/null | grep -v " kernel:" | grep -E "10000|user-runtime|logind|phosh-direct|phoc|wayland" | grep -v "sshd\[" | head -60' 2>&1 | head -90
