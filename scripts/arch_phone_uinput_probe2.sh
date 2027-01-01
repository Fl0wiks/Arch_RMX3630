#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
SCP="scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SCP /mnt/a/LinuxRMX3630/work/uinput_hold.py root@192.168.0.105:/tmp/uinput_hold.py 2>&1
$SSH root@192.168.0.105 'python3 /tmp/uinput_hold.py >/tmp/uinput_hold.log 2>&1 &
sleep 1.5
cat /tmp/uinput_hold.log
echo == input class
ls -la /sys/class/input/
echo == dev
ls -la /dev/input/
echo == devices
cat /proc/bus/input/devices | tail -25
echo == journal
journalctl -b --no-pager 2>/dev/null | grep -i -E "uinput|typer|input:" | tail -10
sleep 5
cat /tmp/uinput_hold.log' 2>&1 | tail -70
