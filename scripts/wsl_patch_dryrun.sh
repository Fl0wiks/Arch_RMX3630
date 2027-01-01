#!/usr/bin/env bash
set -e
T=$(mktemp -d)
mkdir -p "$T/include/linux/sched"
cp ~/rmx3630-build/kernel/include/linux/sched.h "$T/include/linux/sched.h"
cp ~/rmx3630-build/kernel/include/linux/sched/user.h "$T/include/linux/sched/user.h"
P=/mnt/a/LinuxRMX3630/research/droidspaces-oss/Documentation/resources/kernel-patches/GKI/below-kernel-6.12
cd "$T"
echo "=== 001 6_7_8"
patch -p1 --dry-run < "$P/001.GKI-below-6.12-fix_sysvipc_kabi_6_7_8.patch" || true
echo "=== 002"
patch -p1 --dry-run < "$P/002.5.10_or_lower_use_android_abi_padding_for_posix_mqueue.patch" || true
echo "=== apply for real"
patch -p1 < "$P/001.GKI-below-6.12-fix_sysvipc_kabi_6_7_8.patch"
patch -p1 < "$P/002.5.10_or_lower_use_android_abi_padding_for_posix_mqueue.patch"
grep -n "ANDROID_KABI_USE(6\|sysv_sem\|sysv_shm\|mq_bytes\|ANDROID_KABI_RESERVE(7\|ANDROID_KABI_RESERVE(8" include/linux/sched.h include/linux/sched/user.h | head -20
rm -rf "$T"
