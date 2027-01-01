#!/usr/bin/env bash
set -uo pipefail
U="$HOME/rmx3630-build/tools/mkbootimg/unpack_bootimg.py"
for img in /mnt/a/LinuxRMX3630/dist/boot.img /mnt/a/LinuxRMX3630/stock-boot.img; do
  echo "===== $img ====="
  python3 "$U" --boot_img "$img" --out /tmp/unpack-check 2>&1 | grep -E 'magic|kernel_size|ramdisk size|os version|os patch|header version|command line|signature size'
  rm -rf /tmp/unpack-check
done
echo "=== avbtool info dist/boot.img ==="
python3 "$HOME/rmx3630-build/tools/avb/avbtool.py" info_image --image /mnt/a/LinuxRMX3630/dist/boot.img 2>&1 | head -30
