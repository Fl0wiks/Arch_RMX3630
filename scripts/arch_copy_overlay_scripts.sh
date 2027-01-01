#!/usr/bin/env bash
set -euo pipefail
SRC=/mnt/a/rmx3630_work/PostMarketOS/rootfs
OV=/mnt/a/LinuxRMX3630/arch-overlay
mkdir -p "$OV/usr/local/sbin" "$OV/usr/local/bin" "$OV/sbin"
for f in rmx3630-load-audio rmx3630-load-gpu rmx3630-load-input rmx3630-wifi-service \
         rmx3630-wmt-launcher rmx3630-wmtdetect-init rmx3630-fix-device-permissions \
         rmx3630-softpower rmx3630-start-pulse-sink; do
    cp "$SRC/$f" "$OV/usr/local/sbin/$f"
    chmod 0755 "$OV/usr/local/sbin/$f"
done
chmod 0755 "$OV/sbin/rmx3630-systemd-wrapper" "$OV/usr/local/bin/rmx3630-phosh-session"
echo "overlay files:"
find "$OV" -type f | sort
echo "=== install log tail ==="
tail -5 "$HOME/rmx3630-arch/work/install.log" 2>/dev/null || true
echo "=== panfrost ==="
ls -la "$HOME/rmx3630-build/out-panfrost/drivers/gpu/drm/panfrost/panfrost.ko" 2>&1 || true
ps aux | grep -E 'cp -a|make|clang' | grep -v grep | head -3
