#!/usr/bin/env bash
set -euo pipefail
B="$HOME/rmx3630-build"
MODE="${1:-baseline}"   # baseline | droidspaces
JOBS="${JOBS:-8}"
export PATH="$B/bin:$B/clang/bin:$PATH"
export CCACHE_DIR="$B/ccache"
export CCACHE_MAXSIZE=8G
export CCACHE_COMPRESS=true
export CCACHE_SLOPPINESS="time_macros,include_file_mtime,file_macro"
export LOCALVERSION=
export ARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-
export LLVM=1
export LLVM_IAS=1

cd "$B"
ln -sfn "$B/vendor-src/vendor" "$B/vendor"
ln -sfn "$B/kernel" "$B/vendor-src/vendor/kernel-5.10"

sed -i 's/^SUBLEVEL = .*/SUBLEVEL = 209/' kernel/Makefile

OUT="$B/out-$MODE"
mkdir -p "$OUT"
cp /mnt/a/LinuxRMX3630/boot_config.extracted "$OUT/.config"
sed -i 's/\r$//' "$OUT/.config"

kernel/scripts/config --file "$OUT/.config" \
  --set-str LOCALVERSION "-android12-9-o-gae960139474e" \
  --disable LOCALVERSION_AUTO \
  --disable DEBUG_INFO \
  --disable DEBUG_INFO_DWARF4 \
  --disable DEBUG_INFO_BTF \
  --disable GDB_SCRIPTS

if [ "$MODE" = "droidspaces" ]; then
  if ! grep -q 'struct sysv_shm sysvshm' kernel/include/linux/sched.h; then
    patch -d kernel -p1 < /mnt/a/LinuxRMX3630/research/droidspaces-oss/Documentation/resources/kernel-patches/GKI/below-kernel-6.12/001.GKI-below-6.12-fix_sysvipc_kabi_6_7_8.patch
    patch -d kernel -p1 < /mnt/a/LinuxRMX3630/research/droidspaces-oss/Documentation/resources/kernel-patches/GKI/below-kernel-6.12/002.5.10_or_lower_use_android_abi_padding_for_posix_mqueue.patch
  fi
  kernel/scripts/config --file "$OUT/.config" \
    --enable SYSVIPC --enable POSIX_MQUEUE --enable IPC_NS --enable PID_NS \
    --enable DEVTMPFS --enable NETFILTER_XT_MATCH_ADDRTYPE --enable USER_NS \
    --enable IP6_NF_NAT --enable IP6_NF_TARGET_MASQUERADE --enable MACVLAN \
    --enable IP_NF_TARGET_REJECT --enable IP6_NF_TARGET_REJECT \
    --enable NETFILTER_XT_TARGET_LOG --enable NETFILTER_XT_MATCH_RECENT \
    --enable IP_SET --enable IP_SET_HASH_IP --enable IP_SET_HASH_NET \
    --enable NETFILTER_XT_SET --enable TMPFS_POSIX_ACL --enable TMPFS_XATTR
fi

MAKE=(make -C kernel O="$OUT" ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu- -j"$JOBS"
      CC="ccache clang" CXX="ccache clang++" HOSTCC="ccache gcc" HOSTCXX="ccache g++")
"${MAKE[@]}" olddefconfig
echo "kernelrelease: $(cat "$OUT/include/config/kernel.release" 2>/dev/null || true)"
"${MAKE[@]}" Image
"${MAKE[@]}" modules
echo "BUILD $MODE DONE"
