#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=5 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
ip=
for i in $(seq 1 40); do
  for cand in 172.16.42.1 192.168.0.105; do
    if timeout 6 $SSH root@$cand 'echo ok' >/dev/null 2>&1; then ip=$cand; break; fi
  done
  [ -n "$ip" ] && break
  sleep 3
done
echo "SSH reachable at: $ip"
[ -n "$ip" ] || exit 1
sleep 12
timeout 40 $SSH root@$ip 'echo == uptime; uptime; date
echo == failed; systemctl --failed --no-pager 2>&1 | head -10
echo == services; for s in rmx3630-wifi rmx3630-mtp rmx3630-phosh-direct user-runtime-dir@10000 avahi-daemon sshd NetworkManager; do echo -n "$s: "; systemctl is-active $s; done
echo == net; ip -br addr show wlan0 usb0
nmcli -t -f DEVICE,STATE,CONNECTION device status 2>&1 | grep -E "wlan0|usb0" 
echo == wifi log; journalctl -b -k --no-pager 2>/dev/null | grep -E "kalRequestFirmware|regulatory.db|wlanProbe: probe success|wlanRemove|hw_rst|completion timeout|cfg80211" | tail -15
echo == gadget; cat /sys/kernel/config/usb_gadget/rmx3630/UDC; echo; ls /sys/kernel/config/usb_gadget/rmx3630/functions/; ls /sys/kernel/config/usb_gadget/rmx3630/configs/c.1/; ps -eo pid,args | grep umtprd | grep -v grep
echo == mtp svc; journalctl -b -u rmx3630-mtp.service --no-pager -n 5 2>&1 | tail -5
echo == udev; for d in sdc4 sdc9 sdc10 sdc18 sdc19 sdc20 sdc71; do echo -n "$d: "; busctl --system get-property org.freedesktop.UDisks2 /org/freedesktop/UDisks2/block_devices/$d org.freedesktop.UDisks2.Block HintIgnore 2>&1; done
echo == home; ls /home/user; cat /home/user/.config/gtk-3.0/bookmarks
echo == wayland; ls -la /run/user/10000/wayland-0 2>&1
echo == console; grep -E "^(Name|Exec|NoDisplay)=" /usr/share/applications/org.gnome.Console.desktop | head -4; command -v kgx' 2>&1
