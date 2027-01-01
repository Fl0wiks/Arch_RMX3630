#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
timeout 15 $SSH root@172.16.42.1 'pacman -Q | wc -l; pacman -Dk 2>&1 | tail -2; df -h / | tail -1; hostname 2>/dev/null || cat /etc/hostname; pacman -Q gnome-console wireless-regdb vte4 libgtop 2>&1' 2>&1 | tail -10
