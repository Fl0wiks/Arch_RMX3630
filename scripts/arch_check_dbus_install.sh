#!/usr/bin/env bash
set -uo pipefail
R="$HOME/rmx3630-arch/rootfs"
echo "=== dbus install script ==="
cat "$R/var/lib/pacman/local/dbus-1.16.6-1/install" 2>&1 | head -60
echo "=== test debugfs sif mode with S_IFREG ==="
base="$HOME/rmx3630-arch"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
FR="$tools/usr/bin/fakeroot-sysv -l $tools/usr/lib/x86_64-linux-gnu/libfakeroot/libfakeroot-sysv.so -f $tools/usr/bin/faked-sysv"
T="$base/work/sif-test"
rm -rf "$T"; mkdir -p "$T/src"
head -c 100000 /dev/zero > "$T/src/helper"
chmod 4510 "$T/src/helper"
$FR -s "$T/state" -- chown -R 0:81 "$T/src" 2>&1 | tail -2
$FR -i "$T/state" -- /usr/sbin/mkfs.ext4 -q -F -m 0 -d "$T/src" "$T/t.img" 16M 2>&1 | tail -3
debugfs -w -R "sif /helper mode 0104110" "$T/t.img" 2>&1 | tail -2
debugfs -R "stat /helper" "$T/t.img" 2>/dev/null | grep -E 'Mode|User|Size'
e2fsck -fn "$T/t.img" 2>&1 | tail -3
