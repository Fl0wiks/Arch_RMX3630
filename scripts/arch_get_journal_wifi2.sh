#!/usr/bin/env bash
S=/mnt/a/LinuxRMX3630/scripts/arch_rssh.sh
bash "$S" 'journalctl -b -k --no-pager -o short-precise 2>/dev/null | grep -v "scmi" | grep -i -E "Direct firmware|sysfs fallback|\.cfg|eeprom|txpower|kalRequest|wlanGetConfig|active_channel|passive_channel|wlanProbe|wlanRemove|WMT.*timeout|assert|firmware.*wlan|18000000.wifi" | head -80' 2>&1
