#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'ps -eo pid,stat,args | grep -E "uinput|touch.py|grim|python3" | grep -v grep; echo == inputdevs; grep -E "^N: Name" /proc/bus/input/devices; echo == uinput-dmesg; dmesg 2>/dev/null | tail -5; echo == test; timeout 5 python3 /tmp/uinput_type.py "1"; echo rc=$?' 2>&1 | tail -30
