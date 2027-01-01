#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'echo == udevdata c13:69; cat /run/udev/data/c13:69 2>&1; echo; echo == rules file; cat /etc/udev/rules.d/99-rmx3630-device-permissions.rules; echo == default rules; ls /usr/lib/udev/rules.d/ | head -30; echo == grep nodev; grep -rn "nodev\|OPTIONS" /usr/lib/udev/rules.d/*.rules /etc/udev/rules.d/*.rules 2>/dev/null | grep -i "nodev" | head; echo == journal event5; journalctl -b --no-pager -o short-precise 2>/dev/null | grep -E "event5|input14|input13|c13:69|udev-worker" | tail -20; echo == udevadm test; python3 /tmp/uinput_hold.py >/dev/null 2>&1 & sleep 1; udevadm test /sys/class/input/event5 2>&1 | tail -30; wait' 2>&1 | tail -90
