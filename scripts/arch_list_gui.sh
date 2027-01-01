#!/usr/bin/env bash
set -uo pipefail
R="$HOME/rmx3630-arch/rootfs"
ls "$R/var/lib/pacman/local" | sed 's/-[0-9][^-]*-[0-9]*$//' | grep -iE 'phosh|phoc|squeek|gnome|gtk|mutter|weston|sway|plasma|xfce|lxqt|mate|cinnamon|wayland|wlroots|feedbackd|iio|upower|network-manager|nm-|applet|console|nautilus|epiphany|firefox|chromium|terminal|foot|alacritty|kgx|pavucontrol|gnome-calls|chatty|megapixels|gnome-text|gnome-calc|gnome-clocks|gnome-weather|gnome-maps|gnome-music|gnome-photos|gnome-camera|gnome-contacts|gnome-calendar|gnome-software|gnome-control|gnome-settings|gnome-shell|gnome-session|xdg-desktop|desktop-file|adwaita|icon-theme|font' | sort | tr '\n' ' '
echo
echo "=== phosh version ==="
ls "$R/var/lib/pacman/local" | grep -E '^(phosh|phoc|squeekboard|phosh-mobile-settings)-'
echo "=== phosh binary ==="
ls -la "$R/usr/lib/phosh/phosh" 2>&1
echo "=== session script ==="
cat "$R/usr/local/bin/rmx3630-phosh-session"
