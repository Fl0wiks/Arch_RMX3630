#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export PROOT_NO_SECCOMP=1
PROOT="$tools/usr/bin/proot"
QEMU="$tools/usr/bin/qemu-aarch64"
R="$base/rootfs"

cat > "$R/etc/pacman.d/mirrorlist" <<'EOF'
Server = https://mirrors.aliyun.com/archlinuxarm/$arch/$repo
Server = https://mirrors.bfsu.edu.cn/archlinuxarm/$arch/$repo
Server = https://mirror.iscas.ac.cn/archlinuxarm/$arch/$repo
Server = https://mirrors.ocf.berkeley.edu/archlinuxarm/$arch/$repo
Server = http://mi.us.mirror.archlinuxarm.org/$arch/$repo
EOF

if ! grep -q '^DisableSandbox' "$R/etc/pacman.conf"; then
    sed -i '/^\[options\]/a DisableSandbox' "$R/etc/pacman.conf"
fi
sed -i 's/^DownloadUser = alpm/DownloadUser = root/' "$R/etc/pacman.conf"

run() {
    "$PROOT" -0 -r "$R" -q "$QEMU" -b /proc -b /sys -b /dev -b /run -w / "$@"
}

echo "=== pacman -Sy ==="
run /usr/bin/pacman -Sy --noconfirm 2>&1 | tail -15
echo "=== pacman -Qu count ==="
run /usr/bin/pacman -Qu 2>/dev/null | wc -l
