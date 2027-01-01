#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
SCP="scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SCP /mnt/a/LinuxRMX3630/arch-overlay/etc/systemd/system/rmx3630-phosh-direct.service root@192.168.0.105:/etc/systemd/system/rmx3630-phosh-direct.service 2>&1
$SSH root@192.168.0.105 'chmod 0644 /etc/systemd/system/rmx3630-phosh-direct.service
systemctl daemon-reload
systemctl restart rmx3630-phosh-direct.service
echo restart_rc=$?
sleep 8
systemctl is-active rmx3630-phosh-direct.service
systemctl is-active user-runtime-dir@10000.service
ls -la /run/user/10000/
ps -eo pid,user,args | grep -E "phosh|phoc|squeek|dbus-run" | grep -v grep | head' 2>&1 | tail -30
