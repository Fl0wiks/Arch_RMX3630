#!/bin/busybox sh
/bin/busybox --install -s /bin
mount -t proc proc /proc
mount -t sysfs sysfs /sys
mount -t devtmpfs devtmpfs /dev
echo "=== DroidSpaces kernel test ==="
/dstest
echo "=== /proc/config.gz options ==="
zcat /proc/config.gz | grep -E '^CONFIG_(SYSVIPC|POSIX_MQUEUE|IPC_NS|PID_NS|USER_NS|DEVTMPFS|NETFILTER_XT_MATCH_ADDRTYPE|IP6_NF_NAT|IP6_NF_TARGET_MASQUERADE|MACVLAN|VETH|BRIDGE|IP_SET|NETFILTER_XT_SET|TMPFS_POSIX_ACL|TMPFS_XATTR|CGROUP_PIDS|CFS_BANDWIDTH|CGROUP_DEVICE|LOCALVERSION|MODVERSIONS|LTO_CLANG_FULL|CFI_CLANG|KASAN)='
echo "=== done ==="
poweroff -f
