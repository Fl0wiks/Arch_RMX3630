#!/usr/bin/env bash
set -uo pipefail
img=/mnt/a/LinuxRMX3630/dist/arch/rootfs.img
T="$HOME/rmx3630-arch/work/final-root"
rm -rf "$T"; mkdir -p "$T"
for f in etc/passwd etc/shadow etc/sudoers etc/hostname etc/locale.conf etc/fstab etc/pacman.conf etc/pacman.d/mirrorlist; do
    debugfs -R "dump /$f $T/$(basename $f)" "$img" 2>/dev/null
done
echo "=== passwd user/root ==="
grep -E '^(user|root):' "$T/passwd"
echo "=== shadow user/root (hash prefix) ==="
grep -E '^(user|root):' "$T/shadow" | cut -d: -f1,2 | sed 's/:\$y\$.*/:<yescrypt-hash>/'
echo "=== sudoers wheel ==="
grep -E '^%wheel' "$T/sudoers"
echo "=== hostname/locale/fstab ==="
cat "$T/hostname" "$T/locale.conf" "$T/fstab"
echo "=== pacman.conf options ==="
grep -E '^(DisableSandbox|DownloadUser|Architecture)' "$T/pacman.conf"
echo "=== mirrorlist ==="
cat "$T/mirrorlist"
echo "=== wants dirs ==="
debugfs -R 'ls -l /etc/systemd/system/multi-user.target.wants' "$img" 2>/dev/null | grep -E 'rmx3630|NetworkManager|sshd|resolved'
debugfs -R 'ls -l /etc/systemd/system/graphical.target.wants' "$img" 2>/dev/null | grep -E 'rmx3630'
echo "=== done ==="
