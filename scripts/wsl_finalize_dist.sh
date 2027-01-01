#!/usr/bin/env bash
set -euo pipefail
B="$HOME/rmx3630-build"
OUT="$B/out-droidspaces"
DIST="$B/dist"
python3 /mnt/a/LinuxRMX3630/research/rmx3630-kernel-ci/scripts/compare_symbols.py "$OUT" /mnt/a/LinuxRMX3630/research/rmx3630-kernel-ci/expected > "$DIST/crc-report.txt" || true
cp "$B/qemu-test/qemu.log" "$DIST/qemu-test.log"
(cd "$DIST" && sha256sum boot.img Image Image.gz Module.symvers System.map kernel.config crc-report.txt > SHA256SUMS)
rm -rf /mnt/a/LinuxRMX3630/dist
cp -r "$DIST" /mnt/a/LinuxRMX3630/dist
ls -la /mnt/a/LinuxRMX3630/dist
cat /mnt/a/LinuxRMX3630/dist/SHA256SUMS
