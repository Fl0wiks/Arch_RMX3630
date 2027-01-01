#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
for i in 1 2 3; do
  timeout 15 $SSH root@192.168.0.105 'systemctl restart rmx3630-mtp.service; sleep 2; systemctl is-active rmx3630-mtp.service; systemctl is-active avahi-daemon; journalctl -b -u rmx3630-mtp.service --no-pager -n 5 2>&1 | tail -5' 2>&1 && break
  sleep 1
done
