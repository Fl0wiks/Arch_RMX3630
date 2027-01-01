#!/usr/bin/env bash
set -euo pipefail
B="$HOME/rmx3630-build"
OUT="$B/out-baseline"
SRC="$HOME/rmx3630-arch/work/kernel-modules"
DEST="$HOME/rmx3630-arch/out/modules"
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

rm -rf "$SRC"
mkdir -p "$SRC"
cp -a /mnt/a/rmx3630_work/PostMarketOS/kernel-modules/rmx3630-battery "$SRC/"
cp -a /mnt/a/rmx3630_work/PostMarketOS/kernel-modules/rmx3630-charge-limit "$SRC/"
chmod -R u+w "$SRC"

MAKE=(make -C kernel O="$OUT" ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu- -j8
      CC="ccache clang" CXX="ccache clang++" HOSTCC="ccache gcc" HOSTCXX="ccache g++")
for name in rmx3630-battery rmx3630-charge-limit; do
    "${MAKE[@]}" M="$SRC/$name" clean
    "${MAKE[@]}" M="$SRC/$name" modules
done

mkdir -p "$DEST/battery" "$DEST/charge-limit"
cp "$SRC/rmx3630-battery/rmx3630_battery.ko" "$DEST/battery/"
cp "$SRC/rmx3630-charge-limit/rmx3630_charge_limit.ko" "$DEST/charge-limit/"
for ko in "$DEST/battery/rmx3630_battery.ko" "$DEST/charge-limit/rmx3630_charge_limit.ko"; do
    echo "=== $ko ==="
    modinfo -F vermagic "$ko"
    modinfo -F depends "$ko"
    python3 /mnt/a/LinuxRMX3630/scripts/arch_crc_compare.py "$OUT/Module.symvers" "$ko"
done
echo "POWER MODULES DONE"
