#!/usr/bin/env bash
set -euo pipefail
img=/mnt/a/LinuxRMX3630/dist/arch/rootfs.img
size=$(stat -c %s "$img")
echo "size=$size"
echo "=== head 16 MiB (offset 0) ==="
dd if="$img" bs=1M count=16 status=none | sha256sum
echo "=== mid 16 MiB (offset 2 GiB = 2147483648) ==="
dd if="$img" bs=1M skip=2048 count=16 status=none | sha256sum
echo "=== tail 1 MiB (offset $((size - 1048576))) ==="
dd if="$img" bs=1M skip=$(( (size - 1048576) / 1048576 )) count=1 status=none | sha256sum
echo "=== last 4096 bytes ==="
tail -c 4096 "$img" | sha256sum
