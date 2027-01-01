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
    "$PROOT" -0 -r "$R" -q "$QEMU" -b /proc -b /sys -b /dev -w / "$@"
}

echo "=== host: systemd-tmpfiles ==="
systemd-tmpfiles --create --root="$R" 2>&1 | tail -5 || true
echo "=== host: ldconfig ==="
ldconfig -r "$R" 2>&1 | tail -5 || true
echo "=== host: systemd-hwdb ==="
systemd-hwdb --root="$R" update 2>&1 | tail -3 || true

echo "=== rootfs: update-ca-trust ==="
run /usr/bin/update-ca-trust 2>&1 | tail -3 || true
echo "=== rootfs: glib-compile-schemas ==="
run /usr/bin/glib-compile-schemas /usr/share/glib-2.0/schemas 2>&1 | tail -3 || true
echo "=== rootfs: gdk-pixbuf-query-loaders ==="
run /usr/bin/gdk-pixbuf-query-loaders --update-cache 2>&1 | tail -3 || true
echo "=== rootfs: gio-querymodules ==="
run /usr/bin/gio-querymodules /usr/lib/gio/modules 2>&1 | tail -3 || true
echo "=== rootfs: gtk-query-immodules-3.0 ==="
run /usr/bin/gtk-query-immodules-3.0 --update-cache 2>&1 | tail -3 || true
echo "=== rootfs: gtk4-querymodules ==="
run /usr/share/libalpm/scripts/gtk4-querymodules 2>&1 | tail -3 || true
echo "=== rootfs: update-desktop-database ==="
run /usr/bin/update-desktop-database --quiet 2>&1 | tail -3 || true
echo "=== rootfs: update-mime-database ==="
run /usr/bin/env PKGSYSTEM_ENABLE_FSYNC=0 /usr/bin/update-mime-database /usr/share/mime 2>&1 | tail -3 || true
echo "=== rootfs: dconf-update ==="
run /usr/share/libalpm/scripts/dconf-update 2>&1 | tail -3 || true
echo "=== rootfs: 40-fontconfig-config ==="
run /usr/share/libalpm/scripts/40-fontconfig-config /etc/fonts/conf.d 2>&1 | tail -3 || true
echo "=== rootfs: fc-cache ==="
run /usr/bin/fc-cache -s 2>&1 | tail -3 || true
echo "=== rootfs: gtk-update-icon-cache ==="
run /usr/share/libalpm/scripts/gtk-update-icon-cache 2>&1 | tail -3 || true
echo "=== done ==="
