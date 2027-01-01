#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
SCP="scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SCP /mnt/a/LinuxRMX3630/arch-overlay/sbin/rmx3630-systemd-wrapper root@172.16.42.1:/usr/bin/rmx3630-systemd-wrapper 2>&1
timeout 20 $SSH root@172.16.42.1 'chmod 0755 /usr/bin/rmx3630-systemd-wrapper
ls -ld /lib /lib/firmware/regulatory.db 2>&1
echo == hashes phone
sha256sum /usr/bin/rmx3630-systemd-wrapper /usr/local/sbin/rmx3630-mtp-service /etc/umtprd/umtprd.conf /etc/systemd/system/rmx3630-mtp.service /etc/systemd/system/rmx3630-phosh-direct.service /etc/udev/rules.d/99-rmx3630-hide-stock-volumes.rules /home/user/.config/gtk-3.0/bookmarks /home/user/.config/gtk-4.0/bookmarks /vendor/firmware/wifi.cfg /vendor/firmware/wifi_sigma.cfg /vendor/firmware/txpowerctrl.cfg /usr/local/bin/umtprd
echo == root dir
ls -la /root/ | head -10' 2>&1 | tail -30
