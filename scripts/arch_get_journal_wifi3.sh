#!/usr/bin/env bash
S=/mnt/a/LinuxRMX3630/scripts/arch_rssh.sh
bash "$S" 'journalctl -b -k --no-pager 2>/dev/null | grep -i -E "active_channel|passive_channel|active domain|passive cfg|domain cfg" | head -20' 2>&1
