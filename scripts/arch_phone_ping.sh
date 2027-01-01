#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
echo "== ping wifi"; ping -c 2 -W 2 192.168.0.105 2>&1 | tail -3
echo "== ssh wifi"; $SSH root@192.168.0.105 'echo WIFI_OK; uptime' 2>&1 | tail -3
echo "== ssh usb"; $SSH root@172.16.42.1 'echo USB_OK; uptime; ip -br addr show wlan0' 2>&1 | tail -5
