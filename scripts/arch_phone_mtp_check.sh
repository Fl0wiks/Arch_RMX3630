#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
timeout 20 $SSH root@172.16.42.1 'ls -la /home/user/ | head -20; cat /home/user/mtp_test.txt 2>&1; echo == journal; journalctl -b -u rmx3630-mtp.service --no-pager -n 15 2>&1 | tail -15' 2>&1 | tail -30
