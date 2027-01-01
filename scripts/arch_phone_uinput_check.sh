#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'ls -la /dev/uinput 2>&1; modprobe uinput 2>&1; echo modprobe_rc=$?; ls -la /dev/uinput 2>&1; lsmod | grep uinput; zcat /proc/config.gz | grep -i UINPUT; find /lib/modules -name "uinput*" 2>/dev/null | head' 2>&1 | tail -20
