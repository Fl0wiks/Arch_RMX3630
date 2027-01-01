#!/usr/bin/env bash
R=$HOME/rmx3630-arch/rootfs
OV=/mnt/a/LinuxRMX3630/arch-overlay
echo "== diff overlay vs staging =="
for f in $(cd "$OV" && find . -type f | sed 's|^\./||'); do
  if [ -f "$R/$f" ]; then
    if ! cmp -s "$OV/$f" "$R/$f"; then echo "DIFF $f"; fi
  else
    echo "MISSING $f"
  fi
done
echo "== staging extra services =="
ls -la "$R/etc/systemd/system/" | head -30
echo "== enabled wants =="
ls -la "$R/etc/systemd/system/multi-user.target.wants/" 2>/dev/null | head -30
ls -la "$R/etc/systemd/system/graphical.target.wants/" 2>/dev/null | head -20
