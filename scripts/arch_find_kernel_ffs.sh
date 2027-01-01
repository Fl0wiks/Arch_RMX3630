#!/usr/bin/env bash
ls ~/rmx3630-build | head -30
find ~/rmx3630-build -maxdepth 4 -name "f_fs.c" 2>/dev/null | head
find ~/rmx3630-build -maxdepth 3 -name "usb_gadget.c" -path "*umtp*" | head
