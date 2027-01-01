#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'python3 /tmp/uinput_hold.py >/tmp/uinput_hold.log 2>&1 &
sleep 0.5
timeout 3 udevadm monitor --udev --kernel --subsystem-match=input 2>&1 | head -30
echo == udev info
udevadm info --path=/sys/class/input/event5 2>&1 | head -20
ls -la /dev/input/event5 2>&1
echo == udevdata
ls /run/udev/data/ 2>/dev/null | grep -E "c13:" | tail -5
echo == journal udev
journalctl -b -u systemd-udevd --no-pager 2>/dev/null | tail -10
wait
cat /tmp/uinput_hold.log' 2>&1 | tail -60
