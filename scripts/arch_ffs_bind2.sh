#!/usr/bin/env bash
cd ~/rmx3630-build
sed -n '/^static struct f_fs_opts \*ffs_do_functionfs_bind/,/^}/p' f_fs_510.c | head -80
echo ==== _ffs_func_bind
sed -n '/^static int _ffs_func_bind/,/^}/p' f_fs_510.c | head -140
