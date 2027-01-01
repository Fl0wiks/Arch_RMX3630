#!/usr/bin/env bash
set -euo pipefail
base="$HOME/rmx3630-arch"
R="$base/rootfs"
out="$base/out"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
FR="$tools/usr/bin/fakeroot-sysv -l $tools/usr/lib/x86_64-linux-gnu/libfakeroot/libfakeroot-sysv.so -f $tools/usr/bin/faked-sysv"
img="$out/rootfs.img"
state="$base/work/fakeroot.state"
rm -f "$img" "$state"
rm -rf "$R/host-rootfs"

chmod 0700 "$R/var/lib/private"
chmod 2755 "$R/var/log/journal"
chmod 1777 "$R/tmp" "$R/var/tmp"
chmod 0700 "$R/root"
chmod 0555 "$R/proc" "$R/sys"
# mkfs.ext4 runs unprivileged and cannot read execute-only files; restore the
# real mode in the image with debugfs after population.
chmod 4510 "$R/usr/lib/dbus-daemon-launch-helper"

used_kb=$(du -sk --exclude=host-rootfs "$R" | awk '{print $1}')
size_mb=$(( (used_kb / 1024) + 1024 ))
size_mb=$(( (size_mb + 63) / 64 * 64 ))
echo "rootfs used: ${used_kb} KiB, image size: ${size_mb} MiB"

echo "=== fakeroot chown root:root ==="
$FR -s "$state" -- chown -R 0:0 "$R"
echo "=== fakeroot chown user:user ==="
$FR -i "$state" -s "$state" -- chown -R 10000:10000 "$R/home/user"
echo "=== fakeroot chown special groups ==="
$FR -i "$state" -s "$state" -- chown 0:981 "$R/var/log/journal"
$FR -i "$state" -s "$state" -- chown -R 965:965 "$R/var/lib/colord"
$FR -i "$state" -s "$state" -- chown -R 963:963 "$R/var/lib/geoclue"
$FR -i "$state" -s "$state" -- chown 0:81 "$R/usr/lib/dbus-daemon-launch-helper"
$FR -i "$state" -s "$state" -- chown 0:996 "$R/usr/lib/utempter/utempter"
$FR -i "$state" -s "$state" -- chown 0:5 "$R/usr/bin/wall"
$FR -i "$state" -s "$state" -- chown 0:5 "$R/usr/bin/write"
ls -la "$state"

echo "=== mkfs.ext4 ==="
$FR -i "$state" -- /usr/sbin/mkfs.ext4 -q -F -m 0 -L rmx3630-arch -d "$R" "$img" "${size_mb}M"

echo "=== restore execute-only mode in image ==="
debugfs -w -R "sif /usr/lib/dbus-daemon-launch-helper mode 0104110" "$img"
chmod 4110 "$R/usr/lib/dbus-daemon-launch-helper"

echo "=== e2fsck ==="
e2fsck -pf "$img" || true
ls -la "$img"
sha256sum "$img"
echo "=== done ==="
