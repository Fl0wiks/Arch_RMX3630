#!/usr/bin/env bash
cd ~/rmx3630-build
grep -n "ffs_epfiles_create\|ffs_epfiles_destroy\|desc_ready\|ffs_ready(" f_fs_510.c | head -20
sed -n '/ffs_data_opened(struct ffs_data/,/^}/p' f_fs_510.c | head -50
