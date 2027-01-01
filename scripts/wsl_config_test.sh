#!/usr/bin/env bash
set -euo pipefail
B="$HOME/rmx3630-build"
export PATH="$B/clang/bin:$PATH"
export LOCALVERSION=
cd "$B"
sed -i 's/^SUBLEVEL = .*/SUBLEVEL = 209/' kernel/Makefile
OUT="$B/out-test"
mkdir -p "$OUT"
cp /mnt/a/LinuxRMX3630/boot_config.extracted "$OUT/.config"
sed -i 's/\r$//' "$OUT/.config"
kernel/scripts/config --file "$OUT/.config" \
  --set-str LOCALVERSION "-android12-9-o-gae960139474e" \
  --disable LOCALVERSION_AUTO
make -C kernel O="$OUT" ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu- \
  CC=clang CXX=clang++ HOSTCC=gcc HOSTCXX=g++ olddefconfig
echo "kernelrelease: $(cat "$OUT/include/config/kernel.release")"
diff <(grep -E '^CONFIG_|^# CONFIG_' /mnt/a/LinuxRMX3630/boot_config.extracted | sed 's/\r$//' | sort) <(grep -E '^CONFIG_|^# CONFIG_' "$OUT/.config" | sort) | head -80 || true
