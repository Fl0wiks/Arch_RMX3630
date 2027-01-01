#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export PROOT_NO_SECCOMP=1
PROOT="$tools/usr/bin/proot"
QEMU="$tools/usr/bin/qemu-aarch64"
R="$base/rootfs"
chmod 700 "$R/etc/pacman.d/gnupg"
run() {
    "$PROOT" -0 -r "$R" -q "$QEMU" -b /proc -b /sys -b /dev -b /run -w / "$@"
}
echo "=== keyring check ==="
run /usr/bin/pacman-key --list-keys 2>&1 | grep -c '^pub'
echo "=== pacman -Sy ==="
run /usr/bin/pacman -Sy --noconfirm 2>&1 | tail -5
echo "=== upgrade urls ==="
run /usr/bin/pacman -Spu --noconfirm --print-format '%l' > "$base/work/upgrade-urls.txt" 2>"$base/work/upgrade-urls.err"
wc -l "$base/work/upgrade-urls.txt"
head -3 "$base/work/upgrade-urls.txt"
echo "=== install urls ==="
run /usr/bin/pacman -Sp --noconfirm --needed --print-format '%l' \
    sudo networkmanager dnsmasq busybox python openssh \
    alsa-utils alsa-ucm-conf pulseaudio pulseaudio-alsa \
    mesa mesa-utils libdrm upower polkit network-manager-applet iw \
    phosh phoc squeekboard phosh-mobile-settings \
    htop tmux git nano socat > "$base/work/install-urls.txt" 2>"$base/work/install-urls.err"
wc -l "$base/work/install-urls.txt"
head -3 "$base/work/install-urls.txt"
echo "=== errors ==="
tail -3 "$base/work/upgrade-urls.err" "$base/work/install-urls.err"
