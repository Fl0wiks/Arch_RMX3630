#!/usr/bin/env bash
set -uo pipefail
IMG="$HOME/rmx3630-arch/out/rootfs.img"
D() { debugfs -R "$1" "$IMG" 2>/dev/null; }
echo "== key files"
for f in /vendor/firmware/wifi.cfg /vendor/firmware/wifi_sigma.cfg /vendor/firmware/txpowerctrl.cfg /usr/local/bin/umtprd /usr/local/sbin/rmx3630-mtp-service /etc/umtprd/umtprd.conf /etc/udev/rules.d/99-rmx3630-hide-stock-volumes.rules /usr/bin/kgx /usr/lib/firmware/regulatory.db /usr/share/applications/org.gnome.Console.desktop /home/user/.config/gtk-3.0/bookmarks /etc/systemd/system/rmx3630-mtp.service; do
  printf "%-70s " "$f"
  D "stat $f" | awk '/Type:/{t=$2} /Mode:/{m=$2} /User:/{u=$4} /Size:/{s=$2} END{print t, m, "uid="u, "size="s}'
done
echo "== bookmarks content"
D "cat /home/user/.config/gtk-3.0/bookmarks"
echo "== phosh unit"
D "cat /etc/systemd/system/rmx3630-phosh-direct.service" | grep -E "Requires|After"
echo "== umtprd conf"
D "cat /etc/umtprd/umtprd.conf" | grep -E "loop_on|show_hidden|storage|product|manufacturer"
echo "== enabled wants"
D "ls /etc/systemd/system/multi-user.target.wants" | tr -s ' ' '\n' | grep -E "rmx3630|avahi|sshd|Network" | sort
D "ls /etc/systemd/system/sockets.target.wants" | tr -s ' ' '\n' | grep -E "avahi" | sort
D "ls /etc/systemd/system/graphical.target.wants" | tr -s ' ' '\n' | grep -E "rmx3630" | sort
echo "== home dirs"
D "ls /home/user" | tr -s ' ' '\n' | grep -v '^\.' | grep -v '^$' | sort | tr '\n' ' '; echo
echo "== wrapper strings"
D "cat /usr/bin/rmx3630-systemd-wrapper" | grep -E "product|configuration" | head -4
echo "== image hash/size"
ls -la "$IMG"; sha256sum "$IMG"
