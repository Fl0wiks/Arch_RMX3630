#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
T="$base/work/mkfs-test"
rm -rf "$T"; mkdir -p "$T/src/dir"
echo hello > "$T/src/file"
echo suid > "$T/src/suid"
chmod 4755 "$T/src/suid"
ln -s file "$T/src/link"
chown ssbul:ssbul "$T/src/file"

echo "=== fakeroot binary ==="
find "$tools" -name 'fakeroot*' | head -5
echo "=== fakeroot mkfs.ext4 -d ==="
"$tools/usr/bin/fakeroot" mkfs.ext4 -q -F -d "$T/src" "$T/fakeroot.img" 16M 2>&1 | tail -3
debugfs -R 'stat /file' "$T/fakeroot.img" 2>/dev/null | grep -E 'User|Mode'
debugfs -R 'stat /suid' "$T/fakeroot.img" 2>/dev/null | grep -E 'User|Mode'
debugfs -R 'stat /dir' "$T/fakeroot.img" 2>/dev/null | grep -E 'User|Mode'

echo "=== proot -0 mkfs.ext4 -d ==="
PROOT_NO_SECCOMP=1 "$tools/usr/bin/proot" -0 -r / -b /dev -b /proc -b /sys -w / \
    /usr/sbin/mkfs.ext4 -q -F -d "$T/src" "$T/proot.img" 16M 2>&1 | tail -3
debugfs -R 'stat /file' "$T/proot.img" 2>/dev/null | grep -E 'User|Mode'
debugfs -R 'stat /suid' "$T/proot.img" 2>/dev/null | grep -E 'User|Mode'
debugfs -R 'stat /dir' "$T/proot.img" 2>/dev/null | grep -E 'User|Mode'
