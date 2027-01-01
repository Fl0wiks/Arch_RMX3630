#!/usr/bin/env bash
set -uo pipefail
img="$HOME/rmx3630-arch/out/rootfs.img"
R="$HOME/rmx3630-arch/rootfs"
K=5.10.209-android12-9-o-gae960139474e
echo "=== unique host inodes ==="
find "$R" -xdev -printf '%i\n' 2>/dev/null | sort -u | wc -l
echo "=== module counts in image ==="
for d in rmx3630-audio rmx3630-gpu rmx3630-panfrost rmx3630-wifi rmx3630-input rmx3630-battery rmx3630-charge-limit; do
    n=$(debugfs -R "ls -l /usr/lib/modules/$K/extra/$d" "$img" 2>/dev/null | grep -c '\.ko')
    echo "$d: $n"
done
echo "=== scp.ko sha256 in image ==="
T="$HOME/rmx3630-arch/work/imgcheck"
rm -rf "$T"; mkdir -p "$T"
debugfs -R "dump /usr/lib/modules/$K/extra/rmx3630-audio/scp.ko $T/scp.ko" "$img" 2>/dev/null
sha256sum "$T/scp.ko"
echo "=== panfrost.ko sha256 in image ==="
debugfs -R "dump /usr/lib/modules/$K/extra/rmx3630-panfrost/panfrost.ko $T/panfrost.ko" "$img" 2>/dev/null
sha256sum "$T/panfrost.ko"
echo "=== wrapper sha256 in image ==="
debugfs -R "dump /usr/bin/rmx3630-systemd-wrapper $T/wrapper" "$img" 2>/dev/null
sha256sum "$T/wrapper" /mnt/a/LinuxRMX3630/arch-overlay/sbin/rmx3630-systemd-wrapper
echo "=== firmware count in image ==="
debugfs -R 'ls -l /vendor/firmware' "$img" 2>/dev/null | grep -c '^ *[0-9]'
echo "=== done ==="
