#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'P=$(pidof systemd-udevd | awk "{print \$1}"); echo "udevd pid=$P"; grep -E " /dev | / " /proc/$P/mountinfo | head -5; echo == nsenter ls; nsenter -t $P -m ls -la /dev/input/ 2>&1 | head; echo == self; grep -E " /dev | / " /proc/self/mountinfo | head -5; echo == test mknod; mknod /dev/input/testnode c 13 69 && ls -la /dev/input/testnode && rm /dev/input/testnode; echo == udevd unit; systemctl cat systemd-udevd.service 2>&1 | head -40; echo == udevd args; tr "\0" " " < /proc/$P/cmdline; echo' 2>&1 | head -80
