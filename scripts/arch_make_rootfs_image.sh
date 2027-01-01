#!/usr/bin/env bash
set -euo pipefail
base="$HOME/rmx3630-arch"
R="$base/rootfs"
out="$base/out"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export PROOT_NO_SECCOMP=1
img="$out/rootfs.img"
rm -f "$img"

# Size: rootfs usage + 1 GiB free space, rounded up to 64 MiB.
used_kb=$(du -sk --exclude=host-rootfs "$R" | awk '{print $1}')
size_mb=$(( (used_kb / 1024) + 1024 ))
size_mb=$(( (size_mb + 63) / 64 * 64 ))
echo "rootfs used: ${used_kb} KiB, image size: ${size_mb} MiB"

"$tools/usr/bin/proot" -0 -r / -b /dev -b /proc -b /sys -w / \
    /usr/sbin/mkfs.ext4 -q -F -m 0 -L rmx3630-arch -d "$R" "$img" "${size_mb}M"

e2fsck -pf "$img" || true
ls -la "$img"
sha256sum "$img"
echo "=== root dir ==="
debugfs -R 'ls -l /' "$img" 2>/dev/null | head -25
echo "=== sudo/su/passwd modes ==="
for f in /usr/bin/sudo /usr/bin/su /usr/bin/passwd /usr/bin/chsh /usr/bin/newgrp; do
    echo -n "$f: "
    debugfs -R "stat $f" "$img" 2>/dev/null | grep -E 'Mode|User' | tr '\n' ' '
    echo
done
echo "=== wrapper ==="
debugfs -R 'stat /sbin/rmx3630-systemd-wrapper' "$img" 2>/dev/null | grep -E 'Mode|User|Size'
echo "=== modules dir ==="
debugfs -R 'ls /usr/lib/modules' "$img" 2>/dev/null
