#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'udevadm control --log-priority=debug; echo set_rc=$?
nohup python3 /tmp/uinput_hold.py >/tmp/uinput_hold.log 2>&1 &
sleep 2
ls -la /dev/input/
echo == udevlog
journalctl -b -u systemd-udevd --no-pager -n 60 2>/dev/null | grep -i -E "event5|input1|node|mknod|error|fail|worker|event" | tail -30
udevadm control --log-priority=info
echo done' 2>&1 | tail -50
