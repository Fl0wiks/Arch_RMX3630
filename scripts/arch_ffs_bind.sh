#!/usr/bin/env bash
cd ~/rmx3630-build
sed -n '/^static int ffs_func_bind/,/^}/p' f_fs_510.c | head -120
echo ==== ffs_ready
sed -n '/^static int ffs_ready/,/^}/p' f_fs_510.c | head -60
echo ==== mount
grep -n "ffs_fs_fill_super\|ffs_acquire_dev\|ffs_dev_name\|dev_name" f_fs_510.c | head -20
sed -n '/ffs_acquire_dev/,/^}/p' f_fs_510.c | head -60
