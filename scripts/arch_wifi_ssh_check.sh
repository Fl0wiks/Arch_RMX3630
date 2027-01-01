#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
echo "=== ssh wifi root"
$SSH root@192.168.0.105 'echo OK; hostname; date; timedatectl 2>&1 | head -8; echo == nm; ls -la /etc/NetworkManager/system-connections/; echo == internet; curl -sI -m 10 https://archlinuxarm.org 2>&1 | head -3; echo == pacman; pacman -Q | wc -l; ls /var/lib/pacman/sync/; echo == avahi; systemctl is-active avahi-daemon 2>&1; systemctl is-enabled sshd 2>&1; echo == user-ssh; getent passwd user; grep -E "^user:" /etc/shadow | cut -c1-30' 2>&1
echo "=== ssh wifi user"
$SSH user@192.168.0.105 'echo USER_OK; id; pwd' 2>&1
