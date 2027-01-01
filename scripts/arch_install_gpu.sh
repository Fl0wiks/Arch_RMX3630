#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
MODDIR=/lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-panfrost
LOCAL="$HOME/rmx3630-build/out-pf61/drivers/gpu/drm/panfrost/panfrost.ko"
timeout 15 $R 'echo alive; uptime' || { echo "phone not reachable"; exit 1; }
cat "$LOCAL" | $R "cat > $MODDIR/panfrost.ko.new && mv $MODDIR/panfrost.ko.new $MODDIR/panfrost.ko && sha256sum $MODDIR/panfrost.ko"
cat /mnt/a/LinuxRMX3630/arch-overlay/usr/local/sbin/rmx3630-load-gpu | $R 'cat > /usr/local/sbin/rmx3630-load-gpu && chmod 0755 /usr/local/sbin/rmx3630-load-gpu && head -5 /usr/local/sbin/rmx3630-load-gpu'
echo "installed"
