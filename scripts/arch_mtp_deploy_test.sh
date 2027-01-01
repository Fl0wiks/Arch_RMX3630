#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
SCP="scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
mkdir -p /mnt/a/LinuxRMX3630/arch-overlay/usr/local/bin
cp -f ~/rmx3630-build/umtp-responder/umtprd /mnt/a/LinuxRMX3630/arch-overlay/usr/local/bin/umtprd
chmod 0755 /mnt/a/LinuxRMX3630/arch-overlay/usr/local/bin/umtprd
$SSH root@192.168.0.105 'ls -la /sys/class/power_supply/ 2>&1; ls -la /sys/class/power_supply/battery/capacity 2>&1' 2>&1
$SSH root@192.168.0.105 'mkdir -p /etc/umtprd' 2>&1
$SCP /mnt/a/LinuxRMX3630/arch-overlay/usr/local/bin/umtprd root@192.168.0.105:/usr/local/bin/umtprd 2>&1
$SCP /mnt/a/LinuxRMX3630/arch-overlay/etc/umtprd/umtprd.conf root@192.168.0.105:/etc/umtprd/umtprd.conf 2>&1
$SCP /mnt/a/LinuxRMX3630/arch-overlay/usr/local/sbin/rmx3630-mtp-service root@192.168.0.105:/usr/local/sbin/rmx3630-mtp-service 2>&1
$SCP /mnt/a/LinuxRMX3630/arch-overlay/etc/systemd/system/rmx3630-mtp.service root@192.168.0.105:/etc/systemd/system/rmx3630-mtp.service 2>&1
timeout 40 $SSH root@192.168.0.105 'chmod 0755 /usr/local/bin/umtprd /usr/local/sbin/rmx3630-mtp-service
chmod 0644 /etc/umtprd/umtprd.conf /etc/systemd/system/rmx3630-mtp.service
systemctl daemon-reload
systemctl enable --now rmx3630-mtp.service
sleep 2
systemctl status rmx3630-mtp.service --no-pager -l 2>&1 | head -20
echo == umtprd
ps -eo pid,user,args | grep umtprd | grep -v grep
echo == gadget
cat /sys/kernel/config/usb_gadget/rmx3630/UDC; echo
ls /sys/kernel/config/usb_gadget/rmx3630/functions/
ls /sys/kernel/config/usb_gadget/rmx3630/configs/c.1/
ls -la /dev/ffs-mtp/ 2>&1
echo == udcstate
cat /sys/class/udc/musb-hdrc/state 2>&1' 2>&1 | tail -40
