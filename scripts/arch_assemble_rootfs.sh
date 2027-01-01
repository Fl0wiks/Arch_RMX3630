#!/usr/bin/env bash
set -euo pipefail
base="$HOME/rmx3630-arch"
R="$base/rootfs"
stock="$base/stock"
ov=/mnt/a/LinuxRMX3630/arch-overlay
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export PROOT_NO_SECCOMP=1
PROOT="$tools/usr/bin/proot"
QEMU="$tools/usr/bin/qemu-aarch64"
run() { "$PROOT" -0 -r "$R" -q "$QEMU" -b /proc -b /sys -b /dev -b /run -w / "$@"; }
KVER=5.10.209-android12-9-o-gae960139474e

echo "=== overlay ==="
chmod 0755 "$R"
rm -rf "$R/host-rootfs"
cp -a "$ov/usr/." "$R/usr/"
cp -a "$ov/etc/." "$R/etc/"
cp -a "$ov/vendor/." "$R/vendor/"
install -Dm0755 "$ov/sbin/rmx3630-systemd-wrapper" "$R/usr/bin/rmx3630-systemd-wrapper"
python3 /mnt/a/LinuxRMX3630/scripts/arch_patch_phosh_threshold.py "$R/usr/lib/phosh/phosh"
run /usr/bin/update-desktop-database /usr/local/share/applications >/dev/null 2>&1 || true
run /usr/bin/glib-compile-schemas /usr/share/glib-2.0/schemas
for f in "$R"/usr/local/sbin/rmx3630-* "$R"/usr/local/bin/rmx3630-* "$R/usr/bin/rmx3630-systemd-wrapper"; do
    chmod 0755 "$f"
done
# drvfs copies files/dirs with 0777; normalize permissions.
find "$R" -type d -exec chmod 0755 {} + 2>/dev/null || true
find "$R" -type f -perm -0002 -exec chmod go-w {} + 2>/dev/null || true
chmod 1777 "$R/tmp" "$R/var/tmp"
chmod 0700 "$R/root"
chmod 0555 "$R/proc" "$R/sys"
chmod 0700 "$R/etc/ssl/private" 2>/dev/null || true
chmod 0600 "$R/etc/shadow" "$R/etc/gshadow" 2>/dev/null || true
chmod 0440 "$R/etc/sudoers" 2>/dev/null || true

echo "=== users ==="
run /usr/bin/groupadd -g 10000 user 2>/dev/null || true
run /usr/bin/useradd -u 10000 -g user -m -d /home/user -s /bin/bash \
    -G wheel,video,audio,input,render,storage,network,rfkill,users user 2>/dev/null || true
run /usr/bin/usermod -aG wheel,video,audio,input,render,storage,network,rfkill,users user 2>/dev/null || true
echo 'user:rmx3630' | run /usr/bin/chpasswd
echo 'root:rmx3630' | run /usr/bin/chpasswd
sed -i 's/^# %wheel ALL=(ALL:ALL) ALL/%wheel ALL=(ALL:ALL) ALL/' "$R/etc/sudoers"
for d in Desktop Documents Downloads Music Pictures Videos Public Templates Projects; do
    mkdir -p "$R/home/user/$d"
done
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

echo "=== system config ==="
printf 'rmx3630\n' > "$R/etc/hostname"
printf '127.0.0.1 localhost\n::1 localhost\n127.0.1.1 rmx3630\n' > "$R/etc/hosts"
printf 'LANG=C.UTF-8\n' > "$R/etc/locale.conf"
ln -sfn /usr/share/zoneinfo/Europe/Moscow "$R/etc/localtime"
ln -sfn /run/systemd/resolve/resolv.conf "$R/etc/resolv.conf"
printf '# / is mounted by the RMX3630 initramfs from /dev/sdc71 (userdata).\n' > "$R/etc/fstab"
cat > "$R/etc/pacman.d/mirrorlist" <<'EOF'
Server = http://mirror.archlinuxarm.org/$arch/$repo
Server = https://mirrors.aliyun.com/archlinuxarm/$arch/$repo
Server = https://mirrors.bfsu.edu.cn/archlinuxarm/$arch/$repo
Server = https://mirror.iscas.ac.cn/archlinuxarm/$arch/$repo
Server = https://mirrors.ocf.berkeley.edu/archlinuxarm/$arch/$repo
EOF
grep -q '^DisableSandbox' "$R/etc/pacman.conf" || sed -i '/^\[options\]/a DisableSandbox' "$R/etc/pacman.conf"
sed -i 's/^DownloadUser = alpm/DownloadUser = root/' "$R/etc/pacman.conf"

echo "=== modules ==="
python3 /mnt/a/LinuxRMX3630/scripts/arch_install_modules.py
run /usr/bin/depmod -b / "$KVER"
ls -la "$R/usr/lib/modules/$KVER/" | head

echo "=== firmware ==="
mkdir -p "$R/vendor/firmware" "$R/odm/firmware" "$R/etc/wifi" "$R/odm/etc/wifi"
for f in "$stock/vendor/"*; do
    b="${f##*/}"
    case "$b" in wpa_supplicant*.conf|p2p_supplicant_overlay.conf) continue ;; esac
    install -m 0644 "$f" "$R/vendor/firmware/$b"
done
for c in wifi.cfg wifisar.cfg txpowerctrl.cfg; do
    install -m 0644 "$stock/odm/$c" "$R/etc/wifi/$c"
    install -m 0644 "$stock/odm/$c" "$R/odm/etc/wifi/$c"
done
# The gen4m WLAN driver requests these through request_firmware(), which only
# searches firmware_class.path (/vendor/firmware); missing files stall probe.
install -m 0644 "$R/etc/wifi/wifi.cfg" "$R/vendor/firmware/wifi.cfg"
install -m 0644 "$R/etc/wifi/wifi.cfg" "$R/vendor/firmware/wifi_sigma.cfg"
install -m 0644 "$R/etc/wifi/txpowerctrl.cfg" "$R/vendor/firmware/txpowerctrl.cfg"
install -m 0644 "$stock/odm/sipa.bin" "$R/odm/firmware/sipa.bin"

echo "=== systemd enable ==="
mkdir -p "$R/etc/systemd/system/multi-user.target.wants" "$R/etc/systemd/system/graphical.target.wants"
for u in NetworkManager.service sshd.service systemd-resolved.service avahi-daemon.service; do
    if [ -f "$R/usr/lib/systemd/system/$u" ]; then
        ln -sfn "/usr/lib/systemd/system/$u" "$R/etc/systemd/system/multi-user.target.wants/$u"
    else
        echo "WARNING: missing unit $u"
    fi
done
mkdir -p "$R/etc/systemd/system/sockets.target.wants"
if [ -f "$R/usr/lib/systemd/system/avahi-daemon.socket" ]; then
    ln -sfn /usr/lib/systemd/system/avahi-daemon.socket "$R/etc/systemd/system/sockets.target.wants/avahi-daemon.socket"
fi
for u in bluetooth.service ModemManager.service; do
    if [ -f "$R/usr/lib/systemd/system/$u" ]; then
        ln -sfn "/usr/lib/systemd/system/$u" "$R/etc/systemd/system/multi-user.target.wants/$u"
    fi
done
for u in rmx3630-audio.service rmx3630-battery.service rmx3630-charge-limit.service \
         rmx3630-gpu.service rmx3630-wifi.service rmx3630-input.service rmx3630-softpower.service \
         rmx3630-mtp.service rmx3630-poweroff.service rmx3630-modem.service rmx3630-at-tty.service \
         rmx3630-bluetooth.service; do
    if [ -f "$R/etc/systemd/system/$u" ]; then
        ln -sfn "../$u" "$R/etc/systemd/system/multi-user.target.wants/$u"
    else
        echo "WARNING: missing unit $u"
    fi
done
for u in rmx3630-phosh-direct.service rmx3630-pulse-sink.service; do
    ln -sfn "../$u" "$R/etc/systemd/system/graphical.target.wants/$u"
done
mkdir -p "$R/etc/systemd/system/poweroff.target.wants"
ln -sfn ../rmx3630-poweroff-guard.service \
    "$R/etc/systemd/system/poweroff.target.wants/rmx3630-poweroff-guard.service"
ln -sfn /usr/lib/systemd/system/graphical.target "$R/etc/systemd/system/default.target"
# NetworkManager manages the network; disable the tarball's systemd-networkd.
rm -f "$R/etc/systemd/system/multi-user.target.wants/systemd-networkd.service"
rm -f "$R/etc/systemd/system/sockets.target.wants/systemd-networkd.socket"
rm -f "$R/etc/systemd/system/multi-user.target.wants/systemd-networkd-wait-online.service"
# Normalize overlay config modes (drvfs copies are 0777).
chmod 0644 "$R"/etc/systemd/system/rmx3630-*.service \
    "$R"/etc/udev/rules.d/78-mm-rmx3630-at-tty.rules \
    "$R"/etc/udev/rules.d/99-rmx3630-device-permissions.rules \
    "$R"/etc/udev/rules.d/99-rmx3630-hide-stock-volumes.rules \
    "$R"/vendor/etc/mdota/*.mcfopota "$R"/vendor/etc/mdota/*.mcfota \
    "$R"/etc/umtprd/umtprd.conf \
    "$R"/etc/NetworkManager/conf.d/99-rmx3630-usb-unmanaged.conf \
    "$R"/etc/polkit-1/rules.d/49-rmx3630-network.rules \
    "$R"/etc/polkit-1/rules.d/49-rmx3630-modemmanager.rules \
    "$R"/etc/libinput/local-overrides.quirks \
    "$R"/etc/systemd/system/upower.service.d/50-rmx3630.conf \
    "$R"/etc/systemd/system/poweroff.target.d/*.conf \
    "$R"/etc/systemd/system.conf.d/*.conf \
    "$R"/etc/md1d.conf \
    "$R"/usr/local/share/applications/*.desktop \
    "$R"/etc/ssh/sshd_config.d/99-rmx3630-ssh.conf \
    "$R"/etc/phosh/rmx3630-phoc.ini \
    "$R"/usr/share/glib-2.0/schemas/99-rmx3630-phosh.gschema.override \
    "$R"/usr/share/glib-2.0/schemas/99-rmx3630-chatty.gschema.override \
    "$R"/usr/share/alsa/ucm2/mt6789mt6366/*.conf \
    "$R"/usr/share/alsa/ucm2/conf.d/mt6789-mt6366/*.conf
rm -f "$R"/etc/ssh/ssh_host_*
rm -f "$R/etc/machine-id"
# Never ship personal NVRAM/IMEI or runtime modem logs; the device-local
# prepare service copies nvdata/protect1/protect2 read-only on first boot.
rm -rf "$R/var/lib/md1_nvdata/md" "$R/var/lib/md1_protect1/md" \
    "$R/var/lib/md1_protect2/md" "$R/var/log/md1" "$R/run/md1d"
rm -rf "$R/var/cache/pacman/pkg/"*
rm -f "$R/etc/pacman.d/gnupg/pubring.kbx~"
rm -rf "$R/host-rootfs"
echo "=== assemble done ==="
du -sh "$R"
