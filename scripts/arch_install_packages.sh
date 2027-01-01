#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export PROOT_NO_SECCOMP=1
PROOT="$tools/usr/bin/proot"
QEMU="$tools/usr/bin/qemu-aarch64"
R="$base/rootfs"
mkdir -p "$base/work"
LOG="$base/work/install.log"
exec > >(tee -a "$LOG") 2>&1

run() {
    "$PROOT" -0 -r "$R" -q "$QEMU" -b /proc -b /sys -b /dev -b /run -w / "$@"
}

echo "=== [$(date)] removing stock kernel/firmware/legacy network packages ==="
run /usr/bin/pacman -Rns --noconfirm \
    linux-aarch64 mkinitcpio mkinitcpio-busybox \
    linux-firmware linux-firmware-amdgpu linux-firmware-atheros \
    linux-firmware-broadcom linux-firmware-cirrus linux-firmware-intel \
    linux-firmware-mediatek linux-firmware-nvidia linux-firmware-other \
    linux-firmware-radeon linux-firmware-realtek linux-firmware-whence \
    netctl dhcpcd net-tools
echo "remove exit=$?"

echo "=== [$(date)] full system upgrade ==="
run /usr/bin/pacman -Syu --noconfirm
echo "upgrade exit=$?"

echo "=== [$(date)] installing RMX3630 Arch packages ==="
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
