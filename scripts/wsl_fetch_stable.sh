#!/usr/bin/env bash
set -euo pipefail
D="$HOME/rmx3630-build/stable-patches"
mkdir -p "$D"
cd "$D"
for i in 198 199 200 201 202 203 204 205 206 207 208; do
  j=$((i + 1))
  f="patch-5.10.${i}-${j}.xz"
  if [ ! -f "$f" ]; then
    curl -fsSL -o "$f" "https://cdn.kernel.org/pub/linux/kernel/v5.x/incr/$f" || echo "FAIL $f"
  fi
done
ls -la
echo "---"
df -h "$HOME" /mnt/d 2>/dev/null | head
