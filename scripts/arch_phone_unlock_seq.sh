#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'set -x
timeout 5 python3 /tmp/touch.py swipe 540 2000 400; sleep 0.6
timeout 5 python3 /tmp/touch.py tap 410 1500; sleep 0.8
timeout 10 python3 /tmp/uinput_type.py "rmx3630"; sleep 0.5
timeout 5 python3 /tmp/touch.py tap 540 1437; sleep 1.0
echo done' 2>&1 | tail -20
