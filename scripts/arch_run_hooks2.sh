#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export PROOT_NO_SECCOMP=1
PROOT="$tools/usr/bin/proot"
QEMU="$tools/usr/bin/qemu-aarch64"
R="$base/rootfs"
run() {
    "$PROOT" -0 -r "$R" -q "$QEMU" -b /proc -b /sys -b /dev -w / "$@" </dev/null
}

echo "=== gdk-pixbuf dirs ==="
find "$R/usr/lib" -maxdepth 3 -iname '*gdk-pixbuf*' 2>/dev/null | head
find "$R/usr/lib" -path '*gdk-pixbuf*' -name '*.so' 2>/dev/null | head -5
echo "=== gtk4 modules dirs ==="
find "$R/usr/lib" -maxdepth 3 -type d -name 'modules' 2>/dev/null | grep -E 'gtk|gio' | head

echo "=== gdk-pixbuf-query-loaders ==="
run /usr/bin/gdk-pixbuf-query-loaders --update-cache 2>&1 | tail -3

echo "=== dconf update ==="
run /usr/bin/dconf update 2>&1 | tail -3

echo "=== 40-fontconfig-config ==="
run /usr/share/libalpm/scripts/40-fontconfig-config /etc/fonts/conf.d 2>&1 | tail -3

echo "=== fc-cache ==="
run /usr/bin/fc-cache -s 2>&1 | tail -3

echo "=== gtk-update-icon-cache ==="
run /usr/share/libalpm/scripts/gtk-update-icon-cache 2>&1 | tail -3

echo "=== gtk4-querymodules ==="
run /usr/share/libalpm/scripts/gtk4-querymodules <<< "/usr/lib/gtk-4.0/modules" 2>&1 | tail -3

echo "=== done ==="
