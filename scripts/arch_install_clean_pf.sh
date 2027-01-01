#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
LOCAL="$HOME/rmx3630-build/out-pf61/drivers/gpu/drm/panfrost/panfrost.ko"
MODDIR=/lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-panfrost
echo "local: $(sha256sum "$LOCAL")"
strings "$LOCAL" | grep -c PFDBG || true
timeout 15 $R 'echo alive; uptime' || { echo "phone not reachable"; exit 1; }
cat "$LOCAL" | $R "cat > /root/panfrost-clean.ko && sha256sum /root/panfrost-clean.ko"
timeout 20 $R "cp -f $MODDIR/panfrost.ko $MODDIR/panfrost.ko.debug && cp -f /root/panfrost-clean.ko $MODDIR/panfrost.ko && sync && sha256sum $MODDIR/panfrost.ko && ls -la $MODDIR/ && (strings $MODDIR/panfrost.ko | grep -c PFDBG || true) && modinfo -F vermagic $MODDIR/panfrost.ko && modinfo -F depends $MODDIR/panfrost.ko"
