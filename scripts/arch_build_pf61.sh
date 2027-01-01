#!/usr/bin/env bash
set -euo pipefail
B="$HOME/rmx3630-build"
SRC="$B/kernel-pf"
OUT="$B/out-pf61"
W=/mnt/a/LinuxRMX3630/work/pf61
if [ ! -d "$OUT" ]; then
  cp -a "$B/out-baseline" "$OUT"
fi
rm -f "$SRC/drivers/gpu/drm/panfrost/"*.c "$SRC/drivers/gpu/drm/panfrost/"*.h
cp "$W"/*.c "$W"/*.h "$W/Kconfig" "$W/Makefile" "$SRC/drivers/gpu/drm/panfrost/"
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
ln -sfn "$SRC" "$B/vendor-src/vendor/kernel-5.10"
MAKE=(make -C "$SRC" O="$OUT" ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu- -j8
      CC="ccache clang" CXX="ccache clang++" HOSTCC="ccache gcc" HOSTCXX="ccache g++")
echo "=== build gpu_sched ==="
"${MAKE[@]}" M=drivers/gpu/drm/scheduler CONFIG_DRM_SCHED=m modules
echo "=== build panfrost ==="
"${MAKE[@]}" M=drivers/gpu/drm/panfrost CONFIG_DRM_PANFROST=m CONFIG_DRM_SCHED=m \
    KBUILD_EXTRA_SYMBOLS="$OUT/drivers/gpu/drm/scheduler/Module.symvers" modules
ls -la "$OUT/drivers/gpu/drm/scheduler/gpu-sched.ko" "$OUT/drivers/gpu/drm/panfrost/panfrost.ko"
modinfo -F vermagic "$OUT/drivers/gpu/drm/panfrost/panfrost.ko"
modinfo -F depends "$OUT/drivers/gpu/drm/panfrost/panfrost.ko"
echo "PANFROST 6.1 BUILD DONE"
