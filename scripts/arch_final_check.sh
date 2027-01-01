#!/usr/bin/env bash
set -uo pipefail
dst=/mnt/a/LinuxRMX3630/dist/arch
cp -f /mnt/a/LinuxRMX3630/ARCH-INSTALL-RU.md "$dst/ARCH-INSTALL-RU.md"
echo "=== dist/arch ==="
ls -la "$dst"
echo "=== SHA256SUMS ==="
cat "$dst/SHA256SUMS"
echo "=== boot_a.img info ==="
python3 "$HOME/rmx3630-build/tools/avb/avbtool.py" info_image --image "$dst/boot_a.img" 2>&1 | head -40
echo "=== unpack boot_a ==="
rm -rf "$HOME/rmx3630-arch/work/final-boot"
mkdir -p "$HOME/rmx3630-arch/work/final-boot"
python3 "$HOME/rmx3630-build/tools/mkbootimg/unpack_bootimg.py" --boot_img "$dst/boot_a.img" --out "$HOME/rmx3630-arch/work/final-boot" 2>&1 | head -20
ls -la "$HOME/rmx3630-arch/work/final-boot"
echo "=== kernel sha256 ==="
sha256sum "$HOME/rmx3630-arch/work/final-boot/kernel" 2>/dev/null
echo "=== misc BCB ==="
xxd -s 0x800 -l 64 "$dst/misc.img"
echo "=== done ==="
