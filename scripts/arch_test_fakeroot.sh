#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
FR="$tools/usr/bin/fakeroot-sysv -l $tools/usr/lib/x86_64-linux-gnu/libfakeroot/libfakeroot-sysv.so -f $tools/usr/bin/faked-sysv"
T="$base/work/fakeroot-test"
rm -rf "$T"; mkdir -p "$T/src/dir" "$T/src/home/user"
echo hello > "$T/src/file"
echo suid > "$T/src/suid"
chmod 4755 "$T/src/suid"
ln -s /run/systemd/resolve/resolv.conf "$T/src/abslink"
ln -s file "$T/src/rellink"
echo home > "$T/src/home/user/.bashrc"
echo "=== state chown ==="
$FR -s "$T/state" -- chown -R 0:0 "$T/src" 2>&1 | tail -3
$FR -i "$T/state" -s "$T/state" -- chown -R 10000:10000 "$T/src/home/user" 2>&1 | tail -3
ls -la "$T/state" 2>&1
echo "=== mkfs ==="
$FR -i "$T/state" -- mkfs.ext4 -q -F -m 0 -d "$T/src" "$T/fakeroot.img" 16M 2>&1 | tail -5
for f in /file /suid /dir /home/user /home/user/.bashrc /abslink /rellink; do
    echo "--- $f"
    debugfs -R "stat $f" "$T/fakeroot.img" 2>/dev/null | grep -E 'User|Mode|Fast link dest|Type:' | head -4
done
e2fsck -fn "$T/fakeroot.img" 2>&1 | tail -2
