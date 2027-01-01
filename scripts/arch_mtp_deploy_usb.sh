#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
SCP="scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@172.16.42.1 'mkdir -p /etc/umtprd' 2>&1
for i in 1 2 3; do
  $SCP /mnt/a/LinuxRMX3630/arch-overlay/usr/local/bin/umtprd root@172.16.42.1:/usr/local/bin/umtprd && break
  sleep 1
done
for i in 1 2 3; do
  $SCP /mnt/a/LinuxRMX3630/arch-overlay/etc/umtprd/umtprd.conf root@172.16.42.1:/etc/umtprd/umtprd.conf && break
  sleep 1
done
for i in 1 2 3; do
  $SCP /mnt/a/LinuxRMX3630/arch-overlay/usr/local/sbin/rmx3630-mtp-service root@172.16.42.1:/usr/local/sbin/rmx3630-mtp-service && break
  sleep 1
done
for i in 1 2 3; do
  $SCP /mnt/a/LinuxRMX3630/arch-overlay/etc/systemd/system/rmx3630-mtp.service root@172.16.42.1:/etc/systemd/system/rmx3630-mtp.service && break
  sleep 1
done
$SSH root@172.16.42.1 'ls -la /usr/local/bin/umtprd /etc/umtprd/umtprd.conf /usr/local/sbin/rmx3630-mtp-service /etc/systemd/system/rmx3630-mtp.service
chmod 0755 /usr/local/bin/umtprd /usr/local/sbin/rmx3630-mtp-service
chmod 0644 /etc/umtprd/umtprd.conf /etc/systemd/system/rmx3630-mtp.service
/usr/local/bin/umtprd -conf /etc/umtprd/umtprd.conf -cmd:unlock 2>&1 | head -3 || true
systemctl daemon-reload
systemctl enable rmx3630-mtp.service 2>&1
echo READY' 2>&1 | tail -15
