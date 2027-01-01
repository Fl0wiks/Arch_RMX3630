#!/usr/bin/env bash
cd ~/rmx3630-build
curl -sL -m 30 https://raw.githubusercontent.com/torvalds/linux/v5.10/fs/configfs/symlink.c -o cfgsym_510.c
sed -n '1,220p' cfgsym_510.c
