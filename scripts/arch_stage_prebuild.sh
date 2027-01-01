#!/usr/bin/env bash
set -euo pipefail
R="$HOME/rmx3630-arch/rootfs"
rm -rf "$R/var/cache/pacman/pkg/"* "$R/host-rootfs"
rm -f "$R/var/lib/pacman/db.lck"
ls "$R/etc/ssh/" 2>&1 | head -5
ls -la "$R/etc/machine-id" 2>&1 || true
echo "pkg cache cleared"
