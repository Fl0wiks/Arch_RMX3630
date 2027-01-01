#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
timeout 25 $SSH root@172.16.42.1 'set -e
rm -f /home/user/mtp_test.txt
runuser -u user -- env HOME=/home/user XDG_CONFIG_HOME=/home/user/.config XDG_CONFIG_DIRS=/etc/xdg xdg-user-dirs-update 2>&1 || true
for d in Desktop Documents Downloads Music Pictures Videos Public Templates; do mkdir -p /home/user/$d; chown user:user /home/user/$d; done
ls -la /home/user/
systemctl enable --now avahi-daemon 2>&1 | tail -2
systemctl is-active avahi-daemon
sed -i "/^loop_on_disconnect/a show_hidden_files 0x0" /etc/umtprd/umtprd.conf
grep -n "show_hidden\|loop_on" /etc/umtprd/umtprd.conf
echo OK' 2>&1 | tail -25
