#!/usr/bin/env bash
P=/mnt/a/rmx3630_work/PostMarketOS/rootfs
ls "$P" 2>/dev/null | head
find "$P" -iname "*mtp*" -o -iname "*umtp*" 2>/dev/null | head -30
echo ==== usb scripts
grep -rln "usb_gadget\|rndis\|ffs\." "$P/etc" "$P/usr/local" "$P/usr/share" 2>/dev/null | head -20
