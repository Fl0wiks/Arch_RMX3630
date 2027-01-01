#!/usr/bin/env bash
cd ~/rmx3630-build/umtp-responder
ls -la
ls -la examples 2>/dev/null || find . -maxdepth 2 -iname "*conf*" -o -iname "*.service"
echo ==== README config
sed -n '120,320p' README.md
echo ==== grep ffs paths
grep -n "ffs\|ep0\|functionfs\|configfs\|/dev/" src/umtprd.c src/usb_gadget.c | head -80
