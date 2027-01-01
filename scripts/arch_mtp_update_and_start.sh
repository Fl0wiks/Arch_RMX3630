#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH_USB="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
SCP_USB="scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SCP_USB /mnt/a/LinuxRMX3630/arch-overlay/usr/local/sbin/rmx3630-mtp-service root@172.16.42.1:/usr/local/sbin/rmx3630-mtp-service 2>&1
$SSH_USB root@172.16.42.1 'chmod 0755 /usr/local/sbin/rmx3630-mtp-service; echo copied' 2>&1
SSH_WIFI="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
for i in 1 2 3; do
  timeout 12 $SSH_WIFI root@192.168.0.105 'systemctl restart rmx3630-mtp.service' 2>&1 && break
  sleep 1
done
sleep 3
for i in 1 2 3; do
  out=$(timeout 15 $SSH_WIFI root@192.168.0.105 'systemctl status rmx3630-mtp.service --no-pager -l 2>&1 | head -14; echo == umtprd; ps -eo pid,user,args | grep umtprd | grep -v grep; echo == gadget; cat /sys/kernel/config/usb_gadget/rmx3630/UDC; echo; ls /sys/kernel/config/usb_gadget/rmx3630/configs/c.1/; echo == ffs; ls -la /dev/ffs-mtp/ 2>&1; echo == state; cat /sys/class/udc/musb-hdrc/state 2>&1; echo == journal; journalctl -b -u rmx3630-mtp.service --no-pager -n 12 2>&1' 2>&1)
  if [ -n "$out" ]; then echo "$out"; break; fi
  sleep 1
done
