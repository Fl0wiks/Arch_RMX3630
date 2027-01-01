#!/usr/bin/env bash
R="$HOME/rmx3630-arch/rootfs"
M="$R/lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-panfrost/panfrost.ko"
ls -la "$M" 2>&1
sha256sum "$M" 2>&1
echo ---load---
grep -n "power_on\|mfgsys" "$R/usr/local/sbin/rmx3630-load-gpu" 2>&1
echo ---wrap---
grep -n "nc -lk\|telnet" "$R/sbin/rmx3630-systemd-wrapper" 2>&1 | head
ls -la "$R/sbin/rmx3630-systemd-wrapper" 2>&1
