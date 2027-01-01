#!/usr/bin/env bash
set -euo pipefail
B="$HOME/rmx3630-build"
T="$B/testmod"
mkdir -p "$T"
cp /mnt/a/LinuxRMX3630/scripts/gpufreq_test.c "$T/"
cat > "$T/Makefile" <<'EOF'
obj-m += gpufreq_test.o
EOF
export PATH="$B/bin:$B/clang/bin:$PATH"
export CCACHE_DIR="$B/ccache"
export ARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-
export LLVM=1
export LLVM_IAS=1
cd "$B"
make -C "$B/kernel-pf" O="$B/out-pf61" ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu- \
  CC="ccache clang" CXX="ccache clang++" HOSTCC="ccache gcc" HOSTCXX="ccache g++" \
  M="$T" modules
ls -la "$T/gpufreq_test.ko"
modinfo -F vermagic "$T/gpufreq_test.ko"
modinfo -F depends "$T/gpufreq_test.ko"
