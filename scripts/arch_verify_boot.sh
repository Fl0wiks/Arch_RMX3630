#!/usr/bin/env bash
set -uo pipefail
img="$HOME/rmx3630-arch/out/boot_a.img"
avb="$HOME/rmx3630-build/tools/avb/avbtool.py"
python3 "$avb" info_image --image "$img" 2>&1 | head -30
echo "=== verify ==="
python3 "$avb" verify_image --image "$img" --key "$HOME/rmx3630-build/tools/mkbootimg/tests/data/testkey_rsa2048.pem" 2>&1 | tail -5
echo "=== sha256 ==="
sha256sum "$img"
