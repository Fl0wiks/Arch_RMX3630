#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
out="$base/out"
work="$base/work/boot-verify"
rm -rf "$work"; mkdir -p "$work"
python3 "$HOME/rmx3630-build/tools/mkbootimg/unpack_bootimg.py" --boot_img "$out/boot_a.img" --out "$work" 2>&1 | grep -E 'magic|kernel_size|ramdisk size|os version|os patch|header version|command line|signature size'
echo "=== kernel sha256 (stock vs boot) ==="
sha256sum "$base/stock/boot/kernel" "$work/kernel"
echo "=== ramdisk ==="
ls -la "$work/ramdisk"
mkdir -p "$work/root"
lz4 -d -c "$work/ramdisk" | (cd "$work/root" && cpio -idmu --no-absolute-filenames 2>/dev/null)
ls -la "$work/root" "$work/root/bin"
file "$work/root/bin/busybox"
echo "modules: $(ls "$work/root/lib/modules"/*.ko | wc -l)"
echo "=== init head ==="
head -5 "$work/root/init"
echo "=== modules.load.probe ==="
wc -l "$work/root/lib/modules/modules.load.probe"
echo "=== signature section zero? ==="
python3 - <<'EOF'
data = open("/home/ssbul/rmx3630-arch/out/boot_a-raw.img", "rb").read()
print("raw size", len(data), "last 4096 all zero:", all(b == 0 for b in data[-4096:]))
EOF
