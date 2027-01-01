#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
LOCAL="$HOME/rmx3630-build/out-pf61/drivers/gpu/drm/panfrost/panfrost.ko"
timeout 15 $R 'echo alive; uptime' || { echo "phone not reachable"; exit 1; }
cat "$LOCAL" | $R 'cat > /root/panfrost.ko && ls -la /root/panfrost.ko'
cat /mnt/a/LinuxRMX3630/scripts/pf_full_phone.sh | $R 'cat > /root/pf_full.sh && chmod +x /root/pf_full.sh'
timeout 25 $R '/root/pf_full.sh'
echo "rc=$?"
