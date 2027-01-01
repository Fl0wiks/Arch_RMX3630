#!/usr/bin/env bash
set -euo pipefail
B="$HOME/rmx3630-build"
mkdir -p "$B/clang" "$B/logs"
cd "$B"

if [ ! -x clang/bin/clang ]; then
  echo "[$(date)] downloading clang r416183b"
  curl -fsSL --retry 3 https://android.googlesource.com/platform/prebuilts/clang/host/linux-x86/+archive/refs/tags/android-12.0.0_r21/clang-r416183b.tar.gz | tar -xz -C clang
  echo "[$(date)] clang done"
fi
clang/bin/clang --version | head -2

if [ ! -d kernel/.git ]; then
  echo "[$(date)] cloning kernel"
  git clone --depth 1 https://github.com/realme-kernel-opensource/realme10-AndroidU-kernel-source.git kernel
  echo "[$(date)] kernel done"
fi
git -C kernel rev-parse HEAD

if [ ! -d vendor-src/.git ]; then
  echo "[$(date)] cloning vendor"
  git clone --depth 1 https://github.com/realme-kernel-opensource/realme10-AndroidU-vendor-source.git vendor-src
  echo "[$(date)] vendor done"
fi
git -C vendor-src rev-parse HEAD
echo "[$(date)] ALL DONE"
