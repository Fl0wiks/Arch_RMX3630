#!/usr/bin/env bash
set -uo pipefail
R="$HOME/rmx3630-arch/rootfs"
echo "=== gnome packages ==="
ls "$R/var/lib/pacman/local" | grep -E '^(gnome-shell|mutter|gnome-session|gnome-settings-daemon|gdm|gnome-desktop|gnome-shell-extensions|gnome-control-center|gnome-tweaks|gnome-terminal|kgx|gnome-console|gnome-mobile|phosh|phoc)-' | sort
echo "=== binaries ==="
ls -la "$R/usr/bin/gnome-shell" "$R/usr/bin/mutter" "$R/usr/bin/gnome-session" "$R/usr/bin/gdm" "$R/usr/lib/gnome-shell" 2>&1 | head -10
echo "=== gdm units ==="
ls "$R/usr/lib/systemd/system/" | grep -iE 'gdm|gnome' | head -10
echo "=== gnome-shell version ==="
ls "$R/var/lib/pacman/local" | grep -E '^gnome-shell-'
echo "=== mutter version ==="
ls "$R/var/lib/pacman/local" | grep -E '^mutter-'
echo "=== gdm installed? ==="
ls "$R/var/lib/pacman/local" | grep -E '^gdm-' || echo "no gdm"
echo "=== gnome-session desktop files ==="
ls "$R/usr/share/wayland-sessions/" "$R/usr/share/xsessions/" 2>&1
