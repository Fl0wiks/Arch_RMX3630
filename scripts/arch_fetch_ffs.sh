#!/usr/bin/env bash
cd ~/rmx3630-build
curl -sL -m 30 https://raw.githubusercontent.com/torvalds/linux/v5.10/drivers/usb/gadget/function/f_fs.c -o f_fs_510.c
wc -l f_fs_510.c
grep -n "ffs_func_bind\|ffs_do_functionfs_bind\|ffs_ep0_open\|FFS_ACTIVE\|ffs_data" f_fs_510.c | head -40
sed -n '/static int ffs_do_functionfs_bind/,/^}/p' f_fs_510.c | head -80
