#!/usr/bin/env bash
set -euo pipefail
OUT="$HOME/rmx3630-build/out-droidspaces"
echo "== release =="
cat "$OUT/include/config/kernel.release"
echo "== built module vermagic =="
KO=$(find "$OUT" -name '*.ko' -print -quit)
echo "$KO"
modinfo -F vermagic "$KO" 2>/dev/null || strings "$KO" | grep -m1 '^vermagic='
echo "== Image version string =="
strings "$OUT/arch/arm64/boot/Image" | grep -m2 'Linux version 5.10.209'
echo "== DroidSpaces options =="
for o in SYSVIPC POSIX_MQUEUE IPC_NS PID_NS DEVTMPFS NETFILTER_XT_MATCH_ADDRTYPE USER_NS IP6_NF_NAT IP6_NF_TARGET_MASQUERADE MACVLAN IP_NF_TARGET_REJECT IP6_NF_TARGET_REJECT NETFILTER_XT_TARGET_LOG NETFILTER_XT_MATCH_RECENT IP_SET IP_SET_HASH_IP IP_SET_HASH_NET NETFILTER_XT_SET TMPFS_POSIX_ACL TMPFS_XATTR CGROUP_PIDS CFS_BANDWIDTH CGROUP_DEVICE; do
  printf "%-32s %s\n" "$o" "$(grep -E "^(# )?CONFIG_${o}(=| is not set)" "$OUT/.config" | head -1)"
done
echo "== kABI patch markers =="
grep -n 'ANDROID_KABI_USE(6, struct sysv_sem sysvsem)\|ANDROID_KABI_USE(1, unsigned long mq_bytes)' "$HOME/rmx3630-build/kernel/include/linux/sched.h" "$HOME/rmx3630-build/kernel/include/linux/sched/user.h"
echo "== qemu =="
which qemu-system-aarch64 || true
