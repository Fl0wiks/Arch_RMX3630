#!/usr/bin/env bash
set -euo pipefail
B="$HOME/rmx3630-build"
OUT="$B/out-panfrost"
if [ ! -d "$OUT" ]; then
    cp -a "$B/out-baseline" "$OUT"
fi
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

kernel/scripts/config --file "$OUT/.config" --module DRM_PANFROST
MAKE=(make -C kernel O="$OUT" ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu- -j8
      CC="ccache clang" CXX="ccache clang++" HOSTCC="ccache gcc" HOSTCXX="ccache g++")
"${MAKE[@]}" olddefconfig
grep -E 'CONFIG_DRM_PANFROST|CONFIG_DRM_SCHED' "$OUT/.config"
"${MAKE[@]}" modules
ls -la "$OUT/drivers/gpu/drm/scheduler/gpu_sched.ko" "$OUT/drivers/gpu/drm/panfrost/panfrost.ko"
modinfo -F vermagic "$OUT/drivers/gpu/drm/scheduler/gpu_sched.ko"
modinfo -F vermagic "$OUT/drivers/gpu/drm/panfrost/panfrost.ko"
modinfo -F depends "$OUT/drivers/gpu/drm/panfrost/panfrost.ko"
echo "PANFROST BUILD DONE"
