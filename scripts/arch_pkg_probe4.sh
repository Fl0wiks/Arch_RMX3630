#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export PROOT_NO_SECCOMP=1
PROOT="$tools/usr/bin/proot"
QEMU="$tools/usr/bin/qemu-aarch64"
R="$base/rootfs"
run() { "$PROOT" -0 -r "$R" -q "$QEMU" -b /proc -b /sys -b /dev -w / "$@"; }
for p in gnome-console kgx foot gnome-terminal xfce4-terminal lxterminal xterm kitty alacritty tilix sakura; do
  echo "--- $p"
  run /usr/bin/pacman -Si "$p" 2>&1 | grep -E "^(Repository|Name|Version|Depends|Installed Size|Download Size)" | head -6
done
