#!/usr/bin/env bash
S=/mnt/a/LinuxRMX3630/scripts/arch_rssh.sh
bash "$S" 'journalctl -b -k --no-pager -o short-precise 2>/dev/null | grep -i -E "firmware|\.cfg|eeprom|txpower|wlanGetConfig|kalRequest|active_channel|passive_channel" | head -80' 2>&1
