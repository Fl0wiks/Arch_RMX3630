#!/usr/bin/env bash
IMG="$HOME/rmx3630-arch/out/rootfs.img"
for f in /usr/local/bin/umtprd /usr/local/sbin/rmx3630-mtp-service /etc/umtprd/umtprd.conf /home/user /home/user/Desktop /home/user/.config/gtk-3.0/bookmarks /usr/bin/kgx; do
  echo "== $f"
  debugfs -R "stat $f" "$IMG" 2>/dev/null | grep -E "Mode:|User:|Size:"
done
