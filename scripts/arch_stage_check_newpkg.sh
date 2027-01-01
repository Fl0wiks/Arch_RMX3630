#!/usr/bin/env bash
R=$HOME/rmx3630-arch/rootfs
ls -l "$R/usr/lib/libgtop-2.0.so.11.1.2" "$R/usr/lib/libsimdutf.so.37.0.0" "$R/usr/lib/libvte-2.91-gtk4.so.0" "$R/usr/bin/fastbase64.coreutils" "$R/usr/bin/kgx" "$R/usr/share/applications/org.gnome.Console.desktop" 2>&1
ls -la "$R/home/user/" 2>&1 | head
ls -la "$R/home/user/.config/" 2>&1 | head
ls -la "$R/etc/systemd/system/sockets.target.wants/" 2>&1 | head
ls -la "$R/etc/systemd/system/multi-user.target.wants/" | head -20
cat "$R/etc/wifi/wifi.cfg" | head -3
