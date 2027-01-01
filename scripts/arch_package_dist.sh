#!/usr/bin/env bash
set -euo pipefail
out="$HOME/rmx3630-arch/out"
dst=/mnt/a/LinuxRMX3630/dist/arch
mkdir -p "$dst"
echo "=== copy boot_a.img ==="
cp -f "$out/boot_a.img" "$dst/boot_a.img"
echo "=== copy misc.img ==="
cp -f "$out/misc.img" "$dst/misc.img"
echo "=== copy rootfs.img ==="
cp -f "$out/rootfs.img" "$dst/rootfs.img"
echo "=== write SHA256SUMS ==="
cd "$dst"
sha256sum boot_a.img misc.img rootfs.img > SHA256SUMS
cat SHA256SUMS
ls -la "$dst"
echo "=== verify copy ==="
sha256sum -c SHA256SUMS
echo "=== panfrost build hash ==="
sha256sum "$HOME/rmx3630-build/out-baseline/drivers/gpu/drm/panfrost/panfrost.ko" 2>/dev/null || true
echo "=== done ==="
