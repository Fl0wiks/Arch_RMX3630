#!/usr/bin/env bash
set -euo pipefail
B="$HOME/rmx3630-build"
if [ ! -d "$B/kernel-pf" ]; then
  cp -a "$B/kernel" "$B/kernel-pf"
fi
echo "kernel-pf ready"
ls -ld "$B/kernel-pf"
