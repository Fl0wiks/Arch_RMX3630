#!/usr/bin/env bash
set -euo pipefail
B="$HOME/rmx3630-build"
OUT="$B/out-baseline"
echo "release: $(cat "$OUT/include/config/kernel.release")"
ls -la "$OUT/arch/arm64/boot/Image" "$OUT/vmlinux" "$OUT/Module.symvers"
echo "symvers lines: $(wc -l < "$OUT/Module.symvers")"
echo "modules: $(find "$OUT" -name '*.ko' | wc -l)"
echo "vermagic sample:"
find "$OUT" -name '*.ko' | head -1 | xargs -I{} sh -c 'modinfo -F vermagic {} 2>/dev/null || strings {} | grep -m1 vermagic'
python3 /mnt/a/LinuxRMX3630/scripts/crc_compare.py \
  "$OUT/Module.symvers" \
  /mnt/a/rmx3630_audit_20261225_162127_reports/reports/kernel_Module.symvers.extracted \
  /mnt/a/LinuxRMX3630/research/rmx3630-kernel-ci/expected \
  > "$B/logs/crc-baseline.txt" 2>&1 || true
head -120 "$B/logs/crc-baseline.txt"
