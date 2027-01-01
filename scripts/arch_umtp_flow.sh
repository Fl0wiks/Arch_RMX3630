#!/usr/bin/env bash
cd ~/rmx3630-build/umtp-responder
sed -n '1040,1175p' src/usb_gadget.c
echo ==== init_eps callers
grep -n "init_eps\|init_usb_mtp_gadget\|handle_ffs_ep0\|mtp_loop" src/usb_gadget.c src/umtprd.c | head -30
sed -n '120,230p' src/umtprd.c
