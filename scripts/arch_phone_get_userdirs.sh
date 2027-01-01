#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
timeout 15 $SSH root@172.16.42.1 'cat /home/user/.config/user-dirs.dirs 2>&1; echo ==; ls -la /home/user/.config/' 2>&1 | head -30
