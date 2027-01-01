#!/usr/bin/env bash
R=~/rmx3630-arch/rootfs
grep -rln "usb_gadget\|gadget/rmx3630\|rndis.usb0\|dummy_udc" "$R/etc" "$R/usr/local" "$R/usr/lib/systemd" "$R/usr/bin" "$R/usr/sbin" "$R/root" 2>/dev/null | head -30
echo ==== overlay
grep -rln "usb_gadget\|gadget/rmx3630\|rndis.usb0\|dummy_udc" /mnt/a/LinuxRMX3630/arch-overlay 2>/dev/null | head -30
echo ==== initramfs?
ls ~/rmx3630-arch/ 2>/dev/null
echo ==== phone processes
