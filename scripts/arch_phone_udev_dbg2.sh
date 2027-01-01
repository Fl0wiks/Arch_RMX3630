#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'echo == ps; ps -eo pid,user,args | grep udev | grep -v grep; echo == dev mount in udevd; grep " /dev " /proc/647/mountinfo; echo == unit rest; systemctl cat systemd-udevd.service 2>&1 | sed -n "40,90p"; echo == enable debug; udevadm control --log-priority=debug; python3 /tmp/uinput_hold.py >/tmp/uinput_hold.log 2>&1 & sleep 2; ls -la /dev/input/; echo == logs; journalctl -b -u systemd-udevd --no-pager -o short-precise --since "2026-12-30 13:05:00" 2>/dev/null | grep -i -E "event5|input1|node|mknod|error|fail|worker" | tail -40; udevadm control --log-priority=info; wait' 2>&1 | tail -80
