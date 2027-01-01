#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'python3 /tmp/uinput_type.py "" 8 >/tmp/uinput.log 2>&1 &
sleep 2
echo == devices
grep -A 6 "rmx3630-typer" /proc/bus/input/devices
echo == evdev
for e in /sys/class/input/event*; do n=$(cat $e/device/name 2>/dev/null); [ "$n" = "rmx3630-typer" ] && { echo $e; udevadm info --query=property --name=/dev/$(basename $e) | grep -E "ID_INPUT|NAME|KEY"; }
done
echo == journal
journalctl -b --no-pager 2>/dev/null | grep -i -E "libinput|typer|input.*keyboard|phoc.*input" | tail -15
wait
cat /tmp/uinput.log' 2>&1 | tail -40
