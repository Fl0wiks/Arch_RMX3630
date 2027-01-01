#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'grep -A 8 -B 1 "Name=\"touchpanel\"" /proc/bus/input/devices | head -40; echo == abs; cat /sys/class/input/event0/device/capabilities/abs; echo; cat /sys/class/input/event0/device/capabilities/key; echo; python3 -c "import evdev" 2>&1' 2>&1 | head -50
