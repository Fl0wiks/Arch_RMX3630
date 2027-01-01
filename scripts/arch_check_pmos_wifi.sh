#!/usr/bin/env bash
P=/mnt/a/rmx3630_work/PostMarketOS/rootfs
ls "$P" 2>&1 | head
echo ---wifi files---
find "$P" -maxdepth 4 \( -iname "*wifi*" -o -iname "*wmt*" \) 2>/dev/null | head -40
echo ---grep wmtWifi---
grep -rn "wmtWifi\|mfgsys\|LPBK\|wmt-launcher" "$P/usr" "$P/etc" "$P/sbin" 2>/dev/null | head -40
