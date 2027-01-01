#!/usr/bin/env bash
cd ~/rmx3630-build
grep -n "ffs_alloc_inst\|ffs_dev_alloc\|ffs_alloc_dev\|instance_name\|dev_name\|->name" f_fs_510.c | sed -n '1,60p'
echo ====
sed -n '/static struct usb_function_instance \*ffs_alloc_inst/,/^}/p' f_fs_510.c | head -80
echo ==== ffs_do_functionfs_bind
grep -n "ffs_do_functionfs_bind" f_fs_510.c
sed -n '/ffs_do_functionfs_bind(struct usb_function/,/^}/p' f_fs_510.c | head -80
