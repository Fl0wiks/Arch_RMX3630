#!/usr/bin/env bash
set -euo pipefail
OUT="$HOME/rmx3630-build/out-droidspaces"
echo "release: $(cat "$OUT/include/config/kernel.release")"
ls -la "$OUT/arch/arm64/boot/Image" "$OUT/vmlinux" "$OUT/Module.symvers"
echo "modules: $(find "$OUT" -name '*.ko' | wc -l)"
python3 /mnt/a/LinuxRMX3630/scripts/crc_compare.py \
  "$OUT/Module.symvers" \
  /mnt/a/rmx3630_audit_20261225_162127_reports/reports/kernel_Module.symvers.extracted \
  /mnt/a/LinuxRMX3630/research/rmx3630-kernel-ci/expected \
  > "$HOME/rmx3630-build/logs/crc-droidspaces.txt" 2>&1 || true
head -80 "$HOME/rmx3630-build/logs/crc-droidspaces.txt"
