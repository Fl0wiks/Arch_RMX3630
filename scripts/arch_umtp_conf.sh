#!/usr/bin/env bash
cd ~/rmx3630-build/umtp-responder
cat conf/umtprd.conf
echo ==== open device
grep -n "usb_device\|ffs_ep0\|/dev/ffs\|umtprd_ffs\|mount" src/*.c inc/*.h | head -40
echo ==== Makefile
cat Makefile
