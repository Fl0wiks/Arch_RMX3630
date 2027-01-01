#!/usr/bin/env bash
set -uo pipefail
echo "=== out-baseline config diff vs stock ==="
diff <(sort /mnt/a/LinuxRMX3630/boot_config.extracted) <(sort "$HOME/rmx3630-build/out-baseline/.config") | head -40
echo "=== out-baseline modules ==="
find "$HOME/rmx3630-build/out-baseline" -name '*.ko' | wc -l
find "$HOME/rmx3630-build/out-baseline" -name 'gpu_sched.ko' -o -name 'panfrost.ko'
echo "=== out-droidspaces gpu modules ==="
find "$HOME/rmx3630-build/out-droidspaces" -name 'gpu_sched.ko' -o -name 'panfrost.ko'
echo "=== kernel-209 ==="
ls "$HOME/rmx3630-build/kernel-209" | head -20
echo "=== dist ==="
ls -la "$HOME/rmx3630-build/dist"
echo "=== logs ==="
ls -la "$HOME/rmx3630-build/logs" | tail -20
echo "=== compare CRC: stock scp.ko __versions vs out-droidspaces Module.symvers ==="
python3 - <<'EOF'
import struct, re, sys
def read_versions(path):
    data = open(path,'rb').read()
    # find __versions section via readelf-like parsing is complex; use modinfo? Instead parse ELF sections with pyelftools? not installed.
    return data
EOF
which readelf objdump
readelf -S "$HOME/rmx3630-arch/stock/vendor_dlkm/lib/modules/scp.ko" | grep -E '__versions|__ksymtab' | head
