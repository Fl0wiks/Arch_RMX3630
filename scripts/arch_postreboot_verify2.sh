#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=5 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
for ip in 172.16.42.1 192.168.0.105; do
echo "===== via $ip"
timeout 25 $SSH root@$ip 'echo == failed; systemctl --failed --no-pager --plain 2>&1 | head -5
echo == svc; for s in rmx3630-wifi rmx3630-mtp rmx3630-phosh-direct user-runtime-dir@10000 avahi-daemon sshd; do echo -n "$s: "; systemctl is-active $s; done
echo == net; ip -br addr show wlan0; ip -br addr show usb0
echo == wifi-journal; journalctl -b -k --no-pager 2>/dev/null | grep -E "kalRequestFirmware|regulatory.db|wlanProbe: probe success|wlanRemove|hw_rst|completion timeout|cfg80211: Loading|cfg80211: failed" | tail -12
echo == wifi-svc; journalctl -b -u rmx3630-wifi --no-pager -n 6 2>&1 | tail -6' 2>&1 | tail -30
done
