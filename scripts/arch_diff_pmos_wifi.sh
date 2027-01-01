#!/usr/bin/env bash
P=/mnt/a/rmx3630_work/PostMarketOS/rootfs
O=/mnt/a/LinuxRMX3630/arch-overlay
for f in rmx3630-wifi-service rmx3630-wmt-launcher rmx3630-wmtdetect-init; do
  echo "===== $f"
  diff -u "$P/$f" "$O/usr/local/sbin/$f" 2>&1 | head -60
done
echo "===== service"
diff -u "$P/rmx3630-wifi.service" "$O/etc/systemd/system/rmx3630-wifi.service" 2>&1 | head -40
echo "===== pmos service"
cat "$P/rmx3630-wifi.service"
