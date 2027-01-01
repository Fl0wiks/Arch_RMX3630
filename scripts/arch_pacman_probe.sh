#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export PROOT_NO_SECCOMP=1
PROOT="$tools/usr/bin/proot"
QEMU="$tools/usr/bin/qemu-aarch64"
R="$base/rootfs"

sed -i 's/^DownloadUser = alpm/DownloadUser = root/' "$R/etc/pacman.conf"

run() {
    "$PROOT" -0 -r "$R" -q "$QEMU" -b /proc -b /sys -b /dev -b /run -w / "$@"
}

echo "=== pacman -Sy ==="
run /usr/bin/pacman -Sy --noconfirm 2>&1 | tail -10
echo "=== package availability ==="
for p in sway cage weston squeekboard phosh greetd seatd pipewire pipewire-pulse pulseaudio networkmanager openssh sudo mesa mesa-utils libdrm alsa-utils upower polkit network-manager-applet python iw wpa_supplicant dnsmasq busybox nano vim htop tmux git foot wvkbd onboard xdg-desktop-portal-wlr xdg-desktop-portal-gtk polkit-gnome brightnessctl; do
    res=$(run /usr/bin/pacman -Si "$p" 2>/dev/null | grep -E '^(Repository|Version)' | tr '\n' ' ')
    if [ -n "$res" ]; then
        echo "OK   $p: $res"
    else
        echo "MISS $p"
    fi
done
