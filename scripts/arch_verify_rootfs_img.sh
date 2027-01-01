#!/usr/bin/env bash
set -uo pipefail
img="$HOME/rmx3630-arch/out/rootfs.img"
echo "=== image ==="
ls -la "$img"
sha256sum "$img"
echo "=== e2fsck ==="
e2fsck -fn "$img" 2>&1 | tail -5
echo "=== sudo/su/passwd modes ==="
for f in /usr/bin/sudo /usr/bin/su /usr/bin/passwd /usr/bin/chsh /usr/bin/newgrp /usr/bin/mount /usr/bin/umount; do
    echo "--- $f"
    debugfs -R "stat $f" "$img" 2>&1 | grep -E 'Mode|User|Size|Type' | head -6
done
echo "=== wrapper ==="
debugfs -R 'stat /sbin/rmx3630-systemd-wrapper' "$img" 2>&1 | grep -E 'Mode|User|Size|Type'
debugfs -R 'stat /usr/bin/rmx3630-systemd-wrapper' "$img" 2>&1 | grep -E 'Mode|User|Size|Type'
echo "=== modules dir ==="
debugfs -R 'ls /usr/lib/modules' "$img" 2>&1
echo "=== key symlinks ==="
for f in /etc/resolv.conf /var/run /var/lock /bin /sbin /lib /lib64 /usr/sbin /etc/os-release /etc/localtime; do
    echo -n "$f -> "
    debugfs -R "stat $f" "$img" 2>/dev/null | grep -E 'Fast link dest|Type:' | tr '\n' ' '
    echo
done
echo "=== host rootfs symlink targets (absolute) ==="
R="$HOME/rmx3630-arch/rootfs"
find "$R" -type l -printf '%p -> %l\n' 2>/dev/null | awk '$3 ~ /^\//' | sed "s|$R||" | head -60
echo "=== count symlinks ==="
find "$R" -type l 2>/dev/null | wc -l
echo "=== host-rootfs present? ==="
ls -ld "$R/host-rootfs" 2>&1 || true
