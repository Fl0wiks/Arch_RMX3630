#!/usr/bin/env bash
S=/mnt/a/LinuxRMX3630/scripts/arch_rssh.sh
sleep 25
for i in $(seq 1 30); do
  if bash "$S" 'echo up' >/dev/null 2>&1; then
    echo "ssh up after $i tries"
    break
  fi
  sleep 4
done
sleep 20
bash "$S" 'echo == uptime; uptime; echo == svc; systemctl is-active rmx3630-wifi; systemctl status rmx3630-wifi --no-pager -l 2>&1 | head -25; echo == link; ip -br link show wlan0; ip addr show wlan0; echo == iw; iw dev 2>&1 | head -20; echo == scan; timeout 15 iw dev wlan0 scan 2>&1 | grep -E "^BSS|SSID|signal" | head -30; echo == nm; nmcli device status 2>&1 | head -8; nmcli device wifi list 2>&1 | head -15; echo == journal; journalctl -b -k --no-pager -o short-precise 2>/dev/null | grep -v scmi | grep -i -E "Direct firmware|wlanProbe|wlanRemove|wlan0|WMT.*timeout|assert|opId|probe success|WIFI_write|driver_loaded|halSetDriverOwn|FW OWN|WMT-CORE.*hw_rst|opfunc_hw_rst" | tail -50' 2>&1
