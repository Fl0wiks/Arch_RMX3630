#!/usr/bin/env bash
set -uo pipefail
R="$HOME/rmx3630-arch/rootfs"
echo "=== files without owner read ==="
find "$R" -xdev -type f ! -perm -0400 -printf '%m %p\n' 2>/dev/null | sed "s|$R||" | head -40
echo "=== count ==="
find "$R" -xdev -type f ! -perm -0400 2>/dev/null | wc -l
echo "=== dbus service ==="
grep -E '^(User|Group|ExecStart|BusName)' "$R/usr/lib/systemd/system/dbus.service" 2>/dev/null
echo "=== dbus package files ==="
grep -E 'dbus-daemon-launch-helper' "$R/var/lib/pacman/local/"*/files 2>/dev/null | head -5
echo "=== dbus group ==="
grep -E '^(dbus|messagebus):' "$R/etc/group" "$R/etc/passwd"
