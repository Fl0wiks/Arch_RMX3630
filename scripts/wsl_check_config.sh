#!/usr/bin/env bash
OUT="$HOME/rmx3630-build/out-droidspaces"
for o in SYSVIPC POSIX_MQUEUE IPC_NS PID_NS DEVTMPFS NETFILTER_XT_MATCH_ADDRTYPE USER_NS IP6_NF_NAT IP6_NF_TARGET_MASQUERADE MACVLAN IP_NF_TARGET_REJECT IP6_NF_TARGET_REJECT NETFILTER_XT_TARGET_LOG NETFILTER_XT_MATCH_RECENT IP_SET IP_SET_HASH_IP IP_SET_HASH_NET NETFILTER_XT_SET TMPFS_POSIX_ACL TMPFS_XATTR CGROUP_PIDS CFS_BANDWIDTH CGROUP_DEVICE LOCALVERSION LOCALVERSION_AUTO DEBUG_INFO KASAN LTO_CLANG_FULL CFI_CLANG MODULE_SCMVERSION; do
  printf "%-32s %s\n" "$o" "$(grep -E "^(# )?CONFIG_${o}(=| is not set)" "$OUT/.config" | head -1)"
done
echo "--- config diff vs stock (only lines differing) ---"
diff <(grep -E '^CONFIG_|^# CONFIG_' /mnt/a/LinuxRMX3630/boot_config.extracted | sed 's/\r$//' | sort) <(grep -E '^CONFIG_|^# CONFIG_' "$OUT/.config" | sort) | grep -E '^[<>]' | head -100
