#!/usr/bin/env bash
set -euo pipefail
R="$HOME/rmx3630-arch/rootfs"
OV=/mnt/a/LinuxRMX3630/arch-overlay
cp -a "$OV/usr/." "$R/usr/"
cp -a "$OV/etc/." "$R/etc/"
install -Dm0755 "$OV/sbin/rmx3630-systemd-wrapper" "$R/usr/bin/rmx3630-systemd-wrapper"
chmod 0755 "$R/usr/local/bin/umtprd" "$R/usr/local/sbin/rmx3630-mtp-service" "$R/usr/bin/rmx3630-systemd-wrapper"
chmod 0644 "$R/etc/umtprd/umtprd.conf" "$R/etc/systemd/system/rmx3630-mtp.service" "$R/etc/systemd/system/rmx3630-phosh-direct.service" "$R/etc/udev/rules.d/99-rmx3630-hide-stock-volumes.rules"
chmod 0755 "$R/etc/udev/rules.d" "$R/etc/umtprd"
install -m 0644 "$R/etc/wifi/wifi.cfg" "$R/vendor/firmware/wifi.cfg"
install -m 0644 "$R/etc/wifi/wifi.cfg" "$R/vendor/firmware/wifi_sigma.cfg"
install -m 0644 "$R/etc/wifi/txpowerctrl.cfg" "$R/vendor/firmware/txpowerctrl.cfg"
for d in Desktop Documents Downloads Music Pictures Videos Public Templates Projects; do mkdir -p "$R/home/user/$d"; done
mkdir -p "$R/home/user/.config/gtk-3.0" "$R/home/user/.config/gtk-4.0"
printf 'file:/// 107 GB (root)\n' > "$R/home/user/.config/gtk-3.0/bookmarks"
cp "$R/home/user/.config/gtk-3.0/bookmarks" "$R/home/user/.config/gtk-4.0/bookmarks"
chmod 0600 "$R/home/user/.config/gtk-3.0/bookmarks" "$R/home/user/.config/gtk-4.0/bookmarks"
cat > "$R/home/user/.config/user-dirs.dirs" <<'EOD'
# This file is written by xdg-user-dirs-update
# If you want to change or add directories, just edit the line you're
# interested in. All local changes will be retained on the next run.
# Format is XDG_xxx_DIR="$HOME/yyy", where yyy is a shell-escaped
# homedir-relative path, or XDG_xxx_DIR="/yyy", where /yyy is an
# absolute path. No other format is supported.
# 
XDG_DESKTOP_DIR="$HOME/Desktop"
XDG_DOWNLOAD_DIR="$HOME/Downloads"
XDG_TEMPLATES_DIR="$HOME/Templates"
XDG_PUBLICSHARE_DIR="$HOME/Public"
XDG_DOCUMENTS_DIR="$HOME/Documents"
XDG_MUSIC_DIR="$HOME/Music"
XDG_PICTURES_DIR="$HOME/Pictures"
XDG_VIDEOS_DIR="$HOME/Videos"
XDG_PROJECTS_DIR="$HOME/Projects"
EOD
printf 'C\n' > "$R/home/user/.config/user-dirs.locale"
chmod 0600 "$R/home/user/.config/user-dirs.dirs" "$R/home/user/.config/user-dirs.locale"
mkdir -p "$R/etc/systemd/system/multi-user.target.wants" "$R/etc/systemd/system/sockets.target.wants"
ln -sfn /usr/lib/systemd/system/avahi-daemon.service "$R/etc/systemd/system/multi-user.target.wants/avahi-daemon.service"
ln -sfn /usr/lib/systemd/system/avahi-daemon.socket "$R/etc/systemd/system/sockets.target.wants/avahi-daemon.socket"
ln -sfn ../rmx3630-mtp.service "$R/etc/systemd/system/multi-user.target.wants/rmx3630-mtp.service"
echo "== verify"
ls -la "$R/usr/local/bin/umtprd" "$R/usr/local/sbin/rmx3630-mtp-service" "$R/etc/umtprd/umtprd.conf" "$R/vendor/firmware/wifi.cfg" "$R/vendor/firmware/wifi_sigma.cfg" "$R/vendor/firmware/txpowerctrl.cfg" "$R/etc/udev/rules.d/99-rmx3630-hide-stock-volumes.rules" "$R/etc/systemd/system/multi-user.target.wants/" "$R/etc/systemd/system/sockets.target.wants/avahi-daemon.socket" "$R/home/user/.config/gtk-3.0/bookmarks"
ls -la "$R/usr/lib/systemd/system/avahi-daemon.service" "$R/usr/lib/systemd/system/avahi-daemon.socket"
grep -n "user-runtime-dir\|Requires" "$R/etc/systemd/system/rmx3630-phosh-direct.service"
echo "== done"
