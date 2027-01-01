#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
tools="$base/tools/root"
echo "=== fakeroot-sysv head ==="
head -40 "$tools/usr/bin/fakeroot-sysv"
echo "=== libfakeroot ==="
find "$tools" -name 'libfakeroot*' | sort
echo "=== tmpfiles for key dirs ==="
R="$base/rootfs"
grep -rhE '/(var/log/journal|var/lib/colord|var/lib/geoclue|var/lib/AccountsService|var/lib/private|var/lib/polkit-1|var/lib/seatd|var/lib/dnsmasq|var/lib/avahi|var/lib/upower|var/lib/NetworkManager|var/lib/systemd)([[:space:]]|$)' "$R/usr/lib/tmpfiles.d/" "$R/etc/tmpfiles.d/" 2>/dev/null | sort -u | head -40
