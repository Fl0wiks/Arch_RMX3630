#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'echo == mounts; grep -E " /dev | /dev/| /sys " /proc/self/mountinfo; echo == stat; stat -c "%n %y %U %G %a" /dev /dev/input /dev/input/event0 /dev/uinput; echo == udevd; systemctl status systemd-udevd --no-pager 2>&1 | head -8; echo == rules; ls /etc/udev/rules.d/; echo == trigger test; udevadm trigger --action=add --sysname-match=event0; sleep 1; ls -la /dev/input/ | head; echo == devtmpfs?; zcat /proc/config.gz | grep -E "CONFIG_DEVTMPFS"' 2>&1 | head -40
