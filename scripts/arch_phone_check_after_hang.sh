#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
timeout 15 $SSH root@192.168.0.105 'echo OK; uptime; ls -la /tmp/s?.png 2>&1; ps -eo pid,stat,user,args | grep -E "phoc|phosh|grim|python3|touch|uinput" | grep -v grep | head -20; ls -la /dev/input/' 2>&1 | tail -30
