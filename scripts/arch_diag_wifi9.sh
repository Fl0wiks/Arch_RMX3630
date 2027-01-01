#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'journalctl -b -k --no-pager 2>&1 | sed -n "9500,10150p" | grep -vE "\[wlan\]|\[DISP\]|\[oplus_wfd_mtk\]" | grep -iE "assert|timeout|rst|reset|fail|error|opid|wmtd_worker|trg|WMT-CORE|WMT-FUNC|HIF-SDIO|WIFI" | head -120'
