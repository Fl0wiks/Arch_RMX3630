#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export PROOT_NO_SECCOMP=1
PROOT="$tools/usr/bin/proot"
QEMU="$tools/usr/bin/qemu-aarch64"
R="$base/rootfs"
LOG="$base/work/install2.log"
exec > >(tee -a "$LOG") 2>&1

run() {
    "$PROOT" -0 -r "$R" -q "$QEMU" -b /proc -b /sys -b /dev -b /run -w / "$@"
}

echo "=== [$(date)] full system upgrade (cached) ==="
run /usr/bin/pacman -Syu --noconfirm
echo "upgrade exit=$?"

echo "=== [$(date)] installing RMX3630 Arch packages (cached) ==="
run /usr/bin/pacman -S --noconfirm --needed \
    sudo networkmanager dnsmasq busybox python openssh \
    alsa-utils alsa-ucm-conf pulseaudio pulseaudio-alsa \
    mesa mesa-utils libdrm upower polkit network-manager-applet iw \
    phosh phoc squeekboard phosh-mobile-settings \
    htop tmux git nano socat
echo "install exit=$?"

echo "=== [$(date)] done ==="
run /usr/bin/pacman -Q | wc -l
du -sh "$R"
