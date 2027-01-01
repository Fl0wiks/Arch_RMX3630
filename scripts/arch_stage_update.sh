#!/usr/bin/env bash
set -euo pipefail
R="$HOME/rmx3630-arch/rootfs"
MOD="$R/lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-panfrost"
OUT="$HOME/rmx3630-build/out-pf61/drivers/gpu/drm"
df -h "$HOME" | tail -1
echo "staging before:"
sha256sum "$MOD/panfrost.ko" "$MOD/gpu-sched.ko" 2>&1 || true
cp -f "$OUT/panfrost/panfrost.ko" "$MOD/panfrost.ko"
cp -f "$OUT/scheduler/gpu-sched.ko" "$MOD/gpu-sched.ko"
cp -f /mnt/a/LinuxRMX3630/arch-overlay/usr/local/sbin/rmx3630-load-gpu "$R/usr/local/sbin/rmx3630-load-gpu"
chmod 0755 "$R/usr/local/sbin/rmx3630-load-gpu"
mkdir -p "$R/usr/share/alsa/ucm2/platform-soc_sound"
cp -f "$R/usr/share/alsa/ucm2/mt6789mt6366/mt6789mt6366.conf" "$R/usr/share/alsa/ucm2/platform-soc_sound/platform-soc_sound.conf"
echo "staging after:"
sha256sum "$MOD/panfrost.ko" "$MOD/gpu-sched.ko"
grep -n "power_on\|mfgsys" "$R/usr/local/sbin/rmx3630-load-gpu"
ls -la "$R/usr/share/alsa/ucm2/platform-soc_sound/"
