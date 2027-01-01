#!/usr/bin/env bash
set -euo pipefail
IMG="$HOME/rmx3630-arch/out/rootfs.img"
T=$(mktemp -d)
debugfs -R "dump /lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-panfrost/panfrost.ko $T/panfrost.ko" "$IMG" >/dev/null 2>&1
debugfs -R "dump /usr/local/sbin/rmx3630-load-gpu $T/rmx3630-load-gpu" "$IMG" >/dev/null 2>&1
debugfs -R "dump /usr/share/alsa/ucm2/platform-soc_sound/platform-soc_sound.conf $T/ucm.conf" "$IMG" >/dev/null 2>&1
echo "panfrost in img: $(sha256sum "$T/panfrost.ko")"
echo "load-gpu power_on lines: $(grep -c power_on "$T/rmx3630-load-gpu")"
echo "ucm: $(cat "$T/ucm.conf" | head -2 | tr '\n' ' ')"
rm -rf "$T"
echo "boot_a out: $(sha256sum "$HOME/rmx3630-arch/out/boot_a.img")"
echo "misc out: $(sha256sum "$HOME/rmx3630-arch/out/misc.img")"
echo "rootfs out: $(sha256sum "$IMG")"
